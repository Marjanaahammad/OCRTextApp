import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Image Text Compare',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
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
  File? _image;
  Uint8List? _webImage;
  String _extractedText = '';
  String _apiTemperature = '';
  String _comparisonResult = '';
  bool _isLoading = false;

  final picker = ImagePicker();

  Future<void> _pickImage() async {
    setState(() {
      _isLoading = true;
    });

    try {
      if (kIsWeb) {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
          withData: true,
        );

        if (result != null && result.files.single.bytes != null) {
          _webImage = result.files.single.bytes!;
          final tempDir = await getTemporaryDirectory();
          final file = File('${tempDir.path}/${result.files.single.name}');
          await file.writeAsBytes(_webImage!);
          await _extractTextFromImage(file);
          setState(() {
            _image = null;
          });
        }
      } else {
        final pickedFile = await picker.pickImage(source: ImageSource.gallery);
        if (pickedFile != null) {
          final file = File(pickedFile.path);
          await _extractTextFromImage(file);
          setState(() {
            _image = file;
            _webImage = null;
          });
        }
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _extractTextFromImage(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final RecognizedText recognizedText =
    await textRecognizer.processImage(inputImage);

    String text = recognizedText.text;
    setState(() {
      _extractedText = text;
    });

    final tempMatch = RegExp(r'(\d{2,3})\s?').firstMatch(text);
    if (tempMatch != null) {
      final extractedTemp = tempMatch.group(1);
      await _compareWithWeatherAPI(extractedTemp!);
    } else {
      setState(() {
        _comparisonResult = 'No temperature (like 28°C) found in image.';
      });
    }
  }

  Future<void> _compareWithWeatherAPI(String extractedTemp) async {
    const city = 'Dhaka';
    const apiKey =
        '06a65dee27044553b1b942a04280cd8d'; // Replace with your OpenWeatherMap API key

    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric',
    );
    debugPrint("url-->$url");

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final apiTemp = data['main']['temp'].toString();
        setState(() {
          _apiTemperature = apiTemp;
          _comparisonResult = (extractedTemp == apiTemp.split('.').first)
              ? "✅ Match"
              : "❌ Mismatch (API: $apiTemp°C)";
        });
      } else {
        setState(() {
          _comparisonResult = '⚠️ Failed to get weather data.';
        });
      }
    } catch (e) {
      setState(() {
        _comparisonResult = '❌ Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Image Text Compare'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildImagePicker(),
            const SizedBox(height: 24),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(),
              )
            else
              _buildResults(),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Column(
      children: [
        Container(
          height: 250,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade400),
          ),
          child: _image != null || _webImage != null
              ? ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: kIsWeb
                ? Image.memory(_webImage!, fit: BoxFit.cover)
                : Image.file(_image!, fit: BoxFit.cover),
          )
              : const Center(
            child: Text(
              'No image selected.',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          icon: const Icon(Icons.image_outlined),
          label: const Text('Select Image'),
          onPressed: _pickImage,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            textStyle: const TextStyle(fontSize: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoCard(
          title: '📝 Extracted Text',
          content: _extractedText,
        ),
        const SizedBox(height: 16),
        _buildInfoCard(
          title: '🌦️ API Temperature',
          content: '$_apiTemperature°C',
        ),
        const SizedBox(height: 24),
        _buildResultIndicator(),
      ],
    );
  }

  Widget _buildInfoCard({required String title, required String content}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: double.infinity,),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              content.isEmpty ? 'N/A' : content,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _comparisonResult.contains('✅')
            ? Colors.green.shade100
            : Colors.red.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              "🔍 Result: $_comparisonResult",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: _comparisonResult.contains('✅')
                    ? Colors.green.shade800
                    : Colors.red.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}