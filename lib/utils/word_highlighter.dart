class WordHighlighter {
  final String text;
  int currentIndex = 0;
  List<String> words = [];

  WordHighlighter(this.text) {
    // Split text into words while preserving spaces and punctuation
    words = _splitIntoWords(text);
  }

  List<String> _splitIntoWords(String text) {
    // Simple word splitting that preserves spaces
    List<String> result = [];
    StringBuffer currentWord = StringBuffer();
    
    for (int i = 0; i < text.length; i++) {
      String char = text[i];
      
      if (char == ' ' || char == '\n' || char == '\t') {
        if (currentWord.isNotEmpty) {
          result.add(currentWord.toString());
          currentWord.clear();
        }
        result.add(char);
      } else {
        currentWord.write(char);
      }
    }
    
    // Add the last word if exists
    if (currentWord.isNotEmpty) {
      result.add(currentWord.toString());
    }
    
    return result;
  }

  String getCurrentWord() {
    if (currentIndex < words.length) {
      return words[currentIndex];
    }
    return '';
  }

  String getHighlightedText() {
    if (currentIndex >= words.length) return text;
    
    StringBuffer highlighted = StringBuffer();
    for (int i = 0; i <= currentIndex; i++) {
      highlighted.write(words[i]);
    }
    return highlighted.toString();
  }

  String getRemainingText() {
    if (currentIndex >= words.length) return '';
    
    StringBuffer remaining = StringBuffer();
    for (int i = currentIndex + 1; i < words.length; i++) {
      remaining.write(words[i]);
    }
    return remaining.toString();
  }

  bool moveToNextWord() {
    if (currentIndex < words.length - 1) {
      currentIndex++;
      return true;
    }
    return false;
  }

  void reset() {
    currentIndex = 0;
  }

  int getWordCount() => words.where((word) => word.trim().isNotEmpty).length;
  int getCurrentPosition() => currentIndex;
}