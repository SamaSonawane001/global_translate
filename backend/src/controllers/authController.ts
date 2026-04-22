// import { FastifyRequest, FastifyReply } from 'fastify';
// // import { EmailOtpServiceImpl } from '../services/impl/emailOtpServiceImpl';

// // const otpService = new EmailOtpServiceImpl();

// // SEND OTP
// export const sendEmailOtp = async (
//   req: FastifyRequest<{ Body: { email: string } }>,
//   reply: FastifyReply
// ) => {
//   try {
//     const { email } = req.body;

//     await otpService.sendOtp(email);

//     return reply.send({ message: 'OTP sent successfully' });
//   } catch (error: any) {
//     return reply.status(400).send({
//       message: error.message,
//     });
//   }
// };

// // VERIFY OTP
// export const verifyEmailOtp = async (
//   req: FastifyRequest<{ Body: { email: string; otp: string } }>,
//   reply: FastifyReply
// ) => {
//   try {
//     const { email, otp } = req.body;

//     await otpService.verifyOtp(email, otp);

//     return reply.send({
//       message: 'OTP verified successfully',
//     });
//   } catch (error: any) {
//     return reply.status(400).send({
//       message: error.message,
//     });
//   }
// };