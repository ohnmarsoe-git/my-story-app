import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class StoryDetailScreen extends StatefulWidget {
  final String title;
  final String story;

  const StoryDetailScreen({
    super.key,
    required this.title,
    required this.story,
  });

  @override
  State<StoryDetailScreen> createState() => _StoryDetailScreenState();
}

class _StoryDetailScreenState extends State<StoryDetailScreen> {
  late FlutterTts flutterTts;
  bool isPlaying = false;
  bool isPaused = false;
  List<String> words = [];
  List<int> wordOffsets = []; // Track character offsets for each word
  int currentWordIndex = -1;
  double speechRate = 0.5;
  double speechVolume = 1.0;
  double speechPitch = 1.0;
  List<String> paragraphs = [];

  @override
  void initState() {
    super.initState();
    _parseStory();
    initTts();
  }

  void _parseStory() {
    // Split the story into words while preserving spaces
    words = [];
    wordOffsets = [];
    int offset = 0;
    
    // Split by spaces but keep the spaces
    List<String> parts = widget.story.split(RegExp(r'(\s+)'));
    for (int i = 0; i < parts.length; i++) {
      if (parts[i].isNotEmpty) {
        words.add(parts[i]);
        wordOffsets.add(offset);
      }
      offset += parts[i].length;
    }
    
    // Split the story into paragraphs for better formatting
    paragraphs = widget.story.split('\n\n').where((p) => p.trim().isNotEmpty).toList();
  }

  initTts() async {
    flutterTts = FlutterTts();
    
    await flutterTts.setLanguage("en-US");
    await flutterTts.setSpeechRate(speechRate);
    await flutterTts.setVolume(speechVolume);
    await flutterTts.setPitch(speechPitch);
    
    flutterTts.setStartHandler(() {
      setState(() {
        isPlaying = true;
        isPaused = false;
      });
    });
    
    flutterTts.setCompletionHandler(() {
      setState(() {
        isPlaying = false;
        isPaused = false;
        currentWordIndex = -1;
      });
    });
    
    flutterTts.setCancelHandler(() {
      setState(() {
        isPlaying = false;
        isPaused = false;
        currentWordIndex = -1;
      });
    });
    
    flutterTts.setPauseHandler(() {
      setState(() {
        isPlaying = false;
        isPaused = true;
      });
    });
    
    // Set word boundary handler for highlighting
    flutterTts.setProgressHandler((String text, int startOffset, int endOffset, String word) {
      // Find the word index based on character offset
      for (int i = 0; i < wordOffsets.length; i++) {
        if (wordOffsets[i] >= startOffset) {
          setState(() {
            currentWordIndex = i;
          });
          break;
        }
      }
    });
  }

  Future<void> _speak() async {
    if (isPlaying) {
      // If already playing, stop
      await flutterTts.stop();
      setState(() {
        isPlaying = false;
        isPaused = false;
        currentWordIndex = -1;
      });
      return;
    }
    
    if (isPaused) {
      // If paused, we need to restart since flutter_tts doesn't have resume
      await flutterTts.stop();
    }
    
    // Start speaking from the beginning
    currentWordIndex = -1;
    await flutterTts.speak(widget.story);
  }

  Future<void> _pause() async {
    if (isPlaying) {
      await flutterTts.pause();
      setState(() {
        isPlaying = false;
        isPaused = true;
      });
    }
  }

  Future<void> _stop() async {
    await flutterTts.stop();
    setState(() {
      isPlaying = false;
      isPaused = false;
      currentWordIndex = -1;
    });
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }

  // Function to build a paragraph with word highlighting
  Widget _buildParagraph(String paragraphText) {
    // Create a TextSpan for the entire paragraph with proper word highlighting
    List<InlineSpan> children = [];
    
    // Get all words in this paragraph with their positions
    List<String> paragraphParts = paragraphText.split(RegExp(r'(\s+)'));
    int paragraphStartIndex = widget.story.indexOf(paragraphText);
    
    int localOffset = 0;
    for (int i = 0; i < paragraphParts.length; i++) {
      String part = paragraphParts[i];
      int partStartOffset = paragraphStartIndex + localOffset;
      
      if (part.trim().isEmpty) {
        // This is whitespace, just add it as is
        children.add(TextSpan(text: part));
      } else {
        // This is a word, check if it should be highlighted
        bool isHighlighted = false;
        
        // Find the global index of this word
        for (int j = 0; j < wordOffsets.length; j++) {
          if (wordOffsets[j] == partStartOffset) {
            isHighlighted = j <= currentWordIndex;
            break;
          }
        }
        
        children.add(TextSpan(
          text: part,
          style: TextStyle(
            backgroundColor: isHighlighted ? Colors.yellow : Colors.transparent,
            fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
          ),
        ));
      }
      
      localOffset += part.length;
    }
    
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontSize: 18.0,
          height: 1.6,
          color: Colors.black87,
          fontFamily: 'Roboto', // Use a consistent font
        ),
        children: children,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        elevation: 4,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Share functionality coming soon!')),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Story header
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                border: const Border(
                  bottom: BorderSide(
                    color: Colors.grey,
                    width: 0.5,
                  ),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.auto_stories, color: Colors.blue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Story content with word highlighting
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...paragraphs.map((paragraph) => Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: _buildParagraph(paragraph),
                  )),
                    ],
                  ),
                ),
              ),
            ),
            
            // Speech controls
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Colors.grey,
                    width: 0.5,
                  ),
                ),
              ),
              child: Column(
                children: [
                  // Speech rate control
                  Row(
                    children: [
                      const Icon(Icons.speed, size: 20),
                      const SizedBox(width: 8),
                      const Text('Speed'),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Slider(
                          value: speechRate,
                          onChanged: (value) {
                            setState(() {
                              speechRate = value;
                            });
                            flutterTts.setSpeechRate(value);
                          },
                          min: 0.1,
                          max: 1.0,
                          divisions: 9,
                          label: '${(speechRate * 100).toInt()}%',
                        ),
                      ),
                    ],
                  ),
                  
                  // Control buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        icon: Icon(isPlaying ? Icons.stop : Icons.play_arrow),
                        onPressed: _speak,
                        iconSize: 36,
                        color: Colors.blue,
                      ),
                      IconButton(
                        icon: const Icon(Icons.pause),
                        onPressed: isPlaying ? _pause : null,
                        iconSize: 36,
                        color: Colors.blue,
                      ),
                      IconButton(
                        icon: const Icon(Icons.replay),
                        onPressed: _stop,
                        iconSize: 36,
                        color: Colors.blue,
                      ),
                    ],
                  ),
                  
                  // Status indicator
                  if (isPlaying)
                    const Padding(
                      padding: EdgeInsets.only(top: 8.0),
                      child: Text(
                        'Playing story...',
                        style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else if (isPaused)
                    const Padding(
                      padding: EdgeInsets.only(top: 8.0),
                      child: Text(
                        'Paused',
                        style: TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}