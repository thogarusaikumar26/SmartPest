import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:fl_chart/fl_chart.dart';

class AnalyticsPage extends StatelessWidget {
  final uid = FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pest Analytics", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color.fromARGB(255, 49, 97, 49),
        centerTitle: true,
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 139, 178, 133),
              Color.fromARGB(255, 49, 97, 49)
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection("users")
              .doc(uid)
              .collection("history")
              .snapshots(),

          builder: (context, snapshot) {

            // ✅ Show loading spinner while connecting
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }

            // ✅ No data OR empty → Show Lottie
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Lottie.asset("assets/empty.json", height: 180),
                    const SizedBox(height: 10),
                    const Text(
                      "No Analytics Yet",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }

            final docs = snapshot.data!.docs;

            // ✅ Count occurrences of each detected pest
            Map<String, int> counts = {};
            for (var doc in docs) {
              final pest = (doc["pest_name"] as String).replaceAll("_", " ");
              counts[pest] = (counts[pest] ?? 0) + 1;
            }

            // ✅ Prepare Pie Chart sections
            final sections = counts.entries.map((e) {
              return PieChartSectionData(
                value: e.value.toDouble(),
                title: e.key.toUpperCase(),
                color: Colors.primaries[
                    counts.keys.toList().indexOf(e.key) % Colors.primaries.length
                ],
                radius: 70,
                titleStyle: const TextStyle(
                  fontSize: 11,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              );
            }).toList();

            // ✅ Show analytics pie chart
            return Center(
              child: PieChart(
                PieChartData(
                  centerSpaceRadius: 42,
                  sectionsSpace: 3,
                  sections: sections,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
