import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ems/src/core/constants/app_colors.dart';
import 'package:ems/src/core/services/secure_storage_service.dart';
import 'package:ems/services/Extratech_oval/user_details_services.dart';
import 'package:ems/src/features/extratech_oval/login/presentation/screens/login_screen.dart';
import 'package:ems/src/features/extratech_oval/login/presentation/screens/change_password_screen.dart';

/// Dashboard drawer widget that provides navigation options and user actions.
class DashboardDrawer extends StatelessWidget {
  final UserModel? currentUser;
  
  const DashboardDrawer({
    Key? key, 
    this.currentUser,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Format name with capitalized first letters
    String formatName() {
      if (currentUser == null) return '';
      
      String firstName = currentUser!.name.split(' ').first;
      if (firstName.isNotEmpty) {
        firstName = firstName[0].toUpperCase() + firstName.substring(1).toLowerCase();
      }
      
      final nameParts = currentUser!.name.split(' ');
      if (nameParts.length > 1) {
        String lastName = nameParts.last;
        if (lastName.isNotEmpty) {
          lastName = lastName[0].toUpperCase() + lastName.substring(1).toLowerCase();
        }
        return '$firstName $lastName';
      }
      
      return firstName;
    }

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: AppColors.primaryBlue,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 36,
                  child: Icon(
                    Icons.person,
                    size: 40,
                    color: AppColors.primaryBlue,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  formatName(),
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  currentUser?.email ?? '',
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context); // Close the drawer
            },
          ),

          const Divider(),
          ListTile(
            leading: const Icon(Icons.lock_reset_outlined),
            title: const Text('Change Password'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ChangePasswordScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.logout_rounded, color: Colors.red[700]),
            title: Text(
              'Logout',
              style: TextStyle(color: Colors.red[700]),
            ),
            onTap: () => _handleLogout(context),
          ),
        ],
      ),
    );
  }

  /// Handles the logout process with confirmation dialog.
  /// Fixed to properly preserve navigation stack when returning to welcome screen
  Future<void> _handleLogout(BuildContext context) async {
    // Store the navigator before closing the drawer
    final navigator = Navigator.of(context);
    
    // Close the drawer first
    navigator.pop();
    
    // Show professional confirmation dialog with branded styling
    final shouldLogout = await showDialog<bool>(
      context: context,
      barrierDismissible: false, // User must make a choice
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.logout_rounded,
              color: Colors.red[700],
              size: 24,
            ),
            const SizedBox(width: 8),
            const Text('Logout Confirmation'),
          ],
        ),
        content: const Text(
          'Are you sure you want to logout from Extratech Oval?',
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.darkGrey,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[700],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Logout',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    ) ?? false;

    if (shouldLogout) {
      try {
        // Clear user credentials and tokens
        await SecureStorageService.clearCredentials();

        if (navigator.canPop()) {
          navigator.pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => const ExtratechOvalScreen(),
              settings: const RouteSettings(name: '/login'),
            ),
            // This predicate preserves the welcome screen in navigation stack
            (route) => route.settings.name == '/welcome' || route.isFirst,
          );
        } else {
          // Fallback if navigator can't pop
          navigator.pushReplacement(
            MaterialPageRoute(builder: (_) => const ExtratechOvalScreen()),
          );
        }
      } catch (e) {
        debugPrint('Error during logout: $e');
        // Show error message if logout fails
        if (navigator.canPop()) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Failed to logout. Please try again.'),
              backgroundColor: Colors.red[700],
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    }
  }
}