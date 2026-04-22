import { FastifyInstance } from 'fastify';
import { sendOtp, verifyOtp } from '../controllers/authController';

export default async function authRoutes(app: FastifyInstance) {
  app.post('/send-otp', sendOtp);
  app.post('/verify-otp', verifyOtp);
}