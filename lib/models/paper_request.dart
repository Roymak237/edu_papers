class PaperRequest {
  final String id;
  final String studentId;
  final String studentName;
  final String studentEmail;
  final String subject;
  final String level;
  final String year;
  final String description;
  final String status; // 'pending', 'fulfilled', 'rejected'
  final DateTime submittedAt;
  final DateTime? fulfilledAt;

  PaperRequest({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.studentEmail,
    required this.subject,
    required this.level,
    required this.year,
    required this.description,
    this.status = 'pending',
    required this.submittedAt,
    this.fulfilledAt,
  });

  factory PaperRequest.fromJson(Map<String, dynamic> json) {
    return PaperRequest(
      id: json['id'] ?? '',
      studentId: json['studentId'] ?? '',
      studentName: json['studentName'] ?? '',
      studentEmail: json['studentEmail'] ?? '',
      subject: json['subject'] ?? '',
      level: json['level'] ?? '',
      year: json['year'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? 'pending',
      submittedAt: DateTime.parse(json['submittedAt'] ?? DateTime.now().toIso8601String()),
      fulfilledAt: json['fulfilledAt'] != null ? DateTime.parse(json['fulfilledAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'subject': subject,
      'level': level,
      'year': year,
      'description': description,
      'status': status,
      'submittedAt': submittedAt.toIso8601String(),
      'fulfilledAt': fulfilledAt?.toIso8601String(),
    };
  }

  PaperRequest copyWith({
    String? id,
    String? studentId,
    String? studentName,
    String? studentEmail,
    String? subject,
    String? level,
    String? year,
    String? description,
    String? status,
    DateTime? submittedAt,
    DateTime? fulfilledAt,
  }) {
    return PaperRequest(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      studentEmail: studentEmail ?? this.studentEmail,
      subject: subject ?? this.subject,
      level: level ?? this.level,
      year: year ?? this.year,
      description: description ?? this.description,
      status: status ?? this.status,
      submittedAt: submittedAt ?? this.submittedAt,
      fulfilledAt: fulfilledAt ?? this.fulfilledAt,
    );
  }
}
