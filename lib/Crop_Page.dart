import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:lucide_icons/lucide_icons.dart';

class CropInfoPage extends StatelessWidget {
  const CropInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    // List using Translation Keys
    final List<Map<String, dynamic>> crops = [
      {
        "id": "wheat",
        "icon": "🌾",
        "color": Colors.orange.shade100,
      },
      {
        "id": "rice",
        "icon": "🍚",
        "color": Colors.blue.shade100,
      },
      {
        "id": "cotton",
        "icon": "☁️",
        "color": Colors.grey.shade200,
      },
      {
        "id": "sugarcane",
        "icon": "🎋",
        "color": Colors.green.shade100,
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120.0,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.green[700],
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              title: Text(
                "crop_info_title".tr(),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.green.shade800, Colors.green.shade500],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _buildCropCard(context, crops[index]),
                childCount: crops.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCropCard(BuildContext context, Map<String, dynamic> crop) {
    String id = crop['id'];
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => _showCropDetails(context, crop),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  height: 70, width: 70,
                  decoration: BoxDecoration(color: crop['color'], borderRadius: BorderRadius.circular(20)),
                  alignment: Alignment.center,
                  child: Text(crop['icon'], style: const TextStyle(fontSize: 35)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("${id}_name".tr(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32))),
                      const SizedBox(height: 4),
                      Text("${id}_desc".tr(), maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                    ],
                  ),
                ),
                Icon(LucideIcons.chevronRight, color: Colors.grey.shade400),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCropDetails(BuildContext context, Map<String, dynamic> crop) {
    String id = crop['id'];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 20),
            Row(
              children: [
                Text(crop['icon'], style: const TextStyle(fontSize: 40)),
                const SizedBox(width: 15),
                Text("${id}_name".tr(), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                children: [
                  _buildDetailSection(LucideIcons.info, "desc_label".tr(), "${id}_desc".tr()),
                  _buildDetailGrid(id),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailGrid(String id) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildInfoTile(LucideIcons.calendar, "season_label".tr(), "${id}_season".tr()),
        _buildInfoTile(LucideIcons.droplets, "water_label".tr(), "${id}_water".tr()),
        _buildInfoTile(LucideIcons.thermometerSnowflake, "temp_label".tr(), "${id}_temp".tr()),
        _buildInfoTile(LucideIcons.mountain, "soil_label".tr(), "${id}_soil".tr()),
        _buildInfoTile(LucideIcons.sprout, "harvest_label".tr(), "${id}_harvest".tr()),
      ],
    );
  }

  Widget _buildDetailSection(IconData icon, String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Icon(icon, size: 18, color: Colors.green[700]), const SizedBox(width: 8), Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green[700]))]),
          const SizedBox(height: 8),
          Text(content, style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.green.shade100)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: Colors.green.shade800),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 11, color: Colors.green.shade900, fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}