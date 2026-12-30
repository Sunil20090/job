import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:job/constants/theme_constant.dart';
import 'package:job/constants/url_constant.dart';
import 'package:job/pages/dashboard/my_jobs/job_details_screen.dart';
import 'package:job/user/user_service.dart';
import 'package:job/utils/api_service.dart';
import 'package:job/utils/project_wise/helper_functions.dart';

class MyJobs extends StatefulWidget {
  const MyJobs({super.key});

  @override
  State<MyJobs> createState() => _MyJobsState();
}

class _MyJobsState extends State<MyJobs> {
  bool _loading = false;
  String? _errorMessage;

  List<Map<String, dynamic>> _jobs = [];
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    getTaskList();
  }

  Future<void> getTaskList() async {
    if (!mounted) return;

    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final body = {'user_id': await getUserId()};
      final ApiResponse response = await postService(
        URL_GET_ASSIGNED_JOBS,
        body,
      );

      if (!mounted) return;

      if (response.isSuccess) {
        // Update this property if your ApiResponse uses
        // a different name for its response body.
        final dynamic result = response.body;

        List<dynamic> items = [];

        if (result is List) {
          items = result;
        } else if (result is Map) {
          final dynamic nested =
              result['data'] ?? result['jobs'] ?? result['results'];

          if (nested is List) {
            items = nested;
          } else if (nested is Map && nested['jobs'] is List) {
            items = nested['jobs'] as List;
          }
        }

        setState(() {
          _jobs = items
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList();
          _loading = false;
        });
      } else {
        setState(() {
          _loading = false;
          _errorMessage = 'Unable to load your jobs.';
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _errorMessage = 'Something went wrong. Please try again.';
      });

      debugPrint('getTaskList error: $e');
    }
  }

  bool _isCompleted(Map<String, dynamic> job) =>
      '${job['status']}'.toLowerCase() == 'completed';

  List<Map<String, dynamic>> get _filteredJobs {
    if (_selectedTab == 1) {
      return _jobs.where((job) => !_isCompleted(job)).toList();
    }

    if (_selectedTab == 2) {
      return _jobs.where(_isCompleted).toList();
    }

    return _jobs;
  }

  int get _inProgressCount => _jobs.where((job) => !_isCompleted(job)).length;

  int get _completedCount => _jobs.where(_isCompleted).length;

  String _formatDate(dynamic value) {
    if (value == null || value.toString().isEmpty) return '—';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return '—';

    return DateFormat('dd MMM yyyy').format(date);
  }

  String _formatDateTime(dynamic value) {
    if (value == null || value.toString().isEmpty) return '—';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return '—';

    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThemeColor.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        titleSpacing: 20,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Jobs',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w600,
                color: ThemeColor.textColor,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Track your work and progress',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.normal,
                color: ThemeColor.secondaryText,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loading ? null : getTaskList,
            icon: const Icon(
              Icons.refresh_rounded,
              color: ThemeColor.textColor,
            ),
          ),
          const SizedBox(width: 8),
        ],
        toolbarHeight: 85,
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildTabs(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildTabs() {
    final tabs = [
      'All (${_jobs.length})',
      'In Progress ($_inProgressCount)',
      'Completed ($_completedCount)',
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 15),
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F3F7),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: List.generate(tabs.length, (index) {
            final selected = _selectedTab == index;

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() => _selectedTab = index);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? ThemeColor.primaryBlue
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Text(
                        tabs[index],
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? Colors.white
                              : const Color(0xFF657186),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: ThemeColor.primaryBlue),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 55,
                color: ThemeColor.secondaryText,
              ),
              const SizedBox(height: 12),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: getTaskList,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_filteredJobs.isEmpty) {
      return RefreshIndicator(
        onRefresh: getTaskList,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 150),
            Icon(
              Icons.work_outline_rounded,
              size: 60,
              color: ThemeColor.secondaryText,
            ),
            SizedBox(height: 12),
            Center(
              child: Text(
                'No jobs found',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: ThemeColor.textColor,
                ),
              ),
            ),
            SizedBox(height: 6),
            Center(
              child: Text(
                'Your assigned jobs will appear here.',
                style: TextStyle(color: ThemeColor.secondaryText),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: getTaskList,
      color: ThemeColor.primaryBlue,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
        itemCount: _filteredJobs.length,
        itemBuilder: (context, index) {
          return _buildJobCard(_filteredJobs[index]);
        },
      ),
    );
  }

  openDetailScreen(Map<String, dynamic> job) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            JobDetailsScreen(job: job, isClient: job['isClient'] != 0),
      ),
    );
  }

  Widget _buildJobCard(Map<String, dynamic> job) {
    final completed = _isCompleted(job);

    return InkWell(
      onTap: () {
        openDetailScreen(job);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFECEFF4)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.035),
              blurRadius: 9,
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
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF3FF),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.work_outline_rounded,
                    color: ThemeColor.primaryBlue,
                    size: 27,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    job['title'] ?? '',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: ThemeColor.textColor,
                    ),
                  ),
                ),
                statusBadge('${job['status'] ?? 'Unknown'}'),
              ],
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: _infoItem(
                    Icons.currency_rupee_rounded,
                    'Agreed Cost',
                    '₹ ${job['agreed_cost'] ?? '0.00'}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _infoItem(
                    Icons.calendar_today_outlined,
                    'Start Date',
                    _formatDate(job['start_date']),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            _infoItem(
              Icons.event_available_outlined,
              'Expected End Date',
              _formatDate(job['expected_end_date']),
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: _infoItem(
                    Icons.access_time_rounded,
                    'Created On',
                    _formatDateTime(job['created_at']),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _infoItem(
                    Icons.sync_rounded,
                    'Last Updated',
                    _formatDateTime(job['updated_at']),
                  ),
                ),
              ],
            ),

            if (completed && job['completed_at'] != null) ...[
              const SizedBox(height: 24),
              _infoItem(
                Icons.check_circle_outline,
                'Completed On',
                _formatDateTime(job['completed_at']),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoItem(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: const Color(0xFF78869B)),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: ThemeColor.secondaryText,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: ThemeColor.textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
