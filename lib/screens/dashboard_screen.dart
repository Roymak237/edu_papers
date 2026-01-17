// dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/paper.dart';
import '../models/enums.dart';
import '../app_state.dart';
import '../colors.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        final approvedCount = appState.papers.length;
        final pendingCount =
            appState.uploadedPapers.where((p) => p.status == 'pending').length;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildUserCard(context),
              const SizedBox(height: 20),
              _buildQuickStats(context, approvedCount, pendingCount),
              const SizedBox(height: 20),
              _buildQuickActions(context),
              const SizedBox(height: 20),
              _buildRecentPapers(context, appState),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUserCard(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        final user = appState.currentUser;
        final isAdmin = user?.isAdmin ?? false;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  child: Icon(Icons.person, size: 30),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isAdmin) ...[
                        Row(
                          children: [
                            Text(
                              'Welcome back, ${user?.username ?? 'Student'}!',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              user?.currentLevel.emoji ?? '🌱',
                              style: const TextStyle(fontSize: 20),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: (user?.currentLevel.color ?? EduColors.secondaryTeal).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: (user?.currentLevel.color ?? EduColors.secondaryTeal).withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                user?.currentLevel.emoji ?? '🌱',
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Level ${user?.currentLevel.level ?? 1}: ${user?.currentLevel.title ?? 'Rookie'}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: EduColors.secondaryTeal,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Enhanced XP Progress Tracker (Graph-style)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: EduColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: EduColors.outline,
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header with level and XP info
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.trending_up,
                                        size: 16,
                                        color: user?.currentLevel.color ?? EduColors.secondaryTeal,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Level ${user?.currentLevel.level ?? 1} Progress',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: EduColors.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: (user?.currentLevel.color ?? EduColors.secondaryTeal).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${user?.experiencePoints ?? 0} XP',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: user?.currentLevel.color ?? EduColors.secondaryTeal,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              
                              // Enhanced Progress Graph
                              Stack(
                                children: [
                                  // Background track
                                  Container(
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: EduColors.surfaceVariant,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                  
                                  // Progress fill with gradient
                                  Positioned.fill(
                                    child: FractionallySizedBox(
                                      alignment: Alignment.centerLeft,
                                      widthFactor: user?.xpProgress ?? 0.0,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.centerLeft,
                                            end: Alignment.centerRight,
                                            colors: [
                                              user?.currentLevel.color ?? EduColors.secondaryTeal,
                                              EduColors.lighten(user?.currentLevel.color ?? EduColors.secondaryTeal, 0.2) ?? EduColors.secondaryTeal,
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                      ),
                                    ),
                                  ),
                                  
                                  // Progress indicators (dots)
                                  if ((user?.xpProgress ?? 0.0) > 0)
                                    Positioned(
                                      left: (user?.xpProgress ?? 0.0) * MediaQuery.of(context).size.width - 20,
                                      top: -2,
                                      child: Container(
                                        width: 16,
                                        height: 16,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          border: Border.all(
                                            color: user?.currentLevel.color ?? EduColors.secondaryTeal,
                                            width: 2,
                                          ),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          Icons.circle,
                                          size: 8,
                                          color: user?.currentLevel.color ?? EduColors.secondaryTeal,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              
                              const SizedBox(height: 12),
                              
                              // XP Details
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Current XP',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: EduColors.onSurfaceVariant,
                                        ),
                                      ),
                                      Text(
                                        '${user?.experiencePoints ?? 0}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: user?.currentLevel.color ?? EduColors.secondaryTeal,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Progress',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: EduColors.onSurfaceVariant,
                                        ),
                                      ),
                                      Text(
                                        '${((user?.xpProgress ?? 0.0) * 100).toInt()}%',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: EduColors.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Next Level',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: EduColors.onSurfaceVariant,
                                        ),
                                      ),
                                      Text(
                                        '${user?.currentLevel.maxXP ?? 0}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: EduColors.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              
                              const SizedBox(height: 8),
                              
                              // Next level info
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: EduColors.surfaceVariant.withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.emoji_events,
                                      size: 16,
                                      color: Colors.amber,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '${user?.xpToNextLevel ?? 0} XP to reach Level ${(user?.currentLevel.level ?? 1) + 1}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: EduColors.onSurface,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      user?.currentLevel.emoji ?? '🌱',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Badges
                        if ((user?.badges.where((b) => b.isEarned).length ?? 0) > 0) ...[
                          Row(
                            children: [
                              const Text('Badges: ', style: TextStyle(fontSize: 12)),
                              ...user!.badges.where((b) => b.isEarned).take(3).map((badge) => Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: Icon(
                                  _getBadgeIcon(badge.type),
                                  size: 16,
                                  color: Colors.amber,
                                ),
                              )),
                              if ((user.badges.where((b) => b.isEarned).length) > 3)
                                const Padding(
                                  padding: EdgeInsets.only(left: 4),
                                  child: Text('+more', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                ),
                            ],
                          ),
                        ],
                      ] else ...[
                        Text('Administrator Panel - ${user?.username ?? 'Admin'}'),
                        const SizedBox(height: 4),
                        const Text('System Administrator'),
                        const SizedBox(height: 4),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuickStats(
      BuildContext context, int approvedCount, int pendingCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Stats',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildStatCard(context, 'Total Papers', approvedCount.toString(),
                Icons.library_books, EduColors.secondaryTeal),
            const SizedBox(width: 12),
            _buildStatCard(context, 'Pending', pendingCount.toString(),
                Icons.pending, EduColors.warning),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value,
      IconData icon, Color color) {
    return Expanded(
      child: Card(
        color: color.withAlpha(40),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 8),
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
              Text(title, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _navigateToUpload(context),
              icon: const Icon(Icons.upload),
              label: const Text('Upload New Content'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _navigateToLibrary(context),
              icon: const Icon(Icons.search),
              label: const Text('Browse Library'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentPapers(BuildContext context, AppState appState) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Community Papers',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            ...appState.papers
                .take(3)
                .map((paper) => _buildPaperItem(context, paper)),
          ],
        ),
      ),
    );
  }

  Widget _buildPaperItem(BuildContext context, Paper paper) {
    return ListTile(
      leading: Icon(
        _getContentTypeIcon(paper.contentType),
        color: _getContentTypeColor(paper.contentType),
      ),
      title: Text('${paper.subject} - ${paper.levelString}'),
      subtitle: Text('${paper.year} • ${paper.uploaderName}'),
      trailing: Chip(
        label: Text(paper.fileType),
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  void _navigateToUpload(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);
    appState.changeIndex(1);
  }

  void _navigateToLibrary(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);
    appState.changeIndex(2);
  }

  IconData _getContentTypeIcon(ContentType type) {
    switch (type) {
      case ContentType.pastPaper:
        return Icons.assignment;
      case ContentType.notes:
        return Icons.note;
      case ContentType.answerSheet:
        return Icons.assignment_turned_in;
      case ContentType.quiz:
        return Icons.quiz;
    }
  }

  Color _getContentTypeColor(ContentType type) {
    switch (type) {
      case ContentType.pastPaper:
        return EduColors.pastPaper;
      case ContentType.notes:
        return EduColors.notes;
      case ContentType.answerSheet:
        return EduColors.answerSheet;
      case ContentType.quiz:
        return EduColors.quiz;
    }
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