import 'dart:math';
import 'package:flutter/material.dart';
import 'package:taro_cards/models/spread_card_interpretation.dart';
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
  final Future<List<SpreadCardInterpretation>> future;
  final String title;

  const SpreadCardInterpretationWidget(
      {super.key, required this.future, required this.title});

  @override
  State<SpreadCardInterpretationWidget> createState() =>
      _SpreadCardInterpretationWidgetState();
}

class _SpreadCardInterpretationWidgetState
    extends State<SpreadCardInterpretationWidget>
    with SingleTickerProviderStateMixin {
  static const _color = Colors.white;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );

  /// Cached future containing interpretations for the current spread.
  late final Future<List<SpreadCardInterpretation>> _future;

  /// Toggles expansion and collapse animation.
  void _toggle() {
    if (_controller.isDismissed) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void initState() {
    super.initState();
    _future = widget.future;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.background,
      child: FutureBuilder<List<SpreadCardInterpretation>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const SizedBox.shrink();
          }

          return _buildContent(snapshot.data!);
        },
      ),
    );
  }

  /// Builds the animated content of the spread section.
  ///
  /// Includes a tappable header and a list of interpretations
  /// revealed using a size transition animation.
  Widget _buildContent(List<SpreadCardInterpretation> items) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: _toggle,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (_, __) => Container(
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: Color.lerp(
                    _color,
                    _color.withOpacity(0.4),
                    _controller.value,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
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
          ),
        ),
        SizeTransition(
          sizeFactor: CurvedAnimation(
            parent: _controller,
            curve: Curves.easeInOut,
          ),
          axisAlignment: -1,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: items.map((item) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: Colors.white.withAlpha(150),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(5, 5, 5, 0),
                          child: Text(
                            "${item.position} - "
                            "${item.orientation == 'upright' ? S.of(context).upright : S.of(context).reversed}",
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge!
                                .copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8.0, vertical: 5.0),
                          child: Text(
                            item.text,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium!
                                .copyWith(fontSize: 18),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
