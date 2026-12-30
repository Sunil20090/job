import 'package:flutter/material.dart';

class ProblemCard extends StatelessWidget {
  final Map<String, dynamic> problem;

  final Function(int id) onPressed;

  const ProblemCard({
    super.key,
    required this.problem,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final title = problem['title'] ?? 'Untitled Problem';
    final description = problem['description'] ?? '';
    final createdOn = problem['created_on'] ?? '';
    final id = problem['id'];

    return InkWell(
      onTap: () {
        onPressed(problem['id']);
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        elevation: 1,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.shade200),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --------------------------------------------------
              // Header
              // --------------------------------------------------
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.lightbulb_outline_rounded,
                      color: Colors.orange.shade700,
                      size: 27,
                    ),
                  ),

                  const SizedBox(width: 13),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1F2937),
                          ),
                        ),

                        const SizedBox(height: 6),

                        Row(
                          children: [
                            Icon(
                              Icons.public_rounded,
                              size: 14,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Global Community',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              Text(
                description,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.55,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 16),

              Divider(height: 1, color: Colors.grey.shade200),
              // --------------------------------------------------
              // Posted information
              // --------------------------------------------------
              const SizedBox(height: 16),

              Row(
                children: [
                  Icon(
                    Icons.access_time_rounded,
                    size: 15,
                    color: Colors.grey.shade500,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Posted ${_formatDate(createdOn)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),

                  const Spacer(),

                  Icon(
                    Icons.people_outline_rounded,
                    size: 16,
                    color: Colors.grey.shade500,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Proposals: ${problem['proposal_count']}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(String date) {
    try {
      final parsed = DateTime.parse(date);

      return '${parsed.day.toString().padLeft(2, '0')}/'
          '${parsed.month.toString().padLeft(2, '0')}/'
          '${parsed.year}';
    } catch (_) {
      return date;
    }
  }
}
