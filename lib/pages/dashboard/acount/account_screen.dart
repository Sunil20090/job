import 'package:flutter/material.dart';
import 'package:job/components/colored_button.dart';
import 'package:job/components/profile_thumbnail.dart';
import 'package:job/components/progress_circular.dart';
import 'package:job/constants/theme_constant.dart';
import 'package:job/constants/url_constant.dart';
import 'package:job/modals/skill_modal.dart';
import 'package:job/pages/common_pages/image_view_screen.dart';
import 'package:job/pages/dashboard/acount/auth/create_profile.dart';
import 'package:job/pages/dashboard/acount/auth/edit_profile_screen.dart';
import 'package:job/pages/dashboard/acount/auth/login_page.dart';
import 'package:job/pages/dashboard/problem/edit_problem_screen.dart';
import 'package:job/user/user_service.dart';
import 'package:job/utils/api_service.dart';
import 'package:job/utils/common_function.dart';
import 'package:job/utils/project_wise/helper_functions.dart';

class AccountScreen extends StatefulWidget {
  final int user_id;

  final Function(String) onChanged;

  AccountScreen({super.key, required this.user_id, required this.onChanged});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen>
    with WidgetsBindingObserver {
  var _accountDetails;

  bool isLoading = false;

  var _skills = [];
  var _achievements = [];
  var _posts = [];

  bool _isSelfId = false;
  bool _fetchingSkill = false;

  @override
  void initState() {
    super.initState();

    initAccountDetails();
  }

  Future<void> initAccountDetails() async {
    var userId = await getUserId();

    _isSelfId = userId == widget.user_id;

    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    var response = await postService(URL_GET_PROFILE, {
      "user_id": widget.user_id,
      "device_user_id": userId,
    });

    if (!mounted) {
      return;
    }

    setState(() {
      isLoading = false;
    });

    if (response.isSuccess) {
      setState(() {
        _accountDetails = response.body['profile'];
        _posts = response.body['posts'] ?? [];
        _skills = response.body['skills'] ?? [];

        saveUserThumbnail(_accountDetails['image_url']);
        widget.onChanged(_accountDetails['image_url']);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
        actions: _accountDetails != null && _isSelfId
            ? [
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    openEditingProfileScreen(_accountDetails);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Icons.edit_outlined,
                      size: 21,
                      color: COLOR_PRIMARY,
                    ),
                  ),
                ),
              ]
            : [],
      ),
      body: isLoading
          ? _buildLoading()
          : _accountDetails != null
          ? _buildProfile()
          : _buildNoProfile(),
    );
  }

  // ============================================================
  // LOADING
  // ============================================================

  Widget _buildLoading() {
    return const Center(
      child: SizedBox(
        width: 28,
        height: 28,
        child: CircularProgressIndicator(),
      ),
    );
  }

  // ============================================================
  // PROFILE
  // ============================================================

  Widget _buildProfile() {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: initAccountDetails,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfileHeader(),

              const SizedBox(height: 18),

              _buildStatistics(),

              const SizedBox(height: 18),

              _buildAboutSection(),

              const SizedBox(height: 18),

              _buildSkillsSection(),

              const SizedBox(height: 18),

              _buildProblemsSection(),

              const SizedBox(height: 25),

              if (_isSelfId) _buildAccountActions(),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // PROFILE HEADER
  // ============================================================

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // ----------------------------------------------------
          // PROFILE IMAGE
          // ----------------------------------------------------
          ProfileThumbnail(
            tag: _accountDetails['name'],
            onClicked: () {
              final imageUrl = _accountDetails['image_url'];

              if (imageUrl != null && imageUrl.toString().isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (builder) => ImageViewScreen(
                      tag: _accountDetails['name'],
                      title: _accountDetails['name'],
                      imageProvider: NetworkImage(imageUrl),
                    ),
                  ),
                );
              }
            },
            width: 115,
            height: 115,
            radius: 58,
            thumnail_url: _accountDetails['thumbnail_url'],
            imageUrl: _accountDetails['image_url'],
          ),

          const SizedBox(height: 15),

          // ----------------------------------------------------
          // NAME
          // ----------------------------------------------------
          Text(
            '${_accountDetails['name'] ?? ''}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 5),

          // ----------------------------------------------------
          // USERNAME
          // ----------------------------------------------------
          Text(
            '@${_accountDetails['username'] ?? ''}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 12),

          // ----------------------------------------------------
          // PROFILE TYPE
          // ----------------------------------------------------
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: COLOR_PRIMARY.withOpacity(0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_outlined, size: 15, color: COLOR_PRIMARY),
                const SizedBox(width: 5),
                Text(
                  'Problem Solver',
                  style: TextStyle(
                    color: COLOR_PRIMARY,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STATISTICS
  // ============================================================

  Widget _buildStatistics() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              icon: Icons.lightbulb_outline,
              value: formatNumber(
                _accountDetails['proposal_posted_count'] ?? 0,
              ),
              label: 'Proposals',
            ),
          ),

          _buildVerticalDivider(),

          Expanded(
            child: _buildStatItem(
              icon: Icons.help_outline,
              value: formatNumber(_accountDetails['problem_posted_count'] ?? 0),
              label: 'Problems',
            ),
          ),

          _buildVerticalDivider(),

          Expanded(
            child: _buildStatItem(
              icon: Icons.account_tree_outlined,
              value: formatNumber(_accountDetails['job_count'] ?? 0),
              label: 'Jobs',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(icon, size: 23, color: COLOR_PRIMARY),

        const SizedBox(height: 7),

        Text(
          value,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),

        const SizedBox(height: 3),

        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return Container(width: 1, height: 45, color: Colors.grey.shade200);
  }

  // ============================================================
  // ABOUT
  // ============================================================

  Widget _buildAboutSection() {
    final description = (_accountDetails['description'] ?? '')
        .toString()
        .trim();

    return _buildSectionCard(
      title: 'About',
      icon: Icons.person_outline,
      trailing: _isSelfId
          ? IconButton(
              onPressed: () {
                openEditingProfileScreen(_accountDetails);
              },
              icon: Icon(Icons.edit_outlined, size: 19, color: COLOR_PRIMARY),
            )
          : null,
      child: description.isEmpty
          ? Text(
              'No description added yet.',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
            )
          : Text(
              description,
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: Colors.grey.shade800,
              ),
            ),
    );
  }

  // ============================================================
  // SKILLS
  // ============================================================

  Widget _buildSkillsSection() {
    return _buildSectionCard(
      title: 'Skills',
      icon: Icons.auto_awesome_outlined,
      trailing: _isSelfId ? _buildAddButton() : null,
      child: _fetchingSkill
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Row(
                children: [
                  ProgressCircular(color: COLOR_BLACK),
                  const SizedBox(width: 10),
                  Text(
                    'Updating skills...',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            )
          : _skills.isEmpty
          ? _buildEmptyMessage(
              icon: Icons.psychology_outlined,
              message: 'No skills added yet.',
            )
          : Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _skills.map((skill) {
                return _buildSkillChip(skill);
              }).toList(),
            ),
    );
  }

  // ============================================================
  // SKILL CHIP
  // ============================================================

  Widget _buildSkillChip(dynamic skill) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: COLOR_PRIMARY.withOpacity(0.08),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: COLOR_PRIMARY.withOpacity(0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_outline, size: 15, color: COLOR_PRIMARY),

          const SizedBox(width: 6),

          Text(
            '${skill['name']}',
            style: TextStyle(
              color: COLOR_PRIMARY,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),

          if (_isSelfId) ...[
            const SizedBox(width: 5),

            InkWell(
              onTap: () {
                _confirmDeleteSkill(skill);
              },
              child: Icon(Icons.close, size: 15, color: Colors.grey.shade600),
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // ADD SKILL BUTTON
  // ============================================================

  Widget _buildAddButton() {
    return SizedBox(
      height: 34,
      width: 34,
      child: ColoredButton(
        radius: 10,
        onPressed: () {
          addSkillFromMaster(context).then((SkillModal? skill) {
            if (skill != null) {
              addSkillToUser(skill.id);
            }
          });
        },
        child: const Icon(Icons.add, color: COLOR_BASE, size: 18),
      ),
    );
  }

  // ============================================================
  // PROBLEMS
  // ============================================================

  Widget _buildProblemsSection() {
    return _buildSectionCard(
      title: _isSelfId ? 'My Problems (${_posts.length})' : 'Problems (${_posts.length})',
      icon: Icons.help_outline,
      child: _posts.isEmpty
          ? _buildEmptyMessage(
              icon: Icons.inbox_outlined,
              message: _isSelfId
                  ? 'You have not posted any problems yet.'
                  : 'No problems posted yet.',
            )
          : Column(
              children: [
                ..._posts.asMap().entries.map((entry) {
                  final index = entry.key;
                  final post = entry.value;

                  return Column(
                    children: [
                      _buildProblemItem(post),

                      if (index != _posts.length - 1)
                        Divider(height: 20, color: Colors.grey.shade200),
                    ],
                  );
                }),
              ],
            ),
    );
  }

  // ============================================================
  // PROBLEM ITEM
  // ============================================================

  Widget _buildProblemItem(dynamic post) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        openProblemEditing(post['id']);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${post['title'] ?? ''}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    '${post['description'] ?? ''}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 11,
                        color: COLOR_PRIMARY,
                      ),

                      const SizedBox(width: 4),

                      Text(
                        'View problem',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: COLOR_PRIMARY,
                        ),
                      ),
                      addHorizontalSpace(),

                      statusBadge('${post['status_of_problem'] ?? 'Unknown'}')

                      
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SECTION CARD
  // ============================================================

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: COLOR_PRIMARY.withOpacity(0.09),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: COLOR_PRIMARY),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              if (trailing != null) trailing,
            ],
          ),

          const SizedBox(height: 16),

          child,
        ],
      ),
    );
  }

  // ============================================================
  // EMPTY MESSAGE
  // ============================================================

  Widget _buildEmptyMessage({required IconData icon, required String message}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        children: [
          Icon(icon, size: 34, color: Colors.grey.shade400),

          const SizedBox(height: 8),

          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ACCOUNT ACTIONS
  // ============================================================

  Widget _buildAccountActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            'Account',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade600,
            ),
          ),
        ),

        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              logoutUser();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.logout_outlined,
                      color: Colors.red,
                      size: 19,
                    ),
                  ),

                  const SizedBox(width: 12),

                  const Expanded(
                    child: Text(
                      'Logout',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),

                  Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: Colors.grey.shade400,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // NO PROFILE
  // ============================================================

  Widget _buildNoProfile() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: COLOR_PRIMARY.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person_off_outlined,
                size: 48,
                color: COLOR_PRIMARY,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'No Profile',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),

            const SizedBox(height: 8),

            Text(
              'Create a profile to start posting problems '
              'and helping others.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  moveToAccountForm();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: COLOR_PRIMARY,
                  foregroundColor: COLOR_BASE,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: const Text(
                  'Create Profile',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () {
                  moveToLoginPage();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: COLOR_PRIMARY,
                  side: BorderSide(color: COLOR_PRIMARY),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: const Text(
                  'Login',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // CONFIRM DELETE SKILL
  // ============================================================

  void _confirmDeleteSkill(dynamic skill) {
    questionDialog(
      context,
      "Remove Skill?",
      'Remove "${skill['name']}" from your profile?',
      okName: 'Remove',
      icon: Icons.delete,
      accentColor: Colors.redAccent,
      okClicked: () {
        deleteSkill(skill['id']);
      },
    );
  }

  void moveToAccountForm() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (builder) => CreateProfile()),
    );
  }

  Future<void> openEditingProfileScreen(accountDetails) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (builder) => EditProfileScreen(
          onChange: widget.onChanged(accountDetails['image_url']),
          accountDetails: accountDetails,
        ),
      ),
    );

    if (mounted) {
      initAccountDetails();
    }
  }

  void moveToLoginPage() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (builder) => LoginPage()),
    );
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  void logoutUser() async {
    questionDialog(
      context,
      "Logout?",
      "Are you sure to logout!",
      icon: Icons.login,
      accentColor: Colors.red,
      okName: "Logout",
      okClicked: () {
        deleteUser();

        if (!mounted) {
          return;
        }
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (builder) => LoginPage()),
        );
      },
    );
  }

  // ============================================================
  // IMAGE VIEW
  // ============================================================

  void openImageView(provider, post) async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (builder) => ImageViewScreen(
          tag: post['image_url'],
          title: post['title'],
          imageProvider: provider,
        ),
      ),
    );
  }

  // ============================================================
  // PROBLEM
  // ============================================================

  void openProblemEditing(int problem_id) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (builder) => EditProblemScreen(problem_id: problem_id),
      ),
    );
  }

  // ============================================================
  // ADD SKILL
  // ============================================================

  void addSkillToUser(int skill_id) async {
    var body = {"skill_id": skill_id, "user_id": await getUserId()};

    ApiResponse response = await postService(URL_ADD_SKILL_TO_USER, body);

    if (!mounted) {
      return;
    }

    if (response.isSuccess) {
      if (response.body['status'] == 'OK') {
        initSkills();
      } else if (response.body['status'] == 'NOT OK') {
        showAlert(context, response.body['heading'], response.body['message']);
      }
    }
  }

  // ============================================================
  // LOAD SKILLS
  // ============================================================

  void initSkills() async {
    var body = {"user_id": await getUserId()};

    if (mounted) {
      setState(() {
        _fetchingSkill = true;
      });
    }

    ApiResponse response = await postService(URL_GET_SKILL_OF_USER, body);

    if (!mounted) {
      return;
    }

    setState(() {
      _fetchingSkill = false;
    });

    if (response.isSuccess) {
      setState(() {
        _skills = response.body ?? [];
      });
    }
  }

  // ============================================================
  // DELETE SKILL
  // ============================================================

  void deleteSkill(int skill_id) async {
    var body = {"skill_id": skill_id};

    setState(() {
      _fetchingSkill = true;
    });

    ApiResponse response = await postService(URL_DELETE_SKILL_OF_USER, body);

    if (!mounted) {
      return;
    }

    setState(() {
      _fetchingSkill = false;
    });

    if (response.isSuccess) {
      initSkills();
    }
  }
}
