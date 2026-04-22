import { AuthService } from '../authService';
import admin from '../../utils/firebase';
import jwt from 'jsonwebtoken';
import { User } from '../../models/user';

const JWT_SECRET = process.env.JWT_SECRET || 'your_secret_key';

export class AuthServiceImpl implements AuthService {
  async loginWithFirebase(idToken: string): Promise<{ token: string }> {
    try {
      const decoded = await admin.auth().verifyIdToken(idToken);

      const uid = decoded.uid;
      const phone = decoded.phone_number || null;

      let user = await User.findOne({ uid });

      if (!user) {
        user = await User.create({
          uid,
          phone,
        });
      } else if (phone && user.phone !== phone) {
        user.phone = phone;
        await user.save();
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
    } catch (error) {
      console.error('Auth Error:', error);
      throw new Error('Authentication failed');
    }
  }
}