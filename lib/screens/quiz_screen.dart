import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/quiz.dart';
import '../app_state.dart';
import '../colors.dart';

class QuizScreen extends StatefulWidget {
  final Quiz quiz;
  final String paperId;

  const QuizScreen({
    super.key,
    required this.quiz,
    required this.paperId,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentQuestionIndex = 0;
  List<int?> _selectedAnswers = [];
  bool _isSubmitted = false;
  bool _isLoading = false;
  DateTime? _quizStartTime;
  DateTime? _quizEndTime;

  @override
  void initState() {
    super.initState();
    _selectedAnswers = List.filled(widget.quiz.questions.length, null);
    _quizStartTime = DateTime.now();
  }

  void _selectAnswer(int answerIndex) {
    if (_isSubmitted) return;
    setState(() {
      _selectedAnswers[_currentQuestionIndex] = answerIndex;
    });
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < widget.quiz.questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    }
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
    }
  }

  Future<void> _submitQuiz() async {
    if (_selectedAnswers.contains(null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please answer all questions before submitting.')),
      );
      return;
    }

    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Submit Quiz'),
        content: const Text('Are you sure you want to submit your answers? You cannot change them after submission.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Submit'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _isLoading = true;
      _isSubmitted = true;
      _quizEndTime = DateTime.now();
    });

    int correctAnswers = 0;
    for (int i = 0; i < widget.quiz.questions.length; i++) {
      if (_selectedAnswers[i] == widget.quiz.questions[i].correctAnswerIndex) {
        correctAnswers++;
      }
    }

    final percentage = (correctAnswers / widget.quiz.questions.length) * 100;
    final passed = percentage >= widget.quiz.passingScore;

    final appState = Provider.of<AppState>(context, listen: false);
    // Award 10 XP for each correct answer
    final xpEarned = correctAnswers * 10;
    appState.awardXP(xpEarned);

    // Mark quiz as completed
    appState.markQuizAsCompleted(widget.quiz.id);

    // Unlock the associated paper if this quiz was for a specific paper
    if (widget.paperId != 'generated') {
      appState.unlockPaper(widget.paperId);
    }

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => _buildResultsDialog(
          correctAnswers,
          widget.quiz.questions.length,
          percentage,
          passed,
          xpEarned,
        ),
      );
    }

    setState(() {
      _isLoading = false;
    });
  }

  Widget _buildResultsDialog(
    int correctAnswers,
    int totalQuestions,
    double percentage,
    bool passed,
    int xpEarned,
  ) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            passed ? Icons.celebration : Icons.assessment,
            color: passed ? Colors.green : Colors.orange,
            size: 32,
          ),
          const SizedBox(width: 8),
          Text(
            passed ? 'Congratulations!' : 'Quiz Completed',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              passed
                  ? 'You have successfully completed this quiz!'
                  : 'Keep practicing to improve your score.',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            _buildScoreCard(correctAnswers, totalQuestions, percentage),
            const SizedBox(height: 16),
            Text(
              'XP Earned: +$xpEarned',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: EduColors.primaryBlue,
              ),
            ),
            if (passed) ...[
              const SizedBox(height: 8),
              const Text(
                'You have shown great progress in this subject!',
                style: TextStyle(color: Colors.green),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            Navigator.of(context).pop();
          },
          child: const Text('Back to Course'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            setState(() {
              _currentQuestionIndex = 0;
              _selectedAnswers.fillRange(0, _selectedAnswers.length, null);
              _isSubmitted = false;
              _quizStartTime = DateTime.now();
            });
          },
          child: const Text('Try Again'),
        ),
      ],
    );
  }

  Widget _buildScoreCard(int correctAnswers, int totalQuestions, double percentage) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              '$correctAnswers / $totalQuestions',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${percentage.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 24,
                color: percentage >= 70 ? Colors.green : Colors.orange,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: percentage / 100,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                percentage >= 70 ? Colors.green : Colors.orange,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quiz.title),
        backgroundColor: EduColors.primaryBlue,
        foregroundColor: Colors.white,
        actions: [
          if (!_isSubmitted)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: Text(
                  'Question ${_currentQuestionIndex + 1}/${widget.quiz.questions.length}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: _buildQuestionCard(),
                ),
                _buildNavigationButtons(),
              ],
            ),
    );
  }

  Widget _buildQuestionCard() {
    final question = widget.quiz.questions[_currentQuestionIndex];
    final selectedAnswer = _selectedAnswers[_currentQuestionIndex];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Chip(
                    label: Text(question.difficulty.toUpperCase()),
                    backgroundColor: _getDifficultyColor(question.difficulty),
                  ),
                  const Spacer(),
                  if (_isSubmitted)
                    Icon(
                      selectedAnswer == question.correctAnswerIndex
                          ? Icons.check_circle
                          : Icons.cancel,
                      color: selectedAnswer == question.correctAnswerIndex
                          ? Colors.green
                          : Colors.red,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                question.questionText,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              ...question.options.asMap().entries.map((entry) {
                final index = entry.key;
                final option = entry.value;
                final isSelected = selectedAnswer == index;
                final isCorrect = index == question.correctAnswerIndex;

                Color? backgroundColor;
                Color? textColor;

                if (_isSubmitted) {
                  if (isCorrect) {
                    backgroundColor = Colors.green.shade100;
                    textColor = Colors.green.shade900;
                  } else if (isSelected && !isCorrect) {
                    backgroundColor = Colors.red.shade100;
                    textColor = Colors.red.shade900;
                  }
                } else if (isSelected) {
                  backgroundColor = EduColors.primaryBlue.withOpacity(0.1);
                  textColor = EduColors.primaryBlue;
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => _selectAnswer(index),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: backgroundColor,
                        border: Border.all(
                          color: isSelected
                              ? EduColors.primaryBlue
                              : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: isSelected
                                ? EduColors.primaryBlue
                                : Colors.grey.shade300,
                            child: Text(
                              String.fromCharCode(65 + index),
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              option,
                              style: TextStyle(
                                color: textColor,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          if (_isSubmitted && isCorrect)
                            const Icon(Icons.check, color: Colors.green),
                          if (_isSubmitted && isSelected && !isCorrect)
                            const Icon(Icons.close, color: Colors.red),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
              if (_isSubmitted && question.explanation.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          question.explanation,
                          style: TextStyle(color: Colors.blue.shade900, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          if (_currentQuestionIndex > 0)
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _previousQuestion,
                icon: const Icon(Icons.arrow_back),
                label: const Text('Previous'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade600,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          if (_currentQuestionIndex > 0) const SizedBox(width: 8),
          Expanded(
            child: _currentQuestionIndex < widget.quiz.questions.length - 1
                ? ElevatedButton.icon(
                    onPressed: _nextQuestion,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Next'),
                  )
                : ElevatedButton.icon(
                    onPressed: _isSubmitted ? null : _submitQuiz,
                    icon: const Icon(Icons.check),
                    label: const Text('Submit Quiz'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return Colors.green.shade100;
      case 'medium':
        return Colors.orange.shade100;
      case 'hard':
        return Colors.red.shade100;
      default:
        return Colors.grey.shade100;
    }
  }
}
