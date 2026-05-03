import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UploadAllDataPage extends StatefulWidget {
  const UploadAllDataPage({super.key});

  @override
  State<UploadAllDataPage> createState() => _UploadAllDataPageState();
}

class _UploadAllDataPageState extends State<UploadAllDataPage> {
  bool _isUploading = false;
  String _status = "Press button to upload all data";

  Future<void> _uploadAllData() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _status = "You must be logged in to upload data!";
      });
      return;
    }

    setState(() {
      _isUploading = true;
      _status = "Uploading data...";
    });

    try {
      final pestCollection = FirebaseFirestore.instance.collection('pests');
      final pesticidesCollection = FirebaseFirestore.instance.collection('pesticides');

      // --- Upload Pest Data ---
      final String pestJson =
          await rootBundle.loadString('assets/pest_description.json');
      final List<dynamic> pestList = jsonDecode(pestJson);

      for (var pest in pestList) {
        if (pest is Map<String, dynamic>) {
          await pestCollection.doc(pest["pest_name"]).set({
            "pest_name": pest["pest_name"] ?? "",
            "description": pest["description"] ?? "",
            "createdAt": FieldValue.serverTimestamp(),
          });
        }
      }

      // --- Upload Pesticides Data ---
      final String pesticidesJson =
          await rootBundle.loadString('assets/pesticides_info.json');
      final List<dynamic> pesticidesList = jsonDecode(pesticidesJson);

      for (var pestEntry in pesticidesList) {
        final String pestName = pestEntry["pest_name"] ?? "";
        final List<dynamic> pesticides = pestEntry["pesticides"] ?? [];

        for (var p in pesticides) {
          await pesticidesCollection.add({
            "pest_name": pestName,
            "name": p["name"] ?? "",
            "dosage": p["dosage"] ?? "",
            "safety_precautions": p["safety_precautions"] ?? "",
            "createdAt": FieldValue.serverTimestamp(),
          });
        }
      }

      setState(() {
        _status = "All pest & pesticide data uploaded successfully!";
      });
    } catch (e) {
      setState(() {
        _status = "Failed to upload: $e";
      });
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Upload All Data"),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 1, 65, 12),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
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
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud_upload, size: 100, color: Colors.green[900]),
                const SizedBox(height: 20),
                Text(
                  _status,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),
                _isUploading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : ElevatedButton(
                        onPressed: _uploadAllData,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[700],
                          padding: const EdgeInsets.symmetric(
                              vertical: 15, horizontal: 40),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "Upload All Data",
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
}
