import { FastifyRequest, FastifyReply } from 'fastify';
import { TwilioOtpServiceImpl } from '../services/impl/twilioOtpServiceImpl';

const otpService = new TwilioOtpServiceImpl();

// SEND OTP
export const sendOtp = async (
  req: FastifyRequest<{ Body: { phone: string } }>,
  reply: FastifyReply
) => {
  try {
    const { phone } = req.body;

    await otpService.sendOtp(phone);

    return reply.send({ message: 'OTP sent successfully' });
  } catch (error: any) {
    return reply.status(400).send({ message: error.message });
  }
};

// VERIFY OTP
export const verifyOtp = async (
  req: FastifyRequest<{ Body: { phone: string; otp: string } }>,
  reply: FastifyReply
) => {
  try {
    const { phone, otp } = req.body;

    const result = await otpService.verifyOtp(phone, otp);

    return reply.send({
      message: 'OTP verified',
      token: result.token,
    });
  } catch (error: any) {
    return reply.status(400).send({ message: error.message });
  }
};