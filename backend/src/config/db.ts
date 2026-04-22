import mongoose from 'mongoose';

export const connectDB = async () => {
  try {
    await mongoose.connect(
      process.env.MONGODB_URI || 'mongodb://localhost:27017/global_translate'
    );
    console.log('MongoDB connected ✅');
  } catch (error) {
    console.error('DB connection error', error);
    process.exit(1);
  }
};