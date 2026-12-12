import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';

/// Authentication Service
/// Centralized authentication logic for the app
class AuthService {
  final SupabaseClient _supabase;

  AuthService(this._supabase);

  // Get current user
  User? get currentUser => _supabase.auth.currentUser;

  // Get current session
  Session? get currentSession => _supabase.auth.currentSession;

  // Check if user is authenticated
  bool get isAuthenticated => currentUser != null;

  // Check if email is verified
  bool get isEmailVerified => currentUser?.emailConfirmedAt != null;

  /// Sign up with email and password
  /// Returns [AuthResponse] on success
  /// Throws [AuthException] on failure
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final response = await _supabase.auth.signUp(
      email: email.trim(),
      password: password,
      data: {
        'full_name': fullName.trim(),
      },
      emailRedirectTo: 'io.supabase.flutter://reset-callback/',
    );
    return response;
  }

  /// Sign in with email and password
  /// Returns [AuthResponse] on success
  /// Throws [AuthException] on failure
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    return response;
  }

  /// Sign out current user
  /// Clears the session and navigates to login
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  /// Send password reset email
  /// Sends an email with a link to reset password
  Future<void> resetPasswordForEmail(String email) async {
    await _supabase.auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: 'io.supabase.flutter://reset-callback/',
    );
  }

  /// Update user password
  /// Requires user to be authenticated and in a recovery session
  Future<void> updatePassword(String newPassword) async {
    await _supabase.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }

  /// Update user email
  /// Requires email verification
  Future<void> updateEmail(String newEmail) async {
    await _supabase.auth.updateUser(
      UserAttributes(email: newEmail.trim()),
    );
  }

  /// Verify OTP (One-Time Password)
  /// Used for email verification and password reset
  Future<AuthResponse> verifyOTP({
    required String token,
    required String email,
    required OtpType type,
  }) async {
    final response = await _supabase.auth.verifyOTP(
      email: email.trim(),
      token: token,
      type: type,
    );
    return response;
  }

  /// Resend email verification
  Future<void> resendEmailVerification() async {
    final user = currentUser;
    if (user == null || user.email == null) {
      throw AuthException('No user logged in');
    }
    await _supabase.auth.resend(
      type: OtpType.signup,
      email: user.email!,
    );
  }

  /// Get user profile from profiles table
  Future<Map<String, dynamic>?> getProfile() async {
    final userId = currentUser?.id;
    if (userId == null) return null;

    try {
      final data = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      return data;
    } catch (e) {
      return null;
    }
  }

  /// Update user profile
  Future<void> updateProfile(Map<String, dynamic> data) async {
    final userId = currentUser?.id;
    if (userId == null) {
      throw AuthException('No user logged in');
    }

    await _supabase.from('profiles').update(data).eq('id', userId);
  }

  /// Upload avatar image to Supabase Storage
  /// Returns the public URL of the uploaded image
  Future<String> uploadAvatar(File imageFile) async {
    final userId = currentUser?.id;
    if (userId == null) {
      throw AuthException('No user logged in');
    }

    final fileExtension = imageFile.path.split('.').last;
    final fileName = '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.$fileExtension';

    await _supabase.storage.from('avatars').upload(
      fileName,
      imageFile,
      fileOptions: const FileOptions(
        cacheControl: '3600',
        upsert: true,
      ),
    );

    final publicUrl = _supabase.storage.from('avatars').getPublicUrl(fileName);
    return publicUrl;
  }

  /// Delete current user account
  /// This will delete the user from auth.users and profiles table
  Future<void> deleteAccount() async {
    await _supabase.rpc('delete_user_account');
  }

  /// Listen to auth state changes
  /// Returns a [Stream] of [AuthState]
  Stream<AuthState> get onAuthStateChange => _supabase.auth.onAuthStateChange;

  /// Validate email format
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email.trim());
  }

  /// Validate password strength
  /// Returns error message if invalid, null if valid
  static String? validatePassword(String password) {
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (password.length > 128) {
      return 'Password must be less than 128 characters';
    }
    // Add more rules as needed
    // if (!RegExp(r'[A-Z]').hasMatch(password)) {
    //   return 'Password must contain at least one uppercase letter';
    // }
    // if (!RegExp(r'[0-9]').hasMatch(password)) {
    //   return 'Password must contain at least one number';
    // }
    return null;
  }

  /// Validate name
  static bool isValidName(String name) {
    return name.trim().length >= 2 && name.trim().length <= 100;
  }
}
