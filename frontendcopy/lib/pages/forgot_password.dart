import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _newPassController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();

  String? mobileNumber;
  bool otpSent = false;
  bool isVerifying = false;

  Future<void> fetchMobileNumber() async {
    String username = _usernameController.text.trim();
    final snapshot = await FirebaseFirestore.instance
        .collection("users")
        .where("name", isEqualTo: username)
        .get();

    if (snapshot.docs.isNotEmpty) {
      mobileNumber = snapshot.docs.first["phone"];
    } else {
      mobileNumber = null;
    }
  }

  Future<void> sendOTP() async {
    await fetchMobileNumber();

    if (mobileNumber == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not found!")),
      );
      return;
    }

    final response = await http.post(
      Uri.parse("https://your-backend-url.com/api/send-otp/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"phone": mobileNumber}),
    );

    if (response.statusCode == 200) {
      setState(() => otpSent = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("OTP sent successfully!")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to send OTP.")),
      );
    }
  }

  Future<void> verifyOTPAndResetPassword() async {
    if (_newPassController.text != _confirmPassController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Passwords do not match!")),
      );
      return;
    }

    setState(() => isVerifying = true);

    final response = await http.post(
      Uri.parse("https://your-backend-url.com/api/verify-otp-reset-password/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "phone": mobileNumber,
        "otp": _otpController.text.trim(),
        "new_password": _newPassController.text.trim(),
      }),
    );

    setState(() => isVerifying = false);

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password reset successfully!")),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("OTP verification failed!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reset Password"),
        backgroundColor: Colors.green[800],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildField(_usernameController, "Username"),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: sendOTP,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[800],
                ),
                child: const Text("Send OTP"),
              ),
              if (otpSent) ...[
                const SizedBox(height: 20),
                _buildField(_otpController, "Enter OTP"),
                const SizedBox(height: 16),
                _buildField(_newPassController, "New Password", obscure: true),
                const SizedBox(height: 16),
                _buildField(_confirmPassController, "Confirm Password", obscure: true),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: isVerifying ? null : verifyOTPAndResetPassword,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[800],
                  ),
                  child: isVerifying
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Reset Password"),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController controller, String label,
      {bool obscure = false}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
