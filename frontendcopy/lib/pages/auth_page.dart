import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smartpest/pages/description_page.dart';
import 'package:smartpest/pages/home_page.dart';
import 'package:smartpest/pages/admin_dashboard.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // 1️⃣ Still waiting for auth state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2️⃣ User not logged in
          if (!snapshot.hasData || snapshot.data == null) {
            return DescriptionPage();
          }

          // 3️⃣ User logged in, fetch Firestore document
          User user = snapshot.data!;
          return FutureBuilder<DocumentSnapshot>(
            future:
                FirebaseFirestore.instance.collection("users").doc(user.uid).get(),
            builder: (context, userSnapshot) {
              // 3a️⃣ Still loading user document
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              // 3b️⃣ User document not found
              if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
                return DescriptionPage();
              }

              // 3c️⃣ User document exists, read userType
              var userData = userSnapshot.data!;
              String userType = userData["userType"] ?? "user";

              // 4️⃣ Redirect based on userType
              if (userType == "admin") {
                return AdminDashboard();
              } else {
                return HomePage();
              }
            },
          );
        },
      ),
    );
  }
}
