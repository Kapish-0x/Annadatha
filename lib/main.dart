import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; 
import 'dart:async';
import 'dart:ui';
import 'login_page.dart';

// --- 🛒 CART LOGIC ---
class CartProvider with ChangeNotifier {
  final Map<String, dynamic> _items = {}; // Product Name as key

  Map<String, dynamic> get items => _items;

  double get totalPrice => _items.values.fold(0, (sum, item) => sum + (item['price'] * item['qty']));

  void addToCart(Map<String, dynamic> product) {
    if (_items.containsKey(product['name'])) {
      _items[product['name']]['qty'] += 1;
    } else {
      _items[product['name']] = {...product, 'qty': 1};
    }
    notifyListeners();
  }

  void removeFromCart(String name) {
    if (_items.containsKey(name)) {
      if (_items[name]['qty'] > 1) {
        _items[name]['qty'] -= 1;
      } else {
        _items.remove(name);
      }
    }
    notifyListeners();
  }

  void deleteItem(String name) {
    _items.remove(name);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}

void main() async {
  // 1. Ensure bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Initialize Localization
  await EasyLocalization.ensureInitialized();

  // 3. INITIALIZE SUPABASE 🔥
  // Bhai yahan apni Project URL aur Anon Key daal dena
  await Supabase.initialize(
    url: 'https://stqqcinllmjrhbyxwodl.supabase.co', 
    anonKey: 'sb_publishable_CPssHjFTLZA7PKHyEoQ84w_JYncVuf0',
  );

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('hi', 'IN'),
        Locale('te', 'IN'),
        Locale('ta', 'IN'),
        Locale('mr', 'IN'),
      ],
      path: 'assets/translation', 
      fallbackLocale: const Locale('en', 'US'),
      child: ChangeNotifierProvider(
        create: (context) => CartProvider(),
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: ThemeData(
        fontFamily: 'Inter',
        primarySwatch: Colors.green,
        useMaterial3: true, // Recommended for modern UI
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0;
  late Timer timer;

  final List<Map<String, dynamic>> languages = [
    {"name": "English", "locale": const Locale('en', 'US')},
    {"name": "हिन्दी", "locale": const Locale('hi', 'IN')},
    {"name": "తెలుగు", "locale": const Locale('te', 'IN')},
    {"name": "தமிழ்", "locale": const Locale('ta', 'IN')},
    {"name": "मराठी", "locale": const Locale('mr', 'IN')},
  ];

  final List<String> welcomeTexts = [
    "Welcome to Annadatha",
    "अन्नदाता में आपका स्वागत है",
    "అన్నదాతకు స్వాగతం",
  ];

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 3), (Timer t) {
      if (mounted) {
        setState(() {
          currentIndex = (currentIndex + 1) % welcomeTexts.length;
        });
      }
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: double.infinity,
            width: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage('https://images.unsplash.com/photo-1500382017468-9049fed747ef?q=80&w=1000'), 
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.3),
                    Colors.black.withOpacity(0.85),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 1),

                Center(
                  child: TweenAnimationBuilder(
                    duration: const Duration(seconds: 1),
                    tween: Tween<double>(begin: 0, end: 1),
                    builder: (context, double value, child) {
                      return Transform.scale(
                        scale: value,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: CircleAvatar(
                            radius: 55,
                            backgroundImage: const AssetImage('assets/aa.png'),
                            backgroundColor: Colors.green.shade100,
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 30),

                SizedBox(
                  height: 60,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 600),
                    child: Text(
                      welcomeTexts[currentIndex],
                      key: ValueKey<int>(currentIndex),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        shadows: [Shadow(blurRadius: 8, color: Colors.black)],
                      ),
                    ),
                  ),
                ),

                const Text(
                  "Choose Language / भाषा चुनें",
                  style: TextStyle(color: Colors.greenAccent, fontSize: 16, letterSpacing: 1.2),
                ),

                const SizedBox(height: 20),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 2.8,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: languages.length,
                    itemBuilder: (context, index) {
                      bool isSelected = context.locale == languages[index]['locale'];
                      return InkWell(
                        onTap: () async {
                          await context.setLocale(languages[index]['locale']);
                          setState(() {}); 
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.green.withOpacity(0.7) : Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: isSelected ? Colors.greenAccent : Colors.white30,
                              width: 1.5,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              languages[index]['name'],
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const Spacer(flex: 2),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _buildGlassButton(
                    context,
                    label: tr('continue'), 
                    icon: Icons.arrow_forward_rounded,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const UserLoginPage()));
                    },
                  ),
                ),

                const SizedBox(height: 30),
                
                const Text(
                  "DEVELOPED BY TEAM PIXELVERSE",
                  style: TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 2),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassButton(BuildContext context, {required String label, required IconData icon, required VoidCallback onTap}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: InkWell(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 10),
                Icon(icon, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}