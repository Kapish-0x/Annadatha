import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:easy_localization/easy_localization.dart';

class SchemesPage extends StatefulWidget {
  const SchemesPage({super.key});

  @override
  State<SchemesPage> createState() => _SchemesPageState();
}

class _SchemesPageState extends State<SchemesPage> {
  String query = "";
  List<Map<String, String>> get schemes => [
        {
          "title": "pm_kisan_title".tr(),
          "desc": "pm_kisan_desc".tr(),
          "details": "pm_kisan_det".tr(),
          "url": "https://pmkisan.gov.in/"
        },
        {
          "title": "fasal_bima_title".tr(),
          "desc": "fasal_bima_desc".tr(),
          "details": "fasal_bima_det".tr(),
          "url": "https://pmfby.gov.in/"
        },
        {
          "title": "kcc_title".tr(),
          "desc": "kcc_desc".tr(),
          "details": "kcc_det".tr(),
          "url": "https://www.myscheme.gov.in/schemes/kcc"
        },
        {
          "title": "kusum_title".tr(),
          "desc": "kusum_desc".tr(),
          "details": "kusum_det".tr(),
          "url": "https://pmkusum.mnre.gov.in/"
        },
        {
          "title": "smam_title".tr(),
          "desc": "smam_desc".tr(),
          "details": "smam_det".tr(),
          "url": "https://agrimachinery.nic.in/"
        },
        {
          "title": "soil_card_title".tr(),
          "desc": "soil_card_desc".tr(),
          "details": "soil_card_det".tr(),
          "url": "https://soilhealth.dac.gov.in/"
        },
      ];

  @override
  Widget build(BuildContext context) {
    final filteredSchemes = schemes.where((scheme) {
      final title = scheme["title"]!.toLowerCase();
      final desc = scheme["desc"]!.toLowerCase();
      return title.contains(query.toLowerCase()) || desc.contains(query.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text("schemes_app_bar".tr(), style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 🔍 Search Bar
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: "search_schemes".tr(),
                prefixIcon: const Icon(Icons.search, color: Colors.green),
                filled: true,
                fillColor: Colors.green[50],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) => setState(() => query = value),
            ),
          ),

          // 📋 List
          Expanded(
            child: filteredSchemes.isEmpty
                ? Center(child: Text("no_schemes".tr()))
                : ListView.builder(
                    itemCount: filteredSchemes.length,
                    itemBuilder: (context, index) {
                      final scheme = filteredSchemes[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 3,
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: CircleAvatar(
                            backgroundColor: Colors.green[100],
                            child: const Icon(Icons.agriculture, color: Colors.green),
                          ),
                          title: Text(
                            scheme["title"]!,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(scheme["desc"]!),
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => SchemeDetailsPage(scheme: scheme),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// 📄 Details Page
class SchemeDetailsPage extends StatelessWidget {
  final Map<String, String> scheme;
  const SchemeDetailsPage({super.key, required this.scheme});

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) throw 'Could not launch $url';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(scheme["title"]!),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              scheme["title"]!,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 10),
            Text(
              scheme["desc"]!,
              style: TextStyle(fontSize: 18, fontStyle: FontStyle.italic, color: Colors.grey[700]),
            ),
            const Divider(height: 40, thickness: 1.5),
            Text("key_details".tr(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Text(
                scheme["details"]!,
                style: const TextStyle(fontSize: 16, height: 1.6),
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: () => _launchURL(scheme["url"]!),
                icon: const Icon(Icons.open_in_new),
                label: Text("apply_portal".tr(), style: const TextStyle(fontSize: 18)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}