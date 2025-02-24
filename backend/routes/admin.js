import { isAuthenticated } from '../middleware/auth.js'
import User from '../models/user.js'
import Membership from '../models/membership.js'
import Purchase from '../models/purchase.js'
import express from 'express'

const router = express.Router()

// Admin credentials
const ADMIN_USERNAME = 'admin'
const ADMIN_PASSWORD = 'admin123'

// Root path handler
router.get('/', (req, res) => {
  if (req.session.isAuthenticated) {
    res.redirect('/admin/dashboard')
  } else {
    res.redirect('/admin/login')
  }
})

// Login page
router.get('/login', (req, res) => {
  res.render('admin/login', {
    error: req.flash('error'),
    success: req.flash('success'),
  })
})

// Login process
router.post('/login', (req, res) => {
  const { username, password } = req.body

  if (username === ADMIN_USERNAME && password === ADMIN_PASSWORD) {
    req.session.isAuthenticated = true
    req.flash('success', '欢迎回到管理后台')
    res.redirect('/admin/dashboard')
  } else {
    req.flash('error', '用户名或密码错误')
    res.redirect('/admin/login')
  }
})

// Dashboard
router.get('/dashboard', isAuthenticated, async (req, res) => {
  try {
    let query = {}

    // 用户名搜索
    if (req.query.username) {
      query.username = { $regex: req.query.username, $options: 'i' }
    }

    const users = await User.find(query).sort({ createdAt: -1 })
    res.render('admin/dashboard', {
      users,
      searchUsername: req.query.username || '',
      error: req.flash('error'),
      success: req.flash('success'),
    })
  } catch (error) {
    req.flash('error', '加载用户列表失败')
    res.render('admin/dashboard', {
      users: [],
      searchUsername: req.query.username || '',
      error: req.flash('error'),
      success: req.flash('success'),
    })
  }
})

// Membership management page
router.get('/memberships', isAuthenticated, async (req, res) => {
  try {
    const memberships = await Membership.find().sort({ price: 1 })
    res.render('admin/memberships/index', {
      memberships,
      error: req.flash('error'),
      success: req.flash('success'),
    })
  } catch (error) {
    req.flash('error', '加载会员等级列表失败')
    res.render('admin/memberships/index', {
      memberships: [],
      error: req.flash('error'),
      success: req.flash('success'),
    })
  }
})

// Add membership page
router.get('/memberships/add', isAuthenticated, (req, res) => {
  res.render('admin/memberships/add', {
    error: req.flash('error'),
    success: req.flash('success'),
  })
})

// Add membership process
router.post('/memberships/add', isAuthenticated, async (req, res) => {
  try {
    const { name, duration, price, isRecommended } = req.body
    const membership = new Membership({
      name,
      duration: parseInt(duration),
      price: parseFloat(price),
      isRecommended: isRecommended === 'true',
    })
    await membership.save()
    req.flash('success', '会员等级添加成功')
    res.redirect('/admin/memberships')
  } catch (error) {
    req.flash('error', error.message)
    res.redirect('/admin/memberships/add')
  }
})

// Edit membership page
router.get('/memberships/edit/:id', isAuthenticated, async (req, res) => {
  try {
    const membership = await Membership.findById(req.params.id)
    if (!membership) {
      req.flash('error', '未找到该会员等级')
      return res.redirect('/admin/memberships')
    }
    res.render('admin/memberships/edit', {
      membership,
      error: req.flash('error'),
      success: req.flash('success'),
    })
  } catch (error) {
    req.flash('error', error.message)
    res.redirect('/admin/memberships')
  }
})

// Update membership process
router.post('/memberships/edit/:id', isAuthenticated, async (req, res) => {
  try {
    const { name, duration, price, isRecommended } = req.body
    const membership = await Membership.findById(req.params.id)

    if (!membership) {
      req.flash('error', '未找到该会员等级')
      return res.redirect('/admin/memberships')
    }

    membership.name = name
    membership.duration = parseInt(duration)
    membership.price = parseFloat(price)
    membership.isRecommended = isRecommended === 'true'

    await membership.save()
    req.flash('success', '会员等级更新成功')
    res.redirect('/admin/memberships')
  } catch (error) {
    req.flash('error', error.message)
    res.redirect(`/admin/memberships/edit/${req.params.id}`)
  }
})

// Delete membership
router.post('/memberships/delete/:id', isAuthenticated, async (req, res) => {
  try {
    await Membership.findByIdAndDelete(req.params.id)
    req.flash('success', '会员等级删除成功')
  } catch (error) {
    req.flash('error', error.message)
  }
  res.redirect('/admin/memberships')
})

// Add user page
router.get('/users/add', isAuthenticated, (req, res) => {
  res.render('admin/users/add', {
    error: req.flash('error'),
    success: req.flash('success'),
  })
})

// Add user process
router.post('/users/add', isAuthenticated, async (req, res) => {
  try {
    const { username, password, vipExpireDate } = req.body
    const user = new User({
      username,
      password,
      vipExpireDate: vipExpireDate || null,
    })
    await user.save()
    req.flash('success', '用户添加成功')
    res.redirect('/admin/dashboard')
  } catch (error) {
    req.flash('error', error.message)
    res.redirect('/admin/users/add')
  }
})

// Edit user page
router.get('/users/edit/:id', isAuthenticated, async (req, res) => {
  try {
    const user = await User.findById(req.params.id)
    if (!user) {
      req.flash('error', '未找到该用户')
      return res.redirect('/admin/dashboard')
    }
    res.render('admin/users/edit', {
      user,
      error: req.flash('error'),
      success: req.flash('success'),
    })
  } catch (error) {
    req.flash('error', error.message)
    res.redirect('/admin/dashboard')
  }
})

// Update user process
router.post('/users/edit/:id', isAuthenticated, async (req, res) => {
  try {
    const { username, password, vipExpireDate } = req.body
    const user = await User.findById(req.params.id)

    if (!user) {
      req.flash('error', '未找到该用户')
      return res.redirect('/admin/dashboard')
    }

    user.username = username
    if (password) {
      user.password = password
    }
    user.vipExpireDate = vipExpireDate || null

    await user.save()
    req.flash('success', '用户更新成功')
    res.redirect('/admin/dashboard')
  } catch (error) {
    req.flash('error', error.message)
    res.redirect(`/admin/users/edit/${req.params.id}`)
  }
})

// Delete user
router.post('/users/delete/:id', isAuthenticated, async (req, res) => {
  try {
    await User.findByIdAndDelete(req.params.id)
    req.flash('success', '用户删除成功')
  } catch (error) {
    req.flash('error', error.message)
  }
  res.redirect('/admin/dashboard')
})

// Purchase records page
router.get('/purchases', isAuthenticated, async (req, res) => {
  try {
    let query = {}

    // 用户名查询
    if (req.query.username) {
      const user = await User.findOne({ username: req.query.username })
      if (user) {
        query.userId = user._id
      }
    }

    // 订单号查询
    if (req.query.orderId) {
      query.orderId = { $regex: req.query.orderId, $options: 'i' }
    }

    // 状态查询
    if (
      req.query.status &&
      ['completed', 'pending', 'failed'].includes(req.query.status)
    ) {
      query.status = req.query.status
    }

    // 分页参数
    const page = parseInt(req.query.page) || 1
    const limit = 10 // 每页显示10条记录
    const skip = (page - 1) * limit

    // 获取总记录数
    const total = await Purchase.countDocuments(query)
    const totalPages = Math.ceil(total / limit)

    // 获取分页数据
    const purchases = await Purchase.find(query)
      .sort({ purchaseDate: -1 })
      .skip(skip)
      .limit(limit)
      .populate('userId', 'username')
      .populate('membershipId', 'name')

    res.render('admin/purchases/index', {
      purchases,
      searchUsername: req.query.username || '',
      searchOrderId: req.query.orderId || '',
      searchStatus: req.query.status || '',
      currentPage: page,
      totalPages,
      error: req.flash('error'),
      success: req.flash('success'),
    })
  } catch (error) {
    req.flash('error', '加载购买记录失败')
    res.render('admin/purchases/index', {
      purchases: [],
      searchUsername: req.query.username || '',
      searchOrderId: req.query.orderId || '',
      searchStatus: req.query.status || '',
      currentPage: 1,
      totalPages: 1,
      error: req.flash('error'),
      success: req.flash('success'),
    })
  }
})

// Logout
router.get('/logout', (req, res) => {
  req.session.destroy()
  res.redirect('/admin/login')
})

export default router
