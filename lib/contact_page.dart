import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart'; // Add this import
import 'utils.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("contact_us").tr(), // Translated
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => launchPhone("+919876543210"),
              child: Text(
                "📞 ${'phone'.tr()}: +91 9876543210", // Translated
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.blue),
              ),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => launchEmail("testmail123@gmail.com"),
              child: Text(
                "✉️ ${'email'.tr()}: testmail123@gmail.com", // Translated
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.blue),
              ),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => launchMap("Hyderabad, India"),
              child: Text(
                "🏢 ${'address'.tr()}: Hyderabad, India", // Translated
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.blue),
              ),
            ),
          ],
        ),
      ),
    );
  }
}