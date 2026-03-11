import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; 
import 'user_dashboard.dart';

class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({super.key});

  @override
  _ProfileSetupPageState createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final locationController = TextEditingController();
  final farmSizeController = TextEditingController();
  final experienceController = TextEditingController();

  String? selectedSoilType;
  String? selectedPrimaryCrop;
  bool isSaving = false;

  // 🧠 REAL SUPABASE SAVE LOGIC
  Future<void> saveProfileData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
      // 1. Get Current User ID
      final user = Supabase.instance.client.auth.currentUser;

      if (user != null) {
        // 2. Update existing row in 'profiles' table
        await Supabase.instance.client.from('profiles').update({
          'full_name': nameController.text.trim(),
          'location': locationController.text.trim(),
          'farm_size': farmSizeController.text.trim(),
          'experience': experienceController.text.trim(),
          'soil_type': selectedSoilType,
          'primary_crop': selectedPrimaryCrop,
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('id', user.id); // 🔥 Matches the ID created during Signup

        if (mounted) {
          // 3. Success! Go to Dashboard
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const DashboardPage()),
          );
        }
      } else {
        throw Exception("No active user found. Please login again.");
      }
    } catch (e) {
      setState(() => isSaving = false);
      _showError("Failed to save: ${e.toString()}");
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF1B5E20);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Farmer Profile Setup", 
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle("Personal Details"),
              _buildTextField("Full Name", nameController, Icons.person_outline),
              _buildTextField("Location (District/State)", locationController, Icons.location_on_outlined),
              
              const SizedBox(height: 25),
              _buildSectionTitle("Farm Information"),
              _buildTextField("Farm Size (In Acres)", farmSizeController, Icons.landscape_outlined, isNumber: true),
              _buildTextField("Years of Experience", experienceController, Icons.history_edu_outlined, isNumber: true),

              _buildDropdown(
                label: "Soil Type",
                value: selectedSoilType,
                items: ['Black Soil', 'Red Soil', 'Alluvial Soil', 'Sandy Soil', 'Clayey Soil'],
                onChanged: (val) => setState(() => selectedSoilType = val),
              ),

              _buildDropdown(
                label: "Primary Crop",
                value: selectedPrimaryCrop,
                items: ['Wheat', 'Rice', 'Cotton', 'Sugarcane', 'Soybean', 'Vegetables'],
                onChanged: (val) => setState(() => selectedPrimaryCrop = val),
              ),

              const SizedBox(height: 40),
              
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveProfileData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 2,
                  ),
                  child: isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Finish Setup", 
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // UI Helpers (Same as before but integrated)
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(title, 
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFF1B5E20)),
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF1B5E20), width: 1.5),
          ),
        ),
        validator: (value) => value == null || value.isEmpty ? 'Required' : null,
      ),
    );
  }

  Widget _buildDropdown({required String label, required String? value, required List<String> items, required void Function(String?) onChanged}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.agriculture_outlined, color: Color(0xFF1B5E20)),
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
        items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
        onChanged: onChanged,
        validator: (val) => val == null ? 'Required' : null,
      ),
    );
  }
}