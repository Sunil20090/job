class JobModel {
  final int id;
  final int problemId;
  final int proposalId;
  final String agreedCost;
  final DateTime? startDate;
  final DateTime? expectedEndDate;
  final DateTime? completedAt;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  JobModel({
    required this.id,
    required this.problemId,
    required this.proposalId,
    required this.agreedCost,
    this.startDate,
    this.expectedEndDate,
    this.completedAt,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      id: json['id'],
      problemId: json['problem_id'],
      proposalId: json['proposal_id'],
      agreedCost: json['agreed_cost']?.toString() ?? '0.00',
      startDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'])
          : null,
      expectedEndDate: json['expected_end_date'] != null
          ? DateTime.parse(json['expected_end_date'])
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'])
          : null,
      status: json['status'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}
