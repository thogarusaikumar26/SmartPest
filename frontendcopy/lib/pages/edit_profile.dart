import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smartpest/components/my_button.dart';
import 'package:smartpest/components/my_textfield.dart';

class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic>? userData;
  const EditProfilePage({super.key, this.userData});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final User? user = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _landExtentController;
  late TextEditingController _landTypeController;
  late TextEditingController _cropsGrownController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final data = widget.userData ?? {};
    _nameController = TextEditingController(text: data["name"] ?? "");
    _phoneController = TextEditingController(text: data["phone"] ?? "");
    _landExtentController =
        TextEditingController(text: data["landExtent"]?.toString() ?? "");
    _landTypeController = TextEditingController(text: data["landType"] ?? "");
    _cropsGrownController =
        TextEditingController(text: data["cropsGrown"] ?? "");
  }

  Future<void> _saveProfile() async {
    if (_nameController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _landExtentController.text.isEmpty ||
        _landTypeController.text.isEmpty ||
        _cropsGrownController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all fields")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _firestore.collection("users").doc(user!.uid).update({
        "name": _nameController.text.trim(),
        "phone": _phoneController.text.trim(),
        "landExtent": double.tryParse(_landExtentController.text.trim()) ?? 0,
        "landType": _landTypeController.text.trim(),
        "cropsGrown": _cropsGrownController.text.trim(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully")),
      );
      Navigator.pop(context, true); // Return true to refresh ProfilePage
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update profile: $e")),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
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
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height,
            ),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    // Logo at top
                    // Circular logo with shadow
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/logo.png',
                          height: 100,
                          width: 100,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    MyTextField(
                        controller: _nameController,
                        hintText: 'Name',
                        obscureText: false),
                    const SizedBox(height: 10),
                    MyTextField(
                        controller: _phoneController,
                        hintText: 'Phone Number',
                        obscureText: false,
                        keyboardType: TextInputType.phone),
                    const SizedBox(height: 10),
                    MyTextField(
                        controller: _landExtentController,
                        hintText: 'Land Extent',
                        obscureText: false,
                        keyboardType: TextInputType.number),
                    const SizedBox(height: 10),
                    MyTextField(
                        controller: _landTypeController,
                        hintText: 'Land Type',
                        obscureText: false),
                    const SizedBox(height: 10),
                    MyTextField(
                        controller: _cropsGrownController,
                        hintText: 'Crops Grown',
                        obscureText: false),
                    const SizedBox(height: 20),
                    _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : MyButton(onTap: _saveProfile, text: "Save Changes"),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
