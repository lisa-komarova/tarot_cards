import 'dart:math';
import 'package:flutter/material.dart';
import 'package:taro_cards/models/spread_card_interpretation.dart';
import 'package:taro_cards/theme/theme.dart';
import 'package:taro_cards/widgets/spread_card_tabbar.dart';
import '../models/spread.dart';
import '../s.dart';

/// Displays a collapsible section with tarot card interpretations
/// for a specific spread.
///
/// The widget:
/// - Accepts a [Future] that provides a list of [SpreadCardInterpretation]
/// - Shows a loading indicator while data is loading
/// - Animates expansion and collapse of the content
/// - Displays position title, orientation, and interpretation text
class SpreadCardInterpretationWidget extends StatefulWidget {
  /// Future containing interpretations for the current spread.
  final Future<List<SpreadCardInterpretation>> future;

  /// Future containing information about the current spread.
  final Future<Spread?> spreadFuture;
  final String title;

  const SpreadCardInterpretationWidget({super.key,
    required this.future,
    required this.spreadFuture,
    required this.title});

  @override
  State<SpreadCardInterpretationWidget> createState() =>
      _SpreadCardInterpretationWidgetState();
}

class _SpreadCardInterpretationWidgetState
    extends State<SpreadCardInterpretationWidget>
    with SingleTickerProviderStateMixin {
  static const _color = Colors.white;
  final Set<String> _expandedPositions = {};
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  late PageController _pageController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
    _future = widget.future;
    _spreadFuture = widget.spreadFuture;
  }

  @override
  void dispose() {
    _pageController.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Cached future containing interpretations for the current spread.
  late final Future<List<SpreadCardInterpretation>> _future;
  late final Future<Spread?> _spreadFuture;

  /// Toggles expansion and collapse animation.
  void _toggle() {
    if (_controller.isDismissed) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void _togglePosition(String position) {
    setState(() {
      if (_expandedPositions.contains(position)) {
        _expandedPositions.remove(position);
      } else {
        _expandedPositions.add(position);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<SpreadCardInterpretation>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final items = snapshot.data!;

        return FutureBuilder<Spread?>(
          future: _spreadFuture,
          builder: (context, spreadSnapshot) {
            if (spreadSnapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (!spreadSnapshot.hasData || spreadSnapshot.data == null) {
              return const SizedBox.shrink();
            }

            final spread = spreadSnapshot.data!;

            return _buildContent(
              items,
              spread,
            );
          },
        );
      },
    );
  }

  /// Builds the animated content of the spread section.
  ///
  /// Includes a tappable header and a list of interpretations
  /// revealed using a size transition animation.
  Widget _buildContent(
    List<SpreadCardInterpretation> items,
    Spread spread,
  ) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: Color.lerp(
                _color,
                AppColors.lavender,
                _controller.value,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: _toggle,
                  child: SizedBox(
                    height: 60,
                    child: Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 12.0),
                            child: Text(
                              widget.title,
                              textAlign: TextAlign.start,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        Transform.rotate(
                          angle: pi * _controller.value,
                          child: const Icon(
                            Icons.arrow_drop_up,
                            color: Color(0xFF5E017D),
                            size: 60,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: SizeTransition(
                    sizeFactor: CurvedAnimation(
                      parent: _controller,
                      curve: Curves.easeInOut,
                    ),
                    axisAlignment: -1,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 2,
                            horizontal: 8,
                          ),
                          child: SpreadCardTabBar(
                            tabs: [
                              S.of(context).card,
                              S.of(context).spread,
                            ],
                            selectedIndex: _selectedIndex,
                            onTap: (index) {
                              if (_selectedIndex == index) return;

                              setState(() {
                                _selectedIndex = index;
                              });
                            },
                          ),
                        ),
                        _selectedIndex == 0
                            ? KeyedSubtree(
                                key: const ValueKey('card'),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: _buildPositionItems(items),
                                ),
                              )
                            : KeyedSubtree(
                                key: const ValueKey('spread'),
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children:
                                        _buildSpreadDescriptionItems(spread),
                                  ),
                                ),
                              ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Builds the list of position interpretation widgets.
  List<Widget> _buildPositionItems(
    List<SpreadCardInterpretation> items,
  ) {
    final positions = <String>[];

    for (final item in items) {
      if (!positions.contains(item.position)) {
        positions.add(item.position);
      }
    }

    return positions.map((position) {
      final isExpanded = _expandedPositions.contains(position);

      final positionItems =
          items.where((item) => item.position == position).toList();

      SpreadCardInterpretation? upright;
      SpreadCardInterpretation? reversed;

      for (final item in positionItems) {
        if (item.orientation == 'upright') {
          upright = item;
        } else {
          reversed = item;
        }
      }

      return SizeTransition(
        sizeFactor: CurvedAnimation(
          parent: _controller,
          curve: Curves.easeInOut,
        ),
        axisAlignment: -1,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: AppColors.lavenderLight,
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => _togglePosition(position),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                position,
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge!
                                    .copyWith(
                                      fontWeight: FontWeight.w300,
                                    ),
                              ),
                            ),
                            AnimatedRotation(
                              turns: isExpanded ? 0.5 : 0,
                              duration: const Duration(milliseconds: 200),
                              child: const Icon(
                                Icons.keyboard_arrow_down,
                                color: Color(0xFF5E017D),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // СОДЕРЖИМОЕ — НЕ КЛИКАБЕЛЬНОЕ
                    GestureDetector(
                      onDoubleTap: () => _togglePosition(position),
                      child: AnimatedSize(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        child: isExpanded
                            ? Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  0,
                                  12,
                                  12,
                                ),
                                child: Column(
                                  children: [
                                    if (upright != null) ...[
                                      Text(
                                        S.of(context).upright,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium!
                                            .copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        upright.text,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium!
                                            .copyWith(
                                              fontSize: 17,
                                            ),
                                      ),
                                    ],
                                    if (upright != null && reversed != null)
                                      const SizedBox(height: 18),
                                    if (reversed != null) ...[
                                      Text(
                                        S.of(context).reversed,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium!
                                            .copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        reversed.text,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium!
                                            .copyWith(
                                              fontSize: 17,
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  /// Builds the list of expandable spread description sections
  List<Widget> _buildSpreadDescriptionItems(Spread spread) {
    final positionsDescription = (List.from(spread.positions)
          ..sort(
              (a, b) => a.spreadPositionIndex.compareTo(b.spreadPositionIndex)))
        .map(
          (position) => '${position.spreadPositionIndex}. ${position.title}\n'
              '${position.description}',
        )
        .join('\n\n');

    return [
      _buildSpreadInfoItem(
        key: 'description',
        title: S.of(context).spreadDescription,
        content: spread.description,
      ),
      _buildSpreadInfoItem(
        key: 'usage',
        title: S.of(context).spreadUsage,
        content: spread.usage,
      ),
      _buildSpreadImageItem(
          key: 'layout',
          title: S.of(context).spreadLayout,
          imagePath: spread.imageUrl ?? '',
          description: positionsDescription),
      _buildSpreadInfoItem(
        key: 'advice',
        title: S.of(context).spreadAdvice,
        content: spread.spreadAdvice,
      ),
    ];
  }

  /// Builds an expandable text information section.
  Widget _buildSpreadInfoItem({
    required String key,
    required String title,
    required String content,
  }) {
    final isExpanded = _expandedPositions.contains(key);

    return SizeTransition(
      sizeFactor: CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
      axisAlignment: -1,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 2,
          horizontal: 8,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: AppColors.lavenderLight,
          ),
          child: Column(
            children: [
              GestureDetector(
                onTap: () => _togglePosition(key),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.titleLarge!.copyWith(
                                    fontWeight: FontWeight.w300,
                                  ),
                        ),
                      ),
                      AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(
                          Icons.keyboard_arrow_down,
                          color: Color(0xFF5E017D),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onDoubleTap: () => _togglePosition(key),
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  child: isExpanded
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(
                            12,
                            0,
                            12,
                            12,
                          ),
                          child: Text(
                            content,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium!
                                .copyWith(
                                  fontSize: 17,
                                ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds an expandable section containing the spread layout image.
  Widget _buildSpreadImageItem({
    required String key,
    required String title,
    required String imagePath,
    required String description,
  }) {
    final isExpanded = _expandedPositions.contains(key);

    return SizeTransition(
      sizeFactor: CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
      axisAlignment: -1,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 2,
          horizontal: 8,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: AppColors.lavenderLight,
          ),
          child: Column(
            children: [
              GestureDetector(
                onTap: () => _togglePosition(key),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.titleLarge!.copyWith(
                                    fontWeight: FontWeight.w300,
                                  ),
                        ),
                      ),
                      AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(
                          Icons.keyboard_arrow_down,
                          color: Color(0xFF5E017D),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onDoubleTap: () => _togglePosition(key),
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  child: isExpanded
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(
                            12,
                            0,
                            12,
                            12,
                          ),
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  imagePath,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                description,
                                textAlign: TextAlign.left,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge!
                                    .copyWith(
                                      fontWeight: FontWeight.w300,
                                    ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
