// © 2026 Neptune.Fintech (neptune.ly) · Neptune Odyssey Community License v1.0

import 'package:flutter/material.dart';

import '../theme/accessibility.dart';
import '../theme/extensions.dart';
import '../theme/identity.dart';
import 'neptune_pocket.dart';

/// The page-level masthead (web `<npt-page-header>`): a display-font title, an
/// optional supporting subtitle below, and trailing actions inline-end of the
/// title row. Theme-only, RTL-safe.
class NeptunePageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? actions;

  const NeptunePageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final type = Theme.of(context).extension<NptType>()!;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: text.displaySmall?.copyWith(
                      fontFamily: type.display,
                      fontWeight: type.displayFontWeight,
                      letterSpacing: type.displayTracking,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ),
              if (actions != null && actions!.isNotEmpty) ...[
                const SizedBox(width: 16),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: actions!,
                ),
              ],
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              style: text.titleMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

/// A themed pill search field (web `<npt-search-field>`): a rounded
/// surface-container with a leading magnifier and a borderless [TextField].
/// Theme-only, RTL-safe.
///
/// A clear button sits at the inline end whenever there is text. It empties
/// the field, reports `''` through [onChanged] and drops the keyboard: leaving
/// it up over an empty query hides the list the customer just went back to.
/// Set [showClearButton] to false to never show it.
class NeptuneSearchField extends StatefulWidget {
  final String? hint;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;

  /// Whether the clear button appears while the field has text. It never
  /// appears on an empty field, whatever this says.
  final bool showClearButton;

  const NeptuneSearchField({
    super.key,
    this.hint,
    this.onChanged,
    this.controller,
    this.showClearButton = true,
  });

  @override
  State<NeptuneSearchField> createState() => _NeptuneSearchFieldState();
}

class _NeptuneSearchFieldState extends State<NeptuneSearchField> {
  /// Owned only when the host passes no controller: the clear button has to
  /// read the text, so there is always a controller to listen to.
  TextEditingController? _ownController;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  @override
  void didUpdateWidget(NeptuneSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == null && widget.controller != null) {
      _ownController?.dispose();
      _ownController = null;
    } else if (oldWidget.controller != null && widget.controller == null) {
      // Carry the text over rather than blanking the field under the user.
      _ownController =
          TextEditingController.fromValue(oldWidget.controller!.value);
    }
  }

  @override
  void dispose() {
    _ownController?.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shape = Theme.of(context).extension<NptShape>()!;
    final text = Theme.of(context).textTheme;
    final a11y = NeptuneAccessibility.of(context);

    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(shape.full),
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Icon(Icons.search, size: 20, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              label: widget.hint ?? a11y.search,
              child: TextField(
                controller: _controller,
                onChanged: widget.onChanged,
                style: text.bodyLarge?.copyWith(color: scheme.onSurface),
                cursorColor: scheme.primary,
                decoration: InputDecoration(
                  isDense: true,
                  // The pill Container is the field's only chrome. The theme's
                  // inputDecorationTheme supplies per-state borders and a fill
                  // that would outrank `border` alone and draw a second box
                  // around just the text area, so every state is cleared here.
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  hintText: widget.hint ?? a11y.search,
                  hintStyle: text.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                  contentPadding:
                      const EdgeInsetsDirectional.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          if (widget.showClearButton)
            // In the Row, not over the pill: long text stops short of the
            // button instead of running underneath it.
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _controller,
              builder: (context, value, _) {
                if (value.text.isEmpty) return const SizedBox.shrink();
                return IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  color: scheme.onSurfaceVariant,
                  tooltip: a11y.clear,
                  onPressed: _clear,
                );
              },
            ),
        ],
      ),
    );
  }
}

/// A centred placeholder for empty collections (web `<npt-empty-state>`): a
/// display-font title, an optional supporting message, an optional action,
/// and above them either an icon in a tinted circle or a flat drawing —
/// whichever the BRAND's tone calls for (`NptIdentity.illustratedEmptyStates`).
///
/// THE CALLER NEVER ASKS WHICH BRAND IT IS. Fifty-three call sites in one host
/// app reach this widget, and any design that needed each of them to know
/// whether its bank illustrates would have been fifty-three places to get it
/// wrong. The call site names the SUBJECT ([art]) and the theme decides
/// whether a subject is drawn at all; a brand whose tone is measured keeps the
/// icon it has today and nothing moves.
class NeptuneEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  /// WHICH drawing, for a brand that illustrates. Ignored entirely by a brand
  /// that does not, so every call site can name one safely.
  ///
  /// The default is deliberately the most general of the six: an empty list is
  /// usually just quiet, and a caller that has not thought about which picture
  /// it wants should get the one that claims the least.
  final NptSpotArtKind art;

  const NeptuneEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
    this.art = NptSpotArtKind.quiet,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shape = Theme.of(context).extension<NptShape>()!;
    final type = Theme.of(context).extension<NptType>()!;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 24, vertical: 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (Theme.of(context).extension<NptIdentity>()?.illustratedEmptyStates
              ?? false)
            NeptuneSpotArt(art, size: 140)
          else
            ExcludeSemantics(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(shape.full),
                ),
                child: Icon(icon, size: 28, color: scheme.onSurfaceVariant),
              ),
            ),
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: text.titleLarge?.copyWith(
                fontFamily: type.display,
                fontWeight: type.displayFontWeight,
                color: scheme.onSurface,
              ),
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 8),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
          if (action != null) ...[
            const SizedBox(height: 16),
            action!,
          ],
        ],
      ),
    );
  }
}

/// Tone of a [NeptuneAlert] — drives its tinted background and accent colour.
enum NeptuneAlertTone { info, success, warning, danger }

/// An inline tonal alert (web `<npt-alert>`): a tinted background (alpha-blended
/// by [tone]), a leading icon in the tone, and an optional title above the
/// message. No accent bar at the edge (3.3.0): the ground, the glyph and the
/// spoken word already say the tone. Theme-only, RTL-safe.
///
/// UNDER THE RULED REGISTER (`NptIdentity.ruledRegister`) it is a flat NOTICE:
/// one tonal ground (`secondaryContainer`) for every tone, no accent bar, and
/// the tone carried by the glyph and the title alone, set on a title row with
/// the message beneath at body size. Information is ink; success, warning and
/// danger are their own roles. A tone is never carried by a wash of colour
/// behind the words, so it survives every ground a brand puts a notice on.
class NeptuneAlert extends StatelessWidget {
  final String message;
  final NeptuneAlertTone tone;
  final String? title;
  final IconData? icon;

  const NeptuneAlert({
    super.key,
    required this.message,
    this.tone = NeptuneAlertTone.info,
    this.title,
    this.icon,
  });

  /// The accent colour for [tone], drawn from the active scheme / Neptune roles.
  Color _accent(ColorScheme scheme, NptColors npt) => switch (tone) {
        NeptuneAlertTone.info => scheme.secondary,
        NeptuneAlertTone.success => npt.success,
        NeptuneAlertTone.warning => scheme.tertiary,
        NeptuneAlertTone.danger => scheme.error,
      };

  /// The default leading icon for [tone].
  IconData _defaultIcon() => switch (tone) {
        NeptuneAlertTone.info => Icons.info_outline,
        NeptuneAlertTone.success => Icons.check_circle_outline,
        NeptuneAlertTone.warning => Icons.warning_amber_outlined,
        NeptuneAlertTone.danger => Icons.error_outline,
      };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shape = Theme.of(context).extension<NptShape>()!;
    final npt = Theme.of(context).extension<NptColors>()!;
    final text = Theme.of(context).textTheme;
    final accent = _accent(scheme, npt);
    final strings = NeptuneAccessibility.of(context);

    // The tone is a colour and a glyph; it is spoken as a word first so
    // "warning" and "error" are never carried by red alone. An alert arrives
    // without a tap, so it is a live region: it reads itself out.
    final toneWord = switch (tone) {
      NeptuneAlertTone.info => strings.info,
      NeptuneAlertTone.success => strings.success,
      NeptuneAlertTone.warning => strings.warning,
      NeptuneAlertTone.danger => strings.error,
    };
    final spoken = [toneWord, if (title != null) title!, message].join(': ');
    final ruled =
        Theme.of(context).extension<NptIdentity>()?.ruledRegister ?? false;
    if (ruled) {
      final tint = tone == NeptuneAlertTone.info ? scheme.onSurface : accent;
      final glyph = Icon(icon ?? _defaultIcon(), size: 24, color: tint);
      return Semantics(
        liveRegion: true,
        label: spoken,
        excludeSemantics: true,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsetsDirectional.all(16),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: shape.rMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title != null) ...[
                Row(
                  children: [
                    glyph,
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title!,
                        style: text.labelLarge?.copyWith(color: tint),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: text.bodyLarge?.copyWith(color: scheme.onSurface),
                ),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    glyph,
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        message,
                        style:
                            text.bodyLarge?.copyWith(color: scheme.onSurface),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      );
    }

    return Semantics(
      liveRegion: true,
      label: spoken,
      excludeSemantics: true,
      child: Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: shape.rMd,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? _defaultIcon(), size: 20, color: accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: text.labelLarge?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  message,
                  style: text.bodyMedium?.copyWith(color: scheme.onSurface),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

/// A full-width banner (web banner surface): a [secondaryContainer] strip with
/// an optional leading icon, a message, and an optional trailing action.
/// Theme-only, RTL-safe.
class NeptuneBanner extends StatelessWidget {
  final String message;
  final Widget? action;
  final IconData? icon;

  const NeptuneBanner({
    super.key,
    required this.message,
    this.action,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shape = Theme.of(context).extension<NptShape>()!;
    final text = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: shape.rMd,
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            ExcludeSemantics(
              child: Icon(icon, size: 20, color: scheme.onSecondaryContainer),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: text.bodyMedium
                    ?.copyWith(color: scheme.onSecondaryContainer),
              ),
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: 12),
            action!,
          ],
        ],
      ),
    );
  }
}

/// A loading placeholder block (web `<npt-skeleton>`): a rounded
/// surface-container-highest bone. Set [circle] for an avatar-style dot.
/// Theme-only, RTL-safe.
class NeptuneSkeleton extends StatelessWidget {
  final double? width;
  final double height;
  final bool circle;

  const NeptuneSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.circle = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shape = Theme.of(context).extension<NptShape>()!;

    return Container(
      width: circle ? height : width,
      height: height,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: circle ? BorderRadius.circular(shape.full) : shape.rSm,
      ),
    );
  }
}
