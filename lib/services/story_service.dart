import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/story.dart';
import '../constants/app_constants.dart';

class StoryGenerationException implements Exception {
  final String message;
  StoryGenerationException(this.message);

  @override
  String toString() => 'StoryGenerationException: $message';
}

class StoryService {
  Future<Story> generateStory(String prompt) async {
    final String? apiKey = dotenv.env['OPENROUTER_API_KEY'];
    
    if (apiKey == null || apiKey.isEmpty) {
      throw StoryGenerationException('API key not found. Please check your .env file.');
    }

    if (prompt.isEmpty) {
      throw StoryGenerationException('Please enter a story idea.');
    }

    try {
      final response = await http.post(
        Uri.parse(AppConstants.openRouterBaseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': AppConstants.storyModelId,
          'messages': [
            {
              'role': 'user',
              'content': AppConstants.storyPromptTemplate.replaceAll('{prompt}', prompt),
            }
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Check for API errors
        if (data is Map<String, dynamic> && data['error'] != null) {
          throw StoryGenerationException('API Error: ${data['error']}');
        }
        
        final storyContent = data['choices']?[0]?['message']?['content'] as String?;
        
        if (storyContent == null) {
          throw StoryGenerationException('Invalid story format received');
        }
        
        // Clean up the story content
        String cleanedContent = storyContent
            .replaceAll(RegExp(r'\*{1,2}'), '') // Remove markdown bold/italic
            .replaceAll(RegExp(r'_{1,2}'), '')  // Remove markdown underscores
            .trim();
        
        // Ensure proper paragraph formatting
        cleanedContent = _formatParagraphs(cleanedContent);
        
        // Generate a more descriptive title based on the story content
        final title = _generateTitle(prompt, cleanedContent);
        
        return Story(title: title, content: cleanedContent);
      } else {
        throw StoryGenerationException('Failed to generate story. Status code: ${response.statusCode}');
      }
    } catch (e) {
      if (e is StoryGenerationException) {
        rethrow;
      }
      throw StoryGenerationException('An error occurred: $e');
    }
  }
  
  // Format paragraphs with proper spacing
  String _formatParagraphs(String content) {
    // Replace multiple newlines with double newlines for proper paragraph separation
    String formatted = content.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    
    // Ensure paragraphs are properly separated\n    formatted = formatted.replaceAllMapped(\n      RegExp(r'([^.!?])\\n([A-Z])'), \n      (match) => '${match.group(1)}\\n\\n${match.group(2)}',\n    );
    
    // Trim each line and remove extra spaces
    List<String> lines = formatted.split('\n');
    lines = lines.map((line) => line.trim()).toList();
    
    // Join non-empty lines with proper paragraph separation
    List<String> paragraphs = [];
    StringBuffer currentParagraph = StringBuffer();
    
    for (String line in lines) {
      if (line.isEmpty) {
        if (currentParagraph.isNotEmpty) {
          paragraphs.add(currentParagraph.toString().trim());
          currentParagraph.clear();
        }
      } else {
        if (currentParagraph.isNotEmpty) {
          currentParagraph.write(' ');
        }
        currentParagraph.write(line);
      }
    }
    
    // Add the last paragraph if it exists
    if (currentParagraph.isNotEmpty) {
      paragraphs.add(currentParagraph.toString().trim());
    }
    
    return paragraphs.join('\n\n');
  }
  
  // Generate a more descriptive title based on the prompt and content
  String _generateTitle(String originalPrompt, String content) {
    // If the content seems to have a title already (first line is short and followed by empty line)
    List<String> lines = content.split('\n');
    if (lines.length > 1 && lines[0].length < 50 && lines[0].isNotEmpty && lines[1].isEmpty) {
      return lines[0]; // Use the first line as title
    }
    
    // Otherwise, make the original prompt more title-like
    String title = originalPrompt.trim();
    if (title.isNotEmpty) {
      // Capitalize first letter
      if (title.length > 1) {
        title = title[0].toUpperCase() + title.substring(1);
      } else {
        title = title.toUpperCase();
      }
      
      // Add "Story" if it doesn't already end with it
      if (!title.toLowerCase().endsWith('story') && !title.toLowerCase().endsWith('tale')) {
        title = 'The $title Story';
      }
    } else {
      title = 'Your Generated Story';
    }
    
    return title;
  }
}