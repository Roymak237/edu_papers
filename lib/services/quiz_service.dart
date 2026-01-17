import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/quiz.dart';

class QuizService {
  Future<Quiz> generateQuiz({
    required String subject,
    required String level,
    int questionCount = 5,
    String? specificTopic,
  }) async {
    try {
      final prompt = _buildQuizPrompt(
        subject: subject,
        level: level,
        questionCount: questionCount,
        specificTopic: specificTopic,
      );

      final questions = await _generateQuestionsFromAI(prompt);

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
    required int questionCount,
    String? specificTopic,
  }) {
    final topicContext = specificTopic != null 
        ? 'focusing specifically on $specificTopic' 
        : 'covering various topics';

    return 'Generate $questionCount multiple choice questions for $subject at $level level, $topicContext. Format each question as JSON with this structure: {"questionText": "Your question here", "options": ["Option A", "Option B", "Option C", "Option D"], "correctAnswerIndex": 0, "explanation": "Brief explanation", "difficulty": "easy/medium/hard"}';
  }

  Future<List<Question>> _generateQuestionsFromAI(String prompt) async {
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
      return _getFallbackQuestions();
    }
  }

  List<Question> _getFallbackQuestions() {
    return [
      Question(
        id: '1',
        questionText: 'What is the primary purpose of studying this subject?',
        options: [
          'To gain knowledge and understanding',
          'To memorize facts',
          'To pass exams only',
          'To please teachers'
        ],
        correctAnswerIndex: 0,
        explanation: 'The primary purpose of studying any subject is to gain knowledge and understanding.',
        difficulty: 'easy',
      ),
      Question(
        id: '2',
        questionText: 'Which study method is generally most effective?',
        options: [
          'Cramming before exams',
          'Consistent, spaced practice',
          'Reading only once',
          'Copying notes'
        ],
        correctAnswerIndex: 1,
        explanation: 'Consistent, spaced practice helps with long-term retention.',
        difficulty: 'medium',
      ),
    ];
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
