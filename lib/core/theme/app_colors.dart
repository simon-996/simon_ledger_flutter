import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Raw color values live here; widgets consume ColorScheme or AppColors.
abstract final class AppPalette {
  // iOS system blue, used sparingly for selection and primary actions.
  static const primary = Color(0xFF0A84FF);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFFE8F3FF);
  static const onPrimaryContainer = Color(0xFF0A3A66);
  static const secondary = Color(0xFF6E6E73);
  static const warning = Color(0xFF9A5A00);
  static const warningContainer = Color(0xFFFFF2D9);
  static const onWarningContainer = Color(0xFF5A3800);
  static const error = Color(0xFFD70015);
  static const errorContainer = Color(0xFFFFE8E8);
  static const onErrorContainer = Color(0xFF69000B);
  static const income = Color(0xFFB45149);
  static const expense = primary;
  static const success = Color(0xFF248A3D);
  static const background = Color(0xFFF2F2F7);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceLow = Color(0xFFFAFAFC);
  static const surfaceMuted = Color(0xFFECECF1);
  static const surfaceStrong = Color(0xFFE1E1E7);
  static const content = Color(0xFF1C1C1E);
  static const disabledContent = Color(0xFF8E8E93);
  static const outline = Color(0xFFC7C7CC);
  static const divider = Color(0xFFD9D9DE);
  static const inversePrimary = Color(0xFF82C7FF);

  static const chartColors = [
    primary,
    income,
    Color(0xFFC7952F),
    Color(0xFF7D6CB0),
    Color(0xFFB76490),
    Color(0xFF3E8F91),
    Color(0xFF627083),
    Color(0xFF9A6F4A),
    Color(0xFF71823F),
  ];
}

/// Domain colors that have no standard Material ColorScheme role.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.income,
    required this.expense,
    required this.onIncome,
    required this.onExpense,
    required this.success,
    required this.info,
    required this.disabledContent,
    required List<Color> chartColors,
  }) : _chartColors = chartColors;

  static const light = AppColors(
    income: AppPalette.income,
    expense: AppPalette.expense,
    onIncome: AppPalette.onPrimary,
    onExpense: AppPalette.onPrimary,
    success: AppPalette.success,
    info: AppPalette.primary,
    disabledContent: AppPalette.disabledContent,
    chartColors: AppPalette.chartColors,
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>() ?? light;

  final Color income;
  final Color expense;
  final Color onIncome;
  final Color onExpense;
  final Color success;
  final Color info;
  final Color disabledContent;
  final List<Color> _chartColors;
  List<Color> get chartColors =>
      _chartColors.isEmpty ? AppPalette.chartColors : _chartColors;

  Color amount(bool isPositive) => isPositive ? income : expense;

  Color transaction(int type) => type == 1 ? income : expense;

  Color onTransaction(int type) => type == 1 ? onIncome : onExpense;

  // Keep built-in categories distinct within each transaction type.
  static const _categorySlots = {
    '默认': 8,
    '交通': 0,
    '购物': 3,
    '餐饮': 7,
    '杂费': 6,
    '娱乐': 4,
    '居住': 5,
    '工资': 1,
    '兼职': 0,
    '理财': 2,
    '红包': 4,
    '其他': 6,
  };

  /// Category color is independent of amount, rank, and time filter.
  Color chartColorFor(String category) {
    final key = category.trim();
    var slot = _categorySlots[key];
    if (slot == null) {
      var hash = 0;
      for (final rune in key.runes) {
        hash = (hash * 31 + rune) & 0x7fffffff;
      }
      slot = hash;
    }
    return chartColors[slot % chartColors.length];
  }

  static Color foregroundFor(Color background, ColorScheme scheme) {
    final luminance = background.computeLuminance();
    double contrast(Color foreground) {
      final other = foreground.computeLuminance();
      return (math.max(luminance, other) + 0.05) /
          (math.min(luminance, other) + 0.05);
    }

    return contrast(scheme.onPrimary) >= contrast(scheme.onSurface)
        ? scheme.onPrimary
        : scheme.onSurface;
  }

  @override
  AppColors copyWith({
    Color? income,
    Color? expense,
    Color? onIncome,
    Color? onExpense,
    Color? success,
    Color? info,
    Color? disabledContent,
    List<Color>? chartColors,
  }) => AppColors(
    income: income ?? this.income,
    expense: expense ?? this.expense,
    onIncome: onIncome ?? this.onIncome,
    onExpense: onExpense ?? this.onExpense,
    success: success ?? this.success,
    info: info ?? this.info,
    disabledContent: disabledContent ?? this.disabledContent,
    chartColors: List.unmodifiable(chartColors ?? this.chartColors),
  );

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null || t <= 0) return this;
    if (t >= 1) return other;
    return AppColors(
      income: Color.lerp(income, other.income, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      onIncome: Color.lerp(onIncome, other.onIncome, t)!,
      onExpense: Color.lerp(onExpense, other.onExpense, t)!,
      success: Color.lerp(success, other.success, t)!,
      info: Color.lerp(info, other.info, t)!,
      disabledContent: Color.lerp(disabledContent, other.disabledContent, t)!,
      chartColors: List.unmodifiable(
        List.generate(
          math.max(chartColors.length, other.chartColors.length),
          (index) => Color.lerp(
            chartColors[index % chartColors.length],
            other.chartColors[index % other.chartColors.length],
            t,
          )!,
        ),
      ),
    );
  }
}
