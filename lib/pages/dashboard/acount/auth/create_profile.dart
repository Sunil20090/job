import 'package:job/components/colored_button.dart';
import 'package:job/components/floating_label_edit_box.dart';
import 'package:job/components/screen_action_bar.dart';
import 'package:job/components/screen_frame.dart';
import 'package:job/constants/theme_constant.dart';
import 'package:job/constants/url_constant.dart';
import 'package:job/pages/dashboard/acount/account_screen.dart';
import 'package:job/pages/dashboard/acount/auth/otp_verification.dart';
import 'package:job/user/user_service.dart';
import 'package:job/utils/api_service.dart';
import 'package:job/utils/common_function.dart';
import 'package:flutter/material.dart';

class CreateProfile extends StatefulWidget {
  final dynamic profile;

  const CreateProfile({super.key, this.profile});

  @override
  State<CreateProfile> createState() => _CreateProfileState();
}

class _CreateProfileState extends State<CreateProfile> {
  final TextEditingController _nameController = TextEditingController();

  final TextEditingController _emailController = TextEditingController();

  final TextEditingController _descriptionController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool isLoading = false;
  bool isSendingOtp = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _descriptionController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final screenWidth = MediaQuery.of(context).size.width;

    final double contentWidth = screenWidth > 650 ? 500 : screenWidth * 0.92;

    return ScreenFrame(
      titleBar: ScreenActionBar(title: 'Create Profile'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: contentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // -------------------------------------------------
                  // Profile Icon
                  // -------------------------------------------------
                  const SizedBox(height: 10),

                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: COLOR_BASE.withOpacity(0.10),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person_outline_rounded,
                        size: 42,
                        color: COLOR_BASE,
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // -------------------------------------------------
                  // Heading
                  // -------------------------------------------------
                  Text(
                    'Create Your Profile',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Tell the community about yourself and your skills',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // -------------------------------------------------
                  // Profile Card
                  // -------------------------------------------------
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 22,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // -------------------------------------------------
                        // Personal Information
                        // -------------------------------------------------
                        Text(
                          'Personal Information',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          'Enter your basic profile information',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Name
                        FloatingLabelEditBox(
                          labelText: 'Full Name',
                          controller: _nameController,
                        ),

                        const SizedBox(height: 18),

                        // Email
                        FloatingLabelEditBox(
                          labelText: 'Email Address',
                          controller: _emailController,
                        ),

                        const SizedBox(height: 26),

                        // -------------------------------------------------
                        // Skills
                        // -------------------------------------------------
                        Text(
                          'Your Skills',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          'Describe your skills, experience and expertise',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),

                        const SizedBox(height: 16),

                        FloatingLabelEditBox(
                          labelText: 'Describe your skills',
                          maxLines: 5,
                          controller: _descriptionController,
                        ),

                        const SizedBox(height: 26),

                        // -------------------------------------------------
                        // Security
                        // -------------------------------------------------
                        Text(
                          'Account Security',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          'Create a secure password for your account',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Password
                        Stack(
                          alignment: Alignment.centerRight,
                          children: [
                            FloatingLabelEditBox(
                              labelText: 'Password',
                              hideText: _obscurePassword,
                              controller: _passwordController,
                            ),

                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: IconButton(
                                tooltip: _obscurePassword
                                    ? 'Show password'
                                    : 'Hide password',
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 21,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // Confirm Password
                        Stack(
                          alignment: Alignment.centerRight,
                          children: [
                            FloatingLabelEditBox(
                              labelText: 'Confirm Password',
                              hideText: _obscureConfirmPassword,
                              controller: _confirmPasswordController,
                            ),

                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: IconButton(
                                tooltip: _obscureConfirmPassword
                                    ? 'Show password'
                                    : 'Hide password',
                                onPressed: () {
                                  setState(() {
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                  });
                                },
                                icon: Icon(
                                  _obscureConfirmPassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 21,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),

                        // -------------------------------------------------
                        // Create Button
                        // -------------------------------------------------
                        SizedBox(
                          height: 52,
                          child: ColoredButton(
                            radius: 10,
                            onPressed: isLoading ? null : sendOTP,
                            child: isLoading
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: COLOR_BASE,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        'Creating Profile...',
                                        style: getTextTheme(color: COLOR_BASE)
                                            .titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ],
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Create Profile',
                                        style: getTextTheme(color: COLOR_BASE)
                                            .titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      const SizedBox(width: 10),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        color: COLOR_BASE,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // -------------------------------------------------
                  // Login Link
                  // -------------------------------------------------
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account?',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                      TextButton(
                        onPressed: isLoading
                            ? null
                            : () {
                                Navigator.pop(context);
                              },
                        child: Text(
                          'Login',
                          style: TextStyle(
                            color: COLOR_BASE,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // -------------------------------------------------
                  // Footer
                  // -------------------------------------------------
                  Text(
                    'By creating an account, you agree to our Terms & Privacy Policy.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade500,
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------
  // Validate Form
  // ---------------------------------------------------------------

  bool formIsValid() {
    return _nameController.text.trim().isNotEmpty &&
        _emailController.text.trim().isNotEmpty &&
        _descriptionController.text.trim().isNotEmpty &&
        _passwordController.text.isNotEmpty &&
        _confirmPasswordController.text.isNotEmpty;
  }

  // ---------------------------------------------------------------
  // OTP Screen
  // ---------------------------------------------------------------

  Future<void> sendOTP() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim().toLowerCase();
    final description = _descriptionController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    // Validate form
    if (!formIsValid()) {
      showAlert(
        context,
        'Incomplete Form',
        'Please complete all the required fields.',
        isError: true,
      );
      return;
    }

    // Email validation
    if (email.contains(' ')) {
      showAlert(
        context,
        'Invalid Email',
        'Email should not contain spaces.',
        isError: true,
      );
      return;
    }

    // Password validation
    if (password.length < 8) {
      showAlert(
        context,
        'Weak Password',
        'Password must contain at least 8 characters.',
        isError: true,
      );
      return;
    }

    // Confirm password
    if (password != confirmPassword) {
      showAlert(
        context,
        'Password Mismatch',
        'Password and confirm password do not match.',
        isError: true,
      );
      return;
    }

    final payload = {
      "name": name,
      "description": description,
      "username": email,
      "password": password,
    };

    setState(() {
      isLoading = true;
    });

    try {
      final ApiResponse response = await postService(URL_CREATE_USER, payload);

      print(payload);
      print(response.body);

      if (!mounted) return;

      if (response.isSuccess) {
        if (response.body['status']) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OtpVerification(
                name: name,
                email: email,
                description: description,
                password: password,
              ),
            ),
          );
        }else {
          showAlert(context, 'Failed!', response.body['message'], isError: true);
        }
      } else {
        showAlert(context, 'Error', 'Service not working', isError: true);
      }
    } catch (e) {
      if (!mounted) return;

      showAlert(
        context,
        'Something went wrong',
        'Unable to send OTP. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
}
