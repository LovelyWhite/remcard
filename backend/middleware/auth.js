// Middleware to check if user is authenticated
const isAuthenticated = (req, res, next) => {
  if (req.session.isAuthenticated) {
    return next()
  }
  req.flash('error', '请先登录')
  res.redirect('/admin/login')
}

export { isAuthenticated }
