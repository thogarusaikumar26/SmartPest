import 'package:flutter/material.dart';
import 'package:smartpest/components/smartpest_footer.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("About SmartPest"),
        centerTitle: true,
        backgroundColor: Color.fromARGB(255, 49, 97, 49),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color.fromARGB(255, 139, 178, 133), Color.fromARGB(255, 49, 97, 49)], // light green gradient
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Welcome to SmartPest!",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 1, 41, 2),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "SmartPest is an intelligent pest detection and management system "
                "designed to help farmers and gardeners identify crop pests "
                "quickly and effectively. Using advanced AI models and real-time "
                "data, SmartPest provides accurate pest detection, information "
                "about affected crops, recommended pesticides with safe dosages, "
                "and preventive measures.",
                style: TextStyle(fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 20),
              const Text(
                "Key Features:",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              const Text("• AI-powered pest detection from crop images",
                  style: TextStyle(fontSize: 16)),
              const Text("• Detailed pest information & safety precautions",
                  style: TextStyle(fontSize: 16)),
              const Text("• Easy-to-use mobile interface",
                  style: TextStyle(fontSize: 16)),
              const SizedBox(height: 20),
              const Text(
                "Our Mission:",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "To empower farmers with AI-driven tools that reduce crop losses, "
                "optimize pesticide usage, and promote sustainable farming.",
                style: TextStyle(fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 100)
            ],
          ),
        ),
      ),
      bottomNavigationBar: const SmartPestFooter(currentIndex: 2),
    );
  }
}