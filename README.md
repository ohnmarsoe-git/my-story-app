# StoryKing - AI Story Generator

StoryKing is a Flutter application that generates short stories for language learners using AI. The app allows users to input story ideas and receive AI-generated stories in simple English with explanations of new vocabulary.

## Features

- Generate short stories (200-400 words) on any topic
- Stories written in simple English for language learners
- New vocabulary words explained within the story
- Beautiful, responsive UI with Material Design
- Loading indicators for better user feedback
- Error handling with user-friendly messages
- Story history for revisiting previous generations
- Markdown formatting support for better readability

## Screenshots

<div style="display:flex; flex-wrap:wrap; gap:10px;">
  <img src="screenshots/home_screen.png" alt="Home Screen" width="200"/>
  <img src="screenshots/story_generation.png" alt="Story Generation" width="200"/>
  <img src="screenshots/story_detail.png" alt="Story Detail" width="200"/>
</div>

## Getting Started

### Prerequisites

- Flutter SDK (version 3.8.1 or higher)
- Dart SDK (version 3.8.1 or higher)
- An OpenRouter API key

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/my_story_app.git
   cd my_story_app
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Create a `.env` file in the root directory with your API key:
   ```env
   OPENROUTER_API_KEY=your_openrouter_api_key_here
   ```

4. Run the app:
   ```bash
   flutter run
   ```
   ```bash
   flutter run -d chrome
   ```
    
## Usage

1. Enter a story idea in the text field (e.g., "a brave explorer in the jungle")
2. Tap the "Generate Story" button
3. Wait for the AI to generate your story (watch the loading indicator)
4. Tap on any generated story in the list to view it in detail
5. Previous stories are saved in the list for later viewing

## Dependencies

This project uses the following main dependencies:

- `http`: For making API requests to OpenRouter
- `flutter_dotenv`: For managing environment variables
- `flutter_markdown`: For rendering stories with markdown formatting

For a complete list of dependencies, see [pubspec.yaml](pubspec.yaml).

## Project Structure

```
lib/
├── main.dart                    # Entry point and home screen
├── story_detail_screen.dart     # Story detail view
├── models/
│   └── story.dart               # Story data model
└── services/
    └── story_service.dart       # API service for story generation
```

## How It Works

1. The app uses the OpenRouter API to access AI models
2. When a user submits a story idea, it sends a request to the API
3. The AI generates a short story in simple English with vocabulary explanations
4. The story is displayed in the app with markdown formatting

## Configuration

The app requires an API key from OpenRouter:

1. Sign up at [OpenRouter](https://openrouter.ai/)
2. Get your API key from the dashboard
3. Add it to your `.env` file

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Thanks to [OpenRouter](https://openrouter.ai/) for providing access to AI models
- Built with [Flutter](https://flutter.dev/)