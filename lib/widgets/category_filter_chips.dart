import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class CategoryFilterChips extends StatelessWidget {
  final HelpCategory? selectedCategory;
  final Function(HelpCategory?) onCategorySelected;

  const CategoryFilterChips({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  Color _getCategoryColor(HelpCategory category) {
    switch (category) {
      case HelpCategory.household:
        return AppColors.householdColor;
      case HelpCategory.course:
        return AppColors.courseColor;
      case HelpCategory.transportation:
        return AppColors.transportationColor;
      case HelpCategory.package:
        return AppColors.packageColor;
      case HelpCategory.other:
        return AppColors.otherColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          // All categories chip
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: const Text('Tümü'),
              selected: selectedCategory == null,
              onSelected: (_) => onCategorySelected(null),
              backgroundColor: AppColors.surfaceVariant,
              selectedColor: AppColors.primary.withOpacity(0.2),
              checkmarkColor: AppColors.primary,
              labelStyle: TextStyle(
                color: selectedCategory == null
                    ? AppColors.primary
                    : AppColors.textSecondary,
                fontWeight: selectedCategory == null
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
          ),
          
          // Category chips
          ...HelpCategory.values.map((category) {
            final isSelected = selectedCategory == category;
            final categoryColor = _getCategoryColor(category);
            
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      category.icon,
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(width: 4),
                    Text(category.displayName),
                  ],
                ),
                selected: isSelected,
                onSelected: (_) => onCategorySelected(
                  isSelected ? null : category,
                ),
                backgroundColor: categoryColor.withOpacity(0.1),
                selectedColor: categoryColor.withOpacity(0.2),
                checkmarkColor: categoryColor,
                side: BorderSide(
                  color: isSelected
                      ? categoryColor
                      : categoryColor.withOpacity(0.3),
                ),
                labelStyle: TextStyle(
                  color: isSelected ? categoryColor : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}