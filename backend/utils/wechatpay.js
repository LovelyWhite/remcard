import { fileURLToPath } from 'url'
import { dirname, join } from 'path'
import path from 'path'
import fs from 'fs'
import WechatPay from 'wechatpay-node-v3'

const __filename = fileURLToPath(import.meta.url)
const __dirname = dirname(__filename)

// 初始化微信支付SDK
const initWechatPay = () => {
  try {
    // 初始化微信支付SDK
    const wechatpay = new WechatPay({
      appid: process.env.WECHAT_APP_ID,
      mchid: process.env.WECHAT_MCH_ID,
      publicKey: fs.readFileSync(
        path.join(__dirname, '../certs/wechat/apiclient_cert.pem'),
        'ascii'
      ),
      privateKey: fs.readFileSync(
        path.join(__dirname, '../certs/wechat/apiclient_key.pem'),
        'ascii'
      ),
      key: process.env.WECHAT_API_KEY,
    })

    return wechatpay
  } catch (error) {
    console.error('初始化微信支付SDK失败:', error)
    throw error
  }
}

// 创建微信APP支付订单
const createWechatAppPayment = async (orderId, amount, description) => {
  try {
    const wechatpay = initWechatPay()

    // 金额需要转换为分
    const totalFee = Math.floor(amount * 100)

    // 创建支付订单
    const result = await wechatpay.transactions_app({
      description: description,
      out_trade_no: orderId,
      notify_url: `${process.env.API_BASE_URL}/api/membership/wechat-callback`,
      amount: {
        total: totalFee,
        currency: 'CNY',
      },
    })

    return result
  } catch (error) {
    console.error('创建微信支付订单失败:', error)
    throw error
  }
}

// 验证微信支付回调
const verifyWechatPayCallback = async (headers, body) => {
  try {
    // 获取微信支付公钥
    const wxPayPublicKey = fs.readFileSync(
      path.join(__dirname, '../certs/wechat/pub_key.pem'),
      'ascii'
    )

    // 获取必要的请求头信息
    const timestamp = headers['wechatpay-timestamp']
    const nonce = headers['wechatpay-nonce']
    const signature = headers['wechatpay-signature']

    // 构造验签名串，格式为：应答时间戳\n应答随机串\n应答报文主体\n
    const message = `${timestamp}\n${nonce}\n${
      typeof body === 'string' ? body : JSON.stringify(body)
    }\n`

    // 使用 crypto 模块进行验签
    const crypto = await import('crypto')
    const verify = crypto.createVerify('RSA-SHA256')
    verify.update(message)

    // 验证签名
    const result = verify.verify(wxPayPublicKey, signature, 'base64')

    return result
  } catch (error) {
    console.error('验证微信支付回调失败:', error)
    return false
  }
}

// 解密微信支付回调报文
const decryptWechatPayResource = async (resource) => {
  try {
    // 使用 crypto 模块进行解密
    const crypto = await import('crypto')
    
    // 获取解密所需参数
    const { ciphertext, associated_data, nonce } = resource
    
    // 使用 APIv3 密钥进行解密
    const key = process.env.WECHAT_API_KEY
    if (!key) {
      throw new Error('缺少 WECHAT_API_KEY 环境变量')
    }
    
    // 创建解密器
    const decipher = crypto.createDecipheriv(
      'aes-256-gcm', 
      Buffer.from(key), 
      Buffer.from(nonce)
    )
    
    // 设置关联数据
    if (associated_data) {
      decipher.setAAD(Buffer.from(associated_data))
    }
    
    // 解码密文
    const ciphertextBuffer = Buffer.from(ciphertext, 'base64')
    
    // 分离密文和认证标签
    const authTagLength = 16 // GCM 认证标签长度为 16 字节
    const ciphertextData = ciphertextBuffer.slice(0, ciphertextBuffer.length - authTagLength)
    const authTag = ciphertextBuffer.slice(ciphertextBuffer.length - authTagLength)
    
    // 设置认证标签
    decipher.setAuthTag(authTag)
    
    // 解密
    let decrypted = decipher.update(ciphertextData, null, 'utf8')
    decrypted += decipher.final('utf8')
    
    // 返回解密后的 JSON 对象
    return JSON.parse(decrypted)
  } catch (error) {
    console.error('解密微信支付回调报文失败:', error)
    throw error
  }
}

// 查询微信支付订单状态
const queryWechatPayOrder = async (orderId) => {
  try {
    const wechatpay = initWechatPay()
    return await wechatpay.query({
      out_trade_no: orderId,
    })
  } catch (error) {
    console.error('查询微信支付订单失败:', error)
    throw error
  }
}

export {
  initWechatPay,
  createWechatAppPayment,
  verifyWechatPayCallback,
  queryWechatPayOrder,
  decryptWechatPayResource,
}
