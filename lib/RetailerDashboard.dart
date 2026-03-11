import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart'; 
import 'package:supabase_flutter/supabase_flutter.dart'; // 👈 Supabase Added
import 'dart:io';

class RetailerDashboard extends StatefulWidget {
  const RetailerDashboard({super.key});

  @override
  State<RetailerDashboard> createState() => _RetailerDashboardState();
}

class _RetailerDashboardState extends State<RetailerDashboard> {
  int _selectedIndex = 0;
  static const Color primaryGreen = Color(0xFF1B5E20);

  // --- DATABASE DATA ---
  Map<String, dynamic>? retailerData;
  bool _isLoadingProfile = true;

  @override
  void initState() {
    super.initState();
    _fetchRetailerData(); // Load data on start
  }

  // 🔥 Fetch Retailer Info from Supabase
  Future<void> _fetchRetailerData() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        final data = await Supabase.instance.client
            .from('profiles')
            .select()
            .eq('id', user.id)
            .single();
        
        setState(() {
          retailerData = data;
          _isLoadingProfile = false;
        });
      }
    } catch (e) {
      debugPrint("Retailer Data Error: $e");
      setState(() => _isLoadingProfile = false);
    }
  }

  List<Map<String, dynamic>> myItems = [
    {"name": "Organic Fertilizer", "price": "₹850", "stock": "15 Units", "icon": Icons.eco},
    {"name": "Hybrid Wheat Seeds", "price": "₹1200", "stock": "40 Bags", "icon": Icons.grass},
    {"name": "DAP Fertilizer", "price": "₹1400", "stock": "10 Bags", "icon": Icons.science},
  ];

  Future<void> _makeAction(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Could not launch $url")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(retailerData?['shop_name'] ?? "Annadatha Business", 
            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        actions: [_buildProfileIcon(), const SizedBox(width: 15)],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [_buildHomeTab(), _buildInventoryTab(), _buildStatsTab(), _buildHelplineTab()],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: primaryGreen,
        items: const [
          BottomNavigationBarItem(icon: Icon(LucideIcons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(LucideIcons.package), label: "Inventory"),
          BottomNavigationBarItem(icon: Icon(LucideIcons.barChart3), label: "Stats"),
          BottomNavigationBarItem(icon: Icon(LucideIcons.helpCircle), label: "Help"),
        ],
      ),
      floatingActionButton: _selectedIndex == 1 
          ? FloatingActionButton.extended(
              onPressed: () => _showAddItemSheet(context),
              backgroundColor: primaryGreen,
              label: const Text("Add Product", style: TextStyle(color: Colors.white)),
              icon: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  // --- TAB 1: HOME ---
  Widget _buildHomeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRevenueCard(),
          const SizedBox(height: 25),
          _buildSectionHeader("Best Selling Products"),
          const SizedBox(height: 15),
          SizedBox(
            height: 170,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: myItems.length,
              itemBuilder: (context, index) => _buildBestSellerCard(myItems[index]),
            ),
          ),
          const SizedBox(height: 25),
          _buildSectionHeader("Recent Updates"),
          _buildActivityItem("Order #1024", "Farmer Vikas bought 2 Bags Seeds", "10m ago"),
          _buildActivityItem("Payment Received", "₹2,400 credited to wallet", "1h ago"),
        ],
      ),
    );
  }

  // --- TAB 2: INVENTORY ---
  Widget _buildInventoryTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: myItems.length,
      itemBuilder: (context, index) => _buildProductCard(myItems[index]),
    );
  }

  // --- TAB 3: STATS ---
  Widget _buildStatsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader("Performance Overview"),
          const SizedBox(height: 15),
          _buildGraph(primaryGreen),
          const SizedBox(height: 25),
          _buildSectionHeader("Customer Satisfaction"),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey[200]!)),
            child: Row(
              children: [
                Column(
                  children: [
                    const Text("4.8", style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: primaryGreen)),
                    Row(children: List.generate(5, (i) => Icon(Icons.star, color: Colors.orange, size: 16))),
                    const Text("1.2k Ratings", style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
                const VerticalDivider(width: 40),
                Expanded(
                  child: Column(
                    children: [
                      _buildRatingBar("5 star", 0.8),
                      _buildRatingBar("4 star", 0.15),
                      _buildRatingBar("3 star", 0.05),
                    ],
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 25),
          _buildStatTile("Net Profit", "₹42,000", LucideIcons.trendingUp),
          _buildStatTile("Top Category", "Fertilizers", LucideIcons.layers),
        ],
      ),
    );
  }

  // --- TAB 4: HELPLINE ---
  Widget _buildHelplineTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(LucideIcons.headphones, size: 80, color: primaryGreen),
            const SizedBox(height: 20),
            const Text("Retailer Support", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            _buildActionTile("Call Helpdesk", "+91 800-555-0199", Icons.call, "tel:+918005550199"),
            const SizedBox(height: 15),
            _buildActionTile("Email Support", "business@annadatha.com", Icons.email, "mailto:business@annadatha.com"),
          ],
        ),
      ),
    );
  }

  // --- UI HELPERS ---

  Widget _buildRevenueCard() {
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [primaryGreen, Color(0xFF388E3C)]), borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text("Total Net Earnings", style: TextStyle(color: Colors.white70)),
        const Text("₹1,45,280.00", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
        const Padding(padding: EdgeInsets.symmetric(vertical: 15), child: Divider(color: Colors.white24)),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildRevenueSplit("This Month", "₹28,400"),
            _buildRevenueSplit("This Week", "₹6,150"),
          ],
        )
      ]),
    );
  }

  Widget _buildRevenueSplit(String label, String val) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12)),
      Text(val, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    ]);
  }

  Widget _buildBestSellerCard(Map<String, dynamic> item) {
    return Container(
      width: 140, margin: const EdgeInsets.only(right: 15), padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey[200]!)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(item['icon'], color: primaryGreen, size: 24),
        const Spacer(),
        Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), maxLines: 2),
        Text(item['price'], style: const TextStyle(color: primaryGreen, fontWeight: FontWeight.bold)),
      ]),
    );
  }

  Widget _buildRatingBar(String label, double val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [
        Text(label, style: const TextStyle(fontSize: 10)),
        const SizedBox(width: 8),
        Expanded(child: LinearProgressIndicator(value: val, backgroundColor: Colors.grey[200], color: Colors.orange, minHeight: 4)),
      ]),
    );
  }

  void _showAddItemSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    File? pickedFile;

    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("List New Product", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () async {
                    final res = await ImagePicker().pickImage(source: ImageSource.gallery);
                    if (res != null) setModalState(() => pickedFile = File(res.path));
                  },
                  child: Container(
                    height: 100, width: double.infinity,
                    decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey[300]!)),
                    child: pickedFile == null ? const Icon(Icons.add_a_photo, color: Colors.grey) : ClipRRect(borderRadius: BorderRadius.circular(15), child: Image.file(pickedFile!, fit: BoxFit.cover)),
                  ),
                ),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Product Name *")),
                TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: "Price (₹) *"), keyboardType: TextInputType.number),
                TextField(controller: descCtrl, decoration: const InputDecoration(labelText: "Description *"), maxLines: 2),
                const SizedBox(height: 25),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: primaryGreen, minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  onPressed: () {
                    if (nameCtrl.text.isEmpty || priceCtrl.text.isEmpty || descCtrl.text.isEmpty || pickedFile == null) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Bhai, saari details bharna zaroori hai!"), backgroundColor: Colors.red));
                    } else {
                      setState(() => myItems.add({"name": nameCtrl.text, "price": "₹${priceCtrl.text}", "stock": "Available", "icon": Icons.new_releases}));
                      Navigator.pop(context);
                    }
                  },
                  child: const Text("List Now", style: TextStyle(color: Colors.white)),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 🔥 DYNAMIC PROFILE ICON & DETAILS
  Widget _buildProfileIcon() {
    return GestureDetector(
      onTap: () => _showProfileDetails(context), 
      child: CircleAvatar(
        radius: 18, 
        backgroundColor: primaryGreen, 
        child: _isLoadingProfile 
          ? const SizedBox(width: 10, height: 10, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
          : const Icon(Icons.person, color: Colors.white, size: 20)
      )
    );
  }

  void _showProfileDetails(BuildContext context) {
    showModalBottomSheet(
      context: context, 
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))), 
      builder: (context) => Padding(
        padding: const EdgeInsets.all(25), 
        child: Column(
          mainAxisSize: MainAxisSize.min, 
          children: [
            const CircleAvatar(radius: 35, child: Icon(Icons.storefront, size: 35)), 
            const SizedBox(height: 15), 
            Text(retailerData?['shop_name'] ?? "No Shop Name", 
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), 
            const Divider(), 
            _buildProfileRow(Icons.person, "Owner", retailerData?['full_name'] ?? "Unknown"), 
            _buildProfileRow(Icons.location_on, "Location", retailerData?['location'] ?? "Not Set"),
            _buildProfileRow(Icons.card_membership, "License", retailerData?['license_no'] ?? "N/A"),
          ]
        )
      )
    );
  }

  Widget _buildProfileRow(IconData i, String l, String v) => Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(children: [Icon(i, size: 20, color: primaryGreen), const SizedBox(width: 15), Text(l), const Spacer(), Text(v, style: const TextStyle(fontWeight: FontWeight.bold))]));
  Widget _buildSectionHeader(String t) => Text(t, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold));
  Widget _buildActivityItem(String t, String d, String tm) => ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.check_circle, color: Colors.green, size: 16), title: Text(t, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(d), trailing: Text(tm, style: const TextStyle(fontSize: 10)));
  Widget _buildStatTile(String t, String v, IconData i) => ListTile(leading: Icon(i, color: primaryGreen), title: Text(t), trailing: Text(v, style: const TextStyle(fontWeight: FontWeight.bold)));
  Widget _buildActionTile(String t, String s, IconData i, String url) => ListTile(onTap: () => _makeAction(url), tileColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), leading: Icon(i, color: primaryGreen), title: Text(t, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(s), trailing: const Icon(Icons.chevron_right));
  Widget _buildProductCard(Map<String, dynamic> item) => Card(margin: const EdgeInsets.only(bottom: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), child: ListTile(leading: Icon(item['icon'] ?? LucideIcons.package, color: primaryGreen), title: Text(item['name']), subtitle: Text("Stock: ${item['stock']}"), trailing: Text(item['price'], style: const TextStyle(color: primaryGreen, fontWeight: FontWeight.bold))));
  Widget _buildGraph(Color color) => Container(height: 150, padding: const EdgeInsets.only(top: 20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: LineChart(LineChartData(gridData: const FlGridData(show: false), titlesData: const FlTitlesData(show: false), borderData: FlBorderData(show: false), lineBarsData: [LineChartBarData(spots: [const FlSpot(0, 1), const FlSpot(1, 3), const FlSpot(2, 2), const FlSpot(3, 4)], isCurved: true, color: color, barWidth: 4, dotData: const FlDotData(show: false))])));
}