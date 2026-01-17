import 'dart:io';
import 'package:flutter/material.dart' hide Badge;
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../models/user.dart';
import '../models/enums.dart';
import '../app_state.dart';
import 'paper_request_screen.dart';

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  File? _selectedImage;

  Future<void> _pickImage() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _selectedImage = File(result.files.single.path!);
        });

        // Update user profile picture in app state
        final appState = Provider.of<AppState>(context, listen: false);
        if (appState.currentUser != null) {
          // In a real app, you would upload the image to a server and get a URL
          // For now, we'll use the local file path
          appState.currentUser = appState.currentUser!.copyWith(
            profilePictureUrl: result.files.single.path,
          );
          appState.notifyListeners();
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile picture updated!')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        final user = appState.currentUser;
        if (user == null) return const SizedBox.shrink();

        return Scaffold(
          appBar: AppBar(
            title: const Text('My Profile'),
            backgroundColor: Colors.blue.shade700,
            foregroundColor: Colors.white,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProfileHeader(user),
                const SizedBox(height: 24),
                _buildLevelProgress(context, user),
                const SizedBox(height: 24),
                _buildStatsGrid(context, user),
                const SizedBox(height: 24),
                _buildRequestPaperButton(context, user),
                const SizedBox(height: 24),
                _buildBadgesSection(context, user),
                const SizedBox(height: 24),
                _buildAchievementsSection(context, user),
                const SizedBox(height: 24),
                _buildActivityStreak(context, user),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileHeader(User user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.blue.shade100,
                    backgroundImage: user.profilePictureUrl != null
                        ? File(user.profilePictureUrl!).existsSync()
                            ? FileImage(File(user.profilePictureUrl!))
                            : const AssetImage('assets/images/profile.png') as ImageProvider
                        : const AssetImage('assets/images/profile.png') as ImageProvider,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade700,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.username,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(user.email),
                  const SizedBox(height: 4),
                  Text(
                    'Level ${user.currentLevel.level}: ${user.currentLevel.title}',
                    style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.w500),
                  ),
                  Text(
                    '${user.contributionPoints} XP',
                    style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelProgress(BuildContext context, User user) {
    final progress = user.contributionPoints / user.currentLevel.maxPoints;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Level Progress',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade700),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${user.contributionPoints} / ${user.currentLevel.maxPoints} XP'),
                Text('${user.pointsToNextLevel} XP to next level'),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              user.currentLevel.description,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, User user) {
    final appState = Provider.of<AppState>(context, listen: false);
    final uploadsCount = appState.uploadedPapers.length;
    final downloadsCount = user.downloadedPapers.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Statistics',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildStatItem('Papers Uploaded', uploadsCount.toString(), Icons.upload, Colors.blue),
                _buildStatItem('Downloads', downloadsCount.toString(), Icons.download, Colors.green),
                _buildStatItem('Helpful Votes', '23', Icons.thumb_up, Colors.orange),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildStatItem('Badges Earned', user.badges.where((b) => b.isEarned).length.toString(), Icons.emoji_events, Colors.amber),
                _buildStatItem('Achievements', user.achievements.where((a) => a.isCompleted).length.toString(), Icons.star, Colors.purple),
                _buildStatItem('Streak', '${user.streakDays} days', Icons.local_fire_department, Colors.red),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRequestPaperButton(BuildContext context, User user) {
    // Only show for non-admin users
    if (user.isAdmin) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Need Help?',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Can\'t find the paper you need? Request it from our community!',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PaperRequestScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.add_circle_outline, color: Colors.white),
                label: const Text('Request a Paper', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadgesSection(BuildContext context, User user) {
    final earnedBadges = user.badges.where((b) => b.isEarned).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Earned Badges (${earnedBadges.length})',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (earnedBadges.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No badges earned yet. Keep contributing!'),
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: earnedBadges.map((badge) => _buildBadgeItem(badge)).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadgeItem(Badge badge) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Column(
        children: [
          Icon(
            _getBadgeIcon(badge.type),
            color: Colors.amber.shade700,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            badge.name,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsSection(BuildContext context, User user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Achievements',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...user.achievements.map((achievement) => _buildAchievementItem(achievement)),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementItem(Achievement achievement) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                achievement.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                color: achievement.isCompleted ? Colors.green : Colors.grey,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  achievement.title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    decoration: achievement.isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            achievement.description,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: achievement.progress.clamp(0.0, 1.0),
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation<Color>(
              achievement.isCompleted ? Colors.green : Colors.blue,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${achievement.currentValue} / ${achievement.targetValue}',
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityStreak(BuildContext context, User user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Activity Streak',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.local_fire_department,
                  color: user.streakDays > 0 ? Colors.orange : Colors.grey,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${user.streakDays} day streak',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      user.streakDays > 0
                          ? 'Keep it up! Log in daily to maintain your streak.'
                          : 'Start your streak by being active today!',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getBadgeIcon(BadgeType type) {
    switch (type) {
      case BadgeType.firstUpload:
        return Icons.upload;
      case BadgeType.helpfulContributor:
        return Icons.help;
      case BadgeType.subjectExpert:
        return Icons.school;
      case BadgeType.communityHelper:
        return Icons.people;
      case BadgeType.streakMaster:
        return Icons.local_fire_department;
      case BadgeType.qualityContent:
        return Icons.verified;
    }
  }
}