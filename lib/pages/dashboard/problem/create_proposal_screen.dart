import 'package:flutter/material.dart';
import 'package:job/constants/url_constant.dart';
import 'package:job/user/user_service.dart';
import 'package:job/utils/api_service.dart';
import 'package:job/utils/common_function.dart';

class CreateProposalScreen extends StatefulWidget {
  final int problemId;
  final String problemTitle;
  final String problemDescription;
  final List<String> requiredSkills;

  const CreateProposalScreen({
    super.key,
    required this.problemId,
    required this.problemTitle,
    required this.problemDescription,
    this.requiredSkills = const [],
  });

  @override
  State<CreateProposalScreen> createState() => _CreateProposalScreenState();
}

class _CreateProposalScreenState extends State<CreateProposalScreen> {
  final TextEditingController _proposalController = TextEditingController();

  final TextEditingController _costController = TextEditingController();

  final TextEditingController _daysController = TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _isSubmitting = false;

  @override
  void dispose() {
    _proposalController.dispose();
    _costController.dispose();
    _daysController.dispose();
    super.dispose();
  }

  bool error() {
    if (_proposalController.text.trim().isEmpty) {
      return true;
    }

    if (_proposalController.text.trim().length < 20) {
      return true;
    }

    if (_daysController.text.trim().isEmpty) {
      return true;
    }

    if (_costController.text.trim().isEmpty ) {
      return true;
    }
    return false;
  }

  postProposal() async {
    if (error()) {
      showAlert(
        context,
        'Error!',
        'Complete the form to submit the proposal.',
        isError: true,
      );
      return;
    }

    var userid = await getUserId();

    var body = {
      "problem_id": widget.problemId,
      "user_id": userid,
      "proposal_description": _proposalController.text.trim(),
      "proposed_cost": _costController.text.trim().isEmpty
          ? null
          : double.tryParse(_costController.text.trim()),
      "estimated_days": _daysController.text.trim().isEmpty
          ? null
          : int.tryParse(_daysController.text.trim()),
    };

    setState(() {
      _isSubmitting = true;
    });

    ApiResponse response = await postService(URL_POST_PROPOSAL, body);

    setState(() {
      _isSubmitting = false;
    });

    if (response.isSuccess) {
      if (response.body['status']) {
        Navigator.pop(context, true);
      }else {
        showAlert(context, "Failed!", "${response.body['message']}");
      }
      
      
    } else {
      showAlert(
        context,
        "Error!",
        response.body['message'] ?? 'Unable to submit proposal.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const Text(
          'Submit Proposal',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildProblemCard(),

                      const SizedBox(height: 20),

                      _buildSectionTitle(
                        'Your Proposal',
                        'Explain how you can solve this problem.',
                      ),

                      const SizedBox(height: 10),

                      _buildProposalField(),

                      const SizedBox(height: 20),

                      _buildSectionTitle(
                        'Project Estimate',
                        'These details are optional.',
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(child: _buildCostField()),
                          const SizedBox(width: 12),
                          Expanded(child: _buildDaysField()),
                        ],
                      ),

                      const SizedBox(height: 20),

                      _buildTipsCard(),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),

              _buildBottomButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProblemCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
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
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xFFF77D67).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.lightbulb_outline,
                  color: Color(0xFFF77D67),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Problem',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Text(
            widget.problemTitle,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            widget.problemDescription,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Colors.grey.shade700,
            ),
          ),

          if (widget.requiredSkills.isNotEmpty) ...[
            const SizedBox(height: 16),

            const Text(
              'Required Skills',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 8),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.requiredSkills.map((skill) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F8FB),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Text(
                    skill,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildProposalField() {
    return TextFormField(
      controller: _proposalController,
      minLines: 7,
      maxLines: 12,
      textInputAction: TextInputAction.newline,
      decoration: InputDecoration(
        hintText:
            'Describe your approach, experience, solution, and why you are suitable for this problem...',
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
        filled: true,
        fillColor: Colors.white,
        alignLabelWithHint: true,
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFF77D67), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.red),
        ),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter your proposal';
        }

        if (value.trim().length < 20) {
          return 'Proposal should contain at least 20 characters';
        }

        return null;
      },
    );
  }

  Widget _buildCostField() {
    return TextFormField(
      controller: _costController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: 'Proposed Cost',
        hintText: 'e.g. 25000',
        prefixText: '₹ ',
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return null;
        }

        final cost = double.tryParse(value.trim());

        if (cost == null || cost <= 0) {
          return 'Invalid cost';
        }

        return null;
      },
    );
  }

  Widget _buildDaysField() {
    return TextFormField(
      controller: _daysController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: 'Estimated Days',
        hintText: 'e.g. 15',
        suffixText: 'days',
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return null;
        }

        final days = int.tryParse(value.trim());

        if (days == null || days <= 0) {
          return 'Invalid days';
        }

        return null;
      },
    );
  }

  Widget _buildTipsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF77D67).withOpacity(0.2)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tips_and_updates_outlined, color: Color(0xFFF77D67)),
              SizedBox(width: 8),
              Text(
                'Tips for a good proposal',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            '• Explain how you will solve the problem\n'
            '• Mention relevant experience or skills\n'
            '• Provide a realistic timeline\n'
            '• Clearly mention what you will deliver',
            style: TextStyle(fontSize: 13, height: 1.6, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: _isSubmitting ? null : postProposal,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF77D67),
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFFF77D67).withOpacity(0.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 0,
          ),
          child: _isSubmitting
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.send_outlined),
                    SizedBox(width: 8),
                    Text(
                      'Submit Proposal',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
