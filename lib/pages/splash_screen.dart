import 'package:job/constants/image_constant.dart';
import 'package:job/constants/theme_constant.dart';
import 'package:job/constants/url_constant.dart';
import 'package:job/pages/dashboard/acount/auth/login_page.dart';
import 'package:job/pages/dashboard/dashboard_screen.dart';
import 'package:job/user/user_service.dart';
import 'package:job/utils/api_service.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    print("Splash");

    getUser().then((user) {
      print("Splash $user");
      if (user != null) {
        autoLogin();
      } else {
        moveToLoginPage();
      }
    });
  }

  autoLogin() async {
    var token = await getUserToken();

    var username = await getUserName();

    if (token != null) {
      var body = {"token": token, "username": username};

      ApiResponse response = await postService(URL_USER_LOGIN, body);

      print(response.body);
      if (response.isSuccess) {
        if (response.body['status']) {
          moveToDashBoard(response.body['id']);
        } else {
          moveToLoginPage();
        }
      }
    }
  }

  moveToLoginPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (builder) => LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: COLOR_WHITE,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 50,
                height: 50,
                child: Image.asset(ICON_APP_ICON),
              ),
            ],
          ),
        ],
      ),
    );
  }

  moveToDashBoard(int id) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (builder) => DashboardScreen(userId: id)),
    );
  }
}
