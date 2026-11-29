import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../../core/widgets/currency_widgets.dart';

export 'transaction_split_summary.dart';
export 'transaction_date_control.dart';

const transactionAmountControlHeight = 58.0;

Color transactionAccentColor(BuildContext context, int transactionType) {
  return AppColors.of(context).transaction(transactionType);
}

Color transactionOnAccentColor(BuildContext context, int transactionType) {
  return AppColors.of(context).onTransaction(transactionType);
}

class TransactionTypeSelector extends StatelessWidget {
  const TransactionTypeSelector({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  final int selectedType;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _TransactionTypeButton(
            label: '支出',
            icon: Icons.remove_rounded,
            selected: selectedType == 0,
            value: 0,
            onChanged: onChanged,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _TransactionTypeButton(
            label: '收入',
            icon: Icons.add_rounded,
            selected: selectedType == 1,
            value: 1,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _TransactionTypeButton extends StatelessWidget {
  const _TransactionTypeButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final accent = transactionAccentColor(context, value);
    final mutedColor = colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        key: ValueKey('transaction-type-option-$value'),
        duration: AppMotion.fast,
        curve: AppMotion.standard,
        height: 48,
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.12)
              : colorScheme.surfaceContainerHigh.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: selected ? null : () => onChanged(value),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: selected ? accent : mutedColor),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: selected ? accent : mutedColor,
                    fontWeight: selected
                        ? AppTheme.emphasisWeight
                        : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PaymentModePanel extends StatelessWidget {
  const PaymentModePanel({
    super.key,
    required this.paidByPerson,
    required this.description,
    required this.onChanged,
  });

  final bool paidByPerson;
  final String description;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _PaymentModeOption(
                selected: !paidByPerson,
                icon: Icons.account_balance_wallet_outlined,
                label: '共同钱包',
                onTap: () {
                  if (paidByPerson) onChanged(false);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _PaymentModeOption(
                selected: paidByPerson,
                icon: Icons.person_outline_rounded,
                label: '某人代付',
                onTap: () {
                  if (!paidByPerson) onChanged(true);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: AppMotion.fast,
          child: Text(
            description,
            key: ValueKey(description),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _PaymentModeOption extends StatelessWidget {
  const _PaymentModeOption({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final mutedColor = colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        key: ValueKey('payment-mode-option-$label'),
        duration: AppMotion.fast,
        curve: AppMotion.standard,
        height: 44,
        decoration: BoxDecoration(
          color: selected
              ? colorScheme.primary.withValues(alpha: 0.12)
              : colorScheme.surfaceContainerHigh.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected ? colorScheme.primary : mutedColor,
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: selected ? colorScheme.primary : mutedColor,
                      fontWeight: selected
                          ? AppTheme.emphasisWeight
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TransactionAnimatedVisibility extends StatelessWidget {
  const TransactionAnimatedVisibility({
    super.key,
    required this.visible,
    required this.visibleKey,
    required this.hiddenKey,
    required this.child,
  });

  final bool visible;
  final Object visibleKey;
  final Object hiddenKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: AppMotion.normal,
      curve: AppMotion.emphasized,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: AppMotion.fast,
        switchInCurve: AppMotion.emphasized,
        switchOutCurve: AppMotion.standard,
        transitionBuilder: transactionTopFadeSlideTransition,
        child: visible
            ? KeyedSubtree(key: ValueKey(visibleKey), child: child)
            : SizedBox.shrink(key: ValueKey(hiddenKey)),
      ),
    );
  }
}

class CurrencySelector extends StatelessWidget {
  const CurrencySelector({
    super.key,
    required this.currencies,
    required this.selectedCurrency,
    required this.onChanged,
  });

  final List<String> currencies;
  final String selectedCurrency;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    if (currencies.length == 1) {
      final currency = currencies.first;
      return ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: transactionAmountControlHeight,
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          heightFactor: 1,
          child: CurrencyLabel(
            code: currency,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        if (currencies.length > 4 ||
            (currencies.length > 2 &&
                constraints.maxWidth < currencies.length * 88)) {
          return OutlinedButton.icon(
            key: const ValueKey('currency-picker'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, transactionAmountControlHeight),
            ),
            icon: CurrencyFlag(code: selectedCurrency),
            label: Text(
              currencyDisplayLabel(selectedCurrency),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onPressed: () async {
              Widget picker(BuildContext context) => _CurrencySearchSheet(
                currencies: currencies,
                selected: selectedCurrency,
              );
              final choice = MediaQuery.sizeOf(context).width >= 720
                  ? await showDialog<String>(
                      context: context,
                      builder: (context) => Dialog(
                        child: SizedBox(
                          width: 420,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 20),
                            child: picker(context),
                          ),
                        ),
                      ),
                    )
                  : await showModalBottomSheet<String>(
                      context: context,
                      isScrollControlled: true,
                      useSafeArea: true,
                      showDragHandle: true,
                      builder: picker,
                    );
              if (context.mounted &&
                  choice != null &&
                  choice != selectedCurrency) {
                onChanged(choice);
              }
            },
          );
        }

        if (currencies.length <= 4) {
          // The quick option has two text lines; keep room for accessibility
          // text scaling instead of clipping the currency name.
          final textScale = (MediaQuery.textScalerOf(context).scale(14) / 14)
              .clamp(1.0, double.infinity);
          return SizedBox(
            height: transactionAmountControlHeight * textScale,
            child: Row(
              children: [
                for (var index = 0; index < currencies.length; index++) ...[
                  if (index > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _CurrencyQuickItem(
                      currency: currencies[index],
                      selected: currencies[index] == selectedCurrency,
                      fillWidth: true,
                      onTap: () {
                        final currency = currencies[index];
                        if (currency != selectedCurrency) {
                          onChanged(currency);
                        }
                      },
                    ),
                  ),
                ],
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

class _CurrencyQuickItem extends StatelessWidget {
  const _CurrencyQuickItem({
    required this.currency,
    required this.selected,
    required this.fillWidth,
    required this.onTap,
  });

  final String currency;
  final bool selected;
  final bool fillWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final label = currency.trim().toUpperCase();
    final displayName = currencyName(label);
    final mutedColor = colorScheme.onSurfaceVariant;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 112;
        return Semantics(
          button: true,
          selected: selected,
          label: currencyDisplayLabel(currency),
          child: ExcludeSemantics(
            child: AnimatedContainer(
              key: ValueKey('currency-option-$label'),
              width: fillWidth ? double.infinity : null,
              duration: AppMotion.fast,
              curve: AppMotion.standard,
              decoration: BoxDecoration(
                color: selected
                    ? colorScheme.primary.withValues(alpha: 0.12)
                    : colorScheme.surfaceContainerHigh.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: onTap,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: fillWidth ? 8 : 12,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: fillWidth
                          ? MainAxisSize.max
                          : MainAxisSize.min,
                      mainAxisAlignment: fillWidth
                          ? MainAxisAlignment.center
                          : MainAxisAlignment.start,
                      children: [
                        if (!compact) ...[
                          CurrencyFlag(code: currency, width: 18),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                compact
                                    ? label
                                    : '${currencySymbol(label)} $label'.trim(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      color: selected
                                          ? colorScheme.primary
                                          : mutedColor,
                                      fontWeight: selected
                                          ? AppTheme.emphasisWeight
                                          : FontWeight.w500,
                                    ),
                              ),
                              Text(
                                compact ? currencySymbol(label) : displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: selected
                                          ? colorScheme.onSurfaceVariant
                                          : mutedColor,
                                      fontWeight: selected
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class CategorySelector extends StatelessWidget {
  const CategorySelector({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.isIncome,
    required this.onChanged,
    this.onAddCategory,
  });

  final List<String> categories;
  final String selectedCategory;
  final bool isIncome;
  final ValueChanged<String> onChanged;
  final VoidCallback? onAddCategory;

  @override
  Widget build(BuildContext context) {
    final showAddAction = onAddCategory != null;
    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final category in categories)
            _CategoryQuickItem(
              category: category,
              icon: _iconFor(category),
              selected: category == selectedCategory,
              isIncome: isIncome,
              onTap: () {
                if (category != selectedCategory) {
                  onChanged(category);
                }
              },
            ),
          if (showAddAction)
            _AddCategoryQuickItem(isIncome: isIncome, onTap: onAddCategory!),
        ],
      ),
    );
  }

  IconData _iconFor(String category) {
    return switch (category) {
      '交通' => Icons.directions_bus_filled_outlined,
      '购物' => Icons.shopping_bag_outlined,
      '餐饮' => Icons.restaurant_outlined,
      '杂费' => Icons.widgets_outlined,
      '娱乐' => Icons.sports_esports_outlined,
      '居住' => Icons.home_outlined,
      '工资' => Icons.badge_outlined,
      '兼职' => Icons.work_outline_rounded,
      '理财' => Icons.account_balance_outlined,
      '红包' => Icons.card_giftcard_rounded,
      '其他' => Icons.more_horiz_rounded,
      _ => Icons.category_outlined,
    };
  }
}

Future<String?> showTransactionCategoryCreateSheet({
  required BuildContext context,
  required List<String> categories,
  required bool isIncome,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) =>
        _CategoryCreateSheet(categories: categories, isIncome: isIncome),
  );
}

class _AddCategoryQuickItem extends StatelessWidget {
  const _AddCategoryQuickItem({required this.isIncome, required this.onTap});

  final bool isIncome;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = transactionAccentColor(context, isIncome ? 1 : 0);

    return Tooltip(
      message: '添加自定义分类',
      child: AnimatedContainer(
        key: const ValueKey('category-option-add'),
        duration: AppMotion.fast,
        curve: AppMotion.standard,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, size: 18, color: accent),
                  const SizedBox(width: 6),
                  Text(
                    '自定义',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: accent,
                      fontWeight: AppTheme.emphasisWeight,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryCreateSheet extends StatefulWidget {
  const _CategoryCreateSheet({
    required this.categories,
    required this.isIncome,
  });

  final List<String> categories;
  final bool isIncome;

  @override
  State<_CategoryCreateSheet> createState() => _CategoryCreateSheetState();
}

class _CategoryCreateSheetState extends State<_CategoryCreateSheet> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  String _value = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final accent = transactionAccentColor(context, widget.isIncome ? 1 : 0);
    final normalized = _value.trim();
    final duplicated = widget.categories.contains(normalized);
    final canSubmit = normalized.isNotEmpty && !duplicated;

    return AnimatedPadding(
      duration: AppMotion.fast,
      curve: AppMotion.standard,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '添加${widget.isIncome ? '收入' : '支出'}分类',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: AppTheme.headingWeight,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: '关闭',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                key: const ValueKey('category-create-input'),
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                maxLength: 8,
                textInputAction: TextInputAction.done,
                onChanged: (value) => setState(() => _value = value),
                onSubmitted: (_) => _submit(canSubmit, normalized),
                decoration: InputDecoration(
                  labelText: '分类名称',
                  hintText: widget.isIncome ? '例如 奖金' : '例如 咖啡',
                  prefixIcon: Icon(Icons.category_outlined, color: accent),
                  errorText: duplicated ? '这个分类已经存在' : null,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const ValueKey('category-create-submit'),
                onPressed: canSubmit ? () => _submit(true, normalized) : null,
                icon: const Icon(Icons.add_rounded),
                label: const Text('添加分类'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit(bool canSubmit, String normalized) {
    if (!canSubmit) return;
    Navigator.of(context).pop(normalized);
  }
}

class _CategoryQuickItem extends StatelessWidget {
  const _CategoryQuickItem({
    required this.category,
    required this.icon,
    required this.selected,
    required this.isIncome,
    required this.onTap,
  });

  final String category;
  final IconData icon;
  final bool selected;
  final bool isIncome;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final accent = transactionAccentColor(context, isIncome ? 1 : 0);
    final mutedColor = colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        key: ValueKey('category-option-$category'),
        duration: AppMotion.fast,
        curve: AppMotion.standard,
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.12)
              : colorScheme.surfaceContainerHigh.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: selected ? accent : mutedColor),
                  const SizedBox(width: 6),
                  Text(
                    category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: selected ? accent : mutedColor,
                      fontWeight: selected
                          ? AppTheme.emphasisWeight
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TransactionSaveButton extends StatelessWidget {
  const TransactionSaveButton({
    super.key,
    required this.onPressed,
    required this.loading,
    required this.readyLabel,
    required this.loadingLabel,
  });

  final VoidCallback? onPressed;
  final bool loading;
  final String readyLabel;
  final String loadingLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final enabled = onPressed != null;

    return AppPressable(
      enabled: enabled,
      pressedScale: 0.98,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        curve: AppMotion.standard,
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: colorScheme.primary.withValues(alpha: 0.26),
                    blurRadius: 22,
                    spreadRadius: -8,
                    offset: const Offset(0, 10),
                  ),
                ]
              : null,
        ),
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            disabledBackgroundColor: colorScheme.surfaceContainerHighest,
            disabledForegroundColor: colorScheme.onSurfaceVariant,
            textStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: AppTheme.headingWeight,
              fontSize: 16,
            ),
          ),
          child: AnimatedSwitcher(
            duration: AppMotion.fast,
            child: loading
                ? Row(
                    key: ValueKey('transaction-save-loading-$loadingLabel'),
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(loadingLabel),
                    ],
                  )
                : Row(
                    key: ValueKey('transaction-save-ready-$readyLabel'),
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_rounded, size: 22),
                      const SizedBox(width: 8),
                      Text(readyLabel),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class TransactionResponsivePair extends StatelessWidget {
  const TransactionResponsivePair({
    super.key,
    required this.first,
    required this.second,
    this.breakpoint = 420,
  });

  final Widget first;
  final Widget second;
  final double breakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < breakpoint) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [first, const SizedBox(height: 12), second],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: 12),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}

Widget transactionTopFadeSlideTransition(
  Widget child,
  Animation<double> animation,
) {
  final curved = CurvedAnimation(
    parent: animation,
    curve: AppMotion.emphasized,
  );
  final offset = Tween<Offset>(
    begin: const Offset(0, -0.035),
    end: Offset.zero,
  ).animate(curved);

  return FadeTransition(
    opacity: animation,
    child: SlideTransition(position: offset, child: child),
  );
}

class _CurrencySearchSheet extends StatefulWidget {
  const _CurrencySearchSheet({
    required this.currencies,
    required this.selected,
  });
  final List<String> currencies;
  final String selected;
  @override
  State<_CurrencySearchSheet> createState() => _CurrencySearchSheetState();
}

class _CurrencySearchSheetState extends State<_CurrencySearchSheet> {
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final choices = widget.currencies
        .where(
          (code) => currencyDisplayLabel(
            code,
          ).toLowerCase().contains(_query.trim().toLowerCase()),
        )
        .toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final keyboard = MediaQuery.viewInsetsOf(context).bottom;
        final height = (constraints.maxHeight - keyboard - 20).clamp(
          0.0,
          MediaQuery.sizeOf(context).height * .7,
        );
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, keyboard + 20),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: height),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('选择币种', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: '搜索币种',
                      hintText: '名称、代码或符号',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (value) => setState(() => _query = value),
                  ),
                  if (choices.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('没有匹配的币种')),
                    ),
                  for (final code in choices)
                    Semantics(
                      selected: code == widget.selected,
                      button: true,
                      child: ListTile(
                        leading: CurrencyFlag(code: code),
                        title: Text(currencyDisplayLabel(code)),
                        trailing: code == widget.selected
                            ? const Icon(Icons.check_rounded)
                            : null,
                        onTap: () => Navigator.pop(context, code),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class TransactionFieldError extends StatelessWidget {
  const TransactionFieldError({super.key, required this.message});
  final String? message;
  @override
  Widget build(BuildContext context) => message == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Semantics(
            liveRegion: true,
            child: Text(
              message!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        );
}

void revealTransactionField(GlobalKey key, {FocusNode? focus}) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final context = key.currentContext;
    if (context == null || !context.mounted) return;
    focus?.requestFocus();
    Scrollable.ensureVisible(
      context,
      duration: MediaQuery.maybeOf(context)?.disableAnimations == true
          ? Duration.zero
          : const Duration(milliseconds: 220),
      alignment: .15,
    );
  });
}
