import 'package:firebase_auth/firebase_auth.dart';
import 'package:job/auth/google_auth_service.dart';
import 'package:job/components/colored_button.dart';
import 'package:job/components/floating_label_edit_box.dart';
import 'package:job/components/progress_circular.dart';
import 'package:job/components/screen_action_bar.dart';
import 'package:job/components/screen_frame.dart';
import 'package:job/constants/storage_constant.dart';
import 'package:job/constants/theme_constant.dart';
import 'package:job/constants/url_constant.dart';
import 'package:job/main.dart';
import 'package:job/pages/dashboard/acount/auth/create_profile.dart';
import 'package:job/pages/dashboard/dashboard_screen.dart';
import 'package:job/user/user_service.dart';
import 'package:job/utils/api_service.dart';
import 'package:job/utils/common_function.dart';
import 'package:flutter/material.dart';
import 'package:job/utils/storage_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  bool isLoading = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    autoLogin();

    googleAuthService.signOut();

    _usernameController.text = "sunil.kumar9650116036@gmail.com";
    _passwordController.text = "11111111";
  }

  autoLogin() async {
    var token = await getUserToken();
    var username = await getUserName();

    if (token == "" || username == "") {
      return;
    }

    var body = {'token': token, 'username': username};

    ApiResponse response = await postService(URL_USER_LOGIN, body);

    // print(body);
    // print(response.body);

    if (response.isSuccess) {
      if (response.body['success']) {
        moveToDashBoardPage(response.body['userId']);
      }
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;

    final double contentWidth = screenWidth > 600 ? 420 : screenWidth * 0.90;

    return ScreenFrame(
      titleBar: ScreenActionBar(title: 'Login'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: contentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 25),

                  // App Logo
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: COLOR_BASE.withOpacity(0.10),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 38,
                        color: COLOR_BASE,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Welcome Text
                  Text(
                    'Welcome Back',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Sign in to continue to your account',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 36),

                  // Login Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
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
                        // Username
                        FloatingLabelEditBox(
                          labelText: 'Username',
                          controller: _usernameController,
                        ),

                        const SizedBox(height: 18),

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
                              padding: const EdgeInsets.only(right: 10),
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
                                  color: Colors.grey.shade600,
                                  size: 21,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // Forgot Password
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: isLoading
                                ? null
                                : () {
                                    // TODO: Forgot password
                                  },
                            child: Text(
                              'Forgot password?',
                              style: TextStyle(
                                color: COLOR_BASE,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Login Button
                        SizedBox(
                          height: 50,
                          child: ColoredButton(
                            onPressed: !isLoading ? login : null,
                            child: isLoading
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      ProgressCircular(),
                                      const SizedBox(width: 10),
                                      Text(
                                        'Signing in...',
                                        style: getTextTheme(
                                          color: COLOR_BASE,
                                        ).titleMedium,
                                      ),
                                    ],
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Login',
                                        style: getTextTheme(color: COLOR_BASE)
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      const SizedBox(width: 10),
                                      Icon(
                                        Icons.login_rounded,
                                        color: COLOR_BASE,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  googleSignInButton(
                    onPressed: () async {
                      final UserCredential? userCredential =
                          await googleAuthService.signInWithGoogle();

                      print("User credentials $userCredential");

                      if (userCredential != null) {
                        print(userCredential.user!.email);
                      }
                    },
                  ),
                  const SizedBox(height: 28),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account?",
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                      TextButton(
                        onPressed: isLoading ? null : moveToCreateFormPage,
                        child: Text(
                          'Create account',
                          style: TextStyle(
                            color: COLOR_BASE,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  // Footer
                  Text(
                    'By continuing, you agree to our Terms & Privacy Policy.',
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

  void moveToCreateFormPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (builder) => CreateProfile()),
    );
  }

  Future<void> login() async {
    final username = _usernameController.text.trim().toLowerCase();

    final password = _passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      showAlert(context, 'Empty!', 'Please enter both username and password.');
      return;
    }

    final body = {"username": username, "password": password};

    setState(() {
      isLoading = true;
    });

    try {
      final ApiResponse response = await postService(URL_USER_LOGIN, body);

      if (!mounted) return;

      print(response.response.statusCode);

      if (response.isSuccess) {
        if (response.body['status']) {
          final userObj = {
            "username": response.body['username'],
            "id": response.body['id'],
            "name": response.body['name'],
            "token": response.body['token'],
          };

          await saveUserToLocal(userObj);

          if (!mounted) return;

          moveToDashBoardPage(response.body['id']);
        } else {
          showAlert(
            context,
            response.body['heading'] ?? 'Login Failed',
            response.body['message'] ?? 'Invalid username or password.',
          );
        }
      } else {
        showAlert(
          context,
          'Login Failed',
          'Unable to connect to the server. Please try again.',
        );
      }
    } catch (e) {
      if (!mounted) return;

      showAlert(
        context,
        'Something went wrong',
        'Unable to complete login. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Widget googleSignInButton({
    required VoidCallback onPressed,
    bool isLoading = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF202124),
          disabledForegroundColor: const Color(0xFF9AA0A6),
          side: const BorderSide(color: Color(0xFFDADCE0), width: 1),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('res/icons/icon.png', width: 22, height: 22),

                  const SizedBox(width: 12),
                  const Text(
                    'Continue with Google',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
      ),
    );
  }

  void moveToDashBoardPage(int id) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (builder) => DashboardScreen(userId: id)),
    );
  }

  saveUserToLocal(body) async {
    await saveUser(body);
  }
}
