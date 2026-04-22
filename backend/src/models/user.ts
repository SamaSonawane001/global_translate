import mongoose from 'mongoose';

const userSchema = new mongoose.Schema(
  {
    uid: { type: String, required: true, unique: true },
    phone: { type: String },
    selectedLanguage: { type: String, default: 'English' },
  },
  { timestamps: true }
);

export const User = mongoose.model('User', userSchema);