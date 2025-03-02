import 'dotenv/config'

import express from 'express';
import mongoose from 'mongoose';
import cors from 'cors';
import session from 'express-session';
import flash from 'connect-flash';
import authRoutes from './routes/auth.js';
import membershipRoutes from './routes/membership.js';
import adminRoutes from './routes/admin.js';

const app = express();

// 中间件
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// 设置模板引擎
app.set('view engine', 'ejs');

// 设置静态文件目录
app.use(express.static('public'));

// 设置session
app.use(session({
    secret: process.env.SESSION_SECRET || 'your-secret-key',
    resave: false,
    saveUninitialized: false,
    cookie: { secure: false } // 在生产环境中应设置为true
}));

// 设置flash消息
app.use(flash());

// 连接MongoDB
mongoose.connect("mongodb://localhost:27017/rem_card")
// mongoose.connect(process.env.MONGODB_URI,{
//   dbName: 'rem_card',
//   user: 'root',
//   pass: 'Mishiweilai123',
//   authMechanism: 'SCRAM-SHA-256',
//   authSource: 'admin',
// })
  .then(() => console.log('MongoDB connected successfully'))
  .catch(err => console.error('MongoDB connection error:', err));

// 根路由
app.get('/', (req, res) => {
    res.render('index');
});

// API路由
app.use('/api/auth', authRoutes);
app.use('/api/membership', membershipRoutes);

// 管理页面路由
app.use('/admin', adminRoutes);

// 错误处理中间件
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ message: '服务器错误', error: err.message });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Server is running on port ${PORT}`);
});