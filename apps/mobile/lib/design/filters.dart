import 'package:material_ui/material_ui.dart';

import 'spacing.dart';

/// A rounded drop-down button for one filter. Tinted when it narrows the
/// list, so an active filter is visible at a glance.
class FilterPill<T> extends StatelessWidget {
  const FilterPill({
    super.key,
    required this.icon,
    required this.label,
    required this.active,
    required this.tooltip,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final IconData icon;
  final String label;
  final bool active;
  final String tooltip;
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = active ? scheme.onSecondaryContainer : scheme.onSurfaceVariant;
    return PopupMenuButton<int>(
      tooltip: tooltip,
      position: PopupMenuPosition.under,
      onSelected: (i) => onSelected(options[i].$1),
      itemBuilder: (_) => [
        for (var i = 0; i < options.length; i++)
          CheckedPopupMenuItem(value: i, checked: options[i].$1 == selected, child: Text(options[i].$2)),
      ],
      child: Container(
        height: 44,
        padding: const EdgeInsetsDirectional.only(start: Space.md, end: Space.sm),
        decoration: BoxDecoration(
          color: active ? scheme.secondaryContainer : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(Radii.control),
          border: Border.all(color: active ? scheme.secondaryContainer : scheme.outlineVariant),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: fg),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(color: fg),
              ),
            ),
            Icon(Icons.expand_more_rounded, size: 20, color: fg),
          ],
        ),
      ),
    );
  }
}
