# Sadia Fitness Zone - Authentication System Setup Guide

This document provides complete setup instructions for the production-ready authentication system implemented using Supabase.

---

## Table of Contents

1. [Database Setup](#database-setup)
2. [Supabase Dashboard Configuration](#supabase-dashboard-configuration)
3. [Flutter Dependencies](#flutter-dependencies)
4. [Environment Configuration](#environment-configuration)
5. [Storage Bucket Setup](#storage-bucket-setup)
6. [Testing the Authentication System](#testing-the-authentication-system)
7. [Security Best Practices](#security-best-practices)
8. [Troubleshooting](#troubleshooting)

---

## Database Setup

### Step 1: Run the SQL Schema

1. Open your Supabase project dashboard
2. Navigate to **SQL Editor** (icon with `</>` in the left sidebar)
3. Click **New Query**
4. Copy the contents of `supabase_auth_schema.sql` and paste it into the editor
5. Click **Run** to execute the script

This will create:
- `profiles` table with proper structure
- Automatic profile creation trigger
- Email verification trigger
- Row Level Security (RLS) policies
- Helper functions for authentication

### SQL Schema Location
```
/home/sadia/Documents/sadia/projects/SadiaFitnessZone/supabase_auth_schema.sql
```

---

## Supabase Dashboard Configuration

### Step 1: Enable Email Confirmation

1. Go to **Authentication** → **Providers** → **Email**
2. Ensure **Confirm email** is **ENABLED**
3. Set **Email confirmation redirect URL** to:
   ```
   io.supabase.flutter://reset-callback/
   ```

### Step 2: Configure Email Templates

1. Go to **Authentication** → **Email Templates**
2. Customize the following templates:

#### Confirm Signup Template
```
Subject: Confirm your Sadia Fitness Zone account

Hi {{ .UserMetadata.full_name }},

Please confirm your email address by clicking the link below:

{{ .ConfirmationURL }}

If you didn't create an account, you can safely ignore this email.

Best regards,
Sadia Fitness Zone Team
```

#### Reset Password Template
```
Subject: Reset your Sadia Fitness Zone password

Hi,

Click the link below to reset your password:

{{ .ConfirmationURL }}

If you didn't request a password reset, you can safely ignore this email.

Best regards,
Sadia Fitness Zone Team
```

### Step 3: Configure Site URL

1. Go to **Project Settings** → **General**
2. Set **Site URL** to your app's URL (or `https://your-app-url.com` for production)
3. For development, you can use `http://localhost:3000` or leave blank

---

## Flutter Dependencies

The following dependencies are already included in `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  supabase_flutter: ^2.12.0
  flutter_dotenv: ^6.0.0
  image_picker: ^1.2.1
  pin_code_fields: ^8.0.1
```

If you need to reinstall dependencies:
```bash
flutter pub get
```

---

## Environment Configuration

### Step 1: Create Environment File

The `.env` file should contain your Supabase credentials:

```env
SUPABASE_URL=https://your-project-id.supabase.co
SUPABASE_ANON_KEY=your-anon-key-here
```

### Step 2: Get Your Credentials

1. Go to **Project Settings** → **API** in Supabase Dashboard
2. Copy the **Project URL** and **anon public** key
3. Update your `.env` file with these values

### Step 3: Security Note

⚠️ **IMPORTANT**: Never commit the `.env` file to version control. The `.gitignore` file already excludes it.

For production, use environment variables or secure storage solutions instead of a `.env` file.

---

## Storage Bucket Setup

### Step 1: Create Storage Bucket

1. Go to **Storage** in Supabase Dashboard
2. Click **New Bucket**
3. Name it: `avatars`
4. Make it **Public**
5. Click **Create Bucket**

### Step 2: Configure Bucket Policies

1. Click on the `avatars` bucket
2. Go to **Policies**
3. Add the following policy using the SQL Editor:

```sql
-- Enable RLS on storage
ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY;

-- Policy: Anyone can view avatars
CREATE POLICY "Avatars are publicly viewable"
ON storage.objects FOR SELECT
USING (bucket_id = 'avatars');

-- Policy: Users can upload their own avatars
CREATE POLICY "Users can upload their own avatars"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'avatars' AND 
  auth.uid()::text = (storage.foldername(name))[1]
);

-- Policy: Users can update their own avatars
CREATE POLICY "Users can update their own avatars"
ON storage.objects FOR UPDATE
USING (
  bucket_id = 'avatars' AND 
  auth.uid()::text = (storage.foldername(name))[1]
);

-- Policy: Users can delete their own avatars
CREATE POLICY "Users can delete their own avatars"
ON storage.objects FOR DELETE
USING (
  bucket_id = 'avatars' AND 
  auth.uid()::text = (storage.foldername(name))[1]
);
```

---

## Testing the Authentication System

### Test 1: User Registration

1. Run the app: `flutter run`
2. Navigate to **Sign Up**
3. Enter:
   - Full Name: `Test User`
   - Email: `test@example.com`
   - Password: `test123456`
   - Confirm Password: `test123456`
4. Click **Sign Up**
5. Verify you see the email verification dialog
6. Check your email (or Supabase Dashboard → Authentication → Users)
7. Click the verification link
8. Navigate to **Sign In** and log in

### Test 2: Email Verification Enforcement

1. Try to sign in with an unverified email
2. Verify you see the "Email Not Verified" dialog
3. Click "Resend Verification Email"
4. Verify the email is sent

### Test 3: Password Reset

1. Go to **Sign In** screen
2. Click **Forgot Password?**
3. Enter your email
4. Click **Send code**
5. Check your email for the OTP/link
6. Enter the OTP (if using OTP flow)
7. Set a new password
8. Sign in with the new password

### Test 4: Profile Management

1. Sign in to the app
2. Navigate to **Profile** → **My Profile**
3. Click the edit icon
4. Update your profile information
5. Change your avatar photo
6. Click **Save**
7. Verify the changes are reflected

### Test 5: Password Change

1. Navigate to **Profile**
2. Click **Change Password**
3. Enter current password and new password
4. Click **Update**
5. Sign out and sign in with the new password

### Test 6: Logout

1. Navigate to **Profile**
2. Click **Sign Out**
3. Verify you're redirected to the login screen
4. Try to navigate back (should not be possible without re-login)

### Test 7: Account Deletion

1. Navigate to **Profile**
2. Click **Delete Account**
3. Enter your current password
4. Click **Delete**
5. Verify you're logged out and the account is deleted

---

## Security Best Practices

### 1. Never Expose Service Role Key

The `service_role` key has full administrative access and should **never** be used in client-side code. Only use the `anon` key in Flutter.

### 2. Use RLS Policies

All database tables have Row Level Security enabled. Users can only access and modify their own data.

### 3. Secure Environment Variables

For production deployment:
- Use environment variables instead of `.env` files
- Never commit secrets to version control
- Use CI/CD secrets management for deployment

### 4. Validate Inputs

The `AuthService` includes validation for:
- Email format
- Password strength (minimum 6 characters)
- Name length (2-100 characters)

### 5. Token Refresh

Supabase automatically handles token refresh. The SDK will:
- Refresh access tokens when they expire
- Maintain user sessions seamlessly
- Handle session restoration on app restart

### 6. HTTPS Only

Supabase uses HTTPS for all API calls. Ensure your app also uses HTTPS for any custom API endpoints.

---

## Architecture Overview

### AuthService (`lib/services/auth_service.dart`)

Centralized authentication service that provides:
- Sign up with email/password
- Sign in with email/password
- Sign out
- Password reset
- Email verification
- Profile CRUD operations
- Avatar upload
- Account deletion
- Input validation

### Authentication Screens

- **LoginScreen**: User sign-in with email verification check
- **SignupScreen**: User registration with email verification
- **ForgetScreen**: Password reset initiation
- **VerifyScreen**: OTP verification for password reset
- **ResetScreen**: New password entry

### Profile Screens

- **ProfileScreen**: Main profile menu with logout, password change, delete account
- **MyProfileScreen**: User profile display
- **EditScreen**: Profile editing with avatar upload

### Session Management

The app automatically:
- Checks for existing session on startup
- Listens to auth state changes
- Redirects to appropriate screen based on authentication status
- Maintains session across app restarts

---

## File Structure

```
lib/
├── services/
│   └── auth_service.dart          # Centralized authentication logic
├── features/
│   ├── auth/
│   │   ├── screen/
│   │   │   ├── login_screen.dart
│   │   │   ├── signup_screen.dart
│   │   │   ├── forget_screen.dart
│   │   │   ├── verify_screen.dart
│   │   │   └── reset_screen.dart
│   │   └── widget/
│   │       ├── custom_screen.dart
│   │       └── custom_text_field.dart
│   └── profile/
│       └── screen/
│           ├── profile_screen.dart
│           ├── myprofile_screen.dart
│           └── edit_screen.dart
└── app/
    └── app.dart                     # App entry point with auth state listener
```

---

## Troubleshooting

### Issue: Email verification not received

**Solution:**
1. Check Supabase Dashboard → Authentication → Users
2. Check if the email is marked as confirmed
3. Check your spam folder
4. Verify email templates are configured
5. Check SMTP settings in Supabase Dashboard

### Issue: Password reset link not working

**Solution:**
1. Verify the redirect URL matches your app configuration
2. Check if the link format is correct
3. Ensure the email confirmation is enabled

### Issue: Profile not created after signup

**Solution:**
1. Verify the `handle_new_user` trigger exists
2. Check the `profiles` table exists
3. Review the SQL schema execution logs

### Issue: Avatar upload fails

**Solution:**
1. Verify the `avatars` storage bucket exists
2. Check if the bucket is public
3. Verify RLS policies on storage objects
4. Check file size limits (Supabase default: 50MB)

### Issue: RLS policy errors

**Solution:**
1. Check if RLS is enabled on the table
2. Verify the policy definitions
3. Check if `auth.uid()` is available
4. Review the policy logic in Supabase Dashboard

### Issue: Session not persisting

**Solution:**
1. Verify Supabase client initialization
2. Check if `await Supabase.initialize()` is called
3. Ensure session storage is working
4. Check for network connectivity

---

## API Reference

### AuthService Methods

| Method | Description | Parameters |
|--------|-------------|------------|
| `signUp()` | Register new user | `email`, `password`, `fullName` |
| `signIn()` | Sign in user | `email`, `password` |
| `signOut()` | Sign out user | None |
| `resetPasswordForEmail()` | Send reset email | `email` |
| `updatePassword()` | Update password | `newPassword` |
| `verifyOTP()` | Verify OTP code | `token`, `email`, `type` |
| `resendEmailVerification()` | Resend verification email | None |
| `getProfile()` | Get user profile | None |
| `updateProfile()` | Update user profile | `data` (Map) |
| `uploadAvatar()` | Upload avatar image | `imageFile` (File) |
| `deleteAccount()` | Delete user account | None |

### Static Validation Methods

| Method | Description |
|--------|-------------|
| `isValidEmail()` | Validate email format |
| `validatePassword()` | Validate password strength |
| `isValidName()` | Validate name length |

---

## Production Deployment Checklist

- [ ] Run the production SQL schema in production Supabase project
- [ ] Configure production email templates
- [ ] Set production site URL in Supabase Dashboard
- [ ] Use production environment variables (not `.env` file)
- [ ] Enable email confirmation in production
- [ ] Create and configure storage bucket in production
- [ ] Test all authentication flows in production
- [ ] Review and test RLS policies
- [ ] Set up monitoring for authentication errors
- [ ] Configure error tracking (e.g., Sentry, Crashlytics)

---

## Support

For issues related to:
- **Supabase**: https://supabase.com/docs
- **Flutter**: https://flutter.dev/docs
- **supabase_flutter package**: https://pub.dev/packages/supabase_flutter

---

## Changelog

### Version 1.0.0 (Current)
- Complete authentication system implementation
- Email verification
- Password reset flow
- Profile management
- Avatar upload
- Account deletion
- Session management
- Input validation
- RLS policies
- Security best practices

---

**Last Updated**: December 12, 2026
