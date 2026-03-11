import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart'; 

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  String apiKey = "1e50edb15f2c461b836110509252708"; 
  String city = "Hyderabad"; 
  Map<String, dynamic>? weatherData;
  bool isLoading = true;
  String lastUpdatedTime = "";

  @override
  void initState() {
    super.initState();
    fetchWeather();
  }

  Future<void> fetchWeather() async {
    setState(() => isLoading = true);
    final url = "https://api.weatherapi.com/v1/current.json?key=$apiKey&q=$city";

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        setState(() {
          weatherData = json.decode(response.body);
          lastUpdatedTime = DateFormat('hh:mm a').format(DateTime.now());
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color bgColor = Color(0xFF0F0F0F);
    const Color cardColor = Color(0xFF1A1A1A);
    const Color accentColor = Color(0xFF00D2FF); 
    const Color textPrimary = Colors.white;
    const Color textSecondary = Colors.white70;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("weather_title".tr(), 
          style: const TextStyle(color: textPrimary, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: fetchWeather,
        color: accentColor,
        child: isLoading
            ? const Center(child: CircularProgressIndicator(color: accentColor))
            : weatherData == null
                ? Center(child: Text("fetch_error".tr(), style: const TextStyle(color: Colors.red)))
                : SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: accentColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: accentColor.withOpacity(0.3)),
                          ),
                          child: Text(
                            "${"last_updated".tr()}: $lastUpdatedTime", // Translated
                            style: const TextStyle(color: accentColor, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),

                        const SizedBox(height: 30),

                        Text(
                          weatherData!['location']['name'],
                          style: const TextStyle(color: textPrimary, fontSize: 38, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          "${weatherData!['location']['region']}, ${weatherData!['location']['country']}",
                          style: const TextStyle(color: textSecondary, fontSize: 14),
                        ),

                        const SizedBox(height: 40),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.network(
                              "https:${weatherData!['current']['condition']['icon']}".replaceAll("64x64", "128x128"),
                              width: 100,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              "${weatherData!['current']['temp_c']}°",
                              style: const TextStyle(color: textPrimary, fontSize: 90, fontWeight: FontWeight.w200),
                            ),
                          ],
                        ),
                        
                        Text(
                          weatherData!['current']['condition']['text'].toString().toUpperCase(),
                          style: const TextStyle(color: accentColor, letterSpacing: 4, fontWeight: FontWeight.w600),
                        ),

                        const SizedBox(height: 60),

                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              )
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildDetailColumn(Icons.water_drop, "humidity".tr(), "${weatherData!['current']['humidity']}%", accentColor),
                                  _buildDetailColumn(Icons.air, "wind".tr(), "${weatherData!['current']['wind_kph']} km/h", accentColor),
                                  _buildDetailColumn(Icons.thermostat, "feels_like".tr(), "${weatherData!['current']['feelslike_c']}°", accentColor),
                                ],
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 20),
                                child: Divider(color: Colors.white10),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildDetailColumn(Icons.wb_sunny_outlined, "uv_index".tr(), "${weatherData!['current']['uv']}", accentColor),
                                  _buildDetailColumn(Icons.compress, "pressure".tr(), "${weatherData!['current']['pressure_mb']}mb", accentColor),
                                  _buildDetailColumn(Icons.cloud, "clouds".tr(), "${weatherData!['current']['cloud']}%", accentColor),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildDetailColumn(IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}