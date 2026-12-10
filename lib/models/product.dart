import 'package:material_ui/material_ui.dart';

class IPhoneColorOption {
  const IPhoneColorOption({
    required this.name,
    required this.color,
  });

  final String name;
  final Color color;
}

class IPhoneProduct {
  const IPhoneProduct({
    required this.id,
    required this.name,
    required this.series,
    required this.storageOptions,
    required this.defaultStorage,
    required this.colorName,
    required this.colorValue,
    required this.availableColors,
    required this.grade,
    required this.batteryHealth,
    required this.price,
    required this.rating,
    required this.soldLabel,
    required this.chipset,
    required this.displaySize,
    required this.cameraSummary,
    required this.conditionNote,
    required this.isProModel,
    required this.hasDynamicIsland,
  });

  final String id;
  final String name;
  final String series;
  final List<String> storageOptions;
  final String defaultStorage;
  final String colorName;
  final Color colorValue;
  final List<IPhoneColorOption> availableColors;
  final String grade;
  final int batteryHealth;
  final int price;
  final double rating;
  final String soldLabel;
  final String chipset;
  final String displaySize;
  final String cameraSummary;
  final String conditionNote;
  final bool isProModel;
  final bool hasDynamicIsland;
}

class CategoryItem {
  const CategoryItem({
    required this.label,
    required this.filterKey,
    required this.previewColor,
    required this.isPro,
    required this.hasDynamicIsland,
  });

  final String label;
  final String filterKey;
  final Color previewColor;
  final bool isPro;
  final bool hasDynamicIsland;
}

class PromoBannerItem {
  const PromoBannerItem({
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.badgeText,
    required this.targetCategory,
    required this.deviceColor,
  });

  final String title;
  final String subtitle;
  final String ctaLabel;
  final String badgeText;
  final String targetCategory;
  final Color deviceColor;
}
