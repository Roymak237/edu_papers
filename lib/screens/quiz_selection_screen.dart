// quiz_selection_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/quiz.dart';
import '../app_state.dart';
import '../colors.dart';
import '../services/quiz_service_new.dart' as quiz_service;
import 'quiz_screen.dart';

class QuizSelectionScreen extends StatefulWidget {
  const QuizSelectionScreen({super.key});

  @override
  State<QuizSelectionScreen> createState() => _QuizSelectionScreenState();
}

class _QuizSelectionScreenState extends State<QuizSelectionScreen> {
  final quiz_service.QuizService _quizService = quiz_service.QuizService();
  bool _isLoading = false;
  String _selectedSubject = 'Biology';
  String _selectedLevel = 'Level 1';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quizzes'),
        backgroundColor: EduColors.primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildSubjectSelector(),
          _buildLevelSelector(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildQuizList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: quiz_service.QuizService.supportedSubjects.map((subject) {
            final isSelected = _selectedSubject == subject;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(subject),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _selectedSubject = subject;
                  });
                },
                selectedColor: EduColors.primaryBlue.withOpacity(0.2),
                checkmarkColor: EduColors.primaryBlue,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildLevelSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: ['Level 1', 'Level 2', 'Level 3', 'Level 4'].map((level) {
          final isSelected = _selectedLevel == level;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(level),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _selectedLevel = level;
                  });
                },
                selectedColor: EduColors.primaryBlue.withOpacity(0.2),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildQuizList() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.quiz, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'Select a subject and level to generate a quiz',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _isLoading ? null : _generateQuiz,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Start Quiz'),
            style: ElevatedButton.styleFrom(
              backgroundColor: EduColors.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generateQuiz() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final quiz = await _quizService.generateQuiz(
        subject: _selectedSubject,
        level: _selectedLevel,
        questionCount: 12,
      );

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => QuizScreen(
              quiz: quiz,
              paperId: 'generated',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate quiz: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

}
