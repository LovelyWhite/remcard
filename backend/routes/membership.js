import express from 'express'
import Membership from '../models/membership.js'
import Purchase from '../models/purchase.js'
import User from '../models/user.js'
import authenticateToken from '../utils/auth_middleware.js'
import { fileURLToPath } from 'url'
import { dirname } from 'path'
import { AlipaySdk } from 'alipay-sdk'
import fs from 'fs'
import path from 'path'
const router = express.Router()
const __filename = fileURLToPath(import.meta.url)
const __dirname = dirname(__filename)

// 初始化支付宝SDK
const alipaySdk = new AlipaySdk({
  appId: '2021005122642569',
  privateKey: fs.readFileSync(
    path.join(__dirname, '../certs/private-key.pem'),
    'ascii'
  ),
  // 设置支付宝公钥
  alipayPublicKey: fs.readFileSync(
    path.join(__dirname, '../certs/alipay-public-key.pem'),
    'ascii'
  ),
})

// 初始化会员计划
router.post('/init', async (req, res) => {
  try {
    // 检查是否已经有会员计划
    const count = await Membership.countDocuments()
    if (count > 0) {
      return res.status(400).json({ message: '会员计划已存在' })
    }

    // 创建默认会员计划
    const memberships = await Membership.create([
      {
        name: '月卡',
        duration: 30,
        price: 30,
        isRecommended: false,
      },
      {
        name: '季卡',
        duration: 90,
        price: 80,
        isRecommended: true,
      },
      {
        name: '年卡',
        duration: 365,
        price: 280,
        isRecommended: false,
      },
    ])

    res.status(201).json(memberships)
  } catch (error) {
    res.status(500).json({ message: '服务器错误', error: error.message })
  }
})

// 获取会员计划列表
router.get('/plans', async (req, res) => {
  try {
    const memberships = await Membership.find().sort('price')
    res.json(memberships)
  } catch (error) {
    res.status(500).json({ message: '服务器错误', error: error.message })
  }
})

// 购买会员
router.post('/purchase', authenticateToken, async (req, res) => {
  try {
    const { membershipId } = req.body
    const userId = req.user._id

    // 查找会员计划
    const membership = await Membership.findById(membershipId)
    if (!membership) {
      return res.status(404).json({ message: '会员计划不存在' })
    }

    // 生成订单号
    const orderId = `VIP${Date.now()}${Math.floor(Math.random() * 1000)}`

    // 准备支付宝订单参数
    const bizContent = {
      out_trade_no: orderId,
      total_amount: membership.price.toFixed(2),
      subject: `${membership.name}会员`,
      product_code: 'FAST_INSTANT_TRADE_PAY',
      body: `购买${membership.duration}天会员服务`,
    }

    // 生成支付字符串
    const result = alipaySdk.sdkExecute('alipay.trade.app.pay', {
      bizContent,
      notifyUrl: `${process.env.API_BASE_URL}/api/membership/alipay-callback`,
    })

    // 创建临时订单记录
    await Purchase.create({
      userId,
      membershipId,
      price: membership.price,
      orderId,
      status: 'pending',
      expireDate: new Date(
        Date.now() + membership.duration * 24 * 60 * 60 * 1000
      ),
    })

    res.json({
      orderStr: result,
      orderId,
    })
  } catch (error) {
    console.error('支付创建失败:', error)
    res.status(500).json({ message: '服务器错误', error: error.message })
  }
})

// 支付宝回调接口
router.post('/alipay-callback', async (req, res) => {
  try {
    const params = req.body

    // 验证支付宝回调签名
    const signVerified = alipaySdk.checkNotifySign(params)
    if (!signVerified) {
      return res.status(400).send('fail')
    }

    if (params.trade_status === 'TRADE_SUCCESS') {
      const purchase = await Purchase.findOne({ orderId: params.out_trade_no })
      if (!purchase) {
        return res.status(404).send('fail')
      }

      // 更新购买记录状态
      purchase.status = 'completed'
      purchase.alipayTradeNo = params.trade_no
      await purchase.save()

      // 更新用户会员到期时间
      const user = await User.findById(purchase.userId)
      const now = new Date()
      let expireDate

      if (user.vipExpireDate && user.vipExpireDate > now) {
        // 如果当前会员未到期，在现有到期时间基础上增加
        expireDate = new Date(user.vipExpireDate)
        expireDate.setDate(expireDate.getDate() + purchase.duration)
      } else {
        // 如果已到期或未开通，从当前时间开始计算
        expireDate = purchase.expireDate
      }

      await User.findByIdAndUpdate(purchase.userId, {
        vipExpireDate: expireDate,
      })
    }

    res.send('success')
  } catch (error) {
    console.error('支付回调处理失败:', error)
    res.status(500).send('fail')
  }
})

// 获取用户购买记录
router.get('/purchases', authenticateToken, async (req, res) => {
  try {
    const purchases = await Purchase.find({ userId: req.user._id })
      .populate('membershipId')
      .sort('-purchaseDate')
    res.json(purchases)
  } catch (error) {
    res.status(500).json({ message: '服务器错误', error: error.message })
  }
})

export default router
