import 'package:flutter/material.dart';
import 'package:taro_cards/theme/theme.dart';

/// A tab bar for switching between different spread card views.
///
/// Displays a list of tabs with an animated background for the currently
/// selected tab. The selected tab can be changed by tapping on it.
class SpreadCardTabBar extends StatelessWidget {
  /// The labels displayed for each tab.
  final List<String> tabs;

  /// The index of the currently selected tab.
  final int selectedIndex;

  /// Called when the user taps a tab.
  ///
  /// The callback receives the index of the selected tab.
  final ValueChanged<int> onTap;

  /// Creates a [SpreadCardTabBar].
  ///
  /// The [tabs], [selectedIndex], and [onTap] parameters are required.
  const SpreadCardTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTap,
  });

  /// Builds the tab bar widget.
  ///
  /// Each tab occupies an equal amount of horizontal space. The selected
  /// tab is highlighted with [AppColors.lavenderLight] and has an animated
  /// transition when the selection changes.
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      color: Colors.transparent,
      padding: const EdgeInsets.all(2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: List.generate(
          tabs.length,
          (index) {
            final isSelected = selectedIndex == index;
            BorderRadius borderRadius = BorderRadius.zero;

            if (isSelected) {
              if (index == 0) {
                borderRadius = const BorderRadius.only(
                  topLeft: Radius.circular(15),
                  bottomLeft: Radius.circular(15),
                );
              } else if (index == tabs.length - 1) {
                borderRadius = const BorderRadius.only(
                  topRight: Radius.circular(15),
                  bottomRight: Radius.circular(15),
                );
              } else {
                borderRadius = BorderRadius.zero;
              }
            }

            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.lavenderLight
                        : Colors.transparent,
                    borderRadius: borderRadius,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        tabs[index],
                        style: Theme.of(context).textTheme.titleLarge!.copyWith(
                              fontWeight: FontWeight.w300,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
