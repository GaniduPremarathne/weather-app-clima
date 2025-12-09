import 'package:flutter/material.dart';
import '../../../core/widgets/sharp_card.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/comfort_model.dart';

class ComfortCard extends StatelessWidget {
  final ComfortSuggestion suggestion;

  const ComfortCard({
    super.key,
    required this.suggestion,
  });

  Color _getLevelColor() {
    switch (suggestion.level) {
      case ComfortLevel.comfortable:
        return AppColors.success;
      case ComfortLevel.moderate:
        return AppColors.warmYellow;
      case ComfortLevel.uncomfortable:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SharpCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: _getLevelColor().withValues(alpha: 0.2),
            ),
            child: Center(
              child: Text(
                suggestion.icon,
                style: const TextStyle(fontSize: 32),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  suggestion.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  suggestion.suggestion,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
