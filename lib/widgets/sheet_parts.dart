import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../utils/text_fit.dart';

/// Slim drag handle for bottom sheets. The stock one reserves a tall empty
/// strip; this one keeps the content close to the top edge.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 32,
        height: 4,
        margin: const EdgeInsets.only(top: 8, bottom: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.onSurfaceVariant
              .withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

/// Sheet title row: a back button, a tinted icon, the title with an optional
/// line under it and optional extra actions. Tapping outside a sheet already
/// closes everything, so the button steps back one level instead.
class SheetHeader extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final String title;
  final String? subtitle;
  final List<Widget> actions;

  /// What the back button does; pops the sheet's route when null.
  final VoidCallback? onBack;

  const SheetHeader({
    super.key,
    required this.icon,
    required this.title,
    this.color,
    this.subtitle,
    this.actions = const [],
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = color ?? theme.colorScheme.primary;
    final roomy = needsRoomyLayout(context);
    return Row(
      // The back button stays at the top next to a title of many lines.
      crossAxisAlignment: roomy
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        IconButton(
          tooltip: context.l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: onBack ?? () => Navigator.of(context).pop(),
        ),
        const SizedBox(width: 4),
        // Decoration only: with large text the title needs the width.
        if (!roomy) ...[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: tint, size: 26),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: roomy ? null : 2,
                overflow: roomy ? null : TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  maxLines: roomy ? null : 2,
                  overflow: roomy ? null : TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        ...actions,
      ],
    );
  }
}

/// Big action tile: a large icon on a tinted square over its label. Put
/// several in a [SheetTileRow] so they share the sheet's width.
class SheetTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  /// Null shows the tile dimmed and not tappable.
  final VoidCallback? onTap;

  const SheetTile({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  static const _sidePadding = 2.0;

  Widget _iconBox(double size) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Icon(icon, color: color, size: size * 4 / 7),
  );

  @override
  Widget build(BuildContext context) {
    final tile = InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 8,
          horizontal: _sidePadding,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _iconBox(56),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
    return onTap == null ? Opacity(opacity: 0.4, child: tile) : tile;
  }
}

/// Tiles side by side, each an equal share of the width.
class SheetTileRow extends StatelessWidget {
  final List<SheetTile> tiles;

  /// List the tiles under each other when a label does not fit its share of
  /// the width (large system text).
  final bool stackWhenTight;

  const SheetTileRow(this.tiles, {super.key, this.stackWhenTight = false});

  /// Whether every label fits when the [tiles] share [width].
  static bool fits(
    BuildContext context,
    List<SheetTile> tiles,
    double width, {
    int maxLines = 2,
  }) {
    final style = Theme.of(context).textTheme.bodyMedium;
    final share = width / tiles.length - 2 * SheetTile._sidePadding;
    return tiles.every(
      (t) => textFits(
        context,
        t.label,
        style: style,
        width: share,
        maxLines: maxLines,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!stackWhenTight) return _row();
    return LayoutBuilder(
      builder: (context, constraints) =>
          fits(context, tiles, constraints.maxWidth)
          ? _row()
          : SheetTileList(tiles),
    );
  }

  Widget _row() => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [for (final t in tiles) Expanded(child: t)],
  );
}

/// Tiles under each other: the icon, then the whole label beside it.
class SheetTileList extends StatelessWidget {
  final List<SheetTile> tiles;

  const SheetTileList(this.tiles, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final t in tiles) _line(context, t)],
    );
  }

  Widget _line(BuildContext context, SheetTile tile) {
    final line = InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: tile.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Row(
          children: [
            tile._iconBox(48),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                tile.label,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    );
    return tile.onTap == null ? Opacity(opacity: 0.4, child: line) : line;
  }
}

/// Panel docked at the bottom of the map while the user aims the crosshair in
/// the middle of it. With large text the panel still ends below the crosshair:
/// [children] scroll when they don't fit, the [tiles] always stay in view.
/// Put the way back first in [children], so it is seen without scrolling.
class CrosshairPanel extends StatelessWidget {
  final List<Widget> children;
  final List<SheetTile> tiles;

  /// Index in [tiles] of the action that keeps its label when not all fit.
  final int mainTile;

  /// Lets the panel grow over the crosshair, e.g. while a list is open or a
  /// name is typed.
  final bool coversCrosshair;

  const CrosshairPanel({
    super.key,
    required this.children,
    required this.tiles,
    required this.mainTile,
    this.coversCrosshair = false,
  });

  /// Half of the 44 px crosshair and a little air.
  static const _crosshairRoom = 24.0;

  /// Below this the crosshair can't be kept clear (landscape phones).
  static const _minHeight = 200.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        final free = height / 2 - _crosshairRoom;
        final maxHeight =
            !hasLargeText(context) || coversCrosshair || free < _minHeight
            ? height
            : free;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Material(
            elevation: 8,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            clipBehavior: Clip.antiAlias,
            color: Theme.of(context).colorScheme.surface,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: children,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    LayoutBuilder(
                      builder: (context, constraints) =>
                          SheetTileRow.fits(
                            context,
                            tiles,
                            constraints.maxWidth,
                            // Two enlarged lines would take the height
                            // from what scrolls above.
                            maxLines: needsRoomyLayout(context) ? 1 : 2,
                          )
                          ? SheetTileRow(tiles)
                          : _compactTiles(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// The main action with its label on a full-width button, the others as
  /// large icons under it.
  Widget _compactTiles(BuildContext context) {
    final main = tiles[mainTile];
    final button = Material(
      color: main.color.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: main.onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(main.icon, color: main.color, size: 32),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    main.label,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        main.onTap == null ? Opacity(opacity: 0.4, child: button) : button,
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final t in tiles)
              if (t != main)
                IconButton(
                  tooltip: t.label,
                  onPressed: t.onTap,
                  iconSize: 32,
                  constraints: BoxConstraints.tightFor(
                    width: math.max(56, 200 / tiles.length),
                    height: 56,
                  ),
                  style: IconButton.styleFrom(
                    foregroundColor: t.color,
                    backgroundColor: t.color.withValues(alpha: 0.16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: Icon(t.icon),
                ),
          ],
        ),
      ],
    );
  }
}
