import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_state.dart';
import 'screens/dashboard_screen.dart';
import 'screens/upload_screen.dart';
import 'screens/library_screen.dart';
import 'screens/ai_screen.dart';
import 'screens/admin_screen.dart';
import 'screens/login_screen.dart';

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
                Icon(Icons.admin_panel_settings, size: 28),
                SizedBox(width: 8),
                Text(
                  'EduPapers - Admin',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
            backgroundColor: const Color.fromARGB(255, 164, 47, 211),
            foregroundColor: const Color.fromARGB(255, 255, 255, 255),
            elevation: 2,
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
              
              // Admin badge
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'ADMIN',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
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
                        Icon(Icons.person, size: 20),
                        SizedBox(width: 8),
                        Text('Admin Profile'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'settings',
                    child: Row(
                      children: [
                        Icon(Icons.settings, size: 20),
                        SizedBox(width: 8),
                        Text('Admin Settings'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'users',
                    child: Row(
                      children: [
                        Icon(Icons.people, size: 20),
                        SizedBox(width: 8),
                        Text('Manage Users'),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<String>(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, size: 20, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Logout'),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<String>(
                    value: 'about',
                    child: Row(
                      children: [
                        Icon(Icons.info, size: 20, color: Colors.blue),
                        SizedBox(width: 8),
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
          
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: safeIndex,
            onTap: (index) => appState.changeIndex(index),
            items: navItems,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Colors.red.shade700,
            unselectedItemColor: Colors.grey.shade600,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
            backgroundColor: Colors.grey.shade50,
            elevation: 8,
          ),

          // Floating Action Button for quick upload (only show on Library screen)
          floatingActionButton: appState.currentIndex == 2
              ? FloatingActionButton(
                  onPressed: () => appState.changeIndex(1), // Navigate to Upload screen
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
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
        title: const Row(
          children: [
            Icon(Icons.admin_panel_settings, color: Colors.red),
            SizedBox(width: 8),
            Text('Administrator Profile'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileItem('Username', user.username),
            _buildProfileItem('Email', user.email),
            _buildProfileItem('Role', 'Administrator'),
            _buildProfileItem('Contribution Points', user.contributionPoints.toString()),
            _buildProfileItem('Member Since', 
                '${user.joinDate.day}/${user.joinDate.month}/${user.joinDate.year}'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: const Row(
                children: [
                  Icon(Icons.security, color: Colors.red, size: 16),
                  SizedBox(width: 8),
                  Text(
                    'Full administrative privileges',
                    style: TextStyle(fontSize: 12, color: Colors.red),
                  ),
                ],
              ),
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
        title: const Row(
          children: [
            Icon(Icons.school, color: Colors.blue),
            SizedBox(width: 8),
            Text('About EduPapers'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'EduPapers - Educational Resource Sharing Platform',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Version: 1.0.0'),
            Text('A Flutter-based platform for sharing and managing educational materials.'),
            SizedBox(height: 12),
            Text(
              'Admin Features:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('• Moderate uploaded content'),
            Text('• Manage user accounts'),
            Text('• View platform statistics'),
            Text('• System administration'),
            Text('• All student features included'),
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
}