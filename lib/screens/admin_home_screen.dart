import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../colors.dart';
import 'dashboard_screen.dart';
import 'upload_screen.dart';
import 'library_screen.dart';
import 'ai_screen.dart';
import 'admin_screen.dart';
import 'login_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        // Admin-specific screens (includes admin panel)
        final List<Widget> screens = [
          const DashboardScreen(),
          const UploadScreen(),
          const LibraryScreen(),
          const AiScreen(),
          const AdminScreen(),
        ];

        // Admin navigation items
        final List<BottomNavigationBarItem> navItems = [
          const BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.upload),
            label: 'Upload',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.library_books),
            label: 'Library',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.smart_toy),
            label: 'AI',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.admin_panel_settings),
            label: 'Admin',
          ),
        ];

        // Ensure current index is within bounds
        final int safeIndex = appState.currentIndex.clamp(0, screens.length - 1);

        return Scaffold(
          appBar: AppBar(
            title: const Row(
              children: [
                Icon(Icons.admin_panel_settings, size: 28, color: Colors.white),
                SizedBox(width: 12),
                Text(
                  'EduPapers - Admin',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            backgroundColor: EduColors.adminPrimary,
            foregroundColor: Colors.white,
            elevation: 4,
            shadowColor: EduColors.adminPrimary.withOpacity(0.3),
            actions: [
              // Offline mode indicator
              Tooltip(
                message: appState.isOffline
                    ? 'Offline Mode - Switch to Online'
                    : 'Online Mode - Switch to Offline',
                child: IconButton(
                  icon: Icon(
                    appState.isOffline ? Icons.offline_bolt : Icons.cloud,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    appState.toggleOfflineMode();
                    _showSnackBar(
                      context,
                      appState.isOffline
                          ? 'Offline mode activated'
                          : 'Online mode activated',
                    );
                  },
                ),
              ),
              
              // Admin badge with gradient
              Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [EduColors.warning, EduColors.warningLight],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: EduColors.warning.withOpacity(0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Text(
                  'ADMIN',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              
              // User profile menu
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.white),
                onSelected: (value) {
                  _handleMenuSelection(context, value, appState);
                },
                itemBuilder: (BuildContext context) => [
                  const PopupMenuItem<String>(
                    value: 'profile',
                    child: Row(
                      children: [
                        Icon(Icons.person, size: 20, color: EduColors.adminPrimary),
                        SizedBox(width: 12),
                        Text('Admin Profile'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'settings',
                    child: Row(
                      children: [
                        Icon(Icons.settings, size: 20, color: EduColors.adminAccent),
                        SizedBox(width: 12),
                        Text('Admin Settings'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'users',
                    child: Row(
                      children: [
                        Icon(Icons.people, size: 20, color: EduColors.secondaryTeal),
                        SizedBox(width: 12),
                        Text('Manage Users'),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<String>(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, size: 20, color: EduColors.error),
                        SizedBox(width: 12),
                        Text('Logout'),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<String>(
                    value: 'about',
                    child: Row(
                      children: [
                        Icon(Icons.info, size: 20, color: EduColors.accentPurple),
                        SizedBox(width: 12),
                        Text('About EduPapers'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          body: IndexedStack(
            index: safeIndex,
            children: screens,
          ),
          
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: EduColors.surface,
              boxShadow: [
                BoxShadow(
                  color: EduColors.adminPrimary.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: BottomNavigationBar(
              currentIndex: safeIndex,
              onTap: (index) => appState.changeIndex(index),
              items: navItems,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: EduColors.adminPrimary,
              unselectedItemColor: EduColors.onSurfaceVariant,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
          ),

          // Floating Action Button for quick upload (only show on Library screen)
          floatingActionButton: appState.currentIndex == 2
              ? FloatingActionButton(
                  onPressed: () => appState.changeIndex(1), // Navigate to Upload screen
                  backgroundColor: EduColors.adminPrimary,
                  foregroundColor: Colors.white,
                  elevation: 8,
                  child: const Icon(Icons.upload),
                )
              : null,
        );
      },
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        backgroundColor: EduColors.adminPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  void _handleMenuSelection(BuildContext context, String value, AppState appState) {
    switch (value) {
      case 'profile':
        _showUserProfile(context, appState);
        break;
      case 'settings':
        _showSettings(context);
        break;
      case 'users':
        _showUserManagement(context);
        break;
      case 'logout':
        _logout(context);
        break;
      case 'about':
        _showAboutDialog(context);
        break;
    }
  }

  void _showUserProfile(BuildContext context, AppState appState) {
    final user = appState.currentUser;
    if (user == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [EduColors.adminPrimary, EduColors.adminAccent],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.admin_panel_settings, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            const Text('Administrator Profile'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileItem('Username', user.username),
            _buildProfileItem('Email', user.email),
            _buildProfileItem('Role', 'Administrator'),
            _buildProfileItem('Experience Points (XP)', user.contributionPoints.toString()),
            _buildProfileItem('Member Since',
                '${user.joinDate.day}/${user.joinDate.month}/${user.joinDate.year}'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: EduColors.adminPrimary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: EduColors.adminPrimary.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.security, color: EduColors.adminPrimary, size: 18),
                  const SizedBox(width: 12),
                  Text(
                    'Full administrative privileges',
                    style: TextStyle(
                      fontSize: 14,
                      color: EduColors.adminPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: EduColors.adminPrimary,
            ),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(value),
        ],
      ),
    );
  }

  void _showSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Admin Settings'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.notifications),
              title: Text('Notification Settings'),
              subtitle: Text('Configure admin notifications'),
            ),
            ListTile(
              leading: Icon(Icons.security),
              title: Text('Security Settings'),
              subtitle: Text('Manage security preferences'),
            ),
            ListTile(
              leading: Icon(Icons.backup),
              title: Text('Backup & Restore'),
              subtitle: Text('Data management options'),
            ),
          ],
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

  void _showUserManagement(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('User Management'),
        content: const Text('User management features coming soon!\n\nThis will include:\n• View all users\n• Manage user roles\n• Ban/unban users\n• View user statistics'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Admin Logout'),
        content: const Text('Are you sure you want to logout from admin panel?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [EduColors.adminPrimary, EduColors.adminAccent],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.school, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            const Text('About EduPapers'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Section
              Row(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(40),
                      border: Border.all(color: EduColors.adminPrimary, width: 3),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(40),
                      child: Image.asset(
                        'assets/images/profile.png',
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [EduColors.adminPrimary, EduColors.adminAccent],
                            ),
                            borderRadius: BorderRadius.circular(40),
                          ),
                          child: const Icon(Icons.person, color: Colors.white, size: 40),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'FRU CHI EHUD NEBA',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: EduColors.adminPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Level 3 Student & Software Engineer',
                          style: TextStyle(
                            color: EduColors.onSurfaceVariant,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Multiple Programming Language Master',
                          style: TextStyle(
                            color: EduColors.secondaryTeal,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Coder of This App',
                          style: TextStyle(
                            color: EduColors.accentPurple,
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // CTO Section
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: EduColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: EduColors.warning.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [EduColors.warning, EduColors.warningLight],
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.work, color: Colors.white, size: 16),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'FOWAHJU DANIEL VICTOR',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: EduColors.warning,
                            ),
                          ),
                          Text(
                            'CTO & Product Owner',
                            style: TextStyle(
                              color: EduColors.onSurface,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              const Text(
                'EduPapers - Educational Resource Sharing Platform',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 12),
              const Text('Version: 1.0.0'),
              const SizedBox(height: 8),
              const Text('A Flutter-based platform for sharing and managing educational materials.'),
              const SizedBox(height: 16),
              const Text(
                'Admin Features:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('• Moderate uploaded content'),
              const Text('• Manage user accounts'),
              const Text('• View platform statistics'),
              const Text('• System administration'),
              const Text('• All student features included'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: EduColors.adminPrimary,
            ),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}