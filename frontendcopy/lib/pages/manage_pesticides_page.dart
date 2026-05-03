import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManagePesticidesPage extends StatefulWidget {
  const ManagePesticidesPage({super.key});

  @override
  State<ManagePesticidesPage> createState() => _ManagePesticidesPageState();
}

class _ManagePesticidesPageState extends State<ManagePesticidesPage> {
  String _searchQuery = "";

  // Add a new pest
  Future<void> _addPest(BuildContext context) async {
    final pestNameController = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Pest"),
        content: TextField(
          controller: pestNameController,
          decoration: const InputDecoration(labelText: "Pest Name"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              if (pestNameController.text.isNotEmpty) {
                await FirebaseFirestore.instance.collection("pesticides").add({
                  "pest_name": pestNameController.text,
                  "pesticides": [],
                  "createdAt": FieldValue.serverTimestamp(),
                });
              }
              Navigator.pop(context);
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  // Add a new pesticide under a pest
  Future<void> _addPesticide(BuildContext context, String docId) async {
    final nameController = TextEditingController();
    final dosageController = TextEditingController();
    final safetyController = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Pesticide"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: "Name")),
              TextField(controller: dosageController, decoration: const InputDecoration(labelText: "Dosage")),
              TextField(controller: safetyController, decoration: const InputDecoration(labelText: "Safety Precautions")),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                final docRef = FirebaseFirestore.instance.collection("pesticides").doc(docId);
                await FirebaseFirestore.instance.runTransaction((transaction) async {
                  final snapshot = await transaction.get(docRef);
                  List<dynamic> list = snapshot["pesticides"] ?? [];
                  list.add({
                    "name": nameController.text,
                    "dosage": dosageController.text,
                    "safety_precautions": safetyController.text,
                  });
                  transaction.update(docRef, {"pesticides": list});
                });
              }
              Navigator.pop(context);
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  // Edit an existing pesticide
  Future<void> _editPesticide(BuildContext context, String docId, int index, Map<String, dynamic> data) async {
    final nameController = TextEditingController(text: data["name"]);
    final dosageController = TextEditingController(text: data["dosage"]);
    final safetyController = TextEditingController(text: data["safety_precautions"]);

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Pesticide"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: "Name")),
              TextField(controller: dosageController, decoration: const InputDecoration(labelText: "Dosage")),
              TextField(controller: safetyController, decoration: const InputDecoration(labelText: "Safety Precautions")),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              final docRef = FirebaseFirestore.instance.collection("pesticides").doc(docId);
              await FirebaseFirestore.instance.runTransaction((transaction) async {
                final snapshot = await transaction.get(docRef);
                List<dynamic> list = snapshot["pesticides"] ?? [];
                list[index] = {
                  "name": nameController.text,
                  "dosage": dosageController.text,
                  "safety_precautions": safetyController.text,
                };
                transaction.update(docRef, {"pesticides": list});
              });
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  // Delete a pesticide
  Future<void> _deletePesticide(String docId, int index) async {
    final docRef = FirebaseFirestore.instance.collection("pesticides").doc(docId);
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      List<dynamic> list = snapshot["pesticides"] ?? [];
      list.removeAt(index);
      transaction.update(docRef, {"pesticides": list});
    });
  }

  // Delete entire pest
  Future<void> _deletePest(String docId) async {
    await FirebaseFirestore.instance.collection("pesticides").doc(docId).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Pesticides"),
        backgroundColor: Colors.green[800],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search pests...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection("pesticides").orderBy("pest_name").snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                final docs = snapshot.data!.docs.where((d) {
                  final name = (d["pest_name"] ?? "").toString().toLowerCase();
                  return name.contains(_searchQuery);
                }).toList();

                return ListView(
                  padding: const EdgeInsets.all(12),
                  children: docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final pestName = data["pest_name"] ?? "Unknown Pest";
                    final pesticides = List<Map<String, dynamic>>.from(data["pesticides"] ?? []);

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ExpansionTile(
                        title: Text(
                          pestName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        children: [
                          ...pesticides.asMap().entries.map((entry) {
                            final index = entry.key;
                            final p = entry.value;
                            return ListTile(
                              title: Text(p["name"] ?? "Unnamed"),
                              subtitle: Text("Dosage: ${p["dosage"]}\nSafety: ${p["safety_precautions"]}"),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () => _editPesticide(context, doc.id, index, p),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deletePesticide(doc.id, index),
                                  ),
                                ],
                              ),
                            );
                          }),
                          Padding(
                            padding: const EdgeInsets.only(left: 16, bottom: 10),
                            child: Row(
                              children: [
                                ElevatedButton.icon(
                                  icon: const Icon(Icons.add, size: 18),
                                  label: const Text("Add Pesticide"),
                                  onPressed: () => _addPesticide(context, doc.id),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700]),
                                ),
                                const SizedBox(width: 10),
                                TextButton.icon(
                                  icon: const Icon(Icons.delete_forever, color: Colors.red),
                                  label: const Text("Delete Pest", style: TextStyle(color: Colors.red)),
                                  onPressed: () => _deletePest(doc.id),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addPest(context),
        backgroundColor: Colors.green[700],
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
