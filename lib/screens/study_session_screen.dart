import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:camera/camera.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../providers/learning_provider.dart';
import '../providers/app_state_provider.dart';
import '../services/api_service.dart';
import '../services/learning_engine.dart';
import '../services/mqtt_service.dart';
import '../theme/app_theme.dart';
import '../widgets/kado_mascot.dart';
import '../models/mascot_state.dart';
import '../widgets/silent_communication_button.dart';

class StudySessionScreen extends StatefulWidget {
  const StudySessionScreen({super.key});

  @override
  State<StudySessionScreen> createState() => _StudySessionScreenState();
}

class _StudySessionScreenState extends State<StudySessionScreen> {
  final PageController _pageController = PageController();
  CameraController? _cameraController;
  bool _isProcessing = false;
  bool _showQuiz = false;
  String? _capturedImagePath;

  @override
  void dispose() {
    _cameraController?.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _startBackgroundCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;
      
      final frontCamera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      
      _cameraController = CameraController(
        frontCamera, 
        ResolutionPreset.low,
        enableAudio: false,
      );
      
      await _cameraController!.initialize();
      
      // Keep feed active to simulate background AI facial analysis
      if (mounted) {
        _cameraController!.startImageStream((image) {
          // Frames are silently dropped here while main focus math manages state changes
        });
      }
    } catch (e) {
      debugPrint("Camera silent scanner failed: $e");
    }
  }

  Future<void> _extractPdfText(String filePath) async {
    setState(() => _isProcessing = true);
    try {
      if (_capturedImagePath != null) {
        // Send to AI backend
        await _generateQuizWithAI(filePath);
      } else {
        // Normal processing
        final File file = File(filePath);
        final List<int> bytes = await file.readAsBytes();
        final PdfDocument document = PdfDocument(inputBytes: bytes);
        String text = PdfTextExtractor(document).extractText();
        document.dispose();
        _startLearning(text);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to process PDF')),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _generateQuizWithAI(String pdfPath) async {
    try {
      final uri = Uri.parse('http://localhost:3000/api/ai/generate-quiz'); // Adjust IP if needed
      final request = http.MultipartRequest('POST', uri);
      request.files.add(await http.MultipartFile.fromPath('image', _capturedImagePath!));
      request.files.add(await http.MultipartFile.fromPath('pdf', pdfPath));

      final response = await request.send();
      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        final data = jsonDecode(responseData);
        final quiz = List<Map<String, dynamic>>.from(data['quiz']);
        final provider = context.read<LearningProvider>();
        provider.setQuiz(quiz);
        provider.setContent('AI Generated Quiz');
        provider.setChunks([]);
        setState(() => _showQuiz = true);
      } else {
        throw Exception('Failed to generate quiz');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('AI generation failed: $e')),
        );
      }
    }
  }

  Future<void> _uploadPdf() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && result.files.single.path != null) {
        await _extractPdfText(result.files.single.path!);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF Picker failed')),
        );
      }
    }
  }

  Future<void> _captureImage() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No camera available')),
        );
        return;
      }

      final frontCamera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await controller.initialize();

      final directory = await getApplicationDocumentsDirectory();
      final imagePath = '${directory.path}/captured_image.jpg';

      final XFile image = await controller.takePicture();
      await image.saveTo(imagePath);

      await controller.dispose();

      setState(() {
        _capturedImagePath = imagePath;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image captured successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to capture image: $e')),
      );
    }
  }

  Future<void> _pasteText() async {
    final TextEditingController textController = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Paste Text'),
        content: TextField(
          controller: textController,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Enter text to learn...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, textController.text),
            child: const Text('Start'),
          ),
        ],
      ),
    );

    if (result != null && result.trim().isNotEmpty) {
      _startLearning(result.trim());
    }
  }

  Future<void> _startLearning(String text) async {
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No content provided.')),
      );
      return;
    }

    setState(() => _isProcessing = true);
    final provider = context.read<LearningProvider>();
    final appState = context.read<AppStateProvider>();
    final apiService = ApiService();

    // Turn on the invisible background scanner
    _startBackgroundCamera();

    // Convert 0.0-1.0 to 0-100 focus score
    final focusScore = (appState.focusScore * 100).toInt();
    final mood = getMoodFromFocus(focusScore);

    provider.setContent(text);
    provider.setMood(mood);

    try {
      final result = await apiService.createSession(
        text,
        focusScore,
        appState.currentUser ?? 'demo_user',
      );

      final chunks = List<String>.from(result['chunks'] ?? []);
      final dynamic rawQuiz = result['quiz'];
      final quiz = <Map<String, dynamic>>[];

      if (rawQuiz is List) {
        for (final item in rawQuiz) {
          if (item is Map) {
            quiz.add(Map<String, dynamic>.from(item));
          }
        }
      }

      provider.setChunks(chunks);
      provider.setQuiz(quiz.isNotEmpty ? quiz : generateQuiz(text));
      provider.setMood(result['mood'] ?? mood);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backend unavailable, using local processing.')),
        );
      }
      final chunks = generateAdaptiveChunks(text, mood);
      provider.setChunks(chunks);
      provider.setQuiz(generateQuiz(text));
      provider.setMood(mood);
    } finally {
      if (mounted) setState(() => _isProcessing = false);
      if (mounted) setState(() => _showQuiz = false);
    }
  }

  MascotState _getMascotState(String mood) {
    if (mood == "focused") return MascotState.happy;
    if (mood == "confused") return MascotState.confused;
    return MascotState.sleepy;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LearningProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Study Session", style: TextStyle(color: AppTheme.textDark)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(
          color: AppTheme.textDark,
          onPressed: () {
            // Check if we need to clear state
            provider.setContent('');
            provider.setChunks([]);
            Navigator.pop(context);
          },
        ),
      ),
      body: _isProcessing 
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(provider),
      floatingActionButton: const SilentCommunicationButton(),
    );
  }

  Widget _buildBody(LearningProvider provider) {
    if (provider.chunks.isEmpty) {
      return _buildPhase1Content();
    } else if (!_showQuiz) {
      return _buildPhase2Cards(provider);
    } else {
      return _buildPhase3Quiz(provider);
    }
  }

  Widget _buildPhase1Content() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.menu_book, size: 80, color: AppTheme.primaryBlue),
          const SizedBox(height: 24),
          const Text(
            "Start an Adaptive Session",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textDark),
          ),
          const SizedBox(height: 16),
          Text(
            "Upload a document or paste text to begin. KADO will adapt the instructions based on your current focus level.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: AppTheme.textDark.withValues(alpha: 0.7)),
          ),
          const SizedBox(height: 48),
          ElevatedButton.icon(
            onPressed: _uploadPdf,
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text("Upload PDF"),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: AppTheme.primaryBlue,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _captureImage,
            icon: const Icon(Icons.camera),
            label: const Text("Capture Image"),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: AppTheme.primaryBlue,
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _pasteText,
            icon: const Icon(Icons.paste),
            label: const Text("Paste Text"),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildPhase2Cards(LearningProvider provider) {
    if (provider.chunks.isEmpty) return const SizedBox();
    
    // Defensive check
    final currentIndex = provider.currentIndex < provider.chunks.length 
        ? provider.currentIndex 
        : provider.chunks.length - 1;
        
    final mascotState = _getMascotState(provider.mood);

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "${currentIndex + 1} / ${provider.chunks.length}",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(), // Managed by Next button
              itemCount: provider.chunks.length,
              itemBuilder: (context, index) {
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          KadoMascot(state: mascotState, size: 120, showBubble: false),
                          const SizedBox(height: 20),
                          Text(
                            provider.chunks[index],
                            style: const TextStyle(fontSize: 22, color: AppTheme.textDark, height: 1.5),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                if (provider.currentIndex < provider.chunks.length - 1) {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                  provider.nextChunk();
                } else {
                  setState(() => _showQuiz = true);
                }
              },
              icon: const Icon(Icons.arrow_forward),
              label: Text(
                provider.currentIndex < provider.chunks.length - 1 ? "Next ➡️" : "Start Quiz ➡️",
                style: const TextStyle(fontSize: 18),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: provider.currentIndex < provider.chunks.length - 1 
                    ? AppTheme.primaryGreen 
                    : Colors.orangeAccent,
              ),
            ),
          ),
          const SizedBox(height: 48), // Padding for FAB
        ],
      ),
    );
  }

  Widget _buildPhase3Quiz(LearningProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            "Quiz Time!",
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.textDark),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            "Check your understanding",
            style: TextStyle(fontSize: 16, color: AppTheme.textDark.withValues(alpha: 0.6)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: provider.quiz.length,
              itemBuilder: (context, index) {
                final q = provider.quiz[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Q${index + 1}: ${q['question']}",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textDark),
                        ),
                        const SizedBox(height: 12),
                        ...List<Widget>.generate((q['options'] as List).length, (optIndex) {
                          final isCorrect = q['correct'] == optIndex;
                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                            decoration: BoxDecoration(
                              color: isCorrect ? AppTheme.primaryGreen.withValues(alpha: 0.1) : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isCorrect ? AppTheme.primaryGreen : Colors.grey.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isCorrect ? Icons.check_circle : Icons.radio_button_unchecked,
                                  color: isCorrect ? AppTheme.primaryGreen : Colors.grey,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    q['options'][optIndex],
                                    style: TextStyle(
                                      color: isCorrect ? AppTheme.primaryGreen : AppTheme.textDark,
                                      fontWeight: isCorrect ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () async {
              final mqtt = MqttService();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Connecting to MQTT...')));
              await mqtt.connect();
              
              final message = formatQuizForEsp(provider.quiz);
              mqtt.sendQuiz(message);
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Quiz sent to ESP32!')));
                mqtt.disconnect();
              }
            },
            icon: const Icon(Icons.send),
            label: const Text("Send Quiz to ESP32"),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: AppTheme.primaryBlue,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {
              provider.setContent('');
              provider.setChunks([]);
              Navigator.pop(context); // Go back home
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text("Finish Session"),
          ),
          const SizedBox(height: 48), // Padding for FAB
        ],
      ),
    );
  }
}
