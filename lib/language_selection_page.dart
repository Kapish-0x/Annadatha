import 'package:flutter/material.dart';

class LanguageSelectionPage extends StatelessWidget {
  const LanguageSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Languages ki list
    final List<Map<String, String>> languages = [
      {"name": "English", "sub": "English"},
      {"name": "हिन्दी", "sub": "Hindi"},
      {"name": "తెలుగు", "sub": "Telugu"},
      {"name": "मराठी", "sub": "Marathi"},
      {"name": "தமிழ்", "sub": "Tamil"},
      {"name": "ਪੰਜਾਬੀ", "sub": "Punjabi"},
    ];

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            colors: [Colors.green[800]!, Colors.green[400]!],
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 80),
            const Icon(Icons.language, size: 80, color: Colors.white),
            const SizedBox(height: 20),
            const Text(
              "Select Language / भाषा चुनें",
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
                ),
                child: ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: languages.length,
                  itemBuilder: (context, index) {
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.green[100],
                          child: Text(languages[index]['name']![0], style: const TextStyle(color: Colors.green)),
                        ),
                        title: Text(languages[index]['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(languages[index]['sub']!),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          // Yahan tum language save karne ka logic daal sakte ho
                          // Abhi ke liye ye seedha dashboard/login par bhej dega
                          Navigator.pushReplacementNamed(context, '/login'); 
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}