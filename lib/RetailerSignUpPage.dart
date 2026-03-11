import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:image_picker/image_picker.dart'; 
import 'package:supabase_flutter/supabase_flutter.dart'; 
import 'dart:io'; 

class RetailerSignUpPage extends StatefulWidget {
  const RetailerSignUpPage({super.key});

  @override
  State<RetailerSignUpPage> createState() => _RetailerSignUpPageState();
}

class _RetailerSignUpPageState extends State<RetailerSignUpPage> {
  final _formKey = GlobalKey<FormState>();
  File? _selectedImage; 
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  // Controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController(); // 👈 New
  final shopNameController = TextEditingController();
  final licenseController = TextEditingController();
  final locationController = TextEditingController(); // 👈 New
  
  String selectedCategory = 'Seeds';
  final List<String> categories = ['Seeds', 'Fertilizers', 'Pesticides', 'Machinery'];

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _selectedImage = File(pickedFile.path));
    }
  }

  // 🔥 SUPABASE RETAILER SIGNUP LOGIC
  Future<void> _handleRetailerSignup() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please upload license photo")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Create User in Supabase Auth
      final AuthResponse res = await Supabase.instance.client.auth.signUp(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (res.user != null) {
        // 2. Insert Details into 'profiles' table
        await Supabase.instance.client.from('profiles').insert({
          'id': res.user!.id,
          'role': 'retailer',
          'full_name': nameController.text.trim(), // 👈 Stored
          'location': locationController.text.trim(), // 👈 Stored
          'shop_name': shopNameController.text.trim(),
          'license_no': licenseController.text.trim(),
          'category': selectedCategory,
          'is_verified': false, 
          'created_at': DateTime.now().toIso8601String(),
        });

        if (mounted) _showSuccessDialog();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Signup Error: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF1B5E20);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryGreen,
        title: const Text("Retailer Registration", style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: primaryGreen))
        : SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  color: primaryGreen,
                  child: const Text(
                    "Business Details",
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildInput(nameController, "Owner Full Name", LucideIcons.user),
                        const SizedBox(height: 15),
                        _buildInput(emailController, "Business Email", LucideIcons.mail),
                        const SizedBox(height: 15),
                        _buildInput(passwordController, "Login Password", LucideIcons.lock, isPass: true),
                        const SizedBox(height: 15),
                        _buildInput(shopNameController, "Shop Name", LucideIcons.store),
                        const SizedBox(height: 15),
                        _buildInput(locationController, "Shop Address / Location", LucideIcons.mapPin),
                        const SizedBox(height: 15),
                        _buildInput(licenseController, "License / GST Number", LucideIcons.fileText),
                        const SizedBox(height: 15),
                        
                        DropdownButtonFormField<String>(
                          value: selectedCategory,
                          decoration: _inputDecoration("Category", LucideIcons.layers),
                          items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                          onChanged: (v) => setState(() => selectedCategory = v!),
                        ),
                        
                        const SizedBox(height: 30),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text("Upload Shop License (Proof)", style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(height: 10),

                        GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            width: double.infinity,
                            height: 150,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: _selectedImage == null
                                ? const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(LucideIcons.image, size: 40, color: Colors.grey),
                                      Text("Tap to upload photo", style: TextStyle(color: Colors.grey)),
                                    ],
                                  )
                                : ClipRRect(
                                    borderRadius: BorderRadius.circular(15),
                                    child: Image.file(_selectedImage!, fit: BoxFit.cover),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 40),
                        
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _handleRetailerSignup,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryGreen,
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text("Submit for Verification", 
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20, color: const Color(0xFF1B5E20)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: Colors.white,
    );
  }

  Widget _buildInput(TextEditingController controller, String label, IconData icon, {bool isPass = false}) {
    return TextFormField(
      controller: controller,
      obscureText: isPass,
      validator: (value) => value!.isEmpty ? "Required" : null,
      decoration: _inputDecoration(label, icon),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Icon(Icons.access_time_filled, color: Colors.orange, size: 60),
        content: const Text(
          "Verification Pending!\n\nYour details are submitted. Our admin will verify your shop license. You can login once approved.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20)),
              child: const Text("Go to Home", style: TextStyle(color: Colors.white)),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}