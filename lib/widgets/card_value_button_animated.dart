import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taro_cards/models/card_value.dart';
import 'package:taro_cards/models/tarot_card.dart';
import 'package:taro_cards/theme/theme.dart';
import 'package:taro_cards/widgets/card_value_widget.dart';

import '../bloc/locale_bloc.dart';
import '../database/cards_database.dart';

/// A widget that displays an expandable button
/// for showing and hiding tarot card meanings.
///
/// The widget loads card values asynchronously
/// and reveals the content with a smooth animation.
class CardValueButtonAnimated extends StatefulWidget {
  /// The context in which the card is interpreted
  /// (e.g. love, card of the day, advice).
  ///
  /// Used as a title for the expandable button.
  final String title;

  /// The tarot card for which meanings are loaded and displayed.
  final TarotCard taroCard;
  const CardValueButtonAnimated(
      {super.key, required this.title, required this.taroCard});
  @override
  State createState() => _CardValueButtonAnimatedState();
}

class _CardValueButtonAnimatedState extends State<CardValueButtonAnimated>
    with SingleTickerProviderStateMixin {
  static const _color = Colors.white;
  bool isLoading = true;

  /// List of meanings for the selected tarot card.
  ///
  /// Each index corresponds to a specific reading context
  /// (general, love, advice, etc.).
  List<CardValue?>? cardValues = [];
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );

  /// Toggles the visibility of the card meaning section.
  ///
  /// Plays the animation forward when collapsed
  /// and reverses it when expanded.
  void _toggleCard() {
    if (_controller.isDismissed) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void initState() {
    super.initState();
    getTaroCardValue();
  }

  /// Loads all meanings for the selected tarot card
  /// from the local database.
  ///
  /// The language is determined by the current
  /// [LocaleBloc] state.
  Future getTaroCardValue() async {
    setState(() => isLoading = true);

    cardValues = (await TarotCardsDatabase.instance.readTarotCardValues(
        widget.taroCard.cardId, context.read<LocaleBloc>().state.languageCode));

    setState(() => isLoading = false);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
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
                  onTap: _toggleCard,
                  child: SizedBox(
                    height: 60,
                    child: Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 15.0),
                            child: Text(
                              widget.title,
                              textAlign: TextAlign.start,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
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
                SizeTransition(
                  sizeFactor: CurvedAnimation(
                    parent: _controller,
                    curve: Curves.easeInOut,
                  ),
                  axisAlignment: -1,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: isLoading
                        ? const Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(),
                          )
                        : GestureDetector(
                            onDoubleTap: _toggleCard,
                            child: CardValueWidget(
                              title: widget.title,
                              cardValues: cardValues,
                            ),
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
}
