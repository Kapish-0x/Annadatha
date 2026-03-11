import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'package:easy_localization/easy_localization.dart'; // Added

class PestDetectionPage extends StatefulWidget {
  const PestDetectionPage({super.key});

  @override
  State<PestDetectionPage> createState() => _PestDetectionPageState();
}

class _PestDetectionPageState extends State<PestDetectionPage> {
  late Interpreter _interpreter;
  bool _modelLoaded = false;
  List<String> _labels = [];

  File? _image;
  String _prediction = "pick_start"; // Changed to key
  String _confidence = "";

  static const int imageSize = 224;

  @override
  void initState() {
    super.initState();
    loadModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadLabels();
    });
  }

  Future<void> loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/converted_tflite/model_unquant.tflite');
      _interpreter.allocateTensors();
      setState(() {
        _modelLoaded = true;
      });
    } catch (e) {
      setState(() => _prediction = "model_fail"); // Changed to key
    }
  }

  Future<void> loadLabels() async {
    try {
      final data = await DefaultAssetBundle.of(context).loadString('assets/converted_tflite/labels.txt');
      _labels = data.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    } catch (e) {
      debugPrint("Error loading labels: $e");
    }
  }

  Future<void> pickImage() async {
    if (!_modelLoaded) return;
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _prediction = "analyzing"; // Changed to key
        _confidence = "";
      });
      await classifyImage(pickedFile.path);
    }
  }

  Future<void> classifyImage(String imagePath) async {
    try {
      final imageBytes = await File(imagePath).readAsBytes();
      final image = img.decodeImage(imageBytes);
      if (image == null) return;
      final resized = img.copyResize(image, width: imageSize, height: imageSize);

      final input = List.generate(1, (_) => List.generate(imageSize, (y) => List.generate(imageSize, (x) {
                final p = resized.getPixel(x, y);
                return [(p.r - 127.5) / 127.5, (p.g - 127.5) / 127.5, (p.b - 127.5) / 127.5];
              })));

      final outputTensor = _interpreter.getOutputTensor(0);
      final outputSize = outputTensor.shape.last;
      final output = List.generate(1, (_) => List.filled(outputSize, 0.0));

      _interpreter.run(input, output);

      int bestIndex = 0;
      double bestScore = output[0][0];
      for (int i = 1; i < outputSize; i++) {
        if (output[0][i] > bestScore) {
          bestScore = output[0][i];
          bestIndex = i;
        }
      }

      setState(() {
        // AI model se aane wale label ko translate karne ka logic
        String rawLabel = (_labels.isNotEmpty && bestIndex < _labels.length) ? _labels[bestIndex] : "unknown";
        _prediction = rawLabel; 
        _confidence = "${(bestScore * 100).toStringAsFixed(1)}% Confidence";
      });
    } catch (e) {
      setState(() => _prediction = "error_analysis"); // Changed to key
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text("pest_title".tr(), // Translated
          style: const TextStyle(color: Color(0xFF2D4F1E), fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _modelLoaded ? pickImage : null,
        backgroundColor: const Color(0xFF4CAF50),
        icon: const Icon(Icons.camera_alt),
        label: Text(_modelLoaded ? "scan_plant".tr() : "ai_loading".tr()), // Translated
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _modelLoaded ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 10, color: _modelLoaded ? Colors.green : Colors.orange),
                  const SizedBox(width: 8),
                  Text(_modelLoaded ? "ai_active".tr() : "ai_loading".tr(), // Translated
                       style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _modelLoaded ? Colors.green : Colors.orange)),
                ],
              ),
            ),
            const SizedBox(height: 30),

            Container(
              width: double.infinity,
              height: 300,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: _image != null
                    ? Image.file(_image!, fit: BoxFit.cover)
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image_search, size: 80, color: Colors.grey[300]),
                          const SizedBox(height: 10),
                          Text("no_image".tr(), style: const TextStyle(color: Colors.grey)), // Translated
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 30),

            Container(
              padding: const EdgeInsets.all(24),
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF2D4F1E),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  Text("diagnosis_result".tr(), // Translated
                    style: const TextStyle(color: Colors.white60, letterSpacing: 1.2, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(
                    _prediction.tr(), // Important: translates the result from AI model if key exists
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  if (_confidence.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      _confidence,
                      style: const TextStyle(color: Color(0xFFA5D6A7), fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                  ]
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}