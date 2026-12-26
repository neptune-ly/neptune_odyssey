// © 2026 Neptune.Fintech (neptune.ly) · Neptune Odyssey Community License v1.0

import 'package:flutter/material.dart';

import '../theme/accessibility.dart';
import '../theme/extensions.dart';
import '../theme/feedback.dart';

/// The busy face of a button: the spinner replaces the visible label, so the
/// label must be re-attached for assistive technology or the button becomes an
/// anonymous "button, disabled". The spinner itself says nothing.
Widget neptuneBusyLabel(BuildContext context, String label, Widget spinner) {
  final strings = NeptuneAccessibility.of(context);
  return Semantics(
    label: '$label, ${strings.loading}',
    liveRegion: true,
    child: ExcludeSemantics(child: spinner),
  );
}

/// Visual style for [NeptuneButton], mirroring the web `<npt-button>` variants.
enum NeptuneButtonStyle { filled, tonal, outlined, text }

/// The brand action button. Maps onto the Material button family so it inherits
/// the active theme's pill shape and ≥48dp target — theme-only, RTL-safe.
class NeptuneButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final NeptuneButtonStyle variant;
  final bool expand;
  final bool busy;

  const NeptuneButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = NeptuneButtonStyle.filled,
    this.expand = false,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onTap = busy ? null : onPressed;
    final hasIcon = icon != null && !busy;

    Widget spinner(Color c) => neptuneBusyLabel(
          context,
          label,
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(c),
            ),
          ),
        );

    final Widget button;
    switch (variant) {
      case NeptuneButtonStyle.filled:
        // Full width is the page's one forward action, so it is drawn as
        // [NeptuneCta] is; an inline filled button stays the primary.
        // Busy is not disabled: the button keeps its own colours while it works, so the spinner always sits on
        // the ground it was chosen for (onPrimary on primary), whatever the customer's palette is. The grey
        // disabled ground put a dark spinner on dark grey as soon as the personalised colour moved.
        final style = expand
            ? _forwardStyle(context, busy: busy)
            : busy
                ? FilledButton.styleFrom(
                    disabledBackgroundColor: scheme.primary,
                    disabledForegroundColor: scheme.onPrimary,
                  )
                : null;
        final ink = expand
            ? Theme.of(context).extension<NptColors>()?.onAccent ??
                scheme.onPrimary
            : scheme.onPrimary;
        button = hasIcon
            ? FilledButton.icon(onPressed: onTap, style: style, icon: Icon(icon, size: 20), label: Text(label, textAlign: TextAlign.center))
            : FilledButton(
                onPressed: onTap,
                style: style,
                child: busy ? spinner(ink) : Text(label, textAlign: TextAlign.center),
              );
      case NeptuneButtonStyle.tonal:
        button = hasIcon
            ? FilledButton.tonalIcon(onPressed: onTap, icon: Icon(icon, size: 20), label: Text(label, textAlign: TextAlign.center))
            : FilledButton.tonal(
                onPressed: onTap,
                style: busy
                    ? FilledButton.styleFrom(
                        disabledBackgroundColor: scheme.secondaryContainer,
                        disabledForegroundColor: scheme.onSecondaryContainer,
                      )
                    : null,
                child: busy ? spinner(scheme.onSecondaryContainer) : Text(label, textAlign: TextAlign.center),
              );
      case NeptuneButtonStyle.outlined:
        button = hasIcon
            ? OutlinedButton.icon(onPressed: onTap, icon: Icon(icon, size: 20), label: Text(label, textAlign: TextAlign.center))
            : OutlinedButton(onPressed: onTap, child: busy ? spinner(scheme.primary) : Text(label, textAlign: TextAlign.center));
      case NeptuneButtonStyle.text:
        button = hasIcon
            ? TextButton.icon(onPressed: onTap, icon: Icon(icon, size: 20), label: Text(label, textAlign: TextAlign.center))
            : TextButton(onPressed: onTap, child: busy ? spinner(scheme.primary) : Text(label, textAlign: TextAlign.center));
    }

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// The forward call-to-action (web `<npt-cta>`): the theme's own filled button,
/// full width by default, in the brand's direction accent.
///
/// It is the SAME button as [NeptuneButton] - one height, one corner, one label
/// style, flat - so a page that swaps to `NeptuneButton(busy: true)` while it
/// waits does not change shape or colour. It carried a sheen sweeping across it
/// every 4.8s, a coloured glow and a nudging arrow until 3.3.0: two controllers
/// repainting on every form for as long as it was open, and motion that
/// reported nothing. RTL-safe (the arrow's glyph mirrors itself).
class NeptuneCta extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool arrow;
  final bool expand;

  /// Secondary tone: secondary-container fill (web `variant="tonal"`).
  final bool tonal;

  const NeptuneCta({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.arrow = false,
    this.expand = true,
    this.tonal = false,
  });

  @override
  Widget build(BuildContext context) {
    final feedback = Theme.of(context).extension<NptFeedback>();
    final onTap = onPressed == null
        ? null
        : () {
            feedback?.trigger(NptFeedbackCue.tap);
            onPressed!();
          };
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20),
          const SizedBox(width: 8),
        ],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
        if (arrow) ...[
          const SizedBox(width: 8),
          // `arrow_forward_rounded` matches the text direction by itself:
          // choosing the back arrow under RTL would mirror it twice.
          const Icon(Icons.arrow_forward_rounded, size: 20),
        ],
      ],
    );
    final button = tonal
        ? FilledButton.tonal(onPressed: onTap, child: child)
        : FilledButton(
            onPressed: onTap, style: _forwardStyle(context), child: child);
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// A page's one forward action wears the brand's direction accent, which is the
/// primary for every brand that declares no other.
ButtonStyle? _forwardStyle(BuildContext context, {bool busy = false}) {
  final theme = Theme.of(context);
  final colors = theme.extension<NptColors>();
  final fill = colors?.accent ?? theme.colorScheme.primary;
  final ink = colors?.onAccent ?? theme.colorScheme.onPrimary;
  if (!busy && fill == theme.colorScheme.primary) return null;
  return FilledButton.styleFrom(
    backgroundColor: fill,
    foregroundColor: ink,
    disabledBackgroundColor: busy ? fill : null,
    disabledForegroundColor: busy ? ink : null,
  );
}
