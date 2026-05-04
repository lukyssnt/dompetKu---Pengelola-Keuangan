import 'package:flutter/material.dart';
import '../theme/neo_theme.dart';

/// ══════════════════════════════════════════════════════════════════
/// NEO-BRUTALISM REUSABLE WIDGETS
/// ══════════════════════════════════════════════════════════════════

// ─── NEO CONTAINER ─────────────────────────────────────────────────
/// A container with thick black borders and hard drop shadow.
class NeoContainer extends StatelessWidget {
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderWidth;
  final Offset shadowOffset;
  final Color borderColor;
  final Color shadowColor;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  const NeoContainer({
    super.key,
    required this.child,
    this.color = NeoColors.white,
    this.padding,
    this.margin,
    this.borderWidth = 3,
    this.shadowOffset = const Offset(5, 5),
    this.borderColor = NeoColors.black,
    this.shadowColor = NeoColors.black,
    this.onTap,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final container = Container(
      width: width,
      height: height,
      padding: padding ?? const EdgeInsets.all(16),
      margin: margin,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: borderColor, width: borderWidth),
        borderRadius: NeoRadius.zero,
        boxShadow: NeoShadow.drop(offset: shadowOffset, color: shadowColor),
      ),
      child: child,
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: container,
      );
    }
    return container;
  }
}

// ─── NEO BUTTON ────────────────────────────────────────────────────
/// A bold, flat button with thick border and hard shadow.
class NeoButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final Color color;
  final Color textColor;
  final IconData? icon;
  final double borderWidth;
  final bool isExpanded;
  final bool isLoading;
  final EdgeInsetsGeometry? padding;

  const NeoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = NeoColors.electricYellow,
    this.textColor = NeoColors.black,
    this.icon,
    this.borderWidth = 3,
    this.isExpanded = false,
    this.isLoading = false,
    this.padding,
  });

  @override
  State<NeoButton> createState() => _NeoButtonState();
}

class _NeoButtonState extends State<NeoButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        width: widget.isExpanded ? double.infinity : null,
        padding: widget.padding ??
            const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          color: widget.color,
          border: Border.all(
            color: NeoColors.black,
            width: widget.borderWidth,
          ),
          borderRadius: NeoRadius.zero,
          boxShadow: _isPressed
              ? []
              : NeoShadow.drop(offset: const Offset(4, 4)),
        ),
        transform: _isPressed
            ? Matrix4.translationValues(4, 4, 0)
            : Matrix4.identity(),
        child: widget.isLoading
            ? const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: NeoColors.black,
                  ),
                ),
              )
            : Row(
                mainAxisSize:
                    widget.isExpanded ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, color: widget.textColor, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    widget.label,
                    style: NeoText.bodyBold.copyWith(
                      color: widget.textColor,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

// ─── NEO TOGGLE ────────────────────────────────────────────────────
/// A toggle/switch with neo-brutalism styling for fund type selection.
class NeoToggle extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color activeColor;
  final Color inactiveColor;

  const NeoToggle({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.activeColor = NeoColors.electricYellow,
    this.inactiveColor = NeoColors.lightGray,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: value ? activeColor : inactiveColor,
          border: Border.all(
            color: NeoColors.black,
            width: 3,
          ),
          borderRadius: NeoRadius.zero,
          boxShadow: value
              ? NeoShadow.drop(offset: const Offset(3, 3))
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: value ? NeoColors.black : NeoColors.white,
                border: Border.all(color: NeoColors.black, width: 2),
              ),
              child: value
                  ? const Icon(Icons.check, size: 12, color: NeoColors.white)
                  : null,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: NeoText.bodyBold.copyWith(
                fontSize: 13,
                color: NeoColors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── NEO CHIP ──────────────────────────────────────────────────────
/// A selectable chip/tag for filters or categories.
class NeoChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color selectedColor;
  final IconData? icon;

  const NeoChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.selectedColor = NeoColors.electricYellow,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? selectedColor : NeoColors.white,
          border: Border.all(
            color: NeoColors.black,
            width: isSelected ? 3 : 2,
          ),
          borderRadius: NeoRadius.zero,
          boxShadow:
              isSelected ? NeoShadow.drop(offset: const Offset(3, 3)) : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: NeoColors.black),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: NeoText.bodyBold.copyWith(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── NEO BADGE ─────────────────────────────────────────────────────
/// A small label badge for tags like "Modal", "Titipan", etc.
class NeoBadge extends StatelessWidget {
  final String label;
  final Color color;

  const NeoBadge({
    super.key,
    required this.label,
    this.color = NeoColors.electricYellow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: NeoColors.black, width: 2),
        borderRadius: NeoRadius.zero,
      ),
      child: Text(
        label.toUpperCase(),
        style: NeoText.label.copyWith(
          fontSize: 10,
          color: NeoColors.black,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// ─── NEO DIVIDER ───────────────────────────────────────────────────
class NeoDivider extends StatelessWidget {
  final double thickness;
  final Color color;
  final double height;

  const NeoDivider({
    super.key,
    this.thickness = 2,
    this.color = NeoColors.black,
    this.height = 24,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Center(
        child: Container(
          height: thickness,
          color: color,
        ),
      ),
    );
  }
}

// ─── NEO EMPTY STATE ───────────────────────────────────────────────
class NeoEmptyState extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;

  const NeoEmptyState({
    super.key,
    this.emoji = '📭',
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(title, style: NeoText.heading3, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: NeoText.body.copyWith(color: NeoColors.mediumGray),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
