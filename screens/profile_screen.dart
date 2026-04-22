import 'package:flutter/material.dart';
import '../models/user.dart';
import 'login_screen.dart';
import 'edit_profile_screen.dart';
import 'admin_dashboard.dart';
import 'order_history_screen.dart';

const _darkP = Color(0xFF0D0D0D);
const _goldP = Color(0xFFD4A853);
const _cardBgP = Color(0xFF1A1A1A);
const _surfaceP = Color(0xFF242424);

class ProfileScreen extends StatefulWidget {
  final User user;

  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _cardBgP,
        title: const Text(
          "Confirm Logout",
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          "Are you sure you want to log out?",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
            child: const Text("Logout", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isAdmin = widget.user.role == "admin";
    final String initial = widget.user.name.isNotEmpty
        ? widget.user.name[0].toUpperCase()
        : "U";

    return Scaffold(
      backgroundColor: _darkP,
      appBar: AppBar(
        backgroundColor: _darkP,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Profile",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Header Banner ──────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1A1A1A), Color(0xFF242424)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  // Avatar with gold border
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: _goldP, width: 2),
                    ),
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: _surfaceP,
                      child: Text(
                        initial,
                        style: const TextStyle(
                          color: _goldP,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    widget.user.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    widget.user.email,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Role badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isAdmin
                          ? Colors.orange.withOpacity(0.2)
                          : _goldP.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isAdmin ? Colors.orange : _goldP,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isAdmin ? Icons.admin_panel_settings : Icons.person,
                          color: isAdmin ? Colors.orange : _goldP,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isAdmin ? "Administrator" : "Member",
                          style: TextStyle(
                            color: isAdmin ? Colors.orange : _goldP,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Menu Items ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Admin section — only for admins
                  if (isAdmin) ...[
                    _sectionLabel("Admin"),
                    const SizedBox(height: 8),
                    _menuItem(
                      context,
                      icon: Icons.dashboard,
                      iconColor: Colors.orange,
                      title: "Admin Dashboard",
                      subtitle: "Manage products and store",
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AdminDashboard(user: widget.user),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Account section
                  _sectionLabel("Account"),
                  const SizedBox(height: 8),
                  _menuItem(
                    context,
                    icon: Icons.edit,
                    iconColor: _goldP,
                    title: "Edit Profile",
                    subtitle: "Update your name and email",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditProfileScreen(user: widget.user),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Orders section
                  _sectionLabel("Orders"),
                  const SizedBox(height: 8),
                  _menuItem(
                    context,
                    icon: Icons.receipt_long_outlined,
                    iconColor: Colors.blueAccent,
                    title: "Order History",
                    subtitle: "View your past purchases",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const OrderHistoryScreen(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Other section
                  _sectionLabel("Other"),
                  const SizedBox(height: 8),
                  _menuItem(
                    context,
                    icon: Icons.logout,
                    iconColor: Colors.red,
                    title: "Logout",
                    subtitle: "Sign out of your account",
                    onTap: () => _confirmLogout(context),
                    isDestructive: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) => Text(
    label.toUpperCase(),
    style: const TextStyle(
      color: Colors.white38,
      fontSize: 11,
      fontWeight: FontWeight.bold,
      letterSpacing: 1.5,
    ),
  );

  Widget _menuItem(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBgP,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDestructive
              ? Colors.red.withOpacity(0.15)
              : Colors.white.withOpacity(0.06),
        ),
      ),
      child: Row(
        children: [
          // Icon box
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),

          const SizedBox(width: 16),

          // Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: isDestructive ? Colors.red : Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ],
            ),
          ),

          // Arrow
          Icon(
            Icons.arrow_forward_ios,
            color: isDestructive ? Colors.red : Colors.white24,
            size: 14,
          ),
        ],
      ),
    ),
  );
}
