import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smartpest/components/smartpest_footer.dart';
import 'package:smartpest/pages/edit_profile.dart';
import 'feedback_page.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final User? user = FirebaseAuth.instance.currentUser;
  Map<String, dynamic>? userData;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    if (user != null) {
      DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection("users")
          .doc(user!.uid)
          .get();

      if (snapshot.exists) {
        setState(() {
          userData = snapshot.data() as Map<String, dynamic>;
        });
      }
    }
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  Future<void> _deleteAccount() async {
    try {
      await FirebaseFirestore.instance.collection("users").doc(user!.uid).delete();
      await user!.delete();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to delete account: $e")),
      );
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Account"),
        content: const Text(
            "Are you sure you want to delete your account? This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteAccount();
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = userData?["email"] as String?;
    final phone = userData?["phone"]?.toString() ?? "unknown";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 1, 65, 12),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 208, 234, 204),
              Color.fromARGB(255, 100, 193, 100)
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: userData == null
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.green[700],
                      child: Text(
                        (userData?["name"] ?? "U")[0].toUpperCase(),
                        style: const TextStyle(fontSize: 40, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      userData?["name"] ?? "Unknown User",
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      (email != null && email.isNotEmpty)
                          ? email
                          : "$phone@smartpest.com",
                      style: const TextStyle(fontSize: 16, color: Colors.black87),
                    ),
                    const SizedBox(height: 25),

                    // Full details
                    _buildDetailRow(
                        "Phone", userData?["phone"]?.toString() ?? "N/A"),
                    _buildDetailRow(
                        "Land Extent", userData?["landExtent"]?.toString() ?? "N/A"),
                    _buildDetailRow(
                        "Land Type", userData?["landType"]?.toString() ?? "N/A"),
                    _buildDetailRow(
                        "Crops Grown", userData?["cropsGrown"] ?? "N/A"),
                    const SizedBox(height: 30),

                    // Options
                    _buildOption(
                      icon: Icons.edit,
                      text: "Edit Profile",
                      onTap: () async {
                        final updated = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditProfilePage(userData: userData),
                          ),
                        );
                        if (updated == true) {
                          _fetchUserData(); // Refresh profile after edit
                        }
                      },
                    ),
                    _buildOption(
                      icon: Icons.feedback,
                      text: "Give Feedback",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => FeedbackPage()),
                        );
                      },
                    ),
                    _buildOption(
                      icon: Icons.logout,
                      text: "Log Out",
                      onTap: _logout,
                    ),
                    _buildOption(
                      icon: Icons.delete_forever,
                      text: "Delete Account",
                      color: Colors.red,
                      onTap: _confirmDelete,
                    ),
                  ],
                ),
              ),
      ),
      bottomNavigationBar: const SmartPestFooter(currentIndex: 3),
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: const Icon(Icons.info, color: Colors.green),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value),
      ),
    );
  }

  Widget _buildOption(
      {required IconData icon,
      required String text,
      required VoidCallback onTap,
      Color? color}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: color ?? Colors.green),
        title: Text(
          text,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: color ?? Colors.black,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 18),
        onTap: onTap,
      ),
    );
  }
}
