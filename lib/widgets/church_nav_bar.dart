import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// One tab in [ChurchNavBar].
class ChurchNavItem {
  const ChurchNavItem(this.label, this.icon, this.activeIcon);
  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Floating deep-blue bottom bar. A gold pill slides behind the chosen tab;
/// every tab keeps its label so it is clear for all ages.
class ChurchNavBar extends StatelessWidget {
  const ChurchNavBar({
    super.key,
    required this.items,
    required this.index,
    required this.onSelected,
  });

  final List<ChurchNavItem> items;
  final int index;
  final ValueChanged<int> onSelected;

  static const _duration = Duration(milliseconds: 320);
  static const _curve = Curves.easeOutBack;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 6, 12, 10 + bottom * 0.6),
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            color: Brand.blue,
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: Brand.blueA(0.28),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.all(6),
          child: Stack(
            children: [
              // The sliding gold pill. Only its position animates; its width
              // always follows the bar, so it never stretches.
              AnimatedAlign(
                duration: _duration,
                curve: _curve,
                alignment: Alignment(
                  items.length == 1 ? 0 : -1 + 2 * index / (items.length - 1),
                  0,
                ),
                child: FractionallySizedBox(
                  widthFactor: 1 / items.length,
                  heightFactor: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Brand.gold,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final (i, item) in items.indexed)
                    Expanded(
                      child: _NavButton(
                        item: item,
                        selected: i == index,
                        onTap: () {
                          if (i != index) {
                            HapticFeedback.selectionClick();
                            onSelected(i);
                          }
                        },
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ChurchNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Brand.blue : Brand.whiteA(0.72);
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        splashColor: Brand.whiteA(0.08),
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: selected ? 1.12 : 1,
              duration: ChurchNavBar._duration,
              curve: ChurchNavBar._curve,
              child: Icon(
                selected ? item.activeIcon : item.icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontFamily: 'Jakarta',
                fontSize: 11.5,
                height: 1.1,
                color: color,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
