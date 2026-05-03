import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManagePestsPage extends StatefulWidget {
const ManagePestsPage({super.key});

@override
State<ManagePestsPage> createState() => _ManagePestsPageState();
}

class _ManagePestsPageState extends State<ManagePestsPage> {
String _searchQuery = "";

Future<void> _addPest(BuildContext context) async {
final nameController = TextEditingController();
final descController = TextEditingController();

await showDialog(
  context: context,
  builder: (_) => AlertDialog(
    title: const Text("Add Pest"),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(controller: nameController, decoration: const InputDecoration(labelText: "Pest Name")),
        TextField(controller: descController, decoration: const InputDecoration(labelText: "Description")),
      ],
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
      ElevatedButton(
        onPressed: () async {
          if (nameController.text.isNotEmpty) {
            await FirebaseFirestore.instance.collection("pests").doc(nameController.text).set({
              "pest_name": nameController.text,
              "description": descController.text,
              "createdAt": FieldValue.serverTimestamp(),
            });
          }
          Navigator.pop(context);
        },
        child: const Text("Add"),
      )
    ],
  ),
);


}

Future<void> _editPest(BuildContext context, DocumentSnapshot doc) async {
final nameController = TextEditingController(text: doc["pest_name"]);
final descController = TextEditingController(text: doc["description"]);

await showDialog(
  context: context,
  builder: (_) => AlertDialog(
    title: const Text("Edit Pest"),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(controller: nameController, decoration: const InputDecoration(labelText: "Pest Name")),
        TextField(controller: descController, decoration: const InputDecoration(labelText: "Description")),
      ],
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
      ElevatedButton(
        onPressed: () async {
          await FirebaseFirestore.instance.collection("pests").doc(doc.id).update({
            "pest_name": nameController.text,
            "description": descController.text,
          });
          Navigator.pop(context);
        },
        child: const Text("Save"),
      )
    ],
  ),
);

}

Future<void> _deletePest(DocumentSnapshot doc) async {
await FirebaseFirestore.instance.collection("pests").doc(doc.id).delete();
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: const Text("Manage Pests"),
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
stream: FirebaseFirestore.instance.collection("pests").snapshots(),
builder: (context, snapshot) {
if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
final pests = snapshot.data!.docs.where((doc) {
return doc["pest_name"].toString().toLowerCase().contains(_searchQuery);
}).toList();
return ListView.builder(
itemCount: pests.length,
itemBuilder: (context, index) {
final doc = pests[index];
return Card(
margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
child: ListTile(
title: Text(doc["pest_name"]),
subtitle: Text(doc["description"]),
trailing: Row(
mainAxisSize: MainAxisSize.min,
children: [
IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _editPest(context, doc)),
IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deletePest(doc)),
],
),
),
);
},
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
