type OTPRecord = {
  otp: string;
  expiresAt: number;
};

const otpStore: Record<string, OTPRecord> = {};

export default otpStore;