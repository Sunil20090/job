import 'package:job/components/profile_thumbnail.dart';
import 'package:job/constants/theme_constant.dart';
import 'package:job/pages/dashboard/acount/account_screen.dart';
import 'package:job/pages/dashboard/my_jobs/my_jobs.dart';
import 'package:job/pages/dashboard/problem/problem_screen.dart';
import 'package:flutter/material.dart';

class DashboardScreen extends StatefulWidget {
  final int userId;
  const DashboardScreen({super.key, required this.userId});

  @override
State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _pageIndex = 0;

  late final List<Widget> _pages;

  String? profileUrl;

  @override
  void initState() {
    super.initState();
    _pages = [
      ProblemScreen(),
      MyJobs(),
      AccountScreen(
        user_id: widget.userId,
        onChanged: (url) {
          setState(() {
            profileUrl = url;
          });
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(children: _pages, index: _pageIndex),
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: COLOR_PRIMARY,
        unselectedItemColor: COLOR_BASE_DARKER,
        currentIndex: _pageIndex,
        onTap: (index) {
          setState(() {
            _pageIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            label: 'Problems',
            icon: Icon(Icons.task),
          ),
          BottomNavigationBarItem(label: 'My Jobs', icon: Icon(Icons.work_outline_rounded)),
          // BottomNavigationBarItem(
          //     label: 'Plans', icon: Icon(Icons.meeting_room)),
          BottomNavigationBarItem(
            label: 'Me',
            icon: ProfileThumbnail(
              width: 32,
              height: 32,
              thumnail_url: profileUrl,
            ),
          ),
        ],
      ),
    );
  }
}
