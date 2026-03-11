import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart'; 

class SellPage extends StatefulWidget {
  const SellPage({super.key});

  @override
  State<SellPage> createState() => _SellPageState();
}

class _SellPageState extends State<SellPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();
  
  final Color primaryGreen = const Color(0xFF1B5E20); 
  final Color accentGreen = const Color(0xFFE8F5E9);  

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  String? selectedCategory;
  bool _isPosting = false;

  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  final List<String> categories = ["Seeds", "Tools", "Crops", "Fertilizers"];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 50,
      );
      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      _showSnackBar("image_pick_error".tr(), Colors.red);
    }
  }

  void _showImageSourceOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: Text("take_photo".tr()),
            onTap: () {
              Navigator.pop(context);
              _pickImage(ImageSource.camera);
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: Text("choose_gallery".tr()),
            onTap: () {
              Navigator.pop(context);
              _pickImage(ImageSource.gallery);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _handlePost() async {
    if (!_formKey.currentState!.validate() || selectedCategory == null) {
      _showSnackBar("fill_all_fields".tr(), Colors.orange);
      return;
    }

    setState(() => _isPosting = true);
    final user = Supabase.instance.client.auth.currentUser;

    String? imageBase64;
    if (_selectedImage != null) {
      final bytes = await _selectedImage!.readAsBytes();
      imageBase64 = base64Encode(bytes);
    }

    try {
      await Supabase.instance.client.from('listings').insert({
        'seller_id': user!.id,
        'product_name': _nameController.text,
        'category': selectedCategory,
        'price': double.parse(_priceController.text),
        'description': _descController.text,
        'image_url': imageBase64, 
        'created_at': DateTime.now().toIso8601String(),
      });

      _showSnackBar("post_success".tr(), Colors.green);
      _formKey.currentState!.reset();
      _nameController.clear();
      _priceController.clear();
      _descController.clear();
      setState(() => _selectedImage = null);
      _tabController.animateTo(1); 
    } catch (e) {
      _showSnackBar("error_msg".tr() + ": $e", Colors.red);
    } finally {
      setState(() => _isPosting = false);
    }
  }

  void _showSnackBar(String msg, Color col) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: col));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        title: Text("Annadatha", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: primaryGreen,
          indicatorWeight: 3,
          labelColor: primaryGreen,
          unselectedLabelColor: Colors.grey,
          tabs: [
            Tab(text: "new_post_tab".tr()),
            Tab(text: "my_listings_tab".tr()),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPostForm(),
          _buildMyListings(),
        ],
      ),
    );
  }

  Widget _buildPostForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _buildImagePicker(),
            const SizedBox(height: 25),
            _buildDropdown(),
            const SizedBox(height: 15),
            _buildInputField(_nameController, "product_name_hint".tr(), Icons.shopping_basket_outlined),
            const SizedBox(height: 15),
            _buildInputField(_priceController, "product_price_hint".tr(), Icons.currency_rupee_rounded, isNum: true),
            const SizedBox(height: 15),
            _buildInputField(_descController, "product_desc_hint".tr(), Icons.description_outlined, lines: 3),
            const SizedBox(height: 30),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildMyListings() {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    
    return StreamBuilder(
      stream: Supabase.instance.client
          .from('listings')
          .stream(primaryKey: ['id'])
          .eq('seller_id', userId ?? '')
          .order('created_at'),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!;

        if (docs.isEmpty) return _buildEmptyState();

        return ListView.builder(
          padding: const EdgeInsets.all(15),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final item = docs[index];
            return Card(
              elevation: 2,
              shadowColor: Colors.black12,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: accentGreen, borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.inventory_2_outlined, color: primaryGreen),
                ),
                title: Text(item['product_name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text("₹${item['price']} • ${item[item['category'].toString().toLowerCase().tr() ?? ''] ?? item['category']}", 
                  style: TextStyle(color: primaryGreen, fontWeight: FontWeight.w500)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _showImageSourceOptions,
      child: Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: primaryGreen.withOpacity(0.1)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
          image: _selectedImage != null 
            ? DecorationImage(image: FileImage(_selectedImage!), fit: BoxFit.cover) 
            : null,
        ),
        child: _selectedImage == null 
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_a_photo_rounded, size: 40, color: primaryGreen),
                const SizedBox(height: 8),
                Text("add_photo_text".tr(), style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
              ],
            )
          : Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    icon: const Icon(Icons.edit, color: Colors.green),
                    onPressed: _showImageSourceOptions,
                  ),
                ),
              ),
            ),
      ),
    );
  }

  Widget _buildDropdown() {
    return DropdownButtonFormField<String>(
      decoration: _inputDecoration("category_label".tr(), Icons.category_outlined),
      value: selectedCategory,
      items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c.toLowerCase().tr()))).toList(),
      onChanged: (v) => setState(() => selectedCategory = v),
    );
  }

  Widget _buildInputField(TextEditingController ctrl, String hint, IconData icon, {bool isNum = false, int lines = 1}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: isNum ? TextInputType.number : TextInputType.text,
      maxLines: lines,
      decoration: _inputDecoration(hint, icon),
      validator: (v) => v!.isEmpty ? "required_field".tr() : null,
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.grey),
      prefixIcon: Icon(icon, color: primaryGreen),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.black.withOpacity(0.05))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: primaryGreen, width: 2)),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isPosting ? null : _handlePost,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        child: _isPosting 
          ? const CircularProgressIndicator(color: Colors.white)
          : Text("post_now_btn".tr(), style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 80, color: primaryGreen.withOpacity(0.1)),
          const SizedBox(height: 10),
          Text("no_listings_msg".tr(), style: TextStyle(color: Colors.grey[400])),
        ],
      ),
    );
  }
}