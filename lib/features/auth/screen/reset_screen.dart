import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../common/custom_button.dart';
import '../../../services/auth_service.dart';
import '../widget/custom_screen.dart';
import '../widget/custom_text_field.dart';
import '../screen/login_screen.dart';

class ResetScreen extends StatefulWidget {
  const ResetScreen({super.key});

  @override
  State<ResetScreen> createState() => _ResetScreenState();
}

class _ResetScreenState extends State<ResetScreen> {
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool loading = false;

  late final AuthService _authService;

  @override
  void initState() {
    super.initState();
    _authService = AuthService(Supabase.instance.client);
  }

  Future<void> updatePassword() async {
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (password.isEmpty || confirmPassword.isEmpty) {
      _showErrorSnackBar('Please fill all fields');
      return;
    }

    if (password != confirmPassword) {
      _showErrorSnackBar('Passwords do not match');
      return;
    }

    // Validate password
    final passwordError = AuthService.validatePassword(password);
    if (passwordError != null) {
      _showErrorSnackBar(passwordError);
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      await _authService.updatePassword(password);

      // Sign out to clear the recovery session and force fresh login
      await _authService.signOut();

      if (mounted) {
        _showSuccessSnackBar('Password reset successfully. Please login with your new password.');
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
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
    passwordController.dispose();
    confirmPasswordController.dispose();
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
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Center(
              child: Text(
                "Set a new password",
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.only(left: 15.0),
              child: Text(
                "Create a new password. Ensure it differs \n        from previous ones for security",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ),
            const SizedBox(height: 35),
            CustomTextfield(
              hintText: "New Password",
              controller: passwordController,
              isPassword: true,
            ),
            const SizedBox(height: 15),
            CustomTextfield(
              hintText: "Retype New Password",
              controller: confirmPasswordController,
              isPassword: true,
            ),
            const SizedBox(height: 30),
            loading
                ? const Center(child: CircularProgressIndicator())
                : CustomButton(
                    text: "Reset password",
                    onTap: updatePassword,
                  ),
          ],
        ),
      ),
    );
  }
}