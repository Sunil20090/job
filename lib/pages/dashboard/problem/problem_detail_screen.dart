import 'package:flutter/material.dart';
import 'package:job/constants/url_constant.dart';
import 'package:job/modals/problem_modal.dart';
import 'package:job/pages/dashboard/problem/create_proposal_screen.dart';
import 'package:job/pages/dashboard/problem/proposal_detail_screen.dart';
import 'package:job/utils/api_service.dart';
import 'package:job/utils/common_function.dart';

class ProblemDetailScreen extends StatefulWidget {
  final int problemId;
  final int currentUserId;

  const ProblemDetailScreen({
    super.key,
    required this.problemId,
    required this.currentUserId,
  });

  @override
  State<ProblemDetailScreen> createState() => _ProblemDetailScreenState();
}

class _ProblemDetailScreenState extends State<ProblemDetailScreen> {
  Problem? problem;

  List<Proposal> proposals = [];

  bool isLoading = true;
  bool isLoadingProposals = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await postService(URL_GET_PROBLEM, {
        "id": widget.problemId,
      });

      if (response.isSuccess) {
        final Problem loadedProblem = Problem.fromJson(response.body);

        setState(() {
          problem = loadedProblem;
          isLoading = false;
        });

        await _loadProposals();
      } else {
        setState(() {
          isLoading = false;
          errorMessage = response.body['message'] ?? "Unable to load problem.";
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = "Something went wrong. Please try again.";
      });
    }
  }

  // ------------------------------------------------------------
  // LOAD PROPOSALS
  // ------------------------------------------------------------

  Future<void> _loadProposals() async {
    if (problem == null) {
      return;
    }

    setState(() {
      isLoadingProposals = true;
    });

    try {
      final response = await postService(URL_GET_PROPOSAL_LIST, {
        "problem_id": problem!.id,
      });

      if (response.isSuccess) {
        final List<dynamic> data = response.body is List ? response.body : [];

        setState(() {
          proposals = data.map((item) => Proposal.fromJson(item)).toList();

          isLoadingProposals = false;
        });
      } else {
        setState(() {
          proposals = [];
          isLoadingProposals = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoadingProposals = false;
      });
    }
  }

  // ------------------------------------------------------------
  // REFRESH
  // ------------------------------------------------------------

  Future<void> _refresh() async {
    await _loadData();
  }

  // ------------------------------------------------------------
  // OPEN PROPOSAL
  // ------------------------------------------------------------

  void _openProposal(Proposal proposal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProposalDetailScreen(
          proposalId: proposal.id,
          currentUserId: widget.currentUserId,
          isProblemOwner: problem!.ownerId == widget.currentUserId,
        ),
      ),
    ).then((value) {
      if(value != null){
        _loadProposals();
      }
    });
  }

  // ------------------------------------------------------------
  // CREATE PROPOSAL
  // ------------------------------------------------------------

  void _createProposal() {
    if (problem == null) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateProposalScreen(
          problemId: problem!.id,
          problemTitle: problem!.title,
          problemDescription: problem!.description,
          requiredSkills: problem!.skills,
        ),
      ),
    ).then((_) {
      _loadProposals();
    });
  }

  // ------------------------------------------------------------
  // PROPOSALS BOTTOM SHEET
  // ------------------------------------------------------------

  void _showProposals() {
    if (proposals.isEmpty) {
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),

              // Handle
              Container(
                width: 45,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),

              const SizedBox(height: 18),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        "Proposals",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "${proposals.length}",
                        style: TextStyle(
                          color: Colors.blue.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: proposals.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return _proposalCard(proposals[index], showFull: true);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ------------------------------------------------------------
  // PROPOSAL CARD
  // ------------------------------------------------------------

  Widget _proposalCard(Proposal proposal, {bool showFull = false}) {
    return InkWell(
      onTap: () => _openProposal(proposal),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --------------------------------------------------
            // USER + STATUS
            // --------------------------------------------------
            Row(
              children: [
                buildAvatar(
                  name: "${proposal.proposerName}",
                  radius: 20,
                  imageUrl: proposal.profileImage,
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${proposal.proposerName}",
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        _formatDate(proposal.createdOn),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                _statusChip(proposal.status),
              ],
            ),

            const SizedBox(height: 16),

            // --------------------------------------------------
            // DESCRIPTION
            // --------------------------------------------------
            Text(
              proposal.proposalDescription,
              maxLines: showFull ? null : 3,
              overflow: showFull ? TextOverflow.visible : TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Colors.grey.shade800,
              ),
            ),

            const SizedBox(height: 16),

            // --------------------------------------------------
            // COST + DAYS
            // --------------------------------------------------
            Row(
              children: [
                Expanded(
                  child: _proposalInfo(
                    icon: Icons.currency_rupee,
                    title: "Proposed Cost",
                    value: proposal.proposedCost != null
                        ? "₹${proposal.proposedCost}"
                        : "Not specified",
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _proposalInfo(
                    icon: Icons.schedule,
                    title: "Estimated Time",
                    value: proposal.estimatedDays != null
                        ? "${proposal.estimatedDays} days"
                        : "Not specified",
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  "View proposal",
                  style: TextStyle(
                    color: Colors.blue.shade700,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(width: 4),

                Icon(
                  Icons.arrow_forward_ios,
                  size: 13,
                  color: Colors.blue.shade700,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // PROPOSAL INFO
  // ------------------------------------------------------------

  Widget _proposalInfo({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 19, color: Colors.blue.shade700),

          const SizedBox(width: 8),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),

                const SizedBox(height: 3),

                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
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

  // ------------------------------------------------------------
  // STATUS CHIP
  // ------------------------------------------------------------

  Widget _statusChip(String status) {
  
    Color background;
    Color foreground;

    switch (status.toUpperCase()) {
      case "OPEN":
        background = Colors.green.shade50;
        foreground = Colors.green.shade700;
        break;

      case "IN_PROGRESS":
        background = Colors.orange.shade50;
        foreground = Colors.orange.shade700;
        break;

      case "COMPLETED":
        background = Colors.blue.shade50;
        foreground = Colors.blue.shade700;
        break;

      case "CLOSED":
        background = Colors.grey.shade100;
        foreground = Colors.grey.shade700;
        break;

      case "CANCELLED":
        background = Colors.red.shade50;
        foreground = Colors.red.shade700;
        break;

      case "ACCEPTED":
        background = Colors.green.shade50;
        foreground = Colors.green.shade700;
        break;

      case "REJECTED":
        background = Colors.red.shade50;
        foreground = Colors.red.shade700;
        break;

      default:
        background = Colors.grey.shade100;
        foreground = Colors.grey.shade700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.replaceAll("_", " "),
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // DATE
  // ------------------------------------------------------------

  String _formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/"
        "${date.month.toString().padLeft(2, '0')}/"
        "${date.year}";
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,

        title: const Text(
          "Problem Details",
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 19),
        ),

        actions: [
          IconButton(
            tooltip: "Refresh",
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: _buildBody(),

      bottomNavigationBar: problem == null ? null : _buildBottomAction(),
    );
  }

  // ------------------------------------------------------------
  // BODY
  // ------------------------------------------------------------

  Widget _buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return _buildError();
    }

    if (problem == null) {
      return const Center(child: Text("Problem not found."));
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        children: [
          _buildProblemHeader(),

          const SizedBox(height: 16),

          _buildDescription(),

          const SizedBox(height: 16),

          _buildSkills(),

          const SizedBox(height: 16),

          _buildProposalSection(),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // PROBLEM HEADER
  // ------------------------------------------------------------

  Widget _buildProblemHeader() {
    final bool isOwner = problem!.ownerId == widget.currentUserId;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ----------------------------------------------------
          // OWNER
          // ----------------------------------------------------
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, color: Colors.blue, size: 25),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      problem!.ownerName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      _formatDate(problem!.createdOn),
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              _statusChip(problem!.status),
            ],
          ),

          const SizedBox(height: 18),

          // ----------------------------------------------------
          // OWNER FLAG
          // ----------------------------------------------------
          if (isOwner)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.indigo.shade50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.person, size: 15, color: Colors.indigo.shade700),

                  const SizedBox(width: 5),

                  Text(
                    "Your Problem",
                    style: TextStyle(
                      color: Colors.indigo.shade700,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

          if (isOwner) const SizedBox(height: 12),

          // ----------------------------------------------------
          // TITLE
          // ----------------------------------------------------
          Text(
            problem!.title,
            style: const TextStyle(
              fontSize: 23,
              height: 1.25,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 16),

          // ----------------------------------------------------
          // STATISTICS
          // ----------------------------------------------------
          Row(
            children: [
              _statItem(
                icon: Icons.people_outline,
                value: "${proposals.length}",
                label: "Proposals",
              ),

              const SizedBox(width: 20),

              _statItem(
                icon: Icons.psychology_outlined,
                value: "${problem!.skills.length}",
                label: "Skills",
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // STAT ITEM
  // ------------------------------------------------------------

  Widget _statItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Row(
      children: [
        Icon(icon, size: 19, color: Colors.blue.shade700),

        const SizedBox(width: 7),

        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),

        const SizedBox(width: 4),

        Text(
          label,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // DESCRIPTION
  // ------------------------------------------------------------

  Widget _buildDescription() {
    return _sectionCard(
      title: "Problem Description",
      icon: Icons.description_outlined,
      child: Text(
        problem!.description,
        style: TextStyle(
          fontSize: 14,
          height: 1.6,
          color: Colors.grey.shade800,
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // SKILLS
  // ------------------------------------------------------------

  Widget _buildSkills() {
    return _sectionCard(
      title: "Required Skills",
      icon: Icons.auto_awesome_outlined,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: problem!.skills.map((skill) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              skill,
              style: TextStyle(
                color: Colors.blue.shade800,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ------------------------------------------------------------
  // PROPOSALS SECTION
  // ------------------------------------------------------------

  Widget _buildProposalSection() {
    final bool isOwner = problem!.ownerId == widget.currentUserId;

    return _sectionCard(
      title: isOwner ? "Received Proposals" : "Proposals",
      icon: Icons.handshake_outlined,
      child: Column(
        children: [
          if (isLoadingProposals)
            const Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            )
          else if (proposals.isEmpty)
            _buildEmptyProposals()
          else
            Column(
              children: [
                ...proposals
                    .take(3)
                    .map(
                      (proposal) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _proposalCard(proposal),
                      ),
                    ),

                if (proposals.length > 3)
                  TextButton(
                    onPressed: isOwner ? _showProposals : null,
                    child: Text("View all ${proposals.length} proposals"),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // EMPTY PROPOSALS
  // ------------------------------------------------------------

  Widget _buildEmptyProposals() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 15),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: 42, color: Colors.grey.shade400),

          const SizedBox(height: 10),

          Text(
            "No proposals yet",
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade700,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            "Be the first person to propose a solution.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // SECTION CARD
  // ------------------------------------------------------------

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 21, color: Colors.blue.shade700),

              const SizedBox(width: 8),

              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          child,
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // BOTTOM ACTION
  // ------------------------------------------------------------

  Widget _buildBottomAction() {
    final bool isOwner = problem!.ownerId == widget.currentUserId;

    final bool isOpen = problem!.status.toUpperCase() == "OPEN";

    final bool isAlreadySubmitted = proposals
        .where((el) => el.userId == widget.currentUserId)
        .toList()
        .isNotEmpty;
    // ----------------------------------------------------------
    // OWNER
    // ----------------------------------------------------------

    if (isOwner) {
      return SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: proposals.isEmpty ? null : _showProposals,
              icon: const Icon(Icons.people_outline),
              label: Text(
                proposals.isEmpty
                    ? "No Proposals"
                    : "Review ${proposals.length} Proposals",
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade300,
                disabledForegroundColor: Colors.grey.shade600,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ),
      );
    }

    // ----------------------------------------------------------
    // NON OWNER
    // ----------------------------------------------------------

    if (!isOpen || isAlreadySubmitted) {
      return const SizedBox.shrink();
    }

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SizedBox(
          height: 52,
          child: ElevatedButton.icon(
            onPressed: _createProposal,
            icon: const Icon(Icons.add_comment_outlined),
            label: const Text("Submit Proposal"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // ERROR
  // ------------------------------------------------------------

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 60,
              color: Colors.grey.shade400,
            ),

            const SizedBox(height: 15),

            Text(
              errorMessage ?? "Unable to load problem.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 15),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              label: const Text("Try Again"),
            ),
          ],
        ),
      ),
    );
  }
}
