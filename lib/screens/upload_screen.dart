// upload_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';

import '../models/paper.dart';
import '../models/enums.dart';
import '../app_state.dart';
import '../colors.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  PlatformFile? _selectedFile;
  String _selectedSubject = 'Mathematics';
  String _uploaderEmail = '';
  String _targetUserEmail = '';
  UniversityLevel _selectedLevel = UniversityLevel.level1;
  String _selectedYear = '2024';
  ContentType _selectedContentType = ContentType.pastPaper;
  String _description = '';
  String _content = '';
  final List<String> _selectedTags = [];
  final TextEditingController _tagController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  bool _isUploading = false;
  double _uploadProgress = 0.0;

  final List<String> _subjects = [
    'Mathematics',
    'Biology',
    'Chemistry',
    'Physics',
    'English',
    'Computer Science',
    'Engineering',
    'Medicine',
    'Law',
    'Business'
  ];

  final List<String> _years = ['2025','2024', '2023', '2022', '2021', '2020'];
  final List<String> _popularTags = [
    'final',
    'midterm',
    'lecture-notes',
    'solutions'
  ];

  Future<void> _pickFile() async {
    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _selectedFile = result.files.first;
        });

        // Extract text from the file
        await _extractTextFromFile();
      }
    } catch (e) {
      _showError('Failed to pick file: $e');
    }
  }

  Future<void> _extractTextFromFile() async {
    if (_selectedFile == null) return;

    try {
      String extractedText = '';

      if (_selectedFile!.extension?.toLowerCase() == 'txt') {
        // Read text file
        final file = File(_selectedFile!.path!);
        extractedText = await file.readAsString();
      } else {
        // For other file types, show a message to enter content manually
        extractedText = 'Please enter the content of your ${_selectedFile!.extension?.toUpperCase()} file manually in the field below.';
      }

      setState(() {
        _content = extractedText;
        _contentController.text = extractedText;
      });
    } catch (e) {
      _showError('Failed to read file: $e');
    }
  }

  Future<void> _uploadFile() async {
    if (_selectedFile == null) {
      _showError('Please select a file first');
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
    });

    final appState = Provider.of<AppState>(context, listen: false);
    final user = appState.currentUser!;
    final isAdmin = user.isAdmin;

    try {
      for (int i = 0; i <= 100; i += 10) {
        await Future.delayed(const Duration(milliseconds: 200));
        if (!mounted) return;
        setState(() {
          _uploadProgress = i / 100;
        });
      }

      final newPaper = Paper(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _selectedFile!.name.replaceAll('.${_selectedFile!.extension}', ''),
        subject: _selectedSubject,
        level: _selectedLevel,
        year: _selectedYear,
        uploaderId: user.id,
        uploaderName: user.username,
        contentType: _selectedContentType,
        status: (isAdmin && _targetUserEmail.isNotEmpty) ? 'approved' : 'pending',
        fileType: _selectedFile!.extension?.toUpperCase() ?? 'PDF',
        uploadDate: DateTime.now(),
        description: _description.isEmpty ? null : _description,
        tags: List.from(_selectedTags),
        targetUserEmail: _targetUserEmail.isEmpty ? null : _targetUserEmail,
        content: _content.isEmpty ? null : _content,
      );

      appState.addPaper(newPaper);

      // Award 4 XP for uploading a paper
      appState.awardXP(4);

      _resetForm();
      _showSuccess(
          '${_getContentTypeLabel(_selectedContentType)} uploaded successfully! +4 XP');

      if (mounted) {
        final appState = Provider.of<AppState>(context, listen: false);
        appState.changeIndex(0);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
        _showError('Upload failed: $e');
      }
    }
  }

  void _resetForm() {
    setState(() {
      _selectedFile = null;
      _description = '';
      _content = '';
      _targetUserEmail = '';
      _selectedTags.clear();
      _isUploading = false;
      _uploadProgress = 0.0;
    });
    _tagController.clear();
    _contentController.clear();
  }

  void _addTag(String tag) {
    final trimmedTag = tag.trim();
    if (trimmedTag.isNotEmpty && !_selectedTags.contains(trimmedTag)) {
      setState(() {
        _selectedTags.add(trimmedTag);
      });
      _tagController.clear();
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: EduColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    }
  }

  void _showSuccess(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: EduColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Paper'),
        backgroundColor: EduColors.primaryBlue,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Upload Educational Content',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 20),
            _buildContentTypeCard(),
            const SizedBox(height: 16),
            _buildFileSelectionCard(),
            const SizedBox(height: 16),
            _buildUniversityDetailsCard(),
            const SizedBox(height: 16),
            if (_isUploading) _buildUploadProgressCard(),
            const SizedBox(height: 16),
            _buildUploadButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildContentTypeCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '1. Content Type',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ContentType.values.map((type) {
                return FilterChip(
                  label: Text(_getContentTypeLabel(type)),
                  selected: _selectedContentType == type,
                  onSelected: (selected) {
                    setState(() => _selectedContentType = type);
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileSelectionCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '2. Select File',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _isUploading ? null : _pickFile,
              icon: const Icon(Icons.attach_file, color: Colors.white),
              label: const Text('Choose File (PDF, DOC)', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: EduColors.secondaryTeal,
                foregroundColor: Colors.white,
              ),
            ),
            if (_selectedFile != null) ...[
              const SizedBox(height: 12),
              ListTile(
                leading: Icon(Icons.insert_drive_file,
                    color: EduColors.secondaryTeal, size: 32),
                title: Text(_selectedFile!.name),
                subtitle: Text(
                    '${(_selectedFile!.size / 1024 / 1024).toStringAsFixed(2)} MB'),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: _isUploading
                      ? null
                      : () => setState(() => _selectedFile = null),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildUniversityDetailsCard() {
    final appState = Provider.of<AppState>(context, listen: false);
    final user = appState.currentUser!;
    final isAdmin = user.isAdmin;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '3. University Details',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _buildSubjectDropdown(),
            const SizedBox(height: 12),
            _buildLevelSelection(),
            const SizedBox(height: 12),
            _buildYearDropdown(),
            const SizedBox(height: 12),
            if (isAdmin) ...[
              _buildTargetUserEmailField(),
              const SizedBox(height: 12),
            ],
            _buildTagsSection(),
            const SizedBox(height: 12),
            _buildDescriptionField(),
            const SizedBox(height: 12),
            _buildContentField(),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedSubject,
      items: _subjects.map((subject) {
        return DropdownMenuItem(
          value: subject,
          child: Text(subject),
        );
      }).toList(),
      onChanged: _isUploading
          ? null
          : (value) {
              setState(() => _selectedSubject = value!);
            },
      decoration: const InputDecoration(
        labelText: 'Subject',
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      initialValue: _uploaderEmail,
      decoration: const InputDecoration(
        labelText: 'Email',
        hintText: 'e.g., uploader@example.com',
        border: OutlineInputBorder(),
      ),
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter your email';
        }
        // Basic email validation
        final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
        if (!emailRegex.hasMatch(value.trim())) {
          return 'Please enter a valid email address';
        }
        return null;
      },
      onChanged: _isUploading ? null : (value) => _uploaderEmail = value,
    );
  }

  Widget _buildTargetUserEmailField() {
    return TextFormField(
      initialValue: _targetUserEmail,
      decoration: const InputDecoration(
        labelText: 'Target User Email (Optional)',
        hintText: 'e.g., target@example.com',
        border: OutlineInputBorder(),
      ),
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        if (value != null && value.trim().isNotEmpty) {
          // Basic email validation
          final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
          if (!emailRegex.hasMatch(value.trim())) {
            return 'Please enter a valid email address';
          }
        }
        return null;
      },
      onChanged: _isUploading ? null : (value) => _targetUserEmail = value,
    );
  }

  Widget _buildLevelSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('University Level',
            style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: UniversityLevel.values.map((level) {
            return FilterChip(
              label: Text(_getLevelLabel(level)),
              selected: _selectedLevel == level,
              onSelected: (selected) {
                setState(() => _selectedLevel = level);
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildYearDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedYear,
      items: _years.map((year) {
        return DropdownMenuItem(
          value: year,
          child: Text(year),
        );
      }).toList(),
      onChanged: _isUploading
          ? null
          : (value) {
              setState(() => _selectedYear = value!);
            },
      decoration: const InputDecoration(
        labelText: 'Year',
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget _buildTagsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tags', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _popularTags.map((tag) {
            return FilterChip(
              label: Text(tag),
              selected: _selectedTags.contains(tag),
              onSelected: _isUploading
                  ? null
                  : (selected) {
                      setState(() {
                        if (selected) {
                          _selectedTags.add(tag);
                        } else {
                          _selectedTags.remove(tag);
                        }
                      });
                    },
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _tagController,
                decoration: const InputDecoration(
                  labelText: 'Add custom tag',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: _addTag,
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed:
                  _isUploading ? null : () => _addTag(_tagController.text),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return TextField(
      maxLines: 3,
      decoration: const InputDecoration(
        labelText: 'Description (Optional)',
        border: OutlineInputBorder(),
      ),
      onChanged: _isUploading ? null : (value) => _description = value,
    );
  }

  Widget _buildContentField() {
    return TextField(
      controller: _contentController,
      maxLines: 10,
      decoration: const InputDecoration(
        labelText: 'Paper Content/Notes (Optional)',
        hintText: 'Enter the content of the paper or notes here...',
        border: OutlineInputBorder(),
      ),
      onChanged: _isUploading ? null : (value) => _content = value,
    );
  }

  Widget _buildUploadProgressCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Upload Progress',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: _uploadProgress),
            const SizedBox(height: 8),
            Text('${(_uploadProgress * 100).toStringAsFixed(0)}%'),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadButton() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [EduColors.primaryBlue, EduColors.secondaryTeal],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: EduColors.primaryBlue.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: _isUploading ? null : _uploadFile,
        icon: _isUploading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.cloud_upload, color: Colors.white),
        label: Text(
          _isUploading
              ? 'Uploading...'
              : 'Upload ${_getContentTypeLabel(_selectedContentType)}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  String _getContentTypeLabel(ContentType type) {
    switch (type) {
      case ContentType.pastPaper:
        return 'Past Paper';
      case ContentType.notes:
        return 'Study Notes';
      case ContentType.answerSheet:
        return 'Answer Sheet';
      case ContentType.quiz:
        return 'Quiz';
    }
  }

  String _getLevelLabel(UniversityLevel level) {
    switch (level) {
      case UniversityLevel.level1:
        return 'Level 1';
      case UniversityLevel.level2:
        return 'Level 2';
      case UniversityLevel.level3:
        return 'Level 3';
      case UniversityLevel.level4:
        return 'Level 4';
    }
  }
}