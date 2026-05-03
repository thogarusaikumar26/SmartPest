import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AdminDashboard extends StatefulWidget {
@override
_AdminDashboardState createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
String adminName = "Admin"; // Default value

@override
void initState() {
super.initState();
_fetchAdminName();
}

void _fetchAdminName() async {
User? user = FirebaseAuth.instance.currentUser;
if (user != null) {
DocumentSnapshot userDoc =
await FirebaseFirestore.instance.collection("users").doc(user.uid).get();
if (userDoc.exists) {
setState(() {
adminName = userDoc["name"] ?? "Admin";
});
}
}
}

void _logout(BuildContext context) async {
await FirebaseAuth.instance.signOut();
Navigator.pushReplacementNamed(context, "/login");
}

@override
Widget build(BuildContext context) {
return Scaffold(
body: Container(
width: double.infinity,
height: double.infinity,
decoration: const BoxDecoration(
gradient: LinearGradient(
colors: [Color(0xFF4CAF50), Color(0xFF087F23)],
begin: Alignment.topCenter,
end: Alignment.bottomCenter,
),
),
child: SafeArea(
child: SingleChildScrollView(
padding: const EdgeInsets.all(20),
child: Column(
crossAxisAlignment: CrossAxisAlignment.center,
children: [
// Circular logo at top
Container(
margin: const EdgeInsets.only(top: 20, bottom: 20),
child: ClipOval(
child: Image.asset(
'assets/images/logo.png',
height: 100,
width: 100,
fit: BoxFit.cover,
),
),
),
            Text(
              "Welcome, $adminName!",
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 30),

            // Dashboard Options
            _buildDashboardCard(
              context,
              "Manage Users",
              Icons.person,
              "/user-management",
            ),
            _buildDashboardCard(
              context,
              "Manage Feedback",
              Icons.feedback,
              "/manage-feedback",
            ),
            _buildDashboardCard(
              context,
              "Manage Pests",
              Icons.bug_report,
              "/manage-pests",
            ),
            _buildDashboardCard(
              context,
              "Manage Pesticides",
              Icons.science,
              "/manage-pesticides",
            ),
            _buildDashboardCard(
              context,
              "Upload All Data",
              Icons.upload,
              "/upload-all-data",
            ),

            const SizedBox(height: 30),

            // Logout Button
            ElevatedButton.icon(
              onPressed: () => _logout(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                padding: const EdgeInsets.symmetric(
                    vertical: 15, horizontal: 25),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.logout, color: Colors.white),
              label: const Text(
                "Logout",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);

}

Widget _buildDashboardCard(
BuildContext context, String text, IconData icon, String route) {
return GestureDetector(
onTap: () => Navigator.pushNamed(context, route),
child: Container(
margin: const EdgeInsets.symmetric(vertical: 12),
padding: const EdgeInsets.all(18),
decoration: BoxDecoration(
color: Colors.white.withOpacity(0.9),
borderRadius: BorderRadius.circular(16),
boxShadow: [
BoxShadow(
color: Colors.black26,
blurRadius: 8,
offset: Offset(0, 4),
),
],
),
child: Row(
children: [
Icon(icon, color: Colors.green[700], size: 28),
const SizedBox(width: 15),
Text(
text,
style: TextStyle(
fontSize: 18,
fontWeight: FontWeight.w600,
color: Colors.green[900],
),
),
],
),
),
);
}
}
