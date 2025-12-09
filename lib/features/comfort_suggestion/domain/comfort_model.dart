class ComfortSuggestion {
  final String title;
  final String suggestion;
  final String icon;
  final ComfortLevel level;

  ComfortSuggestion({
    required this.title,
    required this.suggestion,
    required this.icon,
    required this.level,
  });
}

enum ComfortLevel {
  comfortable,
  moderate,
  uncomfortable,
}
