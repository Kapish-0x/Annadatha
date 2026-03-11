import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:aa/Buy_page.dart';
import 'package:aa/Sell_page.dart';
import 'package:aa/Weather_page.dart';
import 'package:aa/Market_page.dart';
import 'package:aa/Crop_Page.dart';
import 'package:aa/pest_detection.dart';
import 'package:aa/Scheme_page.dart';
import 'package:aa/Support_page.dart';
import 'package:aa/subsidy_page.dart';
import 'package:aa/smart_calendar.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  Map<String, dynamic>? userData;
  bool _isProfileLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        final data = await Supabase.instance.client
            .from('profiles')
            .select()
            .eq('id', user.id)
            .single();
        
        setState(() {
          userData = data;
          _isProfileLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching user data: $e");
      setState(() => _isProfileLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color surfaceGrey = Color(0xFFF8FAF9);

    return Scaffold(
      backgroundColor: surfaceGrey,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        automaticallyImplyLeading: false,
        title: Text(
          "app_title".tr(),
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: () => _showUserProfile(context),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFF1B5E20),
                child: _isProfileLoading 
                  ? const SizedBox(width: 10, height: 10, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.person, size: 20, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader("${"greeting".tr()}, ${userData?['full_name']?.split(' ')[0] ?? 'Farmer'}"),
            const SizedBox(height: 20),

            _buildSectionTitle("essentials".tr()),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _buildHeroCard(
                    context,
                    Icons.wb_cloudy_rounded,
                    "weather".tr(),
                    const Color(0xFFE3F2FD),
                    const Color(0xFF1976D2),
                    onTap: () => _navigate(context, const WeatherPage()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: Column(
                    children: [
                      _buildMiniCard(context, Icons.currency_rupee, "market".tr(), const Color(0xFFFFF3E0), Colors.orange,
                        onTap: () => _navigate(context, const MarketPricesPage())),
                      const SizedBox(height: 12),
                      _buildMiniCard(context, Icons.agriculture, "crop".tr(), const Color(0xFFE8F5E9), Colors.green,
                        onTap: () => _navigate(context, const CropInfoPage())),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            _buildSectionTitle("tools".tr()),
            const SizedBox(height: 12),
            _buildSquareGrid([
              _buildModernToolCard(context, LucideIcons.bug, "pest_detection".tr(), Colors.redAccent,
                onTap: () => _navigate(context, const PestDetectionPage())),
              _buildModernToolCard(context, LucideIcons.calendar, "Smart_Calendar".tr(), Colors.amber,
                onTap: () => _navigate(context, const SmartCalendarPage()),
              ),
            ]),

            const SizedBox(height: 25),

            _buildSectionTitle("Schemes & Support".tr()),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildHorizontalCard(context, Icons.policy, "schemes".tr(), Colors.indigo,
                      onTap: () => _navigate(context, const SchemesPage())),
                  _buildHorizontalCard(context, Icons.assignment, "subsidies".tr(), Colors.teal,
                      onTap: () => _navigate(context, const SubsidyPage())),
                  _buildHorizontalCard(context, Icons.support_agent, "support".tr(), Colors.blueGrey,
                      onTap: () => _navigate(context, const SupportPage())),
                ],
              ),
            ),

            const SizedBox(height: 25),

            _buildSectionTitle("marketplace".tr()),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _navigate(context, const BuyPage()),
                    child: _buildActionCard(Icons.shopping_bag, "buy".tr(), Colors.deepPurple),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _navigate(context, const SellPage()),
                    child: _buildActionCard(Icons.sell, "sell".tr(), Colors.pinkAccent),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
  void _showUserProfile(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 45,
              backgroundColor: Color(0xFFE8F5E9),
              child: Icon(Icons.person, size: 50, color: Color(0xFF1B5E20)),
            ),
            const SizedBox(height: 15),
            Text(userData?['full_name'] ?? "Farmer", 
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
            const Text("Krishi Mitra Member", style: TextStyle(color: Colors.grey, fontSize: 12)),
            const Divider(height: 30),
            _buildProfileRow(Icons.location_on_outlined, "Location", userData?['location'] ?? "Not Set"),
            _buildProfileRow(Icons.landscape_outlined, "Farm Size", userData?['farm_size'] ?? "N/A"),
            _buildProfileRow(Icons.grass_outlined, "Main Crop", userData?['primary_crop'] ?? "N/A"),
            _buildProfileRow(Icons.star_outline, "Experience", userData?['experience'] ?? "N/A"),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text("Done", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildProfileRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 22, color: const Color(0xFF1B5E20)),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(String text) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Color(0xFF1B5E20))),
        const SizedBox(height: 4),
        Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(2))),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title.toUpperCase(), style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.grey[600]));
  }

  Widget _buildHeroCard(BuildContext context, IconData icon, String label, Color bg, Color iconCol, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 160,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(24)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, size: 40, color: iconCol),
            Text(label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: iconCol.withOpacity(0.8))),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniCard(BuildContext context, IconData icon, String label, Color bg, Color iconCol, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 74,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18)),
        child: Row(
          children: [
            Icon(icon, size: 24, color: iconCol),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
          ],
        ),
      ),
    );
  }

  Widget _buildModernToolCard(BuildContext context, IconData icon, String label, Color color, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))
        ]),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildSquareGrid(List<Widget> children) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: children.length == 2 ? 2 : 3, // Adjust layout for 2 items
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: children,
    );
  }

  Widget _buildHorizontalCard(BuildContext context, IconData icon, String label, Color color, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [color.withOpacity(0.8), color]),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13))),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(IconData icon, String label, Color col) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(border: Border.all(color: col.withOpacity(0.2)), borderRadius: BorderRadius.circular(20), color: col.withOpacity(0.05)),
      child: Column(
        children: [
          Icon(icon, color: col),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: col, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _navigate(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }
}