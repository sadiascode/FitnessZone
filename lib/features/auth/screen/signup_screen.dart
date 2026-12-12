import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../common/custom_button.dart';
import '../../../services/auth_service.dart';
import '../widget/custom_screen.dart';
import '../widget/custom_text_field.dart';
import '../screen/login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool loading = false;

  late final AuthService _authService;

  @override
  void initState() {
    super.initState();
    _authService = AuthService(Supabase.instance.client);
  }

  Future<void> signUp() async {
    // Validate inputs
    final fullName = fullNameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    // Check if fields are empty
    if (fullName.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _showErrorSnackBar('Please fill all fields');
      return;
    }

    // Validate name
    if (!AuthService.isValidName(fullName)) {
      _showErrorSnackBar('Name must be between 2 and 100 characters');
      return;
    }

    // Validate email
    if (!AuthService.isValidEmail(email)) {
      _showErrorSnackBar('Please enter a valid email address');
      return;
    }

    // Validate password
    final passwordError = AuthService.validatePassword(password);
    if (passwordError != null) {
      _showErrorSnackBar(passwordError);
      return;
    }

    // Check password match
    if (password != confirmPassword) {
      _showErrorSnackBar('Passwords do not match');
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      final response = await _authService.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );

      if (mounted) {
        if (response.user != null) {
          // Check if email confirmation is required
          if (response.user!.emailConfirmedAt != null) {
            // Email already confirmed, go to login
            _showSuccessSnackBar('Account created successfully!');
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            );
          } else {
            // Email confirmation required
            _showEmailVerificationDialog(email);
          }
        }
      }
    } on AuthException catch (e) {
      if (mounted) {
        _showErrorSnackBar(e.message);
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Unexpected error: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  void _showEmailVerificationDialog(String email) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Email Verification Required',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'We have sent a verification email to:',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Text(
              email,
              style: const TextStyle(color: Color(0xff86CC55), fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Please check your inbox and click the verification link to activate your account.',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
            child: const Text(
              'Go to Login',
              style: TextStyle(color: Color(0xff86CC55)),
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xff3CB189),
      ),
    );
  }

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScreen(
        svgPath: 'assets/logo.png',
        svgHeight: 180,
        svgWidth: 130,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: const Text(
                "Create Account",
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ),
            const SizedBox(height: 20),

            const Text("Full Name"),
            const SizedBox(height: 6),
            CustomTextfield(
              hintText: "Enter your full name",
              controller: fullNameController,
            ),

            const SizedBox(height: 12),

            const Text("Email"),
            const SizedBox(height: 6),
            CustomTextfield(
              hintText: "Enter your email",
              controller: emailController,
            ),

            const SizedBox(height: 12),

            const Text("Password"),
            const SizedBox(height: 6),
            CustomTextfield(
              hintText: "Enter password (min 6 characters)",
              isPassword: true,
              controller: passwordController,
            ),

            const SizedBox(height: 12),

            const Text("Confirm Password"),
            const SizedBox(height: 6),
            CustomTextfield(
              hintText: "Confirm your password",
              isPassword: true,
              controller: confirmPasswordController,
            ),

            const SizedBox(height: 20),
            loading
                ? const Center(child: CircularProgressIndicator())
                : CustomButton(
                    text: "Sign Up",
                    onTap: signUp,
                  ),
          ],
        ),
      ),
    );
  }
}