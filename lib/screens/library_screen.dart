// library_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/paper.dart';
import '../models/enums.dart';
import '../app_state.dart';
import '../colors.dart';
import 'paper_content_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  @override
  void initState() {
    super.initState();
    // Refresh papers when screen is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appState = Provider.of<AppState>(context, listen: false);
      appState.loadPapers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        backgroundColor: EduColors.primaryBlue,
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          // Show approved papers plus current user's pending papers
          final approvedPapers = appState.approvedPapers;
          final userPendingPapers = appState.uploadedPapers.where((p) => p.status == 'pending').toList();
          final papers = [...approvedPapers, ...userPendingPapers];

          return Column(
            children: [
              _buildSearchBar(),
              _buildPapersList(papers),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search papers, notes, answers...',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
      ),
    );
  }

  Widget _buildPapersList(List<Paper> papers) {
    return Expanded(
      child: papers.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: papers.length,
              itemBuilder: (context, index) {
                final paper = papers[index];
                return _buildPaperCard(context, paper);
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text('No papers found',
              style: TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildPaperCard(BuildContext context, Paper paper) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPaperHeader(paper),
            const SizedBox(height: 12),
            _buildPaperTitle(context, paper),
            const SizedBox(height: 8),
            _buildPaperSubtitle(context, paper),
            if (paper.description != null) _buildPaperDescription(context, paper),
            _buildPaperTags(paper),
            const SizedBox(height: 12),
            _buildPaperFooter(context, paper),
          ],
        ),
      ),
    );
  }

  Widget _buildPaperHeader(Paper paper) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getLevelColor(paper.level).withAlpha(40),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            paper.levelString,
            style: TextStyle(
              color: _getLevelColor(paper.level),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: _getContentTypeColor(paper.contentType).withAlpha(40),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(
            _getContentTypeIcon(paper.contentType),
            color: _getContentTypeColor(paper.contentType),
            size: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildPaperTitle(BuildContext context, Paper paper) {
    return Text(
      paper.title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }

  Widget _buildPaperSubtitle(BuildContext context, Paper paper) {
    return Text(
      '${paper.subject} • ${paper.year}',
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey[600],
          ),
    );
  }

  Widget _buildPaperDescription(BuildContext context, Paper paper) {
    return Column(
      children: [
        const SizedBox(height: 8),
        Text(
          paper.description!,
          style: Theme.of(context).textTheme.bodyMedium,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildPaperTags(Paper paper) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        Chip(
          label: Text(paper.fileType),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        ),
        ...paper.tags.take(2).map((tag) {
          return Chip(
            label: Text(tag),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
          );
        }),
      ],
    );
  }

  Widget _buildPaperFooter(BuildContext context, Paper paper) {
    final appState = Provider.of<AppState>(context, listen: false);
    final isAdmin = appState.currentUser?.isAdmin ?? false;
    final isUploader = paper.uploaderId == appState.currentUser?.id;
    final canAccess = paper.status == 'approved' && appState.currentUser != null; // Removed quiz requirement
    final hasDownloaded = appState.getUserDownloadCount(paper.id) > 0;

    return Row(
      children: [
        const CircleAvatar(
            radius: 12, child: Text('U', style: TextStyle(fontSize: 10))),
        const SizedBox(width: 8),
        Expanded(
            child: Text(paper.uploaderName,
                style: Theme.of(context).textTheme.bodySmall)),
        const Icon(Icons.download, size: 16, color: Colors.grey),
        const SizedBox(width: 4),
        Text('${appState.getUserDownloadCount(paper.id) > 0 ? 1 : 0}',
            style: Theme.of(context).textTheme.bodySmall),
        const Spacer(),
        // Show View button for admins on all papers, or for approved papers for regular users
        if (isAdmin || paper.status == 'approved') ...[
          TextButton.icon(
            onPressed: () => _openPaper(context, paper),
            icon: const Icon(Icons.visibility, size: 16),
            label: const Text('View'),
          ),
          const SizedBox(width: 8),
        ],
        if (paper.status != 'approved' && !isUploader && !isAdmin) ...[
          Chip(
            label: const Text('Pending Approval'),
            backgroundColor: Colors.orange.shade100,
            labelStyle: const TextStyle(fontSize: 12),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () => _downloadPaper(context, paper, appState),
            icon: hasDownloaded
                ? const Icon(Icons.check_circle, size: 16)
                : const Icon(Icons.download, size: 16),
            label: Text(hasDownloaded ? 'Downloaded' : 'Download'),
            style: ElevatedButton.styleFrom(
              backgroundColor: hasDownloaded ? Colors.grey : EduColors.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
        ] else if (paper.status == 'approved' || isAdmin) ...[
          ElevatedButton.icon(
            onPressed: () => _downloadPaper(context, paper, appState),
            icon: hasDownloaded
                ? const Icon(Icons.check_circle, size: 16)
                : const Icon(Icons.download, size: 16),
            label: Text(hasDownloaded ? 'Downloaded' : 'Download'),
            style: ElevatedButton.styleFrom(
              backgroundColor: hasDownloaded ? Colors.grey : EduColors.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
        ] else ...[
          Chip(
            label: const Text('Pending Approval'),
            backgroundColor: Colors.orange.shade100,
            labelStyle: const TextStyle(fontSize: 12),
          ),
        ],
      ],
    );
  }

  bool _hasUserCompletedQuizForPaper(BuildContext context, String userId, String paperId) {
    final appState = Provider.of<AppState>(context, listen: false);
    return appState.hasUserCompletedQuizForPaper(userId, paperId);
  }

  void _showQuizRequirementDialog(BuildContext context, Paper paper) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quiz Required'),
        content: Text(
          'To access "${paper.title}", you must first complete a quiz on this topic. '
          'This helps ensure you have the foundational knowledge before viewing the material.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/quiz_selection');
            },
            child: const Text('Take Quiz'),
          ),
        ],
      ),
    );
  }

  void _openPaper(BuildContext context, Paper paper) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaperContentScreen(paper: paper),
      ),
    );
  }

  Future<void> _downloadPaper(BuildContext context, Paper paper, AppState appState) async {
    try {
      await appState.downloadPaper(paper.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Downloaded "${paper.title}"! +3 XP awarded'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to download paper: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Color _getLevelColor(UniversityLevel level) {
    switch (level) {
      case UniversityLevel.level1:
        return Colors.blue;
      case UniversityLevel.level2:
        return Colors.green;
      case UniversityLevel.level3:
        return Colors.orange;
      case UniversityLevel.level4:
        return Colors.purple;
    }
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
        return Colors.blue;
      case ContentType.notes:
        return Colors.green;
      case ContentType.answerSheet:
        return Colors.orange;
      case ContentType.quiz:
        return Colors.purple;
    }
  }

  void _viewPaperContent(BuildContext context, Paper paper) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(paper.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Subject: ${paper.subject}'),
              Text('Level: ${paper.levelString}'),
              Text('Year: ${paper.year}'),
              Text('Type: ${paper.contentType.toString().split('.').last}'),
              if (paper.description != null) ...[
                const SizedBox(height: 12),
                Text('Description:', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(paper.description!),
              ],
              const SizedBox(height: 12),
              Text('Uploaded by: ${paper.uploaderName}'),
              Text('Upload Date: ${paper.uploadDate.toString().split(' ')[0]}'),
              if (paper.tags.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('Tags:', style: const TextStyle(fontWeight: FontWeight.bold)),
                Wrap(
                  spacing: 4,
                  children: paper.tags.map((tag) => Chip(label: Text(tag))).toList(),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
