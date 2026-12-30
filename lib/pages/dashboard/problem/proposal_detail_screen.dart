import 'package:flutter/material.dart';
import 'package:job/constants/url_constant.dart';
import 'package:job/modals/problem_modal.dart';
import 'package:job/user/user_service.dart';
import 'package:job/utils/api_service.dart';
import 'package:job/utils/common_function.dart';

class ProposalDetailScreen extends StatefulWidget {
  final int proposalId;
  final int currentUserId;
  final bool isProblemOwner;

  const ProposalDetailScreen({
    super.key,
    required this.proposalId,
    required this.currentUserId,
    required this.isProblemOwner,
  });

  @override
  State<ProposalDetailScreen> createState() => _ProposalDetailScreenState();
}

class _ProposalDetailScreenState extends State<ProposalDetailScreen> {
  Proposal? proposal;

  bool isLoading = true;
  bool isAccepting = false;

  @override
  void initState() {
    super.initState();
    _loadProposal();
  }

  Future<void> _loadProposal() async {
    setState(() {
      isLoading = true;
    });

    var body = {"proposal_id": widget.proposalId};

    try {
      final result = await postService(URL_GET_PROPOSAL, body);

      if (!mounted) return;

      setState(() {
        proposal = Proposal.fromJson(result.body);

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      _showMessage('Unable to load proposal', isError: true);
    }
  }

  Future<void> _acceptProposal() async {
    if (proposal == null) return;

    final confirmed = await _showAcceptConfirmation();

    if (confirmed != true) return;

    setState(() {
      isAccepting = true;
    });

    var body = {
      "proposal_id": widget.proposalId,
      "problem_owner_id": await getUserId(),
    };

    ApiResponse response = await postService(URL_ACCEPT_PROPOSAL, body);

    setState(() {
      isAccepting = false;
    });

    if (response.isSuccess) {
      if (response.body['status']) {
        _showMessage('Proposal accepted successfully');
        Navigator.pop(context);
      }
    }
  }

  Future<bool?> _showAcceptConfirmation() {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Accept Proposal?'),
          content: Text(
            'Are you sure you want to accept '
            '${proposal?.username ?? 'this user'}\'s proposal?\n\n'
            'Once accepted, this proposal will be '
            'selected for your problem.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Accept'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text(
          'Proposal',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (proposal == null) {
      return const Center(child: Text('Proposal not found'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildUserCard(),

        const SizedBox(height: 16),

        _buildProposalCard(),

        const SizedBox(height: 16),

        if (proposal!.proposedCost != null || proposal!.estimatedDays != null)
          _buildProjectInfo(),

        if (proposal!.userBio != null && proposal!.userBio!.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildBio(),
        ],

        const SizedBox(height: 25),

        _buildActionSection(),
      ],
    );
  }

  Widget _buildUserCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          buildAvatar(
            imageUrl: proposal!.profileImage,
            name: proposal!.proposerName,
            radius: 38,
          ),

          const SizedBox(height: 12),

          Text(
            proposal!.proposerName,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 5),

          Text(
            'Proposal submitted '
            '${_formatDate(proposal!.createdOn)}',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),

          const SizedBox(height: 12),

          _buildStatusChip(proposal!.status),
        ],
      ),
    );
  }

  Widget _buildProposalCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Proposal',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 14),

          Text(
            proposal!.proposalDescription,
            style: TextStyle(
              fontSize: 15,
              height: 1.55,
              color: Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Proposal Details',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              if (proposal!.proposedCost != null)
                Expanded(
                  child: _detailItem(
                    Icons.currency_rupee,
                    'Proposed Budget',
                    '₹${proposal!.proposedCost!.toStringAsFixed(0)}',
                  ),
                ),

              if (proposal!.estimatedDays != null)
                Expanded(
                  child: _detailItem(
                    Icons.schedule,
                    'Estimated Time',
                    '${proposal!.estimatedDays} days',
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailItem(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: Colors.blue),

        const SizedBox(width: 10),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),

              const SizedBox(height: 4),

              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBio() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'About the User',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          Text(
            proposal!.userBio!,
            style: TextStyle(height: 1.5, color: Colors.grey.shade800),
          ),
        ],
      ),
    );
  }

  Widget _buildActionSection() {
    if (proposal!.status == 'ACCEPTED') {
      return Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),

                SizedBox(width: 10),

                Expanded(
                  child: Text(
                    'This proposal has been accepted.',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () {
                // TODO:
                // Navigate to chat screen
              },
              icon: const Icon(Icons.chat_outlined),
              label: const Text(
                'Open Chat',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      );
    }

    if (proposal!.status == 'REJECTED') {
      return _messageBox(
        'This proposal was not selected.',
        Icons.cancel_outlined,
      );
    }

    if (proposal!.status == 'WITHDRAWN') {
      return _messageBox('This proposal was withdrawn.', Icons.undo);
    }

    // PENDING
    if (widget.isProblemOwner) {
      return SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton.icon(
          onPressed: isAccepting ? null : _acceptProposal,
          icon: isAccepting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check_circle_outline),
          label: Text(
            isAccepting ? 'Accepting...' : 'Accept Proposal',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      );
    }

    return _messageBox(
      'This proposal is currently pending.',
      Icons.hourglass_empty,
    );
  }

  Widget _messageBox(String text, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    String text = status;
    IconData icon = Icons.hourglass_empty;

    if (status.toUpperCase() == 'ACCEPTED') {
      text = 'Accepted';
      icon = Icons.check_circle;
    } else if (status.toUpperCase() == 'REJECTED') {
      text = 'Rejected';
      icon = Icons.cancel;
    } else if (status.toUpperCase() == 'WITHDRAWN') {
      text = 'Withdrawn';
      icon = Icons.undo;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),

          const SizedBox(width: 5),

          Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : null,
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')} '
        '${_month(date.month)} '
        '${date.year}';
  }

  String _month(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return months[month - 1];
  }
}
