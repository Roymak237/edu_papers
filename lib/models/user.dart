import 'package:flutter/material.dart';
import 'enums.dart';

class User {
  final String id;
  final String username;
  final String email;
  final bool isAdmin;
  final int experiencePoints; // XP instead of points
  final DateTime joinDate;
  final List<Badge> badges;
  final List<Achievement> achievements;
  final int streakDays;
  final DateTime? lastActivityDate;
  final String? profilePictureUrl;
  final Set<String> downloadedPapers; // Track which papers user has downloaded

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.isAdmin,
    this.experiencePoints = 0,
    required this.joinDate,
    this.badges = const [],
    this.achievements = const [],
    this.streakDays = 0,
    this.lastActivityDate,
    this.profilePictureUrl,
    this.downloadedPapers = const {},
  });

  User copyWith({
    String? id,
    String? username,
    String? email,
    bool? isAdmin,
    int? experiencePoints,
    DateTime? joinDate,
    List<Badge>? badges,
    List<Achievement>? achievements,
    int? streakDays,
    DateTime? lastActivityDate,
    String? profilePictureUrl,
    Set<String>? downloadedPapers,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      isAdmin: isAdmin ?? this.isAdmin,
      experiencePoints: experiencePoints ?? this.experiencePoints,
      joinDate: joinDate ?? this.joinDate,
      badges: badges ?? this.badges,
      achievements: achievements ?? this.achievements,
      streakDays: streakDays ?? this.streakDays,
      lastActivityDate: lastActivityDate ?? this.lastActivityDate,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      downloadedPapers: downloadedPapers ?? this.downloadedPapers,
    );
  }

  UserLevel get currentLevel => UserLevel.getLevelForXP(experiencePoints);
  int get xpToNextLevel => currentLevel.maxXP - experiencePoints;
  double get xpProgress => currentLevel.maxXP > 0
      ? (experiencePoints - currentLevel.minXP) / (currentLevel.maxXP - currentLevel.minXP)
      : 0.0;

  // Backward compatibility getters
  int get contributionPoints => experiencePoints;
  int get pointsToNextLevel => xpToNextLevel;

  factory User.fromJson(Map<String, dynamic> json) {
    // Handle null joinDate - use current date as fallback
    DateTime joinDate;
    if (json['joinDate'] == null) {
      joinDate = DateTime.now();
    } else {
      try {
        joinDate = DateTime.parse(json['joinDate'].toString());
      } catch (e) {
        joinDate = DateTime.now(); // Fallback if parsing fails
      }
    }
    
    return User(
      id: json['id'].toString(), // Ensure string type
      username: json['username'].toString(),
      email: json['email'].toString(),
      isAdmin: json['isAdmin'] is bool ? json['isAdmin'] : (json['isAdmin'] == 1 || json['isAdmin'] == '1' || json['isAdmin'] == true),
      experiencePoints: (json['experiencePoints'] ?? json['contributionPoints'] ?? 0).toInt(), // Ensure int type
      joinDate: joinDate,
      badges: [], // Will be populated separately if needed
      achievements: [], // Will be populated separately if needed
      streakDays: (json['streakDays'] ?? 0).toInt(), // Ensure int type
      lastActivityDate: json['lastActivityDate'] != null ? DateTime.parse(json['lastActivityDate'].toString()) : null,
      profilePictureUrl: json['profilePictureUrl']?.toString(),
      downloadedPapers: (json['downloadedPapers'] as List<dynamic>?)?.map((e) => e.toString()).toSet() ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'isAdmin': isAdmin,
      'experiencePoints': experiencePoints,
      'joinDate': joinDate.toIso8601String(),
      'badges': badges.map((b) => {
        'id': b.id,
        'name': b.name,
        'description': b.description,
        'type': b.type.toString().split('.').last,
        'iconName': b.iconName,
        'pointsValue': b.pointsValue,
        'earnedDate': b.earnedDate?.toIso8601String(),
      }).toList(),
      'achievements': achievements.map((a) => {
        'id': a.id,
        'title': a.title,
        'description': a.description,
        'targetValue': a.targetValue,
        'currentValue': a.currentValue,
        'badgeType': a.badgeType.toString().split('.').last,
        'isCompleted': a.isCompleted,
      }).toList(),
      'streakDays': streakDays,
      'lastActivityDate': lastActivityDate?.toIso8601String(),
      'profilePictureUrl': profilePictureUrl,
      'downloadedPapers': downloadedPapers.toList(),
    };
  }
}

class Badge {
  final String id;
  final String name;
  final String description;
  final BadgeType type;
  final String iconName;
  final int pointsValue;
  final DateTime? earnedDate;

  Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.iconName,
    required this.pointsValue,
    this.earnedDate,
  });

  bool get isEarned => earnedDate != null;

  Badge copyWith({
    String? id,
    String? name,
    String? description,
    BadgeType? type,
    String? iconName,
    int? pointsValue,
    DateTime? earnedDate,
  }) {
    return Badge(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      iconName: iconName ?? this.iconName,
      pointsValue: pointsValue ?? this.pointsValue,
      earnedDate: earnedDate ?? this.earnedDate,
    );
  }
}

class Achievement {
  final String id;
  final String title;
  final String description;
  final int targetValue;
  final int currentValue;
  final BadgeType badgeType;
  final bool isCompleted;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.targetValue,
    required this.currentValue,
    required this.badgeType,
    required this.isCompleted,
  });

  double get progress => currentValue / targetValue;

  Achievement copyWith({
    String? id,
    String? title,
    String? description,
    int? targetValue,
    int? currentValue,
    BadgeType? badgeType,
    bool? isCompleted,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      targetValue: targetValue ?? this.targetValue,
      currentValue: currentValue ?? this.currentValue,
      badgeType: badgeType ?? this.badgeType,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class UserLevel {
  final int level;
  final int minXP;
  final int maxXP;
  final String title;
  final String description;
  final String emoji;
  final Color color;

  UserLevel({
    required this.level,
    required this.minXP,
    required this.maxXP,
    required this.title,
    required this.description,
    required this.emoji,
    required this.color,
  });

  // Backward compatibility getter
  int get maxPoints => maxXP;

  static UserLevel getLevelForXP(int xp) {
    if (xp < 100) {
      return UserLevel(
        level: 1,
        minXP: 0,
        maxXP: 99,
        title: 'Rookie',
        description: 'Just getting started',
        emoji: '🌱',
        color: const Color(0xFF4CAF50), // Green
      );
    }
    if (xp < 250) {
      return UserLevel(
        level: 2,
        minXP: 100,
        maxXP: 249,
        title: 'Learner',
        description: 'Making your first contributions',
        emoji: '📚',
        color: const Color(0xFF2196F3), // Blue
      );
    }
    if (xp < 500) {
      return UserLevel(
        level: 3,
        minXP: 250,
        maxXP: 499,
        title: 'Contributor',
        description: 'Regularly contributing to the community',
        emoji: '🎯',
        color: const Color(0xFF9C27B0), // Purple
      );
    }
    if (xp < 1000) {
      return UserLevel(
        level: 4,
        minXP: 500,
        maxXP: 999,
        title: 'Expert',
        description: 'Sharing valuable knowledge',
        emoji: '⭐',
        color: const Color(0xFFFF9800), // Orange
      );
    }
    if (xp < 2000) {
      return UserLevel(
        level: 5,
        minXP: 1000,
        maxXP: 1999,
        title: 'Master',
        description: 'Community leader and mentor',
        emoji: '🏆',
        color: const Color(0xFFF44336), // Red
      );
    }
    if (xp < 5000) {
      return UserLevel(
        level: 6,
        minXP: 2000,
        maxXP: 4999,
        title: 'Champion',
        description: 'Elite contributor and inspiration',
        emoji: '👑',
        color: const Color(0xFF673AB7), // Deep Purple
      );
    }
    return UserLevel(
      level: 7,
      minXP: 5000,
      maxXP: 999999,
      title: 'Legend',
      description: 'Ultimate educational champion',
      emoji: '🚀',
      color: const Color(0xFFFFEB3B), // Yellow
    );
  }
}