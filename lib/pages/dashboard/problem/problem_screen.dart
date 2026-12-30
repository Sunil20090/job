import 'package:job/components/project_components/problem_card.dart';
import 'package:job/constants/theme_constant.dart';
import 'package:job/constants/url_constant.dart';
import 'package:job/pages/common_pages/notification/notification_screen.dart';
import 'package:job/pages/dashboard/problem/post_problem_screen.dart';
import 'package:job/pages/dashboard/acount/other_account_screen.dart';
import 'package:job/pages/dashboard/problem/problem_detail_screen.dart';
import 'package:job/user/user_service.dart';
import 'package:job/utils/api_service.dart';
import 'package:flutter/material.dart';

class ProblemScreen extends StatefulWidget {
  const ProblemScreen({super.key});

  @override
  State<ProblemScreen> createState() => _ProblemScreenState();
}

class _ProblemScreenState extends State<ProblemScreen> {
  // ==========================================================
  // DATA
  // ==========================================================

  List<dynamic> _problemList = [];

  int _notificationCount = 0;
  int _offset = 0;

  bool _fetchingList = false;
  bool _isSearching = false;

  String? _result;

  final ScrollController _scrollController = ScrollController();

  final TextEditingController _searchController = TextEditingController();

  // ==========================================================
  // INIT
  // ==========================================================

  @override
  void initState() {
    super.initState();

    getList();
    getNotificationCount();

    _scrollController.addListener(_onScroll);
  }


  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);

    _scrollController.dispose();
    _searchController.dispose();

    super.dispose();
  }

  // ==========================================================
  // SCROLL
  // ==========================================================

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 150 &&
        !_fetchingList) {
      getList(search: _result);
    }
  }

  // ==========================================================
  // NOTIFICATION COUNT
  // ==========================================================

  Future<void> getNotificationCount() async {
    // ApiResponse response = await postService(URL_NOTIFICATION_COUNT, {
    //   "user_id": await getUserId(),
    // });

    // if (!mounted) {
    //   return;
    // }

    // if (response.isSuccess) {
    //   setState(() {
    //     _notificationCount = response.body;
    //   });
    // }
  }

  // ==========================================================
  // REFRESH
  // ==========================================================

  Future<void> _handleRefresh() async {
    _problemList.clear();
    _offset = 0;

    await getList(search: _result);

    await getNotificationCount();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F7F9),

        body: Column(
          children: [
          
            _isSearching ? _buildSearchHeader() : _buildHeader(),

            Expanded(child: _buildProblemList()),
          ],
        ),

        floatingActionButton: _buildFloatingActionButton(),
      ),
    );
  }

  // ==========================================================
  // HEADER
  // ==========================================================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
      decoration: const BoxDecoration(color: Colors.white),
      child: Row(
        children: [
          // ----------------------------------------------------
          // TITLE
          // ----------------------------------------------------
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Problems',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF172033),
                  ),
                ),

                SizedBox(height: 3),

                Text(
                  'Discover problems and share solutions',
                  style: TextStyle(fontSize: 12, color: Color(0xFF7B8494)),
                ),
              ],
            ),
          ),

          // ----------------------------------------------------
          // SEARCH
          // ----------------------------------------------------
          _headerIconButton(
            icon: Icons.search_rounded,
            tooltip: 'Search',
            onPressed: () {
              setState(() {
                _isSearching = true;
              });
            },
          ),

          const SizedBox(width: 3),

          // ----------------------------------------------------
          // NOTIFICATIONS
          // ----------------------------------------------------
          Stack(
            clipBehavior: Clip.none,
            children: [
              _headerIconButton(
                icon: Icons.notifications_none_rounded,
                tooltip: 'Notifications',
                onPressed: openNotificationScreen,
              ),

              if (_notificationCount > 0)
                Positioned(
                  right: 2,
                  top: 1,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Text(
                      _notificationCount > 99 ? '99+' : '$_notificationCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(width: 3),

          // ----------------------------------------------------
          // MENU
          // ----------------------------------------------------
          PopupMenuButton<String>(
            tooltip: 'More',
            icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF4B5563)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            onSelected: _handleMenu,
            itemBuilder: (context) {
              return const [
                PopupMenuItem(
                  value: 'about',
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, size: 20),
                      SizedBox(width: 10),
                      Text('About'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'privacy',
                  child: Row(
                    children: [
                      Icon(Icons.privacy_tip_outlined, size: 20),
                      SizedBox(width: 10),
                      Text('Privacy Policy'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'how_to_use',
                  child: Row(
                    children: [
                      Icon(Icons.help_outline, size: 20),
                      SizedBox(width: 10),
                      Text('How to use'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'settings',
                  child: Row(
                    children: [
                      Icon(Icons.settings_outlined, size: 20),
                      SizedBox(width: 10),
                      Text('Settings'),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // HEADER ICON
  // ==========================================================

  Widget _headerIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      splashRadius: 22,
      icon: Icon(icon, size: 23, color: const Color(0xFF374151)),
    );
  }

  // ==========================================================
  // SEARCH HEADER
  // ==========================================================

  Widget _buildSearchHeader() {
    return Container(
      height: 68,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      color: Colors.white,
      child: Row(
        children: [
          // ----------------------------------------------------
          // BACK
          // ----------------------------------------------------
          IconButton(
            onPressed: () {
              _closeSearch();
            },
            icon: const Icon(Icons.arrow_back_rounded),
            color: const Color(0xFF374151),
          ),

          // ----------------------------------------------------
          // SEARCH FIELD
          // ----------------------------------------------------
          Expanded(
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.search_rounded,
                    size: 21,
                    color: Color(0xFF6B7280),
                  ),

                  const SizedBox(width: 9),

                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      onChanged: (_) {
                        setState(() {});
                      },
                      onSubmitted: _searchProblems,
                      decoration: const InputDecoration(
                        hintText: 'Search problems...',
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),

                  if (_searchController.text.isNotEmpty)
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        _searchController.clear();

                        setState(() {
                          _result = null;
                          _problemList.clear();
                          _offset = 0;
                        });

                        getList();
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.close_rounded,
                          size: 19,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 6),

          // ----------------------------------------------------
          // SEARCH
          // ----------------------------------------------------
          IconButton(
            onPressed: () {
              _searchProblems(_searchController.text);
            },
            icon: const Icon(Icons.arrow_forward_rounded),
            color: COLOR_PRIMARY,
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // PROBLEM LIST
  // ==========================================================

  Widget _buildProblemList() {
    if (_problemList.isEmpty && !_fetchingList) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      color: COLOR_PRIMARY,
      backgroundColor: Colors.white,
      onRefresh: _handleRefresh,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 110),
        itemCount: _problemList.length + (_fetchingList ? 1 : 0),
        itemBuilder: (context, index) {
          // --------------------------------------------------
          // PAGINATION LOADER
          // --------------------------------------------------

          if (index == _problemList.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(),
                ),
              ),
            );
          }

          // --------------------------------------------------
          // PROBLEM CARD
          // --------------------------------------------------

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ProblemCard(
              problem: _problemList[index],
              onPressed: (id) {
                openProblemScreen(id);
              },
            ),
          );
        },
      ),
    );
  }

  // ==========================================================
  // EMPTY STATE
  // ==========================================================

  Widget _buildEmptyState() {
    final bool isSearch = _result != null && _result!.trim().isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 30),
          children: [
            SizedBox(height: constraints.maxHeight * 0.20),

            // ------------------------------------------------
            // ICON
            // ------------------------------------------------
            Container(
              width: 88,
              height: 88,
              margin: const EdgeInsets.symmetric(horizontal: 100),
              decoration: BoxDecoration(
                color: COLOR_PRIMARY.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSearch ? Icons.search_off_rounded : Icons.forum_outlined,
                size: 42,
                color: COLOR_PRIMARY,
              ),
            ),

            const SizedBox(height: 22),

            // ------------------------------------------------
            // TITLE
            // ------------------------------------------------
            Text(
              isSearch ? 'No problems found' : 'No problems yet',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1F2937),
              ),
            ),

            const SizedBox(height: 9),

            // ------------------------------------------------
            // DESCRIPTION
            // ------------------------------------------------
            Text(
              isSearch
                  ? 'Try different keywords or search for another problem.'
                  : 'Share a problem with the community and let people around the world help solve it.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: Colors.grey.shade600,
              ),
            ),

            const SizedBox(height: 26),

            // ------------------------------------------------
            // BUTTON
            // ------------------------------------------------
            if (!isSearch)
              Center(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => PostProblemScreen()),
                      );

                      _problemList.clear();
                      _offset = 0;

                      getList();
                    },
                    icon: const Icon(Icons.add_rounded, size: 19),
                    label: const Text('Post a Problem'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: COLOR_PRIMARY,
                      foregroundColor: COLOR_BASE,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  // ==========================================================
  // FLOATING ACTION BUTTON
  // ==========================================================

  Widget _buildFloatingActionButton() {
    return FloatingActionButton.extended(
      backgroundColor: COLOR_PRIMARY,
      foregroundColor: COLOR_BASE,
      elevation: 4,
      extendedPadding: const EdgeInsets.symmetric(horizontal: 18),
      onPressed: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PostProblemScreen()),
        );

        // Refresh after posting
        _problemList.clear();
        _offset = 0;

        getList(search: _result);
      },
      icon: const Icon(Icons.add_rounded),
      label: const Text(
        'Post Problem',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }

  // ==========================================================
  // SEARCH
  // ==========================================================

  void _searchProblems(String value) {
    final query = value.trim();

    if (query.isEmpty) {
      setState(() {
        _result = null;
        _problemList.clear();
        _offset = 0;
      });

      getList();
      return;
    }

    setState(() {
      _result = query;
      _problemList.clear();
      _offset = 0;
    });

    getList(search: query);
  }

  // ==========================================================
  // CLOSE SEARCH
  // ==========================================================

  void _closeSearch() {
    _searchController.clear();

    setState(() {
      _isSearching = false;
      _result = null;
      _problemList.clear();
      _offset = 0;
    });

    getList();
  }

  Future<void> getList({String? search}) async {
    if (_fetchingList) {
      return;
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _fetchingList = true;
    });

    try {
      final body = {
        "user_id": await getUserId(),
        "search_by": search,
        "offset": _offset,
      };

      ApiResponse response = await postService(URL_PROBLEM_LIST, body);

      if (!mounted) {
        return;
      }

      if (response.isSuccess) {
        final List<dynamic> data = response.body ?? [];

        setState(() {
          _problemList.addAll(data);

          if (data.isNotEmpty) {
            _offset += 1;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        // Keep already loaded data visible.
        // You can replace this with your
        // application's error handling.
      }
    } finally {
      if (mounted) {
        setState(() {
          _fetchingList = false;
        });
      }
    }
  }

  // ==========================================================
  // MENU
  // ==========================================================

  void _handleMenu(String value) {
    switch (value) {
      case 'about':
        break;

      case 'privacy':
        break;

      case 'how_to_use':
        break;

      case 'settings':
        break;
    }
  }

  // ==========================================================
  // PROFILE
  // ==========================================================

  void showProfile(int id) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (builder) => OtherAccountScreen(profile_id: id),
      ),
    );
  }

  // ==========================================================
  // NOTIFICATIONS
  // ==========================================================

  void openNotificationScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (builder) => NotificationScreen()),
    ).then((_) {
      getNotificationCount();
    });
  }

  // ==========================================================
  // PROBLEM DETAIL
  // ==========================================================

  void openProblemScreen(int problemId) async {
    var userId = await getUserId();

    if (!mounted) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (builder) =>
            ProblemDetailScreen(problemId: problemId, currentUserId: userId),
      ),
    ).then((_) {
      // Refresh in case the problem was
      // changed from the detail screen.
      // _problemList.clear();
      // _offset = 0;

      // getList(search: _result);
    });
  }
}
