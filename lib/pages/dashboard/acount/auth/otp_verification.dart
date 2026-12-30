import 'package:job/components/colored_button.dart';
import 'package:job/components/floating_label_edit_box.dart';
import 'package:job/components/screen_action_bar.dart';
import 'package:job/components/screen_frame.dart';
import 'package:job/constants/theme_constant.dart';
import 'package:job/constants/url_constant.dart';
import 'package:job/pages/dashboard/acount/auth/login_page.dart';
import 'package:job/pages/dashboard/dashboard_screen.dart';
import 'package:job/user/user_service.dart';
import 'package:job/utils/api_service.dart';
import 'package:job/utils/common_function.dart';
import 'package:flutter/material.dart';

class OtpVerification extends StatefulWidget {
  final String name;
  final String email;
  final String description;
  final String password;

  const OtpVerification({
    super.key,
    required this.name,
    required this.email,
    required this.description,
    required this.password,
  });

  @override
  State<OtpVerification> createState() => _OtpVerificationState();
}

class _OtpVerificationState extends State<OtpVerification> {
  final TextEditingController _otpController = TextEditingController();

  bool isLoading = false;
  bool isResending = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final screenWidth = MediaQuery.of(context).size.width;

    final double contentWidth = screenWidth > 500 ? 430 : screenWidth * 0.92;

    return ScreenFrame(
      titleBar: ScreenActionBar(title: 'Verify Email'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: contentWidth),
              child: Column(
                children: [
                  const SizedBox(height: 40),

                  // -------------------------------------------------
                  // OTP Icon
                  // -------------------------------------------------
                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      color: COLOR_BASE.withOpacity(0.10),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.mark_email_read_outlined,
                      size: 42,
                      color: COLOR_BASE,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // -------------------------------------------------
                  // Title
                  // -------------------------------------------------
                  Text(
                    'Verify Your Email',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    'We have sent a verification code to',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Email
                  Text(
                    widget.email,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: COLOR_BASE,
                    ),
                  ),

                  const SizedBox(height: 35),

                  // -------------------------------------------------
                  // OTP Card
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
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Enter Verification Code',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Enter the 6-digit code sent to your email.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),

                        const SizedBox(height: 25),

                        // OTP field
                        FloatingLabelEditBox(
                          labelText: 'OTP',
                          controller: _otpController,

                          textInputType: TextInputType.number,
                        ),

                        const SizedBox(height: 25),

                        // Verify button
                        SizedBox(
                          height: 52,
                          child: ColoredButton(
                            radius: 10,
                            onPressed: isLoading ? null : verifyOTP,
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
                                        'Verifying...',
                                        style: getTextTheme(
                                          color: COLOR_BASE,
                                        ).titleSmall,
                                      ),
                                    ],
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Verify & Create Account',
                                        style: getTextTheme(color: COLOR_BASE)
                                            .titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      const SizedBox(width: 10),
                                      Icon(
                                        Icons.verified_outlined,
                                        color: COLOR_BASE,
                                      ),
                                    ],
                                  ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Resend
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Didn't receive the code?",
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.grey.shade600,
                              ),
                            ),
                            TextButton(
                              onPressed: isResending ? null : resendOTP,
                              child: isResending
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      'Resend OTP',
                                      style: TextStyle(
                                        color: COLOR_BASE,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  Text(
                    'The verification code will expire after a limited time.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------
  // Verify OTP
  // ---------------------------------------------------------------

  Future<void> verifyOTP() async {
    final otp = _otpController.text.trim();

    if (otp.isEmpty) {
      showAlert(
        context,
        'OTP Required',
        'Please enter the verification code.',
        isError: true,
      );
      return;
    }

    if (otp.length != 6) {
      showAlert(
        context,
        'Invalid OTP',
        'Please enter the 6-digit verification code.',
        isError: true,
      );
      return;
    }

    final payload = {
      "username": widget.email,
      "otp": otp,
      "name": widget.name,
      "description": widget.description,
      "password": widget.password,
    };

    setState(() {
      isLoading = true;
    });

    final ApiResponse response = await postService(
      URL_CREATE_OTP_VERIFICATION,
      payload,
    );

    var user_id = await getUserId();

    if (response.isSuccess) {
      if (response.body['status']) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (builder) => DashboardScreen(userId: user_id),
          ),
        );
      }
    } else {
      showAlert(
        context,
        response.body['heading'] ?? 'Verification Failed',
        response.body['message'] ?? 'Invalid or expired OTP.',
        isError: true,
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  // ---------------------------------------------------------------
  // Resend OTP
  // ---------------------------------------------------------------

  Future<void> resendOTP() async {
    setState(() {
      isResending = true;
    });

    try {
      final payload = {"mail_id": widget.email};

      final ApiResponse response = await postService(
        URL_CREATE_OTP_VERIFICATION,
        payload,
      );

      if (!mounted) return;

      if (response.isSuccess && response.body['status'] == true) {
        showAlert(
          context,
          'OTP Sent',
          'A new verification code has been sent to your email.',
        );
      } else {
        showAlert(
          context,
          'Failed',
          response.body['message'] ?? 'Unable to resend OTP.',
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;

      showAlert(
        context,
        'Failed',
        'Unable to resend OTP. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          isResending = false;
        });
      }
    }
  }
}
