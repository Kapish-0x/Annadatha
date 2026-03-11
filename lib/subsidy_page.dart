import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class SubsidyPage extends StatelessWidget {
  const SubsidyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> subsidies = [
      {
        "title": "sub_machinery_title".tr(),
        "percent": "40% - 80%",
        "icon": Icons.agriculture,
        "color": Colors.orange,
        "items": "sub_machinery_items".tr()
      },
      {
        "title": "sub_solar_title".tr(),
        "percent": "90%",
        "icon": Icons.solar_power,
        "color": Colors.blue,
        "items": "sub_solar_items".tr()
      },
      {
        "title": "sub_seeds_title".tr(),
        "percent": "50%",
        "icon": Icons.grass,
        "color": Colors.green,
        "items": "sub_seeds_items".tr()
      },
      {
        "title": "sub_irrigation_title".tr(),
        "percent": "75% - 90%",
        "icon": Icons.water_drop,
        "color": Colors.cyan,
        "items": "sub_irrigation_items".tr()
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text("subsidies".tr()),
        backgroundColor: Colors.teal[700],
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: subsidies.length,
        itemBuilder: (context, index) {
          final item = subsidies[index];
          return Card(
            elevation: 4,
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: item['color'].withOpacity(0.1),
                        child: Icon(item['icon'], color: item['color']),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item['title'],
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green[700],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          item['percent'],
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Text(
                    "items_covered".tr(),
                    style: TextStyle(fontSize: 14, color: Colors.grey[600], fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item['items'],
                    style: const TextStyle(fontSize: 15, height: 1.4),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}