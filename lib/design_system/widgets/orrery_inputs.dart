import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../icons/orrery_symbols.dart';

import '../tokens/orrery_colors.dart';
import '../tokens/orrery_tokens.dart';
import '../tokens/orrery_typography.dart';
import 'orrery_pressable.dart';

/// Token-styled text field used in dialogs and composer forms.
class OrreryTextField extends StatelessWidget {
  const OrreryTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.errorText,
    this.keyboardType,
    this.inputFormatters,
    this.maxLines = 1,
    this.minLines,
    this.prefixText,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.focusNode,
    this.enabled = true,
    this.prefix,
    this.suffix,
    this.fieldKey,
    this.obscureText = false,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? errorText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLines;
  final int? minLines;
  final String? prefixText;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final bool enabled;
  final Widget? prefix;
  final Widget? suffix;
  final Key? fieldKey;
  final bool obscureText;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final Widget field = TextField(
      key: fieldKey,
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      autofocus: autofocus,
      obscureText: obscureText,
      enableSuggestions: !obscureText,
      autocorrect: !obscureText,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: obscureText ? 1 : maxLines,
      minLines: obscureText ? 1 : minLines,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: textInputAction,
      style: OrreryTypography.body(colors.ink),
      cursorColor: colors.brand,
      decoration: InputDecoration(
        hintText: hint,
        errorText: errorText,
        prefixText: prefixText,
        prefixStyle: OrreryTypography.body(colors.muted),
        prefixIcon: prefix,
        suffixIcon: suffix,
        errorMaxLines: 3,
        counterText: '',
      ),
    );
    final String? fieldLabel = label;
    if (fieldLabel == null || fieldLabel.isEmpty) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            fieldLabel,
            style: OrreryTypography.labelSmall(colors.muted),
          ),
        ),
        field,
      ],
    );
  }
}

/// One selectable row in [OrreryOptionList].
class OrreryOption<T> {
  const OrreryOption({required this.value, required this.label, this.key});

  final T value;
  final String label;
  final Key? key;
}

/// Vertical single-choice list used on settings screens. Every option gets the
/// same row geometry, so choices never wrap into lopsided chip rows and long
/// labels stay readable at 2× text.
class OrreryOptionList<T> extends StatelessWidget {
  const OrreryOptionList({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.enabled = true,
  });

  final List<OrreryOption<T>> options;
  final T selected;
  final ValueChanged<T>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.soft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < options.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 3),
            _OptionRow<T>(
              key: options[i].key,
              option: options[i],
              selected: options[i].value == selected,
              enabled: enabled,
              onTap: onChanged == null
                  ? null
                  : () => onChanged!(options[i].value),
            ),
          ],
        ],
      ),
    );
  }
}

class _OptionRow<T> extends StatelessWidget {
  const _OptionRow({
    super.key,
    required this.option,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final OrreryOption<T> option;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final bool active = enabled && onTap != null;
    final Color fg = selected
        ? (active ? colors.brand : colors.muted)
        : colors.ink;
    return Semantics(
      button: true,
      selected: selected,
      enabled: active,
      label: option.label,
      excludeSemantics: true,
      child: OrreryPressable(
        onTap: active ? onTap : null,
        enabled: active,
        semanticLabel: option.label,
        pressedScale: 0.985,
        child: AnimatedContainer(
          duration: OrreryMotion.of(context, OrreryMotion.fast),
          curve: OrreryMotion.enterCurve,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? colors.tint : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(option.label, style: OrreryTypography.label(fg)),
              ),
              const SizedBox(width: 10),
              AnimatedContainer(
                duration: OrreryMotion.of(context, OrreryMotion.fast),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: selected ? colors.brand : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? colors.brand : colors.outline,
                    width: 1.6,
                  ),
                ),
                child: selected
                    ? Icon(
                        OrrerySymbols.check_rounded,
                        size: 15,
                        color: colors.onBrand,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rounded selectable chip used in forms, filters and appearance choices.
class OrreryChoiceChip extends StatelessWidget {
  const OrreryChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.selectedBackground,
    this.selectedForeground,
    this.unselectedBackground,
    this.unselectedForeground,
    this.enabled = true,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? selectedBackground;
  final Color? selectedForeground;
  final Color? unselectedBackground;
  final Color? unselectedForeground;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final Color bg = !enabled
        ? colors.soft
        : selected
        ? (selectedBackground ?? colors.tint)
        : (unselectedBackground ?? colors.soft);
    final Color fg = !enabled
        ? colors.muted
        : selected
        ? (selectedForeground ?? colors.brand)
        : (unselectedForeground ?? colors.ink);
    final BorderSide side = selected && enabled
        ? BorderSide(color: colors.brand, width: 1.5)
        : BorderSide(color: colors.outline);
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: OrreryPressable(
        enabled: enabled,
        onTap: enabled ? onTap : null,
        semanticLabel: label,
        child: AnimatedContainer(
          duration: OrreryMotion.of(context, OrreryMotion.fast),
          curve: OrreryMotion.enterCurve,
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: OrreryRadius.pillShape,
            border: Border.fromBorderSide(side),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 17, color: fg),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: OrreryTypography.label(fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Four-way (or N-way) tab control. On normal text sizes it renders a pill
/// segmented track; with large text it falls back to wrapping chips so labels
/// are never clipped.
class OrreryTabs<T> extends StatelessWidget {
  const OrreryTabs({
    super.key,
    required this.values,
    required this.labelOf,
    required this.selected,
    required this.onChanged,
  });

  final List<T> values;
  final String Function(T value) labelOf;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final double factor = MediaQuery.textScalerOf(context).scale(14) / 14;
    if (factor >= 1.45) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: <Widget>[
          for (final T value in values)
            OrreryChoiceChip(
              label: labelOf(value),
              selected: value == selected,
              onTap: () => onChanged(value),
            ),
        ],
      );
    }
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.soft,
        borderRadius: OrreryRadius.pillShape,
      ),
      child: Row(
        children: <Widget>[
          for (final T value in values)
            Expanded(
              child: _SegmentTab(
                label: labelOf(value),
                selected: value == selected,
                onTap: () => onChanged(value),
              ),
            ),
        ],
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: OrreryPressable(
        onTap: onTap,
        semanticLabel: label,
        child: AnimatedContainer(
          duration: OrreryMotion.of(context, OrreryMotion.normal),
          curve: OrreryMotion.enterCurve,
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? colors.brand : Colors.transparent,
            borderRadius: OrreryRadius.pillShape,
          ),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: OrreryTypography.label(
                selected ? colors.onBrand : colors.muted,
              ).copyWith(fontSize: 14),
            ),
          ),
        ),
      ),
    );
  }
}

/// Settings switch row with wrapping title/subtitle.
class OrrerySwitchRow extends StatelessWidget {
  const OrrerySwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: OrreryTypography.bodyStrong(colors.ink)),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: OrreryTypography.bodySmall(colors.muted),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}
