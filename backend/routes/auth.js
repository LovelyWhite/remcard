import express from 'express'
import jwt from 'jsonwebtoken'
import User from '../models/user.js'
import authenticateToken from '../utils/auth_middleware.js'
import axios from 'axios'

const router = express.Router()

// 获取用户信息
router.get('/user-info', authenticateToken, async (req, res) => {
  try {
    res.json({
      user: {
        id: req.user._id,
        username: req.user.username,
        vipExpireDate: req.user.vipExpireDate,
      },
    })
  } catch (error) {
    res.status(500).json({ message: '服务器错误', error: error.message })
  }
})

// 注册
router.post('/register', async (req, res) => {
  try {
    const { username, password } = req.body

    // 检查用户是否已存在
    const existingUser = await User.findOne({ username })
    if (existingUser) {
      return res.status(400).json({ message: '用户名已存在' })
    }

    // 创建新用户
    const user = new User({
      username,
      password,
    })

    await user.save()

    // 生成 token
    const token = jwt.sign({ userId: user._id }, process.env.JWT_SECRET, {
      expiresIn: '7d',
    })

    res.status(201).json({
      message: '注册成功',
      token,
      user: {
        id: user._id,
        username: user.username,
        vipExpireDate: user.vipExpireDate,
      },
    })
  } catch (error) {
    res.status(500).json({ message: '服务器错误', error: error.message })
  }
})

// 登录
router.post('/login', async (req, res) => {
  try {
    const { username, password } = req.body

    // 查找用户
    const user = await User.findOne({ username })
    if (!user) {
      return res.status(401).json({ message: '用户名或密码错误' })
    }

    // 验证密码
    const isValidPassword = await user.comparePassword(password)
    if (!isValidPassword) {
      return res.status(401).json({ message: '用户名或密码错误' })
    }

    // 生成 token
    const token = jwt.sign({ userId: user._id }, process.env.JWT_SECRET, {
      expiresIn: '7d',
    })

    res.json({
      message: '登录成功',
      token,
      user: {
        id: user._id,
        username: user.username,
        vipExpireDate: user.vipExpireDate,
      },
    })
  } catch (error) {
    res.status(500).json({ message: '服务器错误', error: error.message })
  }
})

// 微信登录
router.post('/wechat-login', async (req, res) => {
  try {
    const { code } = req.body
    if (!code) {
      return res.status(400).json({ message: '缺少微信授权码' })
    }

    // 获取微信 access_token
    const accessTokenUrl = `https://api.weixin.qq.com/sns/oauth2/access_token?appid=${process.env.WECHAT_APP_ID}&secret=${process.env.WECHAT_APP_SECRET}&code=${code}&grant_type=authorization_code`
    const accessTokenRes = await axios.get(accessTokenUrl)
    const { access_token, openid, errcode, errmsg } = accessTokenRes.data

    if (errcode) {
      return res.status(400).json({ message: `微信授权失败: ${errmsg}` })
    }

    // 获取用户信息
    const userInfoUrl = `https://api.weixin.qq.com/sns/userinfo?access_token=${access_token}&openid=${openid}`
    const userInfoRes = await axios.get(userInfoUrl)
    const {
      nickname,
      unionid,
      errcode: userInfoErrcode,
      errmsg: userInfoErrmsg,
    } = userInfoRes.data

    if (userInfoErrcode) {
      return res
        .status(400)
        .json({ message: `获取用户信息失败: ${userInfoErrmsg}` })
    }

    // 查找或创建用户
    let user = await User.findOne({ unionid })
    if (!user) {
      user = new User({
        username: unionid,
        password: Math.random().toString(36).slice(-8), // 生成随机密码
        unionid,
        openid,
      })
      await user.save()
    }

    // 生成 token
    const token = jwt.sign({ userId: user._id }, process.env.JWT_SECRET, {
      expiresIn: '7d',
    })

    res.json({
      token,
      user: {
        id: user._id,
        username: user.username,
        vipExpireDate: user.vipExpireDate,
      },
    })
  } catch (error) {
    console.error('微信登录错误:', error)
    res.status(500).json({ message: '服务器错误', error: error.message })
  }
})

export default router
