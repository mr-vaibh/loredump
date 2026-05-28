class AppConstants {
  static const String appName = 'LoreDump';
  static const String groqBaseUrl = 'https://api.groq.com/openai/v1';
  static const String defaultModel = 'meta-llama/llama-4-scout-17b-16e-instruct';
  static const int maxStoriesPerBatch = 5;
  static const int seriesTimeWindowMinutes = 30;
  static const double seriesHashDistanceThreshold = 15.0;
}
