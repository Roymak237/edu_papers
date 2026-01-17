import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app_state.dart';
import '../services/api_service.dart';
import '../models/user.dart';
import '../colors.dart';
import 'student_screen.dart';
import 'admin_home_screen.dart';
import 'sign_up_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameOrEmailController = TextEditingController();
  final _passwordController = TextEditingController();

  Map<String, dynamic>? _backendStatus;
  bool _isTestingConnection = false;

  @override
  void dispose() {
    _usernameOrEmailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login(BuildContext context, AppState appState) async {
    if (_formKey.currentState!.validate()) {
      try {
        final input = _usernameOrEmailController.text.trim();

        // Validate input length before sending
        if (input.length < 3 || input.length > 30) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Username or email must be between 3 and 30 characters')),
          );
          return;
        }

        // Determine if input is email or username
        bool isEmail = input.contains('@');

        // Extract username from email if needed
        String username = input;
        if (isEmail) {
          // Use the part before @ as username for backend compatibility
          username = input.split('@')[0];
          // Validate extracted username length
          if (username.length < 3 || username.length > 30) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Username (from email) must be between 3 and 30 characters')),
            );
            return;
          }
        }

        final data = await ApiService().login(
          username, // Always send username
          isEmail ? input : username, // Use username as email if not using email format
          _passwordController.text,
        );

        if (data['success'] == true || data['success'] == 1) {
          final userData = data['user'];

          // Try to load saved user data to preserve XP points
          final prefs = await SharedPreferences.getInstance();
          final savedUserData = prefs.getString('userData');

          int savedXP = 0;
          if (savedUserData != null) {
            try {
              final savedUserJson = jsonDecode(savedUserData);
              final savedUser = User.fromJson(savedUserJson);

              // Only use saved XP if it's for the same user
              if (savedUser.id == userData['id'].toString()) {
                savedXP = savedUser.experiencePoints;
              }
            } catch (e) {
              print('Error loading saved user data: $e');
            }
          }

          // Create user object with preserved XP
          final userFromAPI = User.fromJson(userData);
          appState.currentUser = userFromAPI.copyWith(experiencePoints: savedXP);

          // Save the updated user data with preserved XP
          await prefs.setString('userData', jsonEncode(appState.currentUser!.toJson()));

          await appState.loadPapers(); // Load papers after login

          // Navigate to appropriate screen based on user role
          if (appState.currentUser!.isAdmin) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const AdminHomeScreen()),
            );
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const StudentScreen()),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'] ?? 'Login failed')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login error: ${e.toString()}')),
        );
      }
    }
  }

  void _skipLogin(BuildContext context, AppState appState) {
    appState.switchToStudent();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const StudentScreen()),
    );
  }

  Future<void> _testBackendConnection() async {
    setState(() {
      _isTestingConnection = true;
    });

    try {
      final result = await ApiService.testBackendConnection();
      setState(() {
        _backendStatus = result;
        _isTestingConnection = false;
      });
    } catch (e) {
      setState(() {
        _backendStatus = {'error': 'Connection failed: $e'};
        _isTestingConnection = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: EduColors.authGradient,
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Card(
              elevation: 12,
              shadowColor: EduColors.primaryBlue.withOpacity(0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: EduColors.cardGradient,
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                padding: const EdgeInsets.all(32.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // App Logo/Icon with gradient background
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [EduColors.primaryBlue, EduColors.secondaryTeal],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.school,
                          size: 48,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Title
                      Text(
                        'Welcome to EduPapers',
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: EduColors.primaryBlue,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Educational Resource Sharing Platform',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: EduColors.onSurfaceVariant,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),

                      // Username or Email Field
                      TextFormField(
                        controller: _usernameOrEmailController,
                        decoration: InputDecoration(
                          labelText: 'Username or Email',
                          prefixIcon: const Icon(Icons.person, color: EduColors.primaryBlue),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: EduColors.surfaceVariant,
                          labelStyle: const TextStyle(color: EduColors.onSurfaceVariant),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter username or email';
                          }
                          final trimmedValue = value.trim();
                          if (trimmedValue.length < 3 || trimmedValue.length > 30) {
                            return 'Username or email must be between 3 and 30 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Password Field
                      TextFormField(
                        controller: _passwordController,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock, color: EduColors.primaryBlue),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: EduColors.surfaceVariant,
                          labelStyle: const TextStyle(color: EduColors.onSurfaceVariant),
                        ),
                        obscureText: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a password';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 32),

                      // Login Button
                      Consumer<AppState>(
                        builder: (context, appState, child) {
                          return Container(
                            width: double.infinity,
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [EduColors.primaryBlue, EduColors.secondaryTeal],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: EduColors.primaryBlue.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: () => _login(context, appState),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                foregroundColor: Colors.white,
                              ),
                              child: const Text(
                                'Login',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      // Skip Login Button
                      Consumer<AppState>(
                        builder: (context, appState, child) {
                          return OutlinedButton(
                            onPressed: () => _skipLogin(context, appState),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              side: const BorderSide(
                                color: EduColors.secondaryTeal,
                                width: 2,
                              ),
                              foregroundColor: EduColors.secondaryTeal,
                            ),
                            child: const Text(
                              'Continue as Guest',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      // Create Account Button
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const SignUpScreen()),
                          );
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: EduColors.accentPurple,
                        ),
                        child: const Text(
                          'Don\'t have an account? Create one',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Backend Connection Status
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _backendStatus != null
                              ? (_backendStatus!.containsKey('error')
                                  ? EduColors.errorLight.withOpacity(0.1)
                                  : EduColors.successLight.withOpacity(0.1))
                              : EduColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _backendStatus != null
                                ? (_backendStatus!.containsKey('error')
                                    ? EduColors.error.withOpacity(0.3)
                                    : EduColors.success.withOpacity(0.3))
                                : EduColors.outline,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  _backendStatus != null
                                      ? (_backendStatus!.containsKey('error')
                                          ? Icons.error_outline
                                          : Icons.check_circle_outline)
                                      : Icons.info_outline,
                                  size: 20,
                                  color: _backendStatus != null
                                      ? (_backendStatus!.containsKey('error')
                                          ? EduColors.error
                                          : EduColors.success)
                                      : EduColors.onSurfaceVariant,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Backend Status',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: _backendStatus != null
                                        ? (_backendStatus!.containsKey('error')
                                            ? EduColors.error
                                            : EduColors.success)
                                        : EduColors.onSurfaceVariant,
                                  ),
                                ),
                                const Spacer(),
                                _isTestingConnection
                                    ? SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            EduColors.primaryBlue,
                                          ),
                                        ),
                                      )
                                    : TextButton(
                                        onPressed: _testBackendConnection,
                                        style: TextButton.styleFrom(
                                          foregroundColor: EduColors.primaryBlue,
                                        ),
                                        child: const Text('Test'),
                                      ),
                              ],
                            ),
                            if (_backendStatus != null) ...[
                              const SizedBox(height: 12),
                              if (_backendStatus!.containsKey('message'))
                                Text(
                                  'Message: ${_backendStatus!['message']}',
                                  style: TextStyle(
                                    color: EduColors.onSurface,
                                    fontSize: 14,
                                  ),
                                ),
                              if (_backendStatus!.containsKey('error'))
                                Text(
                                  'Error: ${_backendStatus!['error']}',
                                  style: TextStyle(
                                    color: EduColors.error,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              if (_backendStatus!.containsKey('server_time'))
                                Text(
                                  'Server Time: ${_backendStatus!['server_time']}',
                                  style: TextStyle(
                                    color: EduColors.onSurfaceVariant,
                                    fontSize: 12,
                                  ),
                                ),
                              if (_backendStatus!.containsKey('timestamp'))
                                Text(
                                  'Timestamp: ${_backendStatus!['timestamp']}',
                                  style: TextStyle(
                                    color: EduColors.onSurfaceVariant,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Note
                      Text(
                        'Demo accounts: testuser2/password123 or qqqqq/password123',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: EduColors.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
