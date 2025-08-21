class AppConstants {
  static const String openRouterBaseUrl = 'https://openrouter.ai/api/v1/chat/completions';
  static const String storyModelId = 'deepseek/deepseek-chat-v3-0324:free';
  
  // Story generation prompt template
  static const String storyPromptTemplate = 
      'Generate a short story (200-400 words) in simple English for language learners about: {prompt}. '
      'Structure the story with clear paragraphs separated by double line breaks. '
      'Make it engaging with a beginning, middle, and end. '
      'Use easy vocabulary and include some learning elements like new words explained. '
      'Format the story nicely with proper paragraph breaks for readability.';
}