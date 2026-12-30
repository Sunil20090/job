class Problem {
  final int id;
  final String title;
  final String description;
  final DateTime createdOn;
  final int ownerId;
  final String ownerName;
  final String? ownerProfileImage;
  final List<String> skills;
  final String status;
  final int proposalCount;

  Problem({
    required this.id,
    required this.title,
    required this.description,
    required this.createdOn,
    required this.ownerId,
    required this.ownerName,
    this.ownerProfileImage,
    required this.skills,
    required this.status,
    required this.proposalCount,
  });

  factory Problem.fromJson(Map<String, dynamic> json) {
    return Problem(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      createdOn: DateTime.parse(json['created_on']),
      ownerId: json['owner_id'] ?? 0,
      ownerName: json['owner_name'] ?? '',
      ownerProfileImage: json['owner_profile_image'],
      skills: List<String>.from(json['skills'] ?? []),
      status: json['status'] ?? 'OPEN',
      proposalCount: json['proposal_count'] ?? 0,
    );
  }
}

class Proposal {
  final int id;
  final int problemId;
  final int userId;
  final String username;
  final String? profileImage;
  final String? userBio;
  final String proposerName;
  final String proposalDescription;
  final DateTime createdOn;
  final String status;
  final double? proposedCost;
  final int? estimatedDays;

  Proposal({
    required this.id,
    required this.problemId,
    required this.userId,
    required this.username,
    required this.proposerName,
    this.profileImage,
    this.userBio,
    required this.proposalDescription,
    required this.createdOn,
    required this.status,
    this.proposedCost,
    this.estimatedDays,
  });

  factory Proposal.fromJson(Map<String, dynamic> json) {
    return Proposal(
      id: json['id'],
      problemId: json['problem_id'],
      userId: json['user_id'],
      username: json['username'] ?? '',
      profileImage: json['profile_image'],
      proposerName: json['proposer_name'] ?? '-',
      userBio: json['user_bio'],
      proposalDescription: json['proposal_description'] ?? '',
      createdOn: DateTime.parse(json['created_on']),
      status: json['status'] ?? 'PENDING',
      proposedCost: json['proposed_cost'] != null
          ? double.tryParse(json['proposed_cost'].toString())
          : null,
      estimatedDays: json['estimated_days'] != null
          ? int.tryParse(json['estimated_days'].toString())
          : null,
    );
  }
}
