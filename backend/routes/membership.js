const router = require('express').Router();
const jwt = require('jsonwebtoken');
const Membership = require('../models/membership');
const Purchase = require('../models/purchase');
const User = require('../models/user');

// 中间件：验证 token
const authenticateToken = async (req, res, next) => {
  try {
    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1];
    
    if (!token) {
      return res.status(401).json({ message: '未登录' });
    }

    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    const user = await User.findById(decoded.userId);
    
    if (!user) {
      return res.status(401).json({ message: '用户不存在' });
    }

    req.user = user;
    next();
  } catch (error) {
    return res.status(401).json({ message: '无效的 token' });
  }
};

// 初始化会员计划
router.post('/init', async (req, res) => {
  try {
    // 检查是否已经有会员计划
    const count = await Membership.countDocuments();
    if (count > 0) {
      return res.status(400).json({ message: '会员计划已存在' });
    }

    // 创建默认会员计划
    const memberships = await Membership.create([
      {
        name: '月卡',
        duration: 30,
        price: 30,
        isRecommended: false
      },
      {
        name: '季卡',
        duration: 90,
        price: 80,
        isRecommended: true
      },
      {
        name: '年卡',
        duration: 365,
        price: 280,
        isRecommended: false
      }
    ]);

    res.status(201).json(memberships);
  } catch (error) {
    res.status(500).json({ message: '服务器错误', error: error.message });
  }
});

// 获取会员计划列表
router.get('/plans', async (req, res) => {
  try {
    const memberships = await Membership.find().sort('price');
    res.json(memberships);
  } catch (error) {
    res.status(500).json({ message: '服务器错误', error: error.message });
  }
});

// 购买会员
router.post('/purchase', authenticateToken, async (req, res) => {
  try {
    const { membershipId } = req.body;
    const userId = req.user._id;

    // 查找会员计划
    const membership = await Membership.findById(membershipId);
    if (!membership) {
      return res.status(404).json({ message: '会员计划不存在' });
    }

    // 计算到期时间
    const currentUser = await User.findById(userId);
    const now = new Date();
    let expireDate;

    if (currentUser.vipExpireDate && currentUser.vipExpireDate > now) {
      // 如果当前会员未到期，在现有到期时间基础上增加
      expireDate = new Date(currentUser.vipExpireDate);
      expireDate.setDate(expireDate.getDate() + membership.duration);
    } else {
      // 如果已到期或未开通，从当前时间开始计算
      expireDate = new Date();
      expireDate.setDate(expireDate.getDate() + membership.duration);
    }

    // 创建购买记录
    const purchase = await Purchase.create({
      userId,
      membershipId,
      price: membership.price,
      expireDate
    });

    // 更新用户会员到期时间
    await User.findByIdAndUpdate(userId, {
      vipExpireDate: expireDate
    });

    res.status(201).json({
      message: '购买成功',
      purchase,
      expireDate
    });
  } catch (error) {
    res.status(500).json({ message: '服务器错误', error: error.message });
  }
});

// 获取用户购买记录
router.get('/purchases', authenticateToken, async (req, res) => {
  try {
    const purchases = await Purchase.find({ userId: req.user._id })
      .populate('membershipId')
      .sort('-purchaseDate');
    res.json(purchases);
  } catch (error) {
    res.status(500).json({ message: '服务器错误', error: error.message });
  }
});

module.exports = router; 