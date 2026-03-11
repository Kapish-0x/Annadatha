import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; 

// Dashboard imports
import 'user_dashboard.dart'; 
import 'user_signup_page.dart';
import 'RetailerSignUpPage.dart';
import 'RetailerDashboard.dart'; 

class UserLoginPage extends StatefulWidget {
  const UserLoginPage({super.key});

  @override
  _UserLoginPageState createState() => _UserLoginPageState();
}

class _UserLoginPageState extends State<UserLoginPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool isPasswordVisible = false;
  bool isLoading = false; 

  final TextEditingController farmerEmail = TextEditingController();
  final TextEditingController farmerPass = TextEditingController();
  
  final TextEditingController retailerEmail = TextEditingController();
  final TextEditingController retailerPass = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    farmerEmail.dispose();
    farmerPass.dispose();
    retailerEmail.dispose();
    retailerPass.dispose();
    super.dispose();
  }

  //  CORE LOGIN LOGIC WITH SUPABASE
  Future<void> handleLogin(bool isRetailerLogin) async {
    final email = isRetailerLogin ? retailerEmail.text.trim() : farmerEmail.text.trim();
    final password = isRetailerLogin ? retailerPass.text.trim() : farmerPass.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showError("Please enter both email and password");
      return;
    }

    setState(() => isLoading = true);

    try {
      // 1. Supabase Auth Check (Email/Pass Match)
      final AuthResponse res = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (res.user != null) {
        // 2. Database se Role aur Verification check karna
        final data = await Supabase.instance.client
            .from('profiles')
            .select('role, is_verified')
            .eq('id', res.user!.id)
            .single();

        String userRole = data['role'] ?? 'farmer';
        bool isVerified = data['is_verified'] ?? false;

        // 3. Role Validation
        if (isRetailerLogin && userRole != 'retailer') {
          throw "This account is not registered as a Retailer.";
        }
        if (!isRetailerLogin && userRole != 'farmer') {
          throw "This account is registered as a Retailer. Please use the Retailer tab.";
        }

        // 4. Retailer Verification Check
        if (isRetailerLogin && !isVerified) {
          await Supabase.instance.client.auth.signOut(); // Login block
          throw "Your account is pending admin approval.";
        }

        //  Success - Go to Dashboard
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => isRetailerLogin ? const RetailerDashboard() : const DashboardPage(),
            ),
          );
        }
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => isLoading = false);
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
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              height: 280,
              decoration: const BoxDecoration(
                color: primaryGreen,
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(80)),
              ),
              child: SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(LucideIcons.sprout, size: 60, color: Colors.white),
                    const SizedBox(height: 10),
                    const Text("ANNADATHA", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 30),
                    Container(
                      width: MediaQuery.of(context).size.width * 0.85,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        indicator: BoxDecoration(borderRadius: BorderRadius.circular(25), color: Colors.white),
                        labelColor: primaryGreen,
                        unselectedLabelColor: Colors.white,
                        tabs: [
                          Tab(text: "farmer_tab".tr()),
                          Tab(text: "retailer_tab".tr()),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 550, 
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildLoginForm(false), // Farmer
                  _buildLoginForm(true),  // Retailer
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginForm(bool isRetailer) {
    const Color primaryGreen = Color(0xFF1B5E20);
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(isRetailer ? "retailer_login".tr() : "welcome_back".tr(), 
               style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 35),
          TextField(
            controller: isRetailer ? retailerEmail : farmerEmail,
            decoration: InputDecoration(
              labelText: "email_label".tr(),
              prefixIcon: const Icon(LucideIcons.mail, color: primaryGreen),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: isRetailer ? retailerPass : farmerPass,
            obscureText: !isPasswordVisible,
            decoration: InputDecoration(
              labelText: "password_label".tr(),
              prefixIcon: const Icon(LucideIcons.lock, color: primaryGreen),
              suffixIcon: IconButton(
                icon: Icon(isPasswordVisible ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => isPasswordVisible = !isPasswordVisible),
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
            ),
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isLoading ? null : () => handleLogin(isRetailer),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: isLoading 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text(isRetailer ? "retailer_login_btn".tr() : "login_btn".tr(), 
                   style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(isRetailer ? "not_verified".tr() : "no_account".tr()),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => isRetailer 
                          ? const RetailerSignUpPage() 
                          : const UserSignUpPage(),
                    ),
                  );
                },
                child: Text(
                  isRetailer ? "apply_now".tr() : "sign_up_link".tr(),
                  style: const TextStyle(
                    color: primaryGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}