import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/quiz.dart';

class QuizService {
  static const List<String> supportedSubjects = [
    'Biology',
    'Chemistry',
    'Geography',
    'System Design and Modelling',
    'Software Engineering',
    'Cyber Security',
  ];

  static const List<String> difficultyLevels = ['easy', 'medium', 'hard', 'very_hard'];

  Future<Quiz> generateQuiz({
    required String subject,
    required String level,
    int questionCount = 12,
    String? specificTopic,
  }) async {
    try {
      final questions = await _generateQuestionsWithChainPattern(
        subject: subject,
        level: level,
        questionCount: questionCount,
        specificTopic: specificTopic,
      );

      return Quiz(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: specificTopic != null
            ? '$subject - $specificTopic Quiz'
            : '$subject Quiz',
        subject: subject,
        level: level,
        questions: questions,
        createdAt: DateTime.now(),
        timeLimit: questionCount * 2,
        passingScore: 70,
      );
    } catch (e) {
      throw Exception('Failed to generate quiz: ${e.toString()}');
    }
  }

  String _buildQuizPrompt({
    required String subject,
    required String level,
    required String difficulty,
    required int questionCount,
    String? specificTopic,
  }) {
    final topicContext = specificTopic != null
        ? 'focusing specifically on $specificTopic'
        : 'covering various topics';

    return 'Generate $questionCount $difficulty multiple choice questions for $subject at $level level, $topicContext. Requirements: Questions should be $difficulty difficulty level. Each question must have exactly 4 options. Provide a clear explanation for the correct answer. Format each question as JSON with this structure: {"questionText": "Your question here", "options": ["Option A", "Option B", "Option C", "Option D"], "correctAnswerIndex": 0, "explanation": "Brief explanation", "difficulty": "$difficulty"}. Respond with a valid JSON array of questions.';
  }

  Future<List<Question>> _generateQuestionsWithChainPattern({
    required String subject,
    required String level,
    required int questionCount,
    String? specificTopic,
  }) async {
    final List<Question> allQuestions = [];
    final questionsPerDifficulty = (questionCount / difficultyLevels.length).ceil();

    for (final difficulty in difficultyLevels) {
      final prompt = _buildQuizPrompt(
        subject: subject,
        level: level,
        difficulty: difficulty,
        questionCount: questionsPerDifficulty,
        specificTopic: specificTopic,
      );

      try {
        final questions = await _generateQuestionsFromAI(prompt, difficulty);
        allQuestions.addAll(questions);
      } catch (e) {
        allQuestions.addAll(_getFallbackQuestionsForDifficulty(difficulty));
      }
    }

    if (allQuestions.length > questionCount) {
      return allQuestions.sublist(0, questionCount);
    }

    return allQuestions;
  }

  Future<List<Question>> _generateQuestionsFromAI(String prompt, String difficulty) async {
    const apiKey = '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';
    const apiUrl = 'https://api.openai.com/v1/chat/completions';

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content': 'You are an educational content creator specializing in creating quiz questions. Always respond with valid JSON arrays.'
            },
            {
              'role': 'user',
              'content': prompt
            },
          ],
          'max_tokens': 2000,
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'].trim();
        final List<dynamic> questionsJson = jsonDecode(content);
        return questionsJson.map((q) => Question.fromJson(q)).toList();
      } else {
        throw Exception('AI API request failed');
      }
    } catch (e) {
      return _getFallbackQuestionsForDifficulty(difficulty);
    }
  }

  List<Question> _getFallbackQuestionsForDifficulty(String difficulty) {
    switch (difficulty) {
      case 'easy':
        return [
          Question(
            id: '${difficulty}_1',
            questionText: 'What is primary purpose of studying this subject?',
            options: [
              'To gain knowledge and understanding',
              'To memorize facts',
              'To pass exams only',
              'To please teachers'
            ],
            correctAnswerIndex: 0,
            explanation: 'The primary purpose of studying any subject is to gain knowledge and understanding.',
            difficulty: difficulty,
          ),
          Question(
            id: '${difficulty}_2',
            questionText: 'Which study method is generally most effective?',
            options: [
              'Cramming before exams',
              'Consistent, spaced practice',
              'Reading only once',
              'Copying notes'
            ],
            correctAnswerIndex: 1,
            explanation: 'Consistent, spaced practice helps with long-term retention.',
            difficulty: difficulty,
          ),
          Question(
            id: '${difficulty}_3',
            questionText: 'What is the best way to prepare for assessments?',
            options: [
              'Study the night before',
              'Start early and review regularly',
              'Only read summaries',
              'Ask others for answers'
            ],
            correctAnswerIndex: 1,
            explanation: 'Starting early and reviewing regularly is the most effective preparation method.',
            difficulty: difficulty,
          ),
        ];
      case 'medium':
        return [
          Question(
            id: '${difficulty}_1',
            questionText: 'How should you approach complex topics in this subject?',
            options: [
              'Skip them and focus on easy parts',
              'Break them down into smaller components',
              'Memorize everything without understanding',
              'Only use external resources'
            ],
            correctAnswerIndex: 1,
            explanation: 'Breaking complex topics into smaller components makes them more manageable and easier to understand.',
            difficulty: difficulty,
          ),
          Question(
            id: '${difficulty}_2',
            questionText: 'What is the best approach to problem-solving in this subject?',
            options: [
              'Try random solutions until one works',
              'Follow a systematic approach',
              'Only use memorized solutions',
              'Avoid difficult problems'
            ],
            correctAnswerIndex: 1,
            explanation: 'A systematic approach to problem-solving helps develop understanding and efficiency.',
            difficulty: difficulty,
          ),
          Question(
            id: '${difficulty}_3',
            questionText: 'How can you improve your understanding of concepts?',
            options: [
              'Rely solely on lectures',
              'Practice applying concepts to different scenarios',
              'Memorize definitions',
              'Focus only on past exam questions'
            ],
            correctAnswerIndex: 1,
            explanation: 'Applying concepts to different scenarios deepens understanding and builds problem-solving skills.',
            difficulty: difficulty,
          ),
        ];
      case 'hard':
        return [
          Question(
            id: '${difficulty}_1',
            questionText: 'How should you integrate multiple concepts when solving complex problems?',
            options: [
              'Treat each concept independently',
              'Look for connections and relationships',
              'Focus on only one concept',
              'Use only memorized formulas'
            ],
            correctAnswerIndex: 1,
            explanation: 'Understanding connections between concepts allows for more sophisticated problem-solving approaches.',
            difficulty: difficulty,
          ),
          Question(
            id: '${difficulty}_2',
            questionText: 'What is the best strategy for tackling advanced topics?',
            options: [
              'Skip advanced topics entirely',
              'Build on foundational knowledge systematically',
              'Only memorize advanced formulas',
              'Focus only on practical applications'
            ],
            correctAnswerIndex: 1,
            explanation: 'Building systematically on foundational knowledge provides the best foundation for advanced topics.',
            difficulty: difficulty,
          ),
          Question(
            id: '${difficulty}_3',
            questionText: 'How can you evaluate the validity of different approaches in this subject?',
            options: [
              'Choose the first approach that seems correct',
              'Compare and analyze multiple approaches',
              'Only use the textbook approach',
              'Randomly select an approach'
            ],
            correctAnswerIndex: 1,
            explanation: 'Comparing and analyzing multiple approaches develops critical thinking and understanding.',
            difficulty: difficulty,
          ),
        ];
      case 'very_hard':
        return [
          Question(
            id: '${difficulty}_1',
            questionText: 'How should you approach novel problems that combine multiple advanced concepts?',
            options: [
              'Apply a standard template',
              'Develop a custom approach based on fundamental principles',
              'Avoid such problems',
              'Use only memorized solutions'
            ],
            correctAnswerIndex: 1,
            explanation: 'Developing custom approaches based on fundamental principles is essential for solving novel complex problems.',
            difficulty: difficulty,
          ),
          Question(
            id: '${difficulty}_2',
            questionText: 'What is the most effective way to master advanced problem-solving techniques?',
            options: [
              'Practice only similar problems',
              'Engage with diverse, challenging problems',
              'Focus only on theory',
              'Use only one method for all problems'
            ],
            correctAnswerIndex: 1,
            explanation: 'Engaging with diverse, challenging problems develops flexibility and mastery in problem-solving.',
            difficulty: difficulty,
          ),
          Question(
            id: '${difficulty}_3',
            questionText: 'How should you evaluate and improve your problem-solving strategies?',
            options: [
              'Never change your approach',
              'Reflect on successes and failures, and adapt accordingly',
              'Only use teacher-provided strategies',
              'Avoid reflection on your methods'
            ],
            correctAnswerIndex: 1,
            explanation: 'Reflecting on successes and failures and adapting strategies is crucial for continuous improvement.',
            difficulty: difficulty,
          ),
        ];
      default:
        return [];
    }
  }

  Future<Quiz> generateQuizFromPaper({
    required String paperTitle,
    required String subject,
    required String level,
    List<String>? topics,
  }) async {
    final topicList = topics?.join(', ') ?? 'main topics';
    return generateQuiz(
      subject: subject,
      level: level,
      specificTopic: '$paperTitle ($topicList)',
    );
  }
}
