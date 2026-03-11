import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class MarketPricesPage extends StatefulWidget {
  const MarketPricesPage({super.key});

  @override
  State<MarketPricesPage> createState() => _MarketPricesPageState();
}

class _MarketPricesPageState extends State<MarketPricesPage> {
  late final WebViewController _controller;
  
  // AI Prediction State Variables
  String selectedCrop = 'Cotton'; // Default matching your encoder
  String selectedMarket = 'Medchal'; // Default matching your encoder
  String advice = "Click for AI Advice";
  double predictedPrice = 0.0;
  bool isLoading = false;

  // ✅ Terminal se sync ki hui lists (Spelling matches Encoders exactly)
  final List<String> crops = ['Cotton', 'Maize'];
  final List<String> markets = [
    'Marapally', 'Medchal', 'Pargi', 'Pargi APMC', 
    'Sardarnagar', 'Tanduru', 'Tanduru APMC', 'Vatpally', 'Vikarabad'
  ];

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse('https://crop-pulse-india.lovable.app'));
  }

  // 🧠 AI Prediction Function
  Future<void> getAiPrediction() async {
    setState(() => isLoading = true);
    //final url = Uri.parse('http://40.0.15.120:5000/predict');
    //final url = Uri.parse('http://10.151.144.90:5000/predict'); // Localhost for testing
    final url = Uri.parse('http://40.0.53.25:5000/predict'); 

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "commodity": selectedCrop, 
          "market": selectedMarket, // Dynamic Market
          "last_price": 2200, 
          "month": DateTime.now().month,
          "day": DateTime.now().weekday,
        }),
      ).timeout(const Duration(seconds: 15));

      print("Backend Data: ${response.body}"); 

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        setState(() {
          predictedPrice = double.parse(data['predicted'].toString());
          advice = data['advice'].toString();
          isLoading = false;
        });
        
        _showAdviceDialog();
      } else {
        throw Exception("Server Error");
      }
    } catch (e) {
      setState(() => isLoading = false);
      _showErrorSnackBar("Connection Failed! Ensure Python server is running.");
      print("Error details: $e");
    }
  }

  void _showErrorSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent)
    );
  }

  void _showAdviceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.insights, color: Colors.green[700]),
            const SizedBox(width: 10),
            const Text("AI Price Insight"),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Market: $selectedMarket | Crop: $selectedCrop", 
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 10),
            const Text("Expected Price:", style: TextStyle(fontSize: 14, color: Colors.black54)),
            Text("₹${predictedPrice.toStringAsFixed(2)}", 
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green)),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green),
              ),
              child: Text(
                advice,
                style: TextStyle(color: Colors.green[900], fontWeight: FontWeight.bold, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text("CLOSE", style: TextStyle(fontWeight: FontWeight.bold))
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Annadatha AI Market"),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // 🌾 Dynamic Selection Bar
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Text("Market:", style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButton<String>(
                            value: selectedMarket,
                            isExpanded: true,
                            items: markets.map((m) => DropdownMenuItem(value: m, child: Text(m, style: const TextStyle(fontSize: 13)))).toList(),
                            onChanged: (val) => setState(() => selectedMarket = val!),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Text("Crop:", style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 22),
                        Expanded(
                          child: DropdownButton<String>(
                            value: selectedCrop,
                            isExpanded: true,
                            items: crops.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                            onChanged: (val) => setState(() => selectedCrop = val!),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: getAiPrediction,
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700], foregroundColor: Colors.white),
                          child: const Text("Predict"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // 🌐 WebView
              Expanded(child: WebViewWidget(controller: _controller)),
            ],
          ),
          if (isLoading) 
            Container(
              color: Colors.black45,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 15),
                    Text("AI is analyzing trends...", style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
