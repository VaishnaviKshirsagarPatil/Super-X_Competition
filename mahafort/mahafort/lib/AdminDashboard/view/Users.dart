import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mahafort/AdminDashboard/Controllers/users_controller.dart';
import 'package:mahafort/AdminDashboard/model/users_model.dart';

class Users extends StatefulWidget {
  const Users({super.key});

  @override
  State<Users> createState() => _UsersState();
}

class _UsersState extends State<Users> {
  final UserController _controller = UserController();

  void _confirmDeleteUser(BuildContext context, UsersModel user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete User"),
        content: Text(
          "Are you sure you want to delete '${user.username}' and all their data?",
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _controller.deleteUserAndData(user.uid, user.profileImage);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("${user.username} deleted successfully")),
                );
              }
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("All Users"),
        backgroundColor: const Color(0xFFFF6B35),
        centerTitle: true,
      ),
      body: StreamBuilder<List<UsersModel>>(
        stream: _controller.getAllUsers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No users found"));
          }

          final users = snapshot.data!;
          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final u = users[index];
              final formattedDate =
                  DateFormat('dd MMM yyyy, hh:mm a').format(u.createdAt);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  leading: CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.orange.shade100,
                    backgroundImage: (u.profileImage != null && u.profileImage!.isNotEmpty)
                        ? NetworkImage(u.profileImage!)
                        : null,
                    child: (u.profileImage == null || u.profileImage!.isEmpty)
                        ? Text(
                            u.username.isNotEmpty ? u.username[0].toUpperCase() : "U",
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          )
                        : null,
                  ),
                  title: Text(u.username, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  subtitle: Text("City: ${u.city}\nEmail: ${u.email}\nCreated: $formattedDate", style: const TextStyle(height: 1.4)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _confirmDeleteUser(context, u),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
