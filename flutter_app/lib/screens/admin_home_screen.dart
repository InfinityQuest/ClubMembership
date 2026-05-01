import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/auth_state.dart';
import 'admin_member_search_screen.dart';
import 'admin_qr_scanner_screen.dart';
import 'admin_add_member_screen.dart';
import 'admin_add_membership_screen.dart';
import 'admin_notifications_screen.dart';
import 'admin_add_notification_screen.dart';
import 'admin_pending_dependents_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => auth.logout(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Welcome, Admin',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Club Membership Management',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          _adminTile(
            context,
            icon: Icons.qr_code_scanner,
            title: 'Scan Member QR',
            subtitle:
                'Scan QR to view and manage membership',
            color: Colors.deepOrange,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const AdminQrScannerScreen(),
              ),
            ),
          ),
          _adminTile(
            context,
            icon: Icons.search,
            title: 'Search Members',
            subtitle:
                'Search by name, employee code or CC number',
            color: Colors.indigo,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const AdminMemberSearchScreen(),
              ),
            ),
          ),
          _adminTile(
            context,
            icon: Icons.person_add,
            title: 'Add Member',
            subtitle:
                'Register a new employee or member',
            color: Colors.teal,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const AdminAddMemberScreen(),
              ),
            ),
          ),
          _adminTile(
            context,
            icon: Icons.card_membership,
            title: 'Add Membership to Facility',
            subtitle:
                'Assign gym, pool or other facility',
            color: Colors.purple,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const AdminAddMembershipScreen(),
              ),
            ),
          ),
          _adminTile(
            context,
            icon: Icons.pending_actions,
            title: 'Pending Dependent Requests',
            subtitle:
                'Approve or reject member dependent requests',
            color: Colors.deepPurple,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const AdminPendingDependentsScreen(),
              ),
            ),
          ),
          _adminTile(
            context,
            icon: Icons.notifications_active,
            title: 'Add Notification',
            subtitle:
                'Send message or announcement to members',
            color: Colors.amber.shade700,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const AdminAddNotificationScreen(),
              ),
            ),
          ),
          _adminTile(
            context,
            icon: Icons.notifications,
            title: 'View Notifications',
            subtitle: 'See all sent notifications',
            color: Colors.blueGrey,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const AdminNotificationsScreen(),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const Padding(
        padding: EdgeInsets.all(8),
        child: Text(
          'Developed by Niraj Kumar Choudhary',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _adminTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(
              fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}