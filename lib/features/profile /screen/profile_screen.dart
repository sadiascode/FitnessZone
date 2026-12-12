import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../common/custom_color.dart';
import '../../../services/auth_service.dart';
import '../../auth/screen/login_screen.dart';
import '../widget/custom_edit.dart';
import '../widget/custom_minibutton.dart';
import '../widget/custom_new.dart';
import 'myprofile_screen.dart';
import 'privacy_policy.dart';
import 'terms_conditions.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final AuthService _authService;
  String _userName = '';
  String _userEmail = '';
  String? _userAvatar;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _authService = AuthService(Supabase.instance.client);
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    try {
      final user = _authService.currentUser;
      if (user == null) return;
      _userEmail = user.email ?? '';

      final data = await _authService.getProfile();

      if (data != null && mounted) {
        setState(() {
          _userName = data['full_name'] ?? '';
          _userAvatar = data['avatar_url'];
        });
      }
    } catch (_) {
      // profiles table may not exist yet
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showChangePasswordDialog(BuildContext context, double screenWidth) {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final retypePasswordController = TextEditingController();
    bool isUpdating = false;
    String errorMessage = '';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: const Text(
                'Change Password',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: screenWidth * 0.9,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomEdit(
                      title: 'Current Password',
                      hintText: '**************',
                      controller: currentPasswordController,
                      obscureText: true,
                    ),
                    const SizedBox(height: 10),
                    CustomEdit(
                      title: 'New Password',
                      hintText: '**************',
                      controller: newPasswordController,
                      obscureText: true,
                    ),
                    const SizedBox(height: 10),
                    CustomEdit(
                      title: 'Retype New Password',
                      hintText: '**************',
                      controller: retypePasswordController,
                      obscureText: true,
                    ),
                    if (errorMessage.isNotEmpty) ...[
                      const SizedBox(height: 15),
                      Text(
                        errorMessage,
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: 15),
                  ],
                ),
              ),
              actions: [
                if (isUpdating)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 10, right: 20),
                    child: CircularProgressIndicator(color: Color(0xff86CC55)),
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      CustomMinibutton(
                        text: 'Update',
                        textcolor: Colors.white,
                        onTap: () async {
                          final currentPassword = currentPasswordController.text.trim();
                          final newPassword = newPasswordController.text.trim();
                          final retypePassword = retypePasswordController.text.trim();

                          if (currentPassword.isEmpty || newPassword.isEmpty || retypePassword.isEmpty) {
                            setState(() {
                              errorMessage = 'Please fill all fields.';
                            });
                            return;
                          }

                          if (newPassword != retypePassword) {
                            setState(() {
                              errorMessage = 'New passwords do not match.';
                            });
                            return;
                          }

                          final passwordError = AuthService.validatePassword(newPassword);
                          if (passwordError != null) {
                            setState(() {
                              errorMessage = passwordError;
                            });
                            return;
                          }

                          setState(() {
                            isUpdating = true;
                            errorMessage = '';
                          });

                          try {
                            final user = _authService.currentUser;
                            if (user == null || user.email == null) {
                              throw 'User is not logged in.';
                            }

                            // Verify current password
                            await _authService.signIn(
                              email: user.email!,
                              password: currentPassword,
                            );

                            // Change password
                            await _authService.updatePassword(newPassword);

                            if (context.mounted) {
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Password updated successfully!'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          } catch (e) {
                            setState(() {
                              isUpdating = false;
                              if (e is AuthException) {
                                errorMessage = e.message;
                              } else {
                                errorMessage = e.toString();
                              }
                            });
                          }
                        },
                        backgroundColor: const Color(0xff86CC55),
                      ),
                      const SizedBox(width: 7),
                      CustomMinibutton(
                        text: 'Cancel',
                        textcolor: const Color(0xff86CC55),
                        onTap: () => Navigator.of(context).pop(),
                        backgroundColor: const Color(0xFF1E1E24),
                      ),
                    ],
                  ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    final currentPasswordController = TextEditingController();
    bool isDeleting = false;
    String errorMessage = '';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: const Color(0xFF1E1E24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              insetPadding: const EdgeInsets.symmetric(horizontal: 35),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Confirm Delete Account',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Are you sure you want to delete your account? This action cannot be undone.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    CustomEdit(
                      title: 'Current Password',
                      hintText: '**************',
                      controller: currentPasswordController,
                      obscureText: true,
                    ),
                    if (errorMessage.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        errorMessage,
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (isDeleting)
                          const Padding(
                            padding: EdgeInsets.only(right: 20),
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.red, strokeWidth: 2),
                            ),
                          )
                        else ...[
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                color: Color(0xff86CC55),
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () async {
                              final currentPassword =
                                  currentPasswordController.text.trim();

                              if (currentPassword.isEmpty) {
                                setState(() {
                                  errorMessage =
                                      'Please enter your current password.';
                                });
                                return;
                              }

                              setState(() {
                                isDeleting = true;
                                errorMessage = '';
                              });

                              try {
                                final user = _authService.currentUser;
                                if (user == null || user.email == null) {
                                  throw 'User is not logged in.';
                                }

                                // 1. Verify password
                                await _authService.signIn(
                                  email: user.email!,
                                  password: currentPassword,
                                );

                                // 2. Call RPC to delete account
                                await _authService.deleteAccount();

                                // 3. Sign out local session (already handled by deleteAccount)
                                if (context.mounted) {
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const LoginScreen(),
                                    ),
                                    (route) => false,
                                  );
                                }
                              } catch (e) {
                                setState(() {
                                  isDeleting = false;
                                  if (e is AuthException) {
                                    errorMessage = e.message;
                                  } else if (e is PostgrestException) {
                                    errorMessage = 'Database Error: ${e.message}';
                                  } else {
                                    errorMessage = e.toString();
                                  }
                                });
                              }
                            },
                            child: const Text(
                              'Delete',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: const Color(0xFF1E1E24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 35),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sign Out',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Are you sure you want to sign out?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: Color(0xff86CC55),
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () async {
                        // 1. Close the dialog
                        Navigator.of(context).pop();

                        // 2. Perform sign out
                        await _authService.signOut();

                        // 3. Navigate back to login screen using the parent context
                        if (mounted) {
                          Navigator.pushAndRemoveUntil(
                            this.context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                            (route) => false,
                          );
                        }
                      },
                      child: const Text(
                        'Sign Out',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFF121215),
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: const Color(0xFF121215),
        title: const Text(
          'Profile',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 20),

              InkWell(
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MyprofileScreen(),
                    ),
                  ).then((_) => _loadUserInfo()); // refresh on return
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.04,
                    vertical: screenWidth * 0.035,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E24),
                    borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    border: const Border(
                      left: BorderSide(color: Color(0xff86CC55), width: 5),
                      top: BorderSide(color: Color(0xff86CC55), width: 1),
                      right: BorderSide(color: Color(0xff86CC55), width: 1),
                      bottom: BorderSide(color: Color(0xff86CC55), width: 1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xff86CC55).withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Avatar with gradient
                      Container(
                        width: 54,
                        height: 54,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: AppColors.primaryGradient,
                          ),
                        ),
                        child: ClipOval(
                          child: _userAvatar != null && _userAvatar!.isNotEmpty
                              ? Image.network(
                                  _userAvatar!,
                                  fit: BoxFit.cover,
                                  loadingBuilder: (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return const Center(
                                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2));
                                  },
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.person, size: 28, color: Colors.white),
                                )
                              : const Icon(
                                  Icons.person,
                                  size: 28,
                                  color: Colors.white,
                                ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.04),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isLoading
                                  ? 'Loading...'
                                  : (_userName.isNotEmpty
                                      ? _userName
                                      : 'My Profile'),
                              style: TextStyle(
                                fontSize: screenWidth * 0.045,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            if (_userEmail.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                _userEmail,
                                style: TextStyle(
                                  fontSize: screenWidth * 0.033,
                                  color: Colors.grey[500],
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xff86CC55).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_forward_ios,
                          size: screenWidth * 0.04,
                          color: const Color(0xff86CC55),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Change Password
              CustomNew(
                text: 'Change Password',
                onTap: () {
                  _showChangePasswordDialog(context, screenWidth);
                },
              ),
              const SizedBox(height: 10),
              CustomNew(
                text: 'Privacy Policy', 
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PrivacyPolicy(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              CustomNew(
                text: 'Terms and Conditions', 
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TermsConditions(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),

              // Delete Account
              CustomNew(
                text: 'Delete Account',
                onTap: () {
                  _showDeleteAccountDialog(context);
                },
              ),

              const SizedBox(height: 35),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: AppColors.primaryGradient,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xff86CC55).withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      _showSignOutDialog(context);
                    },
                    icon: const Icon(Icons.logout, color: Colors.white),
                    label: const Text(
                      'Sign Out',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}