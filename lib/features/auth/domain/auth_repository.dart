abstract interface class AuthRepository {
  Future<void> sendOtp(String phone);
  Future<void> verifyOtp({required String phone, required String otp});
  Future<void> signOut();
  bool get isSignedIn;
}
