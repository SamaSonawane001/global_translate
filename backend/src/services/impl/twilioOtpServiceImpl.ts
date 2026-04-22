import twilio from 'twilio';
import otpStore from '../../utils/otpStore';
import { User } from '../../models/user';
import jwt from 'jsonwebtoken';

const client = twilio(
  process.env.TWILIO_ACCOUNT_SID,
  process.env.TWILIO_AUTH_TOKEN
);

const JWT_SECRET = process.env.JWT_SECRET || 'secret';

export class TwilioOtpServiceImpl {
  async sendOtp(phone: string) {
    const otp = Math.floor(100000 + Math.random() * 900000).toString();

    otpStore[phone] = {
      otp,
      expiresAt: Date.now() + 5 * 60 * 1000, // 5 min
    };

    await client.messages.create({
      body: `Your OTP is ${otp}`,
      from: process.env.TWILIO_PHONE_NUMBER,
      to: phone,
    });

    return true;
  }

  async verifyOtp(phone: string, otp: string) {
    const record = otpStore[phone];

    if (!record) throw new Error('OTP not found');
    if (Date.now() > record.expiresAt) throw new Error('OTP expired');
    if (record.otp !== otp) throw new Error('Invalid OTP');

    delete otpStore[phone];

    // user create/find
    let user = await User.findOne({ phone });

    if (!user) {
      user = await User.create({
        uid: phone,
        phone,
      });
    }

    const token = jwt.sign(
      {
        uid: user.uid,
        phone: user.phone,
      },
      JWT_SECRET,
      { expiresIn: '7d' }
    );

    return { token };
  }
}