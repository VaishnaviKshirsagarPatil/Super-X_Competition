import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mahafort/auth/login.dart';

class Sidebar extends StatefulWidget {
  final Function(int) onItemSelected;
  final int selectedIndex;

  const Sidebar({
    super.key,
    required this.onItemSelected,
    required this.selectedIndex,
  });

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> with SingleTickerProviderStateMixin {
  bool isCollapsed = false;

  final List<Map<String, dynamic>> mainMenuItems = [
    {'icon': Icons.dashboard, 'title': 'Dashboard'},
    {'icon': Icons.fort, 'title': 'Forts'},
    {'icon': Icons.people, 'title': 'Users'},
    {'icon': Icons.event, 'title': 'Events'},
    {'icon': Icons.group, 'title': 'Community'},
    {'icon': Icons.report_problem, 'title': 'Incident Reports'},
  ];

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: isCollapsed ? 80 : 220,
        height: double.infinity,
        color: const Color(0xffFF6B35),
        child: Column(
          children: [
            // --- Logo ---
            Padding(
              padding: EdgeInsets.all(isCollapsed ? 10 : 20),
              child: Image.asset(
                'assets/dashboard.png',
                width: isCollapsed ? 30 : 70,
                height: isCollapsed ? 30 : 70,
              ),
            ),

            // --- Header + Collapse Button ---
            Container(
              height: 60,
              padding: EdgeInsets.symmetric(horizontal: isCollapsed ? 4 : 12),
              child: Row(
                children: [
                  if (!isCollapsed)
                    Expanded(
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 300),
                        opacity: isCollapsed ? 0 : 1,
                        child: const Text(
                          'Admin Panel',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Icon(
                      isCollapsed
                          ? Icons.arrow_forward_ios
                          : Icons.arrow_back_ios,
                      color: Colors.black,
                      size: 16,
                    ),
                    onPressed: () => setState(() => isCollapsed = !isCollapsed),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // --- Main Menu Items (Dashboard → Incident Reports) ---
            Expanded(
              child: ListView.builder(
                itemCount: mainMenuItems.length,
                itemBuilder: (context, index) {
                  final item = mainMenuItems[index];
                  final isSelected = widget.selectedIndex == index;

                  return InkWell(
                    onTap: () => widget.onItemSelected(index),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          vertical: 12, horizontal: isCollapsed ? 8 : 12),
                      margin: EdgeInsets.symmetric(
                          vertical: 4, horizontal: isCollapsed ? 4 : 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withOpacity(0.2)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(item['icon'], color: Colors.black),
                          if (!isCollapsed) ...[
                            const SizedBox(width: 12),
                            Flexible(
                              child: Text(
                                item['title'],
                                style: const TextStyle(color: Colors.black),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // --- Logout Button at Bottom ---
            _buildLogoutButton(context, isCollapsed: isCollapsed),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, {required bool isCollapsed}) {
  return InkWell(
    onTap: () {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actionsAlignment: MainAxisAlignment.spaceEvenly,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                Navigator.pop(context); // close dialog

                try {
                  // 🔹 Firebase logout
                  await FirebaseAuth.instance.signOut();

                  // 🔹 Navigate to Login Screen
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const Login(role: '',)),
                    (route) => false,
                  );

                  // 🔹 Show success message
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Logged out successfully!'),
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Logout failed: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: const Text('Logout', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    },
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.logout, color: Colors.black),
          if (!isCollapsed) ...[
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Logout',
                style: TextStyle(color: Colors.black),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
}
