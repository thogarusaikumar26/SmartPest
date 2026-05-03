import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'pest_result_page.dart';
import 'analytics_page.dart';
import '../components/smartpest_footer.dart';
import 'home_page.dart';

class HistoryPage extends StatelessWidget {
  final uid = FirebaseAuth.instance.currentUser!.uid;

 
  static const String baseUrl = "http://192.168.1.5:8000";

  Future<void> _clearHistory() async {
    final batch = FirebaseFirestore.instance.batch();
    final historyRef = FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .collection("history");

    final snapshots = await historyRef.get();
    for (var doc in snapshots.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<void> _deleteSpecificPrediction(BuildContext context, String docId) async {
    try {
      await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .collection("history")
          .doc(docId)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Prediction deleted")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to delete: $e")),
      );
    }
  }

  void _showDeleteDialog(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Prediction"),
        content: const Text("Are you sure you want to delete this prediction?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteSpecificPrediction(context, docId);
            },
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 49, 97, 49),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomePage()),
            );
          },
        ),
        title: const Text(
          "Detection History",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart, color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AnalyticsPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.white),
            onPressed: () async {
              await _clearHistory();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("History cleared")),
              );
            },
          ),
        ],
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
              .orderBy("timestamp", descending: true)
              .snapshots(),

          builder: (context, snapshot) {
            // ✅ While loading
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(color: Colors.white));
            }

            // ✅ If no data OR data empty → Show Lottie
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Lottie.asset("assets/empty.json", height: 180),
                    const SizedBox(height: 10),
                    const Text(
                      "No Detection History Yet",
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

            // ✅ Show list if data exists
            return ListView.builder(
              padding: const EdgeInsets.all(18),
              itemCount: docs.length,
              itemBuilder: (context, i) {
                final doc = docs[i];
                final data = doc.data() as Map<String, dynamic>;

                // ✅ Determine correct image URL (supports both formats)
                final String rawUrl = data["image_url"] ?? data["image_path"] ?? "";
                final String displayUrl =
                    rawUrl.startsWith("http") ? rawUrl : "$baseUrl$rawUrl";

                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PestResultPage(
                        pestName: data["pest_name"],
                        confidence: data["confidence"],
                        imageUrl: displayUrl,
                      ),
                    ),
                  ),

                  // ✅ New long-press delete feature
                  onLongPress: () {
                    _showDeleteDialog(context, doc.id);
                  },

                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.green.shade900, width: 1.2),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            displayUrl,
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 70,
                                height: 70,
                                color: Colors.grey[300],
                                child: const Icon(Icons.broken_image, color: Colors.grey),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 14),

                        Expanded(
                          child: Text(
                            data["pest_name"]
                                .toString()
                                .replaceAll("_", " ")
                                .toUpperCase(),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 1, 40, 1),
                            ),
                          ),
                        ),

                       
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),

      bottomNavigationBar: const SmartPestFooter(currentIndex: 2),
    );
  }
}
