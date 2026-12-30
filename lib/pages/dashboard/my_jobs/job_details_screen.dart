import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:job/components/progress_circular.dart';
import 'package:job/constants/theme_constant.dart';
import 'package:job/constants/url_constant.dart';
import 'package:job/dialogs_boxes/milestone_dialog.dart';
import 'package:job/pages/dashboard/my_jobs/chat_screen.dart';
import 'package:job/user/user_service.dart';
import 'package:job/utils/api_service.dart';
import 'package:job/utils/common_function.dart';
import 'package:job/utils/project_wise/helper_functions.dart';

class JobDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> job;

  // Set true when opening this screen as a client.
  final bool isClient;

  final Future<void> Function(Map<String, dynamic> milestone)? onAddMilestone;
  final Future<void> Function(String remarks)? onSubmitApproval;
  final Future<void> Function(String remarks)? onAcceptJob;
  final Future<void> Function(String remarks)? onRequestRevision;

  const JobDetailsScreen({
    super.key,
    required this.job,
    this.isClient = false,
    this.onAddMilestone,
    this.onSubmitApproval,
    this.onAcceptJob,
    this.onRequestRevision,
  });

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  static const Color blue = Color(0xFF1976D2);
  static const Color background = Color(0xFFF5F6F8);
  static const Color textColor = Color(0xFF202B3C);
  static const Color secondary = Color(0xFF858B95);
  static const Color green = Color(0xFF218747);

  List? milestones;

  String approvalStatus = 'Not Submitted';
  String? clientFeedback;
  bool submitting = false;
  bool isMilestoneLoading = false;

  @override
  void initState() {
    super.initState();

    initMileStones();

    approvalStatus =
        widget.job['approval_status']?.toString() ?? 'Not Submitted';

    clientFeedback = widget.job['client_feedback']?.toString();
  }

  initMileStones() async {
    setState(() {
      isMilestoneLoading = true;
    });

    var body = {"job_id": widget.job['id']};

    ApiResponse response = await postService(URL_GET_MILESTONES_OF_JOBS, body);

    setState(() {
      isMilestoneLoading = false;
    });

    if (response.isSuccess) {
      setState(() {
        milestones = response.body;
      });
    }
  }

  String formatDate(dynamic value) {
    if (value == null || value.toString().isEmpty) return 'Not set';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return 'Not set';

    return DateFormat('dd MMM yyyy').format(date);
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> addMilestone() async {
    final obj = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AddMilestoneDialog(),
    );

    if (obj == null) return;

    debugPrint("Milestone: $obj");

    var body = {
      "job_id": widget.job['id'],
      "title": obj['title'],
      "description": obj["description"],
      "due_date": obj['due_date'],
    };

    print("body: $body");

    ApiResponse response = await postService(URL_ADD_MILESTONES_OF_JOBS, body);

    if (response.isSuccess) {}

    initMileStones();
  }

  Future<void> updateMilestoneStatus(Map<String, dynamic> milestone) async {
    if (widget.isClient ||
        approvalStatus == 'Pending Review' ||
        approvalStatus == 'Accepted') {
      return;
    }

    final current = milestone['status']?.toString() ?? 'PENDING';

    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Update Milestone',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              ...['PENDING', 'IN_PROGRESS', 'COMPLETE'].map(
                (status) => ListTile(
                  leading: Icon(
                    status == 'COMPLETE'
                        ? Icons.check_circle_outline
                        : status == 'IN_PROGRESS'
                        ? Icons.timelapse
                        : Icons.radio_button_unchecked,
                    color: status == 'COMPLETE' ? green : blue,
                  ),
                  title: Text(status),
                  trailing: current == status
                      ? const Icon(Icons.check, color: blue)
                      : null,
                  onTap: () => Navigator.pop(context, status),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (selected == null || !mounted) return;

    var body = {"id": milestone['id'], "status_value": selected};

    ApiResponse response = await postService(
      URL_UPDATE_MILESTONES_OF_JOBS,
      body,
    );

    if (response.isSuccess && response.body['status']) {
      setState(() {
        milestone['status'] = selected;
        milestone['date'] = selected == 'COMPLETE'
            ? DateTime.now().toIso8601String()
            : null;

        approvalStatus = 'Not Submitted';
      });
    }
  }

  Future<void> submitForApproval() async {
    final remarks = await _askRemarks(
      title: 'Submit for Approval',
      hint: 'Describe the completed work for the client...',
      confirmText: 'Send for Approval',
    );

    if (remarks == null || !mounted) return;

    setState(() => submitting = true);

    print("remark $remarks");

    try {
      if (widget.onSubmitApproval != null) {
        await widget.onSubmitApproval!(remarks);
      }

      if (!mounted) return;

      setState(() {
        approvalStatus = 'Pending Review';
        widget.job['approval_status'] = approvalStatus;
        widget.job['submission_remarks'] = remarks;
      });

      showMessage('Job submitted for client approval');
    } catch (e) {
      if (mounted) showMessage('Unable to submit for approval');
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  Future<void> acceptJob() async {
    final remarks = await _askRemarks(
      title: 'Accept Completed Work',
      hint: 'Optional acceptance remarks...',
      confirmText: 'Accept Job',
      required: false,
    );

    if (remarks == null || !mounted) return;

    setState(() => submitting = true);

    try {
      if (widget.onAcceptJob != null) {
        await widget.onAcceptJob!(remarks);
      }

      if (!mounted) return;

      setState(() {
        approvalStatus = 'Accepted';
        widget.job['approval_status'] = approvalStatus;
        clientFeedback = remarks.isEmpty ? null : remarks;
      });

      showMessage('Job accepted successfully');
    } catch (e) {
      if (mounted) showMessage('Unable to accept job');
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  Future<void> requestRevision() async {
    final remarks = await _askRemarks(
      title: 'Request Changes',
      hint: 'Explain what needs to be corrected...',
      confirmText: 'Send Feedback',
    );

    if (remarks == null || !mounted) return;

    setState(() => submitting = true);

    try {
      if (widget.onRequestRevision != null) {
        await widget.onRequestRevision!(remarks);
      }

      if (!mounted) return;

      setState(() {
        approvalStatus = 'Changes Requested';
        widget.job['approval_status'] = approvalStatus;
        clientFeedback = remarks;
      });

      showMessage('Revision request sent');
    } catch (e) {
      if (mounted) showMessage('Unable to send feedback');
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  Future<String?> _askRemarks({
    required String title,
    required String hint,
    required String confirmText,
    bool required = true,
  }) async {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _RemarksDialog(
          title: title,
          hint: hint,
          confirmText: confirmText,
          isRequired: required,
          buttonColor: blue,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final title =
        widget.job['title'] ?? widget.job['job_title'] ?? 'Assigned Job';

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Job Details',
          style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
        ),
        iconTheme: const IconThemeData(color: textColor),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildOverview(title.toString()),
            const SizedBox(height: 16),
            _buildMilestones(),
            const SizedBox(height: 16),
            _buildApprovalCard(),
            const SizedBox(height: 16),
            _buildChatButton(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildOverview(String title) {
    final status = widget.job['status']?.toString() ?? 'Work in Progress';

    return _card(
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
                  color: blue,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          statusBadge(status),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _overviewItem(
                  'Agreed Cost',
                  '₹ ${widget.job['agreed_cost'] ?? '0.00'}',
                  Icons.currency_rupee_rounded,
                ),
              ),
              Expanded(
                child: _overviewItem(
                  'Start Date',
                  formatDate(widget.job['start_date']),
                  Icons.calendar_today_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _overviewItem(
            'Expected Completion',
            formatDate(widget.job['expected_end_date']),
            Icons.event_available_outlined,
          ),
        ],
      ),
    );
  }

  Widget _overviewItem(String title, String value, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: secondary),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 12, color: secondary),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMilestones() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Milestones',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
              ),
              if (!widget.isClient &&
                  approvalStatus != 'Pending Review' &&
                  approvalStatus != 'Accepted') ...[
                if (isMilestoneLoading) const ProgressCircular(),
                IconButton(
                  onPressed: addMilestone,
                  tooltip: 'Add milestone',
                  icon: const Icon(
                    Icons.add_circle_rounded,
                    color: blue,
                    size: 29,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          if (milestones == null || milestones!.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No milestones added yet',
                  style: TextStyle(color: secondary),
                ),
              ),
            )
          else
            ...List.generate(milestones == null ? 0 : milestones!.length, (
              index,
            ) {
              final milestone = milestones![index];
              final isLast = index == milestones!.length - 1;

              return _milestoneTile(milestone, isLast);
            }),
        ],
      ),
    );
  }

  Widget _milestoneTile(Map<String, dynamic> milestone, bool isLast) {
    final status = milestone['status']?.toString() ?? 'Pending';

    final completed = status == 'COMPLETE';
    final inProgress = status == 'IN_PROGRESS';

    final color = completed
        ? green
        : inProgress
        ? blue
        : const Color(0xFFB0B7C3);

    return InkWell(
      onTap: () => updateMilestoneStatus(milestone),
      borderRadius: BorderRadius.circular(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Icon(
                  completed
                      ? Icons.check_circle
                      : inProgress
                      ? Icons.timelapse_rounded
                      : Icons.radio_button_unchecked,
                  color: color,
                  size: 23,
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 76,
                    color: const Color(0xFFE1E6EE),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 15),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFD),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEDF0F5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    milestone['title']?.toString() ?? 'Milestone',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  if ((milestone['description'] ?? '')
                      .toString()
                      .isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      milestone['description'].toString(),
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: secondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            color: color,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (completed)
                        Text(
                          formatDate(milestone['date']),
                          style: const TextStyle(
                            fontSize: 10,
                            color: secondary,
                          ),
                        )
                      else if (!widget.isClient &&
                          approvalStatus != 'Pending Review' &&
                          approvalStatus != 'Accepted')
                        const Icon(
                          Icons.edit_outlined,
                          size: 17,
                          color: secondary,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApprovalCard() {
    final pending = approvalStatus == 'Pending Review';
    final accepted = approvalStatus == 'Accepted';
    final changesRequested = approvalStatus == 'Changes Requested';

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Client Approval',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                accepted
                    ? Icons.check_circle
                    : pending
                    ? Icons.hourglass_top_rounded
                    : changesRequested
                    ? Icons.rate_review_outlined
                    : Icons.pending_actions_rounded,
                color: accepted
                    ? green
                    : changesRequested
                    ? Colors.orange
                    : blue,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  approvalStatus,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
          if (clientFeedback != null && clientFeedback!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F7FD),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Client remarks: $clientFeedback',
                style: const TextStyle(
                  fontSize: 13,
                  color: textColor,
                  height: 1.4,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),

          if (!widget.isClient && !pending && !accepted)
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: submitting ? null : submitForApproval,
                icon: const Icon(Icons.send_rounded),
                label: Text(
                  submitting ? 'Please wait...' : 'Send for Approval',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),

          if (widget.isClient && pending) ...[
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: submitting ? null : acceptJob,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Accept Completed Work'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: submitting ? null : requestRevision,
                icon: const Icon(Icons.edit_note_rounded),
                label: const Text('Request Changes'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: blue,
                  side: const BorderSide(color: blue),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),
          ],

          if (accepted)
            const Text(
              'This job has been accepted by the client.',
              style: TextStyle(color: green, fontSize: 13),
            ),
        ],
      ),
    );
  }

  Widget _buildChatButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: () {
          openChatScreen();
        },
        icon: const Icon(Icons.chat_bubble_outline_rounded),
        label: widget.isClient
            ? const Text('Chat with employee')
            : const Text('Chat with client'),
        style: OutlinedButton.styleFrom(
          foregroundColor: blue,
          side: const BorderSide(color: blue),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFECEFF4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  openChatScreen() async {
    var userId = await getUserId();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          chatRoomId: 'job_${widget.job['id']}',
          currentUserId: '$userId',
          currentUserName: widget.isClient
              ? '${widget.job['client_name']}'
              : '${widget.job['proposer_name']}',
          receiverName: widget.isClient
              ? '${widget.job['proposer_name']}'
              : '${widget.job['client_name']}',
        ),
      ),
    );
  }
}

class _RemarksDialog extends StatefulWidget {
  final String title;
  final String hint;
  final String confirmText;
  final bool isRequired;
  final Color buttonColor;

  const _RemarksDialog({
    required this.title,
    required this.hint,
    required this.confirmText,
    required this.isRequired,
    required this.buttonColor,
  });

  @override
  State<_RemarksDialog> createState() => _RemarksDialogState();
}

class _RemarksDialogState extends State<_RemarksDialog> {
  late final TextEditingController _controller;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(_controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          maxLines: 4,
          maxLength: 500,
          decoration: InputDecoration(
            hintText: widget.hint,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            alignLabelWithHint: true,
          ),
          validator: (value) {
            if (widget.isRequired && (value == null || value.trim().isEmpty)) {
              return 'Please enter remarks';
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.buttonColor,
            foregroundColor: Colors.white,
          ),
          onPressed: _submit,
          child: Text(widget.confirmText),
        ),
      ],
    );
  }
}
