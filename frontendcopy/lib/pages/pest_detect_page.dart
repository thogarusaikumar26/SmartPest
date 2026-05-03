// FULL FINAL CODE — FIXED OVERFLOW + FIXED PROVIDER + SAFE NAVIGATION

import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'pest_result_page.dart';
import '../components/smartpest_footer.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../components/smartpest_appbar.dart';
import '../utils/app_text.dart';

class PestDetectPage extends StatefulWidget {
  @override
  _PestDetectPageState createState() => _PestDetectPageState();
}

class _PestDetectPageState extends State<PestDetectPage> {
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;
  String? _detectionResult;

  // ================= IMAGE PICK =================

  Future<void> _pickImage() async {
    final pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _detectionResult = null;
      });
    }
  }

  Future<void> _captureImage() async {
    final pickedFile =
        await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _detectionResult = null;
      });
    }
  }

  void _retakeImage() {
    setState(() {
      _selectedImage = null;
      _detectionResult = null;
    });
  }

  // ================= UPLOAD =================

  Future<void> _uploadAndDetectPest() async {
    if (_selectedImage == null) return;

    setState(() => _isUploading = true);

    try {
      await _sendToBackend(_selectedImage!);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "${AppText.getByContext(context, "upload_failed")}: $e",
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  Future<void> _sendToBackend(File imageFile) async {
    const String backendUrl =
        "http://192.168.1.5:8000/api/predict/";

    try {
      var request =
          http.MultipartRequest('POST', Uri.parse(backendUrl));

      request.files.add(
        await http.MultipartFile.fromPath(
            'image', imageFile.path),
      );

      var streamedResponse =
          await request.send().timeout(
                const Duration(seconds: 120),
              );

      var response =
          await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        String pestName = data["pest_name"];
        double confidence = data["confidence"];

        String imagePath;
        if (data["image_url"] != null) {
          final fullUrl = data["image_url"] as String;
          final uri = Uri.parse(fullUrl);
          imagePath = uri.path;
        } else {
          imagePath = data["image_path"];
        }

        final uid =
            FirebaseAuth.instance.currentUser?.uid;

        if (uid != null) {
          await FirebaseFirestore.instance
              .collection("users")
              .doc(uid)
              .collection("history")
              .add({
            "pest_name": pestName,
            "confidence": confidence,
            "image_path": imagePath,
            "timestamp":
                FieldValue.serverTimestamp(),
          });
        }

        await FirebaseFirestore.instance
            .collection("global_stats")
            .doc(pestName)
            .set(
          {"count": FieldValue.increment(1)},
          SetOptions(merge: true),
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "${AppText.getByContext(context, "detected_pest")}: "
              "$pestName "
              "(${(confidence * 100).toStringAsFixed(1)}%)",
            ),
          ),
        );

        const String baseUrl =
            "http://192.168.1.5:8000";

        final displayUrl = imagePath.startsWith("http")
            ? imagePath
            : "$baseUrl$imagePath";

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => PestResultPage(
              pestName: pestName,
              confidence: confidence,
              imageUrl: displayUrl,
            ),
          ),
        );
      } else {
        throw Exception("Backend error");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "${AppText.getByContext(context, "failed_send")}: $e",
            ),
          ),
        );
      }
    }
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SmartPestAppBar(
        title:
            AppText.get(context, "pest_detection"),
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
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      constraints.maxHeight,
                ),
                child: Column(
                  children: [

                    // Top Image
                    Container(
                      width: double.infinity,
                      height: MediaQuery.of(context)
                              .size
                              .height *
                          0.3,
                      decoration:
                          const BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage(
                              "assets/images/pest_spray.png"),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),

                    Padding(
                      padding:
                          const EdgeInsets.all(
                              20.0),
                      child: Column(
                        children: [

                          Text(
                            AppText.get(context,
                                "instruction_block"),
                            textAlign:
                                TextAlign.left,
                            style:
                                const TextStyle(
                              fontSize: 16,
                              fontWeight:
                                  FontWeight.bold,
                              color: Color.fromARGB(
                                  255, 1, 42, 2),
                            ),
                          ),

                          const SizedBox(
                              height: 25),

                          _selectedImage == null
                              ? Column(
                                  children: [
                                    _buildCenteredButton(
                                      AppText.get(
                                          context,
                                          "upload_image"),
                                      Icons.upload,
                                      _pickImage,
                                    ),
                                    const SizedBox(
                                        height:
                                            20),
                                    _buildCenteredButton(
                                      AppText.get(
                                          context,
                                          "capture_image"),
                                      Icons
                                          .camera_alt,
                                      _captureImage,
                                    ),
                                  ],
                                )
                              : Column(
                                  children: [
                                    Image.file(
                                      _selectedImage!,
                                      height:
                                          250,
                                      fit: BoxFit
                                          .cover,
                                    ),
                                    const SizedBox(
                                        height:
                                            20),

                                    // 🔥 FIXED ROW OVERFLOW
                                    Row(
                                      children: [
                                        Expanded(
                                          child:
                                              _buildOptionButton(
                                            AppText.get(
                                                context,
                                                "retake"),
                                            Icons
                                                .refresh,
                                            _retakeImage,
                                            isSecondary:
                                                true,
                                          ),
                                        ),
                                        const SizedBox(
                                            width:
                                                10),
                                        Expanded(
                                          child:
                                              _isUploading
                                                  ? SizedBox(
                                                      height:
                                                          55,
                                                      child:
                                                          Center(
                                                        child:
                                                            Lottie.asset(
                                                          "assets/uploading.json",
                                                          height:
                                                              45,
                                                        ),
                                                      ),
                                                    )
                                                  : _buildOptionButton(
                                                      AppText.get(
                                                          context,
                                                          "upload"),
                                                      Icons
                                                          .cloud_upload,
                                                      _uploadAndDetectPest,
                                                    ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar:
          const SmartPestFooter(
              currentIndex: 1),
    );
  }

  // ================= BUTTONS =================

  Widget _buildCenteredButton(
      String text,
      IconData icon,
      VoidCallback onPressed) {
    return FractionallySizedBox(
      widthFactor: 0.8,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon,
            color: const Color.fromARGB(
                255, 2, 45, 7)),
        label: Text(
          text,
          style: const TextStyle(
              fontWeight:
                  FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildOptionButton(
      String text,
      IconData icon,
      VoidCallback onPressed,
      {bool isSecondary = false}) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon,
          color: isSecondary
              ? Colors.black
              : Colors.white),
      label: Text(text),
      style:
          ElevatedButton.styleFrom(
        backgroundColor:
            isSecondary
                ? Colors.grey[300]
                : const Color.fromARGB(
                    255, 1, 65, 12),
      ),
    );
  }
}