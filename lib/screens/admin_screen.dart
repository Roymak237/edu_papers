import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/paper.dart';
import '../models/user.dart';
import '../models/enums.dart';
import '../models/paper_request.dart';
import '../app_state.dart';
import '../colors.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Paper> _pendingPapers = [];
  bool _isLoadingPendingPapers = false;
  String? _approvingPaperId; // Track which paper is being approved
  List<User> _users = [];
  bool _isLoadingUsers = false;
  List<PaperRequest> _paperRequests = [];
  bool _isLoadingPaperRequests = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _loadPendingPapers();
    _loadUsers();
    _loadPaperRequests();
  }

  Future<void> _loadPendingPapers() async {
    setState(() {
      _isLoadingPendingPapers = true;
    });

    try {
      final appState = Provider.of<AppState>(context, listen: false);
      _pendingPapers = await appState.getPendingPapers();
    } catch (e) {
      print('Error loading pending papers: $e');
    } finally {
      setState(() {
        _isLoadingPendingPapers = false;
      });
    }
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoadingUsers = true;
    });

    try {
      final appState = Provider.of<AppState>(context, listen: false);
      _users = await appState.getUsers();
    } catch (e) {
      print('Error loading users: $e');
    } finally {
      setState(() {
        _isLoadingUsers = false;
      });
    }
  }

  Future<void> _loadPaperRequests() async {
    setState(() {
      _isLoadingPaperRequests = true;
    });

    try {
      final appState = Provider.of<AppState>(context, listen: false);
      _paperRequests = await appState.getPaperRequests();
    } catch (e) {
      print('Error loading paper requests: $e');
    } finally {
      setState(() {
        _isLoadingPaperRequests = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Admin Panel'),
            backgroundColor: EduColors.adminPrimary,
            foregroundColor: Colors.white,
            elevation: 4,
            shadowColor: EduColors.adminPrimary.withOpacity(0.3),
            bottom: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Moderation', icon: Icon(Icons.pending)),
                Tab(text: 'Statistics', icon: Icon(Icons.analytics)),
                Tab(text: 'Users', icon: Icon(Icons.people)),
                Tab(text: 'Paper Requests', icon: Icon(Icons.request_page)),
                Tab(text: 'System', icon: Icon(Icons.settings)),
              ],
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
            ),
          ),
          body: SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildModerationTab(appState),
                _buildStatisticsTab(appState),
                _buildUsersTab(appState),
                _buildPaperRequestsTab(appState),
                _buildSystemTab(appState),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModerationTab(AppState appState) {
    if (_isLoadingPendingPapers) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return _pendingPapers.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle, size: 64, color: Colors.green),
                const SizedBox(height: 16),
                const Text('All papers are approved!', style: TextStyle(fontSize: 18)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadPendingPapers,
                  child: const Text('Refresh'),
                ),
              ],
            ),
          )
        : RefreshIndicator(
            onRefresh: _loadPendingPapers,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _pendingPapers.length,
              itemBuilder: (context, index) {
                final paper = _pendingPapers[index];
                return _buildPendingPaperCard(context, paper, appState);
              },
            ),
          );
  }

  Widget _buildStatisticsTab(AppState appState) {
    final totalPapers = appState.papers.length;
    final approvedPapers = appState.papers.where((p) => p.status == 'approved').length;
    final pendingPapers = appState.papers.where((p) => p.status == 'pending').length;
    final rejectedPapers = appState.papers.where((p) => p.status == 'rejected').length;
    final studentUploads = appState.getTotalStudentUploads();
    final totalDownloads = appState.papers.fold<int>(0, (sum, paper) => sum + paper.downloadCount);
    final totalQuizzesCompleted = appState.getTotalQuizzesCompleted();
    final quizCompletionRate = appState.getQuizCompletionRate();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Platform Statistics', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildStatCard('Total Papers', totalPapers.toString(), Icons.library_books, EduColors.secondaryTeal),
              _buildStatCard('Approved', approvedPapers.toString(), Icons.check_circle, EduColors.success),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStatCard('Pending', pendingPapers.toString(), Icons.pending, EduColors.warning),
              _buildStatCard('Rejected', rejectedPapers.toString(), Icons.cancel, EduColors.error),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStatCard('Student Uploads', studentUploads.toString(), Icons.upload, EduColors.primaryBlue),
              _buildStatCard('Total Downloads', totalDownloads.toString(), Icons.download, EduColors.accentPurple),
            ],
          ),
          const SizedBox(height: 20),
          Text('Quiz Statistics', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStatCard('Quizzes Completed', totalQuizzesCompleted.toString(), Icons.quiz, Colors.blue),
              _buildStatCard('Completion Rate', '${quizCompletionRate.toStringAsFixed(1)}%', Icons.show_chart, Colors.green),
            ],
          ),
          const SizedBox(height: 20),
          Text('Recent Activity', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          ...appState.papers.take(5).map((paper) => ListTile(
                leading: Icon(_getContentTypeIcon(paper.contentType)),
                title: Text(paper.title),
                subtitle: Text('${paper.uploaderName} • ${paper.uploadDate.toString().split(' ')[0]}'),
                trailing: Chip(
                  label: Text(paper.status),
                  backgroundColor: _getStatusColor(paper.status),
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildUsersTab(AppState appState) {
    if (_isLoadingUsers) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return _users.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.people_outline, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('No users found', style: TextStyle(fontSize: 18)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadUsers,
                  child: const Text('Refresh'),
                ),
              ],
            ),
          )
        : RefreshIndicator(
            onRefresh: _loadUsers,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _users.length,
              itemBuilder: (context, index) {
                final user = _users[index];
                final userName = user.username;
                final userRole = user.isAdmin ? 'Admin' : 'Student';
                final userPapers = appState.papers.where((p) => p.uploaderId == user.id).length;
                final userPoints = user.experiencePoints;
                final userStatus = 'Active'; // Assuming all users are active for now

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(userName.substring(0, 1).toUpperCase()),
                    ),
                    title: Text(userName),
                    subtitle: Text('$userRole • $userPapers papers • $userPoints points'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Chip(
                          label: Text(userStatus),
                          backgroundColor: Colors.green.shade100,
                        ),
                        PopupMenuButton<String>(
                          onSelected: (value) => _handleUserAction(context, value, userName),
                          itemBuilder: (context) => [
                            const PopupMenuItem(value: 'view', child: Text('View Profile')),
                            const PopupMenuItem(value: 'suspend', child: Text('Suspend User')),
                            const PopupMenuItem(value: 'delete', child: Text('Delete User')),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
  }

  Widget _buildPaperRequestsTab(AppState appState) {
    if (_isLoadingPaperRequests) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return _paperRequests.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.request_page_outlined, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('No paper requests', style: TextStyle(fontSize: 18)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadPaperRequests,
                  child: const Text('Refresh'),
                ),
              ],
            ),
          )
        : RefreshIndicator(
            onRefresh: _loadPaperRequests,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _paperRequests.length,
              itemBuilder: (context, index) {
                final request = _paperRequests[index];
                return _buildPaperRequestCard(context, request, appState);
              },
            ),
          );
  }

  Widget _buildSystemTab(AppState appState) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('System Administration', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 20),
          _buildSystemCard(
            'System Status',
            'All systems operational',
            Icons.check_circle,
            Colors.green,
            [
              'Database: Online',
              'File Storage: Online',
              'AI Service: Limited',
              'Last backup: 2 hours ago',
            ],
          ),
          const SizedBox(height: 16),
          _buildSystemCard(
            'Maintenance',
            'Scheduled maintenance options',
            Icons.build,
            Colors.blue,
            [
              'Clear cache',
              'Optimize database',
              'Update system',
              'Backup data',
            ],
          ),
          const SizedBox(height: 16),
          _buildSystemCard(
            'Security',
            'Security settings and logs',
            Icons.security,
            Colors.red,
            [
              'Failed login attempts: 3',
              'Active sessions: 12',
              'Security alerts: 0',
              'Last security scan: Today',
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPendingPaperCard(BuildContext context, Paper paper, AppState appState) {
    final isApproving = _approvingPaperId == paper.id;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    paper.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                if (isApproving)
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 24,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text('${paper.subject} • ${paper.levelString} • ${paper.year}'),
            const SizedBox(height: 8),
            Text('Uploaded by: ${paper.uploaderName}'),
            if (paper.description != null) ...[
              const SizedBox(height: 8),
              Text(paper.description!),
            ],
            const SizedBox(height: 12),
            if (isApproving)
              const Center(
                child: Text(
                  'Approving...',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      _rejectPaper(context, paper, appState);
                    },
                    icon: const Icon(Icons.close, color: Colors.red),
                    label: const Text('Reject'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () {
                      _approvePaper(context, paper, appState);
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Approve'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        color: color.withAlpha(40),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              Text(title, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSystemCard(String title, String subtitle, IconData icon, Color color, List<String> items) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(subtitle, style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...items.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text('• $item', style: const TextStyle(fontSize: 14)),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildPaperRequestCard(BuildContext context, PaperRequest request, AppState appState) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${request.subject} - ${request.level} - ${request.year}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                Chip(
                  label: Text(request.status),
                  backgroundColor: request.status == 'pending' ? EduColors.warning : EduColors.success,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Requested by: ${request.studentName} (${request.studentEmail})'),
            const SizedBox(height: 8),
            Text('Submitted: ${request.submittedAt.toString().split(' ')[0]}'),
            if (request.description != null) ...[
              const SizedBox(height: 8),
              Text(request.description!),
            ],
            const SizedBox(height: 12),
            if (request.status == 'pending')
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      _rejectRequest(context, request, appState);
                    },
                    icon: const Icon(Icons.close, color: Colors.red),
                    label: const Text('Reject'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () {
                      _fulfillRequest(context, request, appState);
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Fulfill'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _approvePaper(BuildContext context, Paper paper, AppState appState) async {
    // Immediately remove from pending list
    setState(() {
      _pendingPapers.removeWhere((p) => p.id == paper.id);
    });

    try {
      // Update paper status through API
      await appState.updatePaperStatus(paper.id, 'approved');

      // Award 100 XP and silver badge to uploader
      appState.awardXPAndBadge(paper.uploaderId, 100);

      // Refresh all papers to ensure students see the updated status
      await appState.loadPapers();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Paper approved! 100 XP and silver badge awarded to uploader.')),
        );
      }
    } catch (e) {
      // If failed, add back to pending list
      setState(() {
        _pendingPapers.add(paper);
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to approve paper: $e')),
        );
      }
    }
  }

  Future<void> _rejectPaper(BuildContext context, Paper paper, AppState appState) async {
    final reasonController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Paper'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(
            labelText: 'Reason for rejection',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await appState.updatePaperStatus(paper.id, 'rejected', rejectionReason: reasonController.text);
                // Refresh all papers to ensure students see the updated status
                await appState.loadPapers();
                await _loadPendingPapers();
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Paper rejected')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to reject paper: $e')),
                  );
                }
              }
            },
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  void _handleUserAction(BuildContext context, String action, String userName) {
    switch (action) {
      case 'view':
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Viewing profile for $userName')),
        );
        break;
      case 'suspend':
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Suspended user: $userName')),
        );
        break;
      case 'delete':
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete User'),
            content: Text('Are you sure you want to delete $userName? This action cannot be undone.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Deleted user: $userName')),
                  );
                },
                child: const Text('Delete', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
        break;
    }
  }

  Future<void> _fulfillRequest(BuildContext context, PaperRequest request, AppState appState) async {
    try {
      await appState.updateRequestStatus(request.id, 'fulfilled');
      await _loadPaperRequests();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Request fulfilled')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to fulfill request: $e')),
        );
      }
    }
  }

  Future<void> _rejectRequest(BuildContext context, PaperRequest request, AppState appState) async {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Request'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(
            labelText: 'Reason for rejection',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await appState.updateRequestStatus(request.id, 'rejected');
                await _loadPaperRequests();
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Request rejected')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to reject request: $e')),
                  );
                }
              }
            },
            child: const Text('Reject'),
          ),
        ],
      ),
    );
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

  Color _getStatusColor(String status) {
    switch (status) {
      case 'approved':
        return EduColors.success;
      case 'pending':
        return EduColors.warning;
      case 'rejected':
        return EduColors.error;
      default:
        return EduColors.onSurfaceVariant;
    }
  }
}
