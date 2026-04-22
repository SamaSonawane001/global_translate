export interface AuthService {
  loginWithFirebase(idToken: string): Promise<{ token: string }>;
}