import mongoose from 'mongoose'

const purchaseSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
  },
  membershipId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Membership',
    required: true,
  },
  price: {
    type: Number,
    required: true,
  },
  orderId: {
    type: String,
    required: true,
    unique: true,
  },
  alipayTradeNo: {
    type: String,
    sparse: true,
  },
  wechatTradeNo: {
    type: String,
    sparse: true,
  },
  paymentType: {
    type: String,
    enum: ['alipay', 'wechat'],
    required: true,
  },
  status: {
    type: String,
    enum: ['pending', 'completed', 'failed'],
    default: 'pending',
  },
  purchaseDate: {
    type: Date,
    default: Date.now,
  },
  expireDate: {
    type: Date,
    required: true,
  },
})

const Purchase = mongoose.model('Purchase', purchaseSchema)

export default Purchase
