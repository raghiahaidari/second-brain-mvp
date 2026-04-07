import 'package:flutter/material.dart';
import '../services/speech_service.dart';
import '../services/db_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SpeechService speechService = SpeechService();
  final DBService dbService = DBService();

  String recognizedText = "";
  final TextEditingController controller = TextEditingController();

  List<Map<String, dynamic>> ideas = [];
  bool isListening = false;

  @override
  void initState() {
    super.initState();
    initSpeech();
    loadIdeas();
  }

  Future<void> initSpeech() async {
    await speechService.init();
  }

  Future<void> loadIdeas() async {
    final data = await dbService.getIdeas();
    setState(() {
      ideas = data;
    });
  }

  void onSpeechResult(String text) {
    setState(() {
      recognizedText = text;
      controller.text = text;
    });
  }

  void startListening() {
    setState(() {
      isListening = true;
    });

    speechService.startListening(onSpeechResult);
  }

  void stopListening() {
    speechService.stopListening();

    setState(() {
      isListening = false;
    });
  }

  Future<void> saveIdea() async {
    if (controller.text.trim().isEmpty) return;

    await dbService.insertIdea(controller.text.trim());

    controller.clear();
    recognizedText = "";

    await loadIdeas();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Second Brain"),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🎤 Status
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isListening ? Icons.mic : Icons.mic_none,
                  color: isListening ? Colors.red : Colors.grey,
                ),
                const SizedBox(width: 8),
                Text(isListening ? "Listening..." : "Tap to speak"),
              ],
            ),

            const SizedBox(height: 16),

            // 📝 Text Field
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "Your idea will appear here...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // 💾 Save Button
            ElevatedButton(
              onPressed: saveIdea,
              child: const Text("Save Idea"),
            ),

            const SizedBox(height: 20),

            // 📋 Ideas List
            Expanded(
              child: ideas.isEmpty
                  ? const Center(child: Text("No ideas yet..."))
                  : ListView.builder(
                      itemCount: ideas.length,
                      itemBuilder: (context, index) {
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            title: Text(ideas[index]['content']),
                            subtitle:
                                Text(ideas[index]['createdAt'] ?? ""),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      // 🎤 Floating Button
      floatingActionButton: FloatingActionButton(
        onPressed: isListening ? stopListening : startListening,
        child: Icon(isListening ? Icons.stop : Icons.mic),
      ),
    );
  }
}