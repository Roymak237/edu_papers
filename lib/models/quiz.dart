import 'dart:convert';

class Quiz {
  final String id;
  final String title;
  final String subject;
  final String level;
  final List<Question> questions;
  final DateTime createdAt;
  final int timeLimit; // in minutes
  final int passingScore; // percentage

  Quiz({
    required this.id,
    required this.title,
    required this.subject,
    required this.level,
    required this.questions,
    required this.createdAt,
    this.timeLimit = 10,
    this.passingScore = 70,
  });

  factory Quiz.fromJson(Map<String, dynamic> json) {
    return Quiz(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: json['title'] ?? '',
      subject: json['subject'] ?? '',
      level: json['level'] ?? '',
      questions: (json['questions'] as List?)
              ?.map((q) => Question.fromJson(q))
              .toList() ??
          [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      timeLimit: json['timeLimit'] ?? 10,
      passingScore: json['passingScore'] ?? 70,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subject': subject,
      'level': level,
      'questions': questions.map((q) => q.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'timeLimit': timeLimit,
      'passingScore': passingScore,
    };
  }

  int get totalQuestions => questions.length;
  int get maxScore => questions.length;
}

class Question {
  final String id;
  final String questionText;
  final List<String> options;
  final int correctAnswerIndex;
  final String explanation;
  final String difficulty; // easy, medium, hard

  Question({
    required this.id,
    required this.questionText,
    required this.options,
    required this.correctAnswerIndex,
    this.explanation = '',
    this.difficulty = 'medium',
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      questionText: json['questionText'] ?? '',
      options: List<String>.from(json['options'] ?? []),
      correctAnswerIndex: json['correctAnswerIndex'] ?? 0,
      explanation: json['explanation'] ?? '',
      difficulty: json['difficulty'] ?? 'medium',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'questionText': questionText,
      'options': options,
      'correctAnswerIndex': correctAnswerIndex,
      'explanation': explanation,
      'difficulty': difficulty,
    };
  }
}

class QuizResult {
  final String id;
  final String quizId;
  final String studentId;
  final int score;
  final int totalQuestions;
  final List<int> selectedAnswers;
  final DateTime completedAt;
  final bool passed;
  final int timeTaken; // in seconds

  QuizResult({
    required this.id,
    required this.quizId,
    required this.studentId,
    required this.score,
    required this.totalQuestions,
    required this.selectedAnswers,
    required this.completedAt,
    required this.passed,
    required this.timeTaken,
  });

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      quizId: json['quizId'] ?? '',
      studentId: json['studentId'] ?? '',
      score: json['score'] ?? 0,
      totalQuestions: json['totalQuestions'] ?? 0,
      selectedAnswers: List<int>.from(json['selectedAnswers'] ?? []),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : DateTime.now(),
      passed: json['passed'] ?? false,
      timeTaken: json['timeTaken'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quizId': quizId,
      'studentId': studentId,
      'score': score,
      'totalQuestions': totalQuestions,
      'selectedAnswers': selectedAnswers,
      'completedAt': completedAt.toIso8601String(),
      'passed': passed,
      'timeTaken': timeTaken,
    };
  }

  double get percentage => totalQuestions > 0 ? (score / totalQuestions) * 100 : 0;
}
