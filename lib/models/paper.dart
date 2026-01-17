import 'enums.dart';

class Paper {
  final String id;
  final String title;
  final String subject;
  final UniversityLevel level;
  final String year;
  final String uploaderId;
  final String uploaderName;
  final ContentType contentType;
  String status;
  final String fileType;
  final DateTime uploadDate;
  final String? description;
  final List<String> tags;
  final int downloadCount;
  String? rejectionReason;
  final String? targetUserEmail;
  final String? content;

  Paper({
    required this.id,
    required this.title,
    required this.subject,
    required this.level,
    required this.year,
    required this.uploaderId,
    required this.uploaderName,
    required this.contentType,
    required this.status,
    required this.fileType,
    required this.uploadDate,
    this.description,
    this.tags = const [],
    this.downloadCount = 0,
    this.rejectionReason,
    this.targetUserEmail,
    this.content,
  });

  String get levelString {
    switch (level) {
      case UniversityLevel.level1:
        return 'Level 1';
      case UniversityLevel.level2:
        return 'Level 2';
      case UniversityLevel.level3:
        return 'Level 3';
      case UniversityLevel.level4:
        return 'Level 4';
    }
  }

  String get contentTypeString {
    switch (contentType) {
      case ContentType.pastPaper:
        return 'Past Paper';
      case ContentType.notes:
        return 'Study Notes';
      case ContentType.answerSheet:
        return 'Answer Sheet';
      case ContentType.quiz:
        return 'Quiz';
    }
  }

  Paper copyWith({
    String? id,
    String? title,
    String? subject,
    UniversityLevel? level,
    String? year,
    String? uploaderId,
    String? uploaderName,
    ContentType? contentType,
    String? status,
    String? fileType,
    DateTime? uploadDate,
    String? description,
    List<String>? tags,
    int? downloadCount,
    String? rejectionReason,
    String? targetUserEmail,
    String? content,
  }) {
    return Paper(
      id: id ?? this.id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      level: level ?? this.level,
      year: year ?? this.year,
      uploaderId: uploaderId ?? this.uploaderId,
      uploaderName: uploaderName ?? this.uploaderName,
      contentType: contentType ?? this.contentType,
      status: status ?? this.status,
      fileType: fileType ?? this.fileType,
      uploadDate: uploadDate ?? this.uploadDate,
      description: description ?? this.description,
      tags: tags ?? this.tags,
      downloadCount: downloadCount ?? this.downloadCount,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      targetUserEmail: targetUserEmail ?? this.targetUserEmail,
      content: content ?? this.content,
    );
  }

  factory Paper.fromJson(Map<String, dynamic> json) {
    // Handle null uploadDate - use current date as fallback
    DateTime uploadDate;
    if (json['uploadDate'] == null) {
      uploadDate = DateTime.now();
    } else {
      try {
        uploadDate = DateTime.parse(json['uploadDate'].toString());
      } catch (e) {
        uploadDate = DateTime.now(); // Fallback if parsing fails
      }
    }
    
    return Paper(
      id: json['id'].toString(),
      title: json['title'].toString(),
      subject: json['subject'].toString(),
      level: UniversityLevel.values.firstWhere(
        (e) => e.toString().split('.').last == 'level${json['level']}',
        orElse: () => UniversityLevel.level1,
      ),
      year: json['year'].toString(),
      uploaderId: json['uploaderId'].toString(),
      uploaderName: json['uploaderName'].toString(),
      contentType: ContentType.values.firstWhere(
        (e) => e.toString().split('.').last == json['contentType'].toString(),
        orElse: () => ContentType.notes,
      ),
      status: json['status'].toString(),
      fileType: json['fileType'].toString(),
      uploadDate: uploadDate,
      description: json['description']?.toString(),
      tags: List<String>.from(json['tags'] ?? []),
      downloadCount: (json['downloadCount'] ?? 0).toInt(),
      rejectionReason: json['rejectionReason']?.toString(),
      targetUserEmail: json['targetUserEmail']?.toString(),
      content: json['content']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subject': subject,
      'level': level.toString().split('.').last.replaceFirst('level', ''),
      'year': year,
      'uploaderId': uploaderId,
      'uploaderName': uploaderName,
      'contentType': contentType.toString().split('.').last,
      'status': status,
      'fileType': fileType,
      'uploadDate': uploadDate.toIso8601String(),
      'description': description,
      'tags': tags,
      'downloadCount': downloadCount,
      'rejectionReason': rejectionReason,
      'targetUserEmail': targetUserEmail,
      'content': content,
    };
  }
}