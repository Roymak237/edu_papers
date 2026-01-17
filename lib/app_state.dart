import 'dart:convert';
import 'package:flutter/material.dart' hide Badge;
import 'package:shared_preferences/shared_preferences.dart';
import 'models/user.dart';
import 'models/paper.dart';
import 'models/message.dart';
import 'models/paper_request.dart';
import 'models/enums.dart';
import 'services/api_service.dart';

class AppState extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  User? currentUser;
  bool isOffline = false;
  bool isDarkMode = false;
  List<Paper> papers = [];
  int currentIndex = 0;
  List<Message> messages = [];
  List<PaperRequest> paperRequests = [];
  List<Badge> availableBadges = [];
  bool onboardingCompleted = false;
  bool isLoading = false;
  String? errorMessage;
  Set<String> completedQuizzes = {}; // Track completed quiz IDs
  Set<String> unlockedPapers = {}; // Track papers unlocked by quiz completion
  bool isConnected = false; // Track backend connection status
  String? connectionMessage; // Connection status message

  AppState() {
    _initializeBadges();
    _loadSettings();
    _checkBackendConnection(); // Check connection on initialization
  }

  List<Paper> get uploadedPapers =>
      papers.where((p) => p.uploaderId == currentUser?.id).toList();

  List<Paper> get approvedPapers =>
      papers.where((p) => p.status == 'approved').toList();

  void toggleOfflineMode() async {
    isOffline = !isOffline;
    await _saveSettings();
    notifyListeners();
  }

  void toggleDarkMode() async {
    isDarkMode = !isDarkMode;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode = prefs.getBool('isDarkMode') ?? false;
    isOffline = prefs.getBool('isOffline') ?? false;

    // Load user data
    final userData = prefs.getString('userData');
    if (userData != null) {
      try {
        final userJson = jsonDecode(userData);
        currentUser = User.fromJson(userJson);
      } catch (e) {
        print('Error loading user data: $e');
      }
    }

    // Load completed quizzes
    final completedQuizzesList = prefs.getStringList('completedQuizzes');
    if (completedQuizzesList != null) {
      completedQuizzes = completedQuizzesList.toSet();
    }

    // Load unlocked papers
    final unlockedPapersList = prefs.getStringList('unlockedPapers');
    if (unlockedPapersList != null) {
      unlockedPapers = unlockedPapersList.toSet();
    }

    notifyListeners();
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', isDarkMode);
    await prefs.setBool('isOffline', isOffline);

    // Save user data
    if (currentUser != null) {
      try {
        await prefs.setString('userData', jsonEncode(currentUser!.toJson()));
      } catch (e) {
        print('Error saving user data: $e');
      }
    }

    // Save completed quizzes
    await prefs.setStringList('completedQuizzes', completedQuizzes.toList());

    // Save unlocked papers
    await prefs.setStringList('unlockedPapers', unlockedPapers.toList());
  }

  Future<void> _savePapers() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final papersJson = papers.map((p) => p.toJson()).toList();
      await prefs.setString('papers', jsonEncode(papersJson));
    } catch (e) {
      print('Error saving papers: $e');
    }
  }

  Future<void> _loadPapers() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final papersString = prefs.getString('papers');
      if (papersString != null) {
        final List<dynamic> papersJson = jsonDecode(papersString);
        papers = papersJson.map((json) => Paper.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error loading papers: $e');
    }
  }

  Future<void> login(String username, String email, String password) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final result = await _apiService.login(username, email, password);
      if (result['success']) {
        // Load saved user data first to preserve XP points
        final prefs = await SharedPreferences.getInstance();
        final savedUserData = prefs.getString('userData');
        
        if (savedUserData != null) {
          try {
            final savedUserJson = jsonDecode(savedUserData);
            final savedUser = User.fromJson(savedUserJson);
            
            // Only use saved data if it's for the same user
            if (savedUser.id == result['user']['id']) {
              // Use the saved user data with updated XP
              currentUser = savedUser;
            } else {
              // Create new user object
              currentUser = User.fromJson(result['user']);
            }
          } catch (e) {
            print('Error loading saved user data: $e');
            currentUser = User.fromJson(result['user']);
          }
        } else {
          currentUser = User.fromJson(result['user']);
        }
        
        await loadPapers(); // Load papers after login
      } else {
        errorMessage = result['message'] ?? 'Login failed';
      }
    } catch (e) {
      errorMessage = 'Network error: ${e.toString()}';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void completeOnboarding() {
    onboardingCompleted = true;
    notifyListeners();
  }

  Future<void> loadPapers() async {
    try {
      papers = await _apiService.getPapers();
      notifyListeners();
    } catch (e) {
      print('Failed to load papers from API, loading from local storage: $e');
      await _loadPapers();
      notifyListeners();
    }
  }



  Future<List<Paper>> getPendingPapers() async {
    try {
      return await _apiService.getPendingPapers();
    } catch (e) {
      print('Failed to load pending papers from API, loading from local storage: $e');
      // Load from local storage if API fails
      try {
        final prefs = await SharedPreferences.getInstance();
        final papersString = prefs.getString('papers');
        if (papersString != null) {
          final List<dynamic> papersJson = jsonDecode(papersString);
          final allPapers = papersJson.map((json) => Paper.fromJson(json)).toList();
          // Filter for pending papers
          return allPapers.where((p) => p.status == 'pending').toList();
        }
      } catch (localError) {
        print('Error loading pending papers from local storage: $localError');
      }
      return [];
    }
  }

  void switchToStudent() {
    currentUser = User(
      id: '1',
      username: 'john_doe',
      email: 'john@example.com',
      isAdmin: false,
      experiencePoints: 150,
      joinDate: DateTime(2023, 1, 15),
    );
    notifyListeners();
  }

  void switchToAdmin() {
    currentUser = User(
      id: '2',
      username: 'admin',
      email: 'admin@example.com',
      isAdmin: true,
      experiencePoints: 500,
      joinDate: DateTime(2022, 6, 1),
    );
    notifyListeners();
  }

  Future<void> addPaper(Paper paper) async {
    try {
      // Check if current user is admin
      final isAdmin = currentUser?.isAdmin ?? false;

      // Convert Paper to map for API
      final paperData = {
        'id': paper.id,
        'title': paper.title,
        'subject': paper.subject,
        'level': paper.level.toString().split('.').last.replaceFirst('level', ''),
        'year': paper.year,
        'uploaderId': paper.uploaderId,
        'uploaderName': paper.uploaderName,
        'contentType': paper.contentType.toString().split('.').last,
        'status': isAdmin ? 'approved' : 'pending', // Admin papers auto-approved, student papers go to pending
        'fileType': paper.fileType,
        'description': paper.description,
        'tags': paper.tags,
        'uploadDate': paper.uploadDate.toIso8601String(),
      };

      try {
        // Try to upload to API first
        final uploadedPaper = await _apiService.uploadPaper(paperData);
        // Add the paper with the ID returned from the server
        papers.add(uploadedPaper);
        print('Paper successfully uploaded to server with ID: ${uploadedPaper.id}');
      } catch (e) {
        // If API fails, add paper locally with appropriate status
        print('API upload failed, adding paper locally: $e');
        papers.add(paper.copyWith(status: isAdmin ? 'approved' : 'pending'));
      }

      // Save papers to local storage
      await _savePapers();
      notifyListeners();
    } catch (e) {
      errorMessage = 'Failed to upload paper: ${e.toString()}';
      notifyListeners();
    }
  }

  Future<void> updatePaperStatus(String paperId, String status, {String? rejectionReason}) async {
    try {
      await _apiService.updatePaperStatus(paperId, status, rejectionReason: rejectionReason);
      
    // Update local paper status first
    final paperIndex = papers.indexWhere((p) => p.id == paperId);
    if (paperIndex != -1) {
      papers[paperIndex] = papers[paperIndex].copyWith(status: status);
      notifyListeners();
      
      // Save to local storage
      await _savePapers();
    }

    // Try to sync with API if online
    if (!isOffline) {
      try {
        await _apiService.updatePaperStatus(paperId, status, rejectionReason: rejectionReason);
      } catch (e) {
        errorMessage = 'Failed to sync with server: ${e.toString()}';
        notifyListeners();
      }
    }
    } catch (e) {
      errorMessage = 'Failed to update paper status: ${e.toString()}';
      notifyListeners();
    }
  }

  void changeIndex(int index) {
    currentIndex = index;
    notifyListeners();
  }

  Future<void> sendMessage(String content) async {
    try {
      final newMessages = await _apiService.sendMessage(content);
      messages = newMessages;
      notifyListeners();
    } catch (e) {
      errorMessage = 'Failed to send message: ${e.toString()}';
      notifyListeners();
    }
  }

  Future<void> loadMessages() async {
    try {
      messages = await _apiService.getMessages();
      notifyListeners();
    } catch (e) {
      errorMessage = 'Failed to load messages: ${e.toString()}';
      notifyListeners();
    }
  }

  Future<void> clearMessages() async {
    try {
      await _apiService.clearMessages();
      messages.clear();
      notifyListeners();
    } catch (e) {
      errorMessage = 'Failed to clear messages: ${e.toString()}';
      notifyListeners();
    }
  }

  void addMessage(Message message) {
    messages.add(message);
    notifyListeners();
  }

  void _initializeBadges() {
    availableBadges = [
      Badge(
        id: 'first_upload',
        name: 'First Upload',
        description: 'Upload your first paper',
        type: BadgeType.firstUpload,
        iconName: 'upload',
        pointsValue: 10,
      ),
      Badge(
        id: 'helpful_contributor',
        name: 'Helpful Contributor',
        description: 'Help 10 other students',
        type: BadgeType.helpfulContributor,
        iconName: 'help',
        pointsValue: 50,
      ),
      Badge(
        id: 'subject_expert',
        name: 'Subject Expert',
        description: 'Upload 20 papers in one subject',
        type: BadgeType.subjectExpert,
        iconName: 'school',
        pointsValue: 100,
      ),
      Badge(
        id: 'community_helper',
        name: 'Community Helper',
        description: 'Receive 50 positive ratings',
        type: BadgeType.communityHelper,
        iconName: 'people',
        pointsValue: 75,
      ),
      Badge(
        id: 'streak_master',
        name: 'Streak Master',
        description: 'Maintain a 30-day activity streak',
        type: BadgeType.streakMaster,
        iconName: 'local_fire_department',
        pointsValue: 200,
      ),
      Badge(
        id: 'quality_content',
        name: 'Quality Content',
        description: 'Have 10 papers approved without revisions',
        type: BadgeType.qualityContent,
        iconName: 'verified',
        pointsValue: 150,
      ),
    ];
  }

  List<Badge> _getInitialBadges(int points) {
    List<Badge> earnedBadges = [];
    if (points >= 10) {
      earnedBadges.add(availableBadges.firstWhere((b) => b.type == BadgeType.firstUpload).copyWith(earnedDate: DateTime.now()));
    }
    if (points >= 50) {
      earnedBadges.add(availableBadges.firstWhere((b) => b.type == BadgeType.helpfulContributor).copyWith(earnedDate: DateTime.now()));
    }
    return earnedBadges;
  }

  List<Achievement> _getInitialAchievements(int points) {
    return [
      Achievement(
        id: 'upload_achievement',
        title: 'First Steps',
        description: 'Upload your first paper',
        targetValue: 1,
        currentValue: points >= 10 ? 1 : 0,
        badgeType: BadgeType.firstUpload,
        isCompleted: points >= 10,
      ),
      Achievement(
        id: 'points_achievement',
        title: 'Point Collector',
        description: 'Earn 100 contribution points',
        targetValue: 100,
        currentValue: points,
        badgeType: BadgeType.helpfulContributor,
        isCompleted: points >= 100,
      ),
    ];
  }

  void awardXP(int xp) async {
    if (currentUser != null && !currentUser!.isAdmin) {
      currentUser = currentUser!.copyWith(
        experiencePoints: currentUser!.experiencePoints + xp,
      );
      _checkAchievements();
      // Save user data to persist XP points
      await _saveSettings();
      notifyListeners();
    }
  }

  void awardXPAndBadge(String userId, int xp) async {
    // Award XP to the user (skip if admin)
    if (currentUser != null && currentUser!.id == userId && !currentUser!.isAdmin) {
      currentUser = currentUser!.copyWith(
        experiencePoints: currentUser!.experiencePoints + xp,
        badges: [
          ...currentUser!.badges,
          Badge(
            id: 'silver_badge_${DateTime.now().millisecondsSinceEpoch}',
            name: 'Silver Contributor',
            description: 'Awarded for having an upload approved',
            type: BadgeType.qualityContent,
            iconName: 'military_tech',
            pointsValue: 100,
            earnedDate: DateTime.now(),
          )
        ],
      );
      _checkAchievements();
      // Save user data to persist XP points and badges
      await _saveSettings();
      notifyListeners();
    }
  }

  void markQuizAsCompleted(String quizId) {
    completedQuizzes.add(quizId);
    notifyListeners();
  }

  void unlockPaper(String paperId) {
    unlockedPapers.add(paperId);
    notifyListeners();
  }

  bool hasUserCompletedQuizForPaper(String userId, String paperId) {
    // Check if the paper has been unlocked by completing a quiz
    return unlockedPapers.contains(paperId);
  }

  // Check backend connection status
  Future<void> _checkBackendConnection() async {
    try {
      final result = await ApiService.testBackendConnection();
      if (result != null) {
        isConnected = true;
        connectionMessage = result['message'] ?? 'Connected to backend';
      } else {
        isConnected = false;
        connectionMessage = 'Failed to connect to backend';
      }
    } catch (e) {
      isConnected = false;
      connectionMessage = 'Connection error: ${e.toString()}';
    }
    notifyListeners();
  }

  // Public method to manually refresh connection status
  Future<void> refreshConnectionStatus() async {
    await _checkBackendConnection();
  }

  // Download paper and award XP (skip if admin)
  Future<void> downloadPaper(String paperId) async {
    if (currentUser == null) return;

    // Check if user has already downloaded this paper
    if (currentUser!.downloadedPapers.contains(paperId)) {
      return; // Already downloaded, don't award XP again
    }

    // Add paper to user's downloaded papers
    final updatedDownloadedPapers = Set<String>.from(currentUser!.downloadedPapers);
    updatedDownloadedPapers.add(paperId);

    // Award 3 XP for downloading (only if not admin)
    if (!currentUser!.isAdmin) {
      currentUser = currentUser!.copyWith(
        downloadedPapers: updatedDownloadedPapers,
        experiencePoints: currentUser!.experiencePoints + 3,
      );
    } else {
      currentUser = currentUser!.copyWith(
        downloadedPapers: updatedDownloadedPapers,
      );
    }

    // Update paper download count
    final paperIndex = papers.indexWhere((p) => p.id == paperId);
    if (paperIndex != -1) {
      papers[paperIndex] = papers[paperIndex].copyWith(
        downloadCount: papers[paperIndex].downloadCount + 1,
      );
    }

    // Save changes
    await _saveSettings();
    await _savePapers();
    notifyListeners();
  }

  // Get user's download count (0 or 1 per paper)
  int getUserDownloadCount(String paperId) {
    if (currentUser == null) return 0;
    return currentUser!.downloadedPapers.contains(paperId) ? 1 : 0;
  }

  // Get users from API
  Future<List<User>> getUsers() async {
    try {
      return await _apiService.getUsers();
    } catch (e) {
      print('Failed to load users from API: $e');
      return [];
    }
  }

  // Get total papers uploaded by students
  int getTotalStudentUploads() {
    return papers.where((p) => !p.uploaderId.contains('admin')).length;
  }

  // Get total quizzes completed
  int getTotalQuizzesCompleted() {
    return completedQuizzes.length;
  }

  // Get quiz completion rate (percentage)
  double getQuizCompletionRate() {
    final totalQuizzes = 10; // Assuming 10 total quizzes available
    if (totalQuizzes == 0) return 0.0;
    return (completedQuizzes.length / totalQuizzes) * 100;
  }

  void _checkAchievements() {
    if (currentUser == null) return;

    final user = currentUser!;
    final updatedAchievements = user.achievements.map((achievement) {
      switch (achievement.id) {
        case 'xp_achievement':
          final newValue = user.experiencePoints;
          return achievement.copyWith(
            currentValue: newValue,
            isCompleted: newValue >= achievement.targetValue,
          );
        default:
          return achievement;
      }
    }).toList();

    currentUser = user.copyWith(achievements: updatedAchievements);
  }

  // Paper Request Management Methods
  Future<void> submitPaperRequest(String subject, String level, String year, String description, String email) async {
    if (currentUser == null || currentUser!.isAdmin) return;

    try {
      final request = PaperRequest(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        studentId: currentUser!.id,
        studentName: currentUser!.username,
        studentEmail: email,
        subject: subject,
        level: level,
        year: year,
        description: description,
        submittedAt: DateTime.now(),
      );

      paperRequests.add(request);
      await _savePaperRequests();
      notifyListeners();
    } catch (e) {
      errorMessage = 'Failed to submit paper request: ${e.toString()}';
      notifyListeners();
    }
  }

  Future<void> loadPaperRequests() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final requestsString = prefs.getString('paperRequests');
      if (requestsString != null) {
        final List<dynamic> requestsJson = jsonDecode(requestsString);
        paperRequests = requestsJson.map((json) => PaperRequest.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error loading paper requests: $e');
    }
    notifyListeners();
  }

  Future<void> _savePaperRequests() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final requestsJson = paperRequests.map((r) => r.toJson()).toList();
      await prefs.setString('paperRequests', jsonEncode(requestsJson));
    } catch (e) {
      print('Error saving paper requests: $e');
    }
  }

  List<PaperRequest> get pendingRequests => paperRequests.where((r) => r.status == 'pending').toList();

  Future<List<PaperRequest>> getPaperRequests() async {
    await loadPaperRequests();
    return paperRequests;
  }

  Future<void> updateRequestStatus(String requestId, String status) async {
    final requestIndex = paperRequests.indexWhere((r) => r.id == requestId);
    if (requestIndex != -1) {
      paperRequests[requestIndex] = paperRequests[requestIndex].copyWith(
        status: status,
        fulfilledAt: status == 'fulfilled' ? DateTime.now() : null,
      );
      await _savePaperRequests();
      notifyListeners();
    }
  }
}
