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
import {
  createWechatAppPayment,
  verifyWechatPayCallback,
  queryWechatPayOrder,
  decryptWechatPayResource,
} from '../utils/wechatpay.js'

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
    const { membershipId, paymentType } = req.body
    const userId = req.user._id

    // 验证支付类型
    if (!paymentType || !['alipay', 'wechat'].includes(paymentType)) {
      return res.status(400).json({ message: '无效的支付类型' })
    }

    // 查找会员计划
    const membership = await Membership.findById(membershipId)
    if (!membership) {
      return res.status(404).json({ message: '会员计划不存在' })
    }

    // 生成订单号
    const orderId = `VIP${Date.now()}${Math.floor(Math.random() * 1000)}`

    // 创建临时订单记录
    await Purchase.create({
      userId,
      membershipId,
      price: membership.price,
      orderId,
      paymentType,
      status: 'pending',
      expireDate: new Date(
        Date.now() + membership.duration * 24 * 60 * 60 * 1000
      ),
    })

    // 根据支付类型处理不同的支付方式
    if (paymentType === 'alipay') {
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

      res.json({
        orderStr: result,
        orderId,
        paymentType: 'alipay',
      })
    } else if (paymentType === 'wechat') {
      // 创建微信支付订单
      const result = await createWechatAppPayment(
        orderId,
        membership.price,
        `${membership.name}会员`
      )
      res.json(result['data'])
    }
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
      await updateUserMembership(purchase)
    }

    res.send('success')
  } catch (error) {
    console.error('支付宝回调处理失败:', error)
    res.status(500).send('fail')
  }
})

// 微信支付回调接口
router.post('/wechat-callback', async (req, res) => {
  try {
    // 验证微信支付回调签名
    const isValid = await verifyWechatPayCallback(req.headers, req.body)
    if (!isValid) {
      return res.status(400).json({ code: 'FAIL', message: '签名验证失败' })
    }

    const data = req.body
    if (data.event_type === 'TRANSACTION.SUCCESS') {
      // 解密回调报文中的 resource 字段
      const decryptedResource = await decryptWechatPayResource(data.resource)
      // 从解密后的数据中获取订单信息
      const orderId = decryptedResource.out_trade_no
      const transactionId = decryptedResource.transaction_id

      const purchase = await Purchase.findOne({ orderId })
      if (!purchase) {
        return res.status(404).json({ code: 'FAIL', message: '订单不存在' })
      }

      // 更新购买记录状态
      purchase.status = 'completed'
      purchase.wechatTradeNo = transactionId
      await purchase.save()

      // 更新用户会员到期时间
      await updateUserMembership(purchase)
    }

    res.status(200).json({ code: 'SUCCESS', message: 'OK' })
  } catch (error) {
    console.error('微信支付回调处理失败:', error)
    res.status(500).json({ code: 'FAIL', message: '服务器错误' })
  }
})

// 更新用户会员信息的公共函数
async function updateUserMembership(purchase) {
  try {
    const membership = await Membership.findById(purchase.membershipId)
    const user = await User.findById(purchase.userId)
    const now = new Date()
    let expireDate

    if (user.vipExpireDate && user.vipExpireDate > now) {
      // 如果当前会员未到期，在现有到期时间基础上增加
      expireDate = new Date(user.vipExpireDate)
      expireDate.setDate(expireDate.getDate() + membership.duration)
    } else {
      // 如果已到期或未开通，从当前时间开始计算
      expireDate = purchase.expireDate
    }

    await User.findByIdAndUpdate(purchase.userId, {
      vipExpireDate: expireDate,
    })
  } catch (error) {
    console.error('更新用户会员信息失败:', error)
    throw error
  }
}

// 查询订单状态
router.get('/order-status/:orderId', authenticateToken, async (req, res) => {
  try {
    const { orderId } = req.params
    const purchase = await Purchase.findOne({ orderId, userId: req.user._id })

    if (!purchase) {
      return res.status(404).json({ message: '订单不存在' })
    }

    // 如果订单已完成，直接返回状态
    if (purchase.status === 'completed') {
      return res.json({ status: purchase.status })
    }

    // 根据支付类型查询订单状态
    if (purchase.paymentType === 'wechat') {
      try {
        const orderInfo = await queryWechatPayOrder(orderId)
        if (orderInfo.trade_state === 'SUCCESS') {
          // 更新订单状态
          purchase.status = 'completed'
          purchase.wechatTradeNo = orderInfo.transaction_id
          await purchase.save()

          // 更新用户会员到期时间
          await updateUserMembership(purchase)
        }

        return res.json({
          status: purchase.status,
          orderInfo,
        })
      } catch (error) {
        console.error('查询微信订单状态失败:', error)
        return res.json({ status: purchase.status })
      }
    } else {
      // 支付宝订单状态查询逻辑（如果需要）
      return res.json({ status: purchase.status })
    }
  } catch (error) {
    console.error('查询订单状态失败:', error)
    res.status(500).json({ message: '服务器错误', error: error.message })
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
