import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/message.dart';
import '../models/quiz.dart';
import '../app_state.dart';
import '../services/quiz_service.dart';

class AiScreen extends StatefulWidget {
  const AiScreen({super.key});

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isLoading) return;

    setState(() => _isLoading = true);

    final appState = Provider.of<AppState>(context, listen: false);
    final userMessage = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: text,
      isUser: true,
      timestamp: DateTime.now(),
    );

    appState.addMessage(userMessage);
    _messageController.clear();
    _scrollToBottom();

    try {
      // Check for greetings first
      String aiResponse;
      if (_isGreeting(text)) {
        aiResponse = _getGreetingResponse();
      } else {
        aiResponse = await _getOpenAIResponse(text);
      }

      final aiMessage = Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: aiResponse,
        isUser: false,
        timestamp: DateTime.now(),
      );
      appState.addMessage(aiMessage);
    } catch (e) {
      final errorMessage = Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: _getErrorResponse(text, e.toString()),
        isUser: false,
        timestamp: DateTime.now(),
      );
      appState.addMessage(errorMessage);
    }

    setState(() => _isLoading = false);
    _scrollToBottom();
  }

  bool _isGreeting(String message) {
    final lowerMessage = message.toLowerCase();
    final greetings = ['hello', 'hi', 'hey', 'good morning', 'good afternoon', 'good evening', 'greetings'];
    return greetings.any((greeting) => lowerMessage.contains(greeting));
  }

  String _getGreetingResponse() {
    return """Hello! 👋 Welcome to EduPapers AI Tutor! I'm here to help you with your studies. You can ask me to:

• Create quizzes for any subject
• Explain difficult concepts
• Help with homework
• Provide study tips
• Answer academic questions

What would you like to learn about today?""";
  }

  Future<String> _getOpenAIResponse(String userMessage) async {
    const apiKey = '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';
    const apiUrl = 'https://api.openai.com/v1/chat/completions';

    const systemPrompt = '''
You are an AI tutor specialized in secondary school subjects and university courses. You can discuss and help with:

Secondary School Subjects:
- Mathematics (algebra, geometry, calculus, statistics)
- Biology (cell biology, genetics, ecology, human biology)
- Chemistry (organic, inorganic, physical chemistry)
- Physics (mechanics, electricity, thermodynamics, quantum physics)
- English Literature and Language
- History and Social Studies
- Geography
- Computer Science basics

University Courses:
- All STEM fields (Science, Technology, Engineering, Mathematics)
- Business and Economics
- Law
- Medicine and Health Sciences
- Humanities and Social Sciences
- Engineering disciplines
- Computer Science and IT

You can:
- Explain concepts clearly
- Help with homework and assignments
- Generate quiz questions
- Provide study tips and strategies
- Discuss academic topics
- Answer questions about course content

Important: Stay focused on educational topics. If asked about non-academic subjects, politely redirect to educational discussions.
''';

    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': 'gpt-3.5-turbo',
        'messages': [
          {'role': 'system', 'content': systemPrompt},
          {'role': 'user', 'content': userMessage},
        ],
        'max_tokens': 500,
        'temperature': 0.7,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'].trim();
    } else {
      throw Exception('Failed to get response from OpenAI');
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('AI Study Assistant'),
            backgroundColor: Colors.purple.shade700,
            foregroundColor: Colors.white,
          ),
          body: Column(
            children: [
              Expanded(
                child: appState.messages.isEmpty
                    ? _buildWelcomeMessage()
                    : _buildMessagesList(appState.messages),
              ),
              _buildMessageInput(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWelcomeMessage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.smart_toy,
              size: 64,
              color: Colors.purple.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              'Welcome to AI Study Assistant!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Ask me about quizzes, study help, or any academic topic. I\'m here to assist your learning journey!',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildSuggestionChip('Create a Math Quiz'),
                _buildSuggestionChip('Explain Biology Concepts'),
                _buildSuggestionChip('Study Tips'),
                _buildSuggestionChip('Chemistry Help'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionChip(String text) {
    return ActionChip(
      label: Text(text),
      onPressed: () {
        _messageController.text = text;
        _sendMessage();
      },
      backgroundColor: Colors.purple.shade100,
    );
  }

  Widget _buildMessagesList(List<Message> messages) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        return _buildMessageBubble(message);
      },
    );
  }

  Widget _buildMessageBubble(Message message) {
    final isUser = message.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isUser ? Colors.purple.shade700 : Colors.grey.shade200,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isUser ? const Radius.circular(16) : const Radius.circular(4),
            bottomRight: isUser ? const Radius.circular(4) : const Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.content,
              style: TextStyle(
                color: isUser ? Colors.white : Colors.black87,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(message.timestamp),
              style: TextStyle(
                color: isUser ? Colors.white70 : Colors.black54,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Ask me anything about your studies...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              maxLines: null,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          FloatingActionButton(
            onPressed: _isLoading ? null : _sendMessage,
            backgroundColor: _isLoading ? Colors.grey : Colors.purple.shade700,
            foregroundColor: Colors.white,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.send),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inDays > 0) {
      return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  String _getErrorResponse(String userMessage, String error) {
    final message = userMessage.toLowerCase();

    // Check for common question types and provide helpful responses
    if (message.contains('math') || message.contains('mathematics') || message.contains('calculus') || message.contains('algebra')) {
      return "I'd be happy to help with your math question! While I'm currently unable to connect to my knowledge base, here are some general tips:\n\n• Break down the problem into smaller steps\n• Identify what you're trying to solve\n• Look for patterns or formulas that apply\n• Try working backwards from the answer\n\nCould you share the specific math problem you're working on?";
    }

    if (message.contains('biology') || message.contains('science') || message.contains('physics') || message.contains('chemistry')) {
      return "Science questions are fascinating! Even though I can't access my full knowledge base right now, I can offer some study strategies:\n\n• Focus on understanding concepts rather than memorizing\n• Use diagrams and visual aids\n• Practice with real-world applications\n• Connect different topics together\n\nWhat's the specific science topic you'd like help with?";
    }

    if (message.contains('study') || message.contains('learn') || message.contains('exam') || message.contains('test')) {
      return "Great question about studying! Here are some effective study techniques:\n\n• Use active recall and spaced repetition\n• Teach the material to someone else\n• Create mind maps and concept connections\n• Practice with past papers\n• Take regular breaks (Pomodoro technique)\n\nWhat subject are you studying for?";
    }

    if (message.contains('quiz') || message.contains('question') || message.contains('practice')) {
      return "Practice questions are excellent for learning! While I can't generate questions right now, here's how to create effective practice:\n\n• Start with easier questions and build up\n• Review wrong answers immediately\n• Mix different types of questions\n• Time yourself to build speed\n\nWhat type of quiz or practice questions do you need?";
    }

    if (message.contains('help') || message.contains('assist') || message.contains('support')) {
      return "I'm here to help with your studies! Even with the current connection issue, I can guide you on:\n\n• Study strategies and techniques\n• Subject-specific learning tips\n• Time management for studying\n• Motivation and goal setting\n• Resource recommendations\n\nWhat specific help do you need today?";
    }

    // Generic helpful response
    return "I apologize for the technical difficulty, but I'm still here to help with your studies! I can provide guidance on:\n\n• Effective study techniques\n• Learning strategies for different subjects\n• Time management tips\n• Motivation and goal setting\n• General academic advice\n\nWhat would you like to work on today? Feel free to ask about any academic topic!";
  }
}
