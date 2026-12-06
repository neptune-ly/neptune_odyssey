// © 2026 Neptune.Fintech (neptune.ly) · Neptune Odyssey Community License v1.0

import 'package:flutter/material.dart';

import '../theme/accessibility.dart';
import '../theme/extensions.dart';
import '../theme/identity.dart';
import '../theme/neptune_theme.dart';
import 'neptune_icon_slot.dart';

/// A list tile for an account: avatar/icon, name + masked number, balance.
/// Theme-only, RTL-safe, 48dp-min target.
class NeptuneAccountTile extends StatelessWidget {
  final String name;
  final String maskedNumber;
  final String balance;

  /// The Material glyph in the leading tonal square. Ignored when [iconWidget]
  /// is supplied.
  final IconData? icon;

  /// A host-supplied mark rendered in the leading square instead of [icon] — a
  /// per-brand SVG, an [ImageIcon], a bank/account-product mark. White-label
  /// apps ship their own icon sets, so account rows never force Material glyphs
  /// on a brand.
  ///
  /// The widget is laid out in the same square the glyph would occupy and
  /// receives the [ColorScheme.onPrimaryContainer] tint through an [IconTheme] +
  /// [DefaultTextStyle] rather than a hard filter, so a multi-colour brand mark
  /// stays multi-colour. A monochrome SVG should inherit `currentColor` (i.e.
  /// read `IconTheme.of(context).color`).
  final Widget? iconWidget;

  final VoidCallback? onTap;

  /// The ISO code or symbol the [balance] is denominated in, when the visual
  /// string does not already carry it. Used only for the spoken form
  /// ("12,480.500 Libyan dinars"); nothing visible changes.
  final String? currency;

  /// Whether this row is the currently chosen account (account pickers).
  /// Spoken as "selected"; the visual is unchanged.
  final bool selected;

  /// RULE OR SLAB, when the HOST has to be the one to say.
  ///
  /// The tile reads `NptIdentity.ruledRegister` by default and that is still
  /// the right answer for almost every caller. It is the wrong answer for a
  /// brand whose LISTS are ruled and whose BUTTONS are stadiums, because that
  /// one flag carries both decisions: turning it on to rule the register also
  /// squares every call to action in the app. Two decisions on one bit is not
  /// a lever, it is a collision, and until the flags byte has room for a
  /// second one the host can state this half here.
  ///
  /// Null keeps the theme read, so no existing caller and no existing brand
  /// moves.
  final bool? ruled;

  const NeptuneAccountTile({
    super.key,
    required this.name,
    required this.maskedNumber,
    required this.balance,
    this.icon = Icons.account_balance_wallet_outlined,
    this.iconWidget,
    this.onTap,
    this.currency,
    this.selected = false,
    this.ruled,
  }) : assert(
          icon != null || iconWidget != null,
          'NeptuneAccountTile needs a glyph: pass `icon` (IconData) or `iconWidget`.',
        );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shape = Theme.of(context).extension<NptShape>()!;
    final textTheme = Theme.of(context).textTheme;
    final money = NeptuneTheme.moneyStyle(context, base: textTheme.titleMedium)
        .copyWith(color: scheme.onSurface);
    final strings = NeptuneAccessibility.of(context);

    // ONE stop per account: "Salary account, ending in 4 8 2 1, balance
    // 12,480.500 Libyan dinars, button". Without the merge a screen reader
    // walks three fragments and the balance is a bare digit string.
    final spoken = [
      name,
      NeptuneAccessibility.maskedNumber(context, maskedNumber),
      '${strings.balance} ${NeptuneAccessibility.money(context, balance, currency: currency)}',
    ].join(', ');

    // THE RULED REGISTER (`NptIdentity.ruledRegister`). A brand that draws
    // structure in lines gets the same row with no slab under it and a
    // hairline around it: the tone step is what makes a tile read as a card
    // floating on the page, and removing it is what makes it read as a row
    // ruled onto it. Everything else - the glyph, the measure, the tabular
    // balance at the end edge - is identical, so the two registers stay one
    // component rather than two.
    final ruled = this.ruled ??
        Theme.of(context).extension<NptIdentity>()!.ruledRegister;

    // At large text the balance and the name cannot both hold a line: the row
    // is 44dp of glyph plus two gaps before either of them starts. So above
    // this step the balance moves UNDER the name column instead of competing
    // with it for the same line. `minHeight: 64` is a floor, so the row simply
    // grows.
    final stacked = MediaQuery.textScalerOf(context).scale(14) > 20;

    // ONE line, always, and never ellipsized. A truncated account NAME is
    // recoverable from the masked number beside it; a truncated BALANCE is a
    // different figure on the screen that decides a transfer, and a balance
    // broken across lines is worse than either. When the figure is wider than
    // the room it is allowed, the FittedBox below shrinks it instead - a
    // smaller number is bad for low vision, a wrong one is not a number.
    final balanceText = Text(
      balance,
      maxLines: 1,
      softWrap: false,
      textAlign: stacked ? TextAlign.start : TextAlign.end,
      style: money,
    );

    // A RULE, NOT AN OUTLINE. The ruled branch used to draw a hairline BORDER
    // around the row with the fill removed, which is still a box — eight of
    // them down a page is eight objects where there is one list, and it is the
    // shape that makes an account page read as a form rather than as a
    // statement. A register separates rows with the line BETWEEN them: no
    // border, no corner, no fill, and the rule runs to both edges of whatever
    // the row is given, because a rule that stops short of the edge is a box
    // drawn on three sides.
    return Material(
      color: ruled
          ? scheme.surfaceContainerLow.withValues(alpha: 0)
          : scheme.surfaceContainerLow,
      shape: ruled
          ? const RoundedRectangleBorder()
          : RoundedRectangleBorder(borderRadius: shape.rMd),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: onTap != null,
        selected: selected,
        label: spoken,
        excludeSemantics: true,
        child: InkWell(
        onTap: onTap,
        child: _maybeRuled(context, ruled, scheme, ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(
                horizontal: ruled ? 0 : 16, vertical: 12),
            child: LayoutBuilder(
                builder: (context, constraints) {
            // What the two text columns actually compete for, once the 44dp
            // glyph and the two gaps are spent.
            final measure = constraints.maxWidth - 44 - 16 - 12;

            // The ceiling, and both sides of it are measured rather than
            // chosen. A realistic long balance must clear it at full size -
            // `LYD 1,234,567.890` is ~162dp of a 286dp measure, i.e. 0.568 -
            // and the 42% left to the name column must still seat the masked
            // number on one line, which needs ~112dp, i.e. a ceiling under
            // 0.610. 0.58 sits inside that window with room on both sides.
            final balanceCeiling = measure * 0.58;

            return Row(
              children: [
                SizedBox(
                  width: 44,
                  height: 44,
                  // A filled chip inside a ruled row is a second slab smuggled
                  // back in - and on this component the only one left, so it
                  // becomes the loudest object in the group. An OUTLINED chip
                  // is the same object with its fill taken out: still a box,
                  // still drawn once per row, still saying nothing. The ruled
                  // register sets the mark bare in the slot the chip occupied.
                  child: ruled
                      ? Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: NeptuneIconSlot(
                            icon: icon,
                            iconWidget: iconWidget,
                            color: scheme.primary,
                          ),
                        )
                      : DecoratedBox(
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: shape.rSm,
                          ),
                          child: Align(
                            alignment: AlignmentDirectional.center,
                            child: NeptuneIconSlot(
                              icon: icon,
                              iconWidget: iconWidget,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // TWO lines before an ellipsis (3.2.9). On a money
                      // screen the name is how the customer knows which
                      // account pays: one line cut "Current Account" to
                      // "Current Accou…" beside a wide balance. The balance
                      // still keeps its one line and its 58% ceiling.
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall,
                      ),
                      Text(
                        maskedNumber,
                        // The ceiling above is what keeps this line fed; this
                        // is what makes the 2.31.1 tower impossible rather
                        // than merely unlikely. A masked number is one
                        // unbreakable token, so in any squeeze it wrapped to
                        // one character per line and took the row's height
                        // with it. Ellipsis is safe here in a way it never was
                        // on the balance: the digits are already redacted, and
                        // the semantics label speaks them in full regardless.
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      if (stacked) ...[
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: balanceText,
                        ),
                      ],
                    ],
                  ),
                ),
                // The balance takes no flex, so it is measured FIRST at its
                // own width and the name column gets what is left. Before
                // 2.31.1 both were flex children of weight 1: they split the
                // row down the middle and the balance lost digits to a half it
                // had no claim on.
                //
                // Measured-first with no ceiling is then how 2.31.1 starved the
                // name: a real balance of `14,678,363.00` claims 235.9 of 358dp
                // and leaves the column 18dp, and a masked number is ONE
                // unbreakable token - so the row stopped being a row and became
                // a tower one character wide. Hence the ceiling: the balance
                // may take a clear majority of the measure and no more.
                if (!stacked) ...[
                  const SizedBox(width: 12),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: balanceCeiling),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerEnd,
                      child: balanceText,
                    ),
                  ),
                ],
              ],
            );
                }),
          ),
        )),
        ),
      ),
    );
  }

  /// The rule under a ruled row, and nothing at all under a slab one.
  Widget _maybeRuled(
    BuildContext context,
    bool ruled,
    ColorScheme scheme,
    Widget row,
  ) {
    if (!ruled) return row;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row,
        Divider(height: 1, thickness: 1, color: scheme.outlineVariant),
      ],
    );
  }
}
