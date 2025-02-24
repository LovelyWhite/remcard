import mongoose from 'mongoose'

const membershipSchema = new mongoose.Schema({
  name: {
    type: String,
    required: true,
    unique: true,
  },
  duration: {
    type: Number, // 会员时长（天数）
    required: true,
  },
  price: {
    type: Number,
    required: true,
  },
  isRecommended: {
    type: Boolean,
    default: false,
  },
})

const Membership = mongoose.model('Membership', membershipSchema)

export default Membership
