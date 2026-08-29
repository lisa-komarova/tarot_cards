import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taro_cards/database/cards_database.dart';
import 'package:taro_cards/models/card_combination.dart';
import 'package:taro_cards/models/tarot_card.dart';
import 'package:taro_cards/theme/theme.dart';

import '../bloc/locale_bloc.dart';
import '../l10n/app_localizations.dart';

/// Displays a tarot card combination interpretation.
///
/// The widget allows selecting a second card and shows
/// the combined meaning of two tarot cards with
/// an expandable animated layout.
class CombinationWidget extends StatefulWidget {
  /// The primary tarot card used for the combination.
  final TarotCard taroCard;

  const CombinationWidget({super.key, required this.taroCard});

  @override
  State<CombinationWidget> createState() => _CombinationWidgetState();
}

class _CombinationWidgetState extends State<CombinationWidget>
    with SingleTickerProviderStateMixin {
  static const _color = Colors.white;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );

  /// Currently selected second tarot card.
  TarotCard? _secondCard;

  /// List of all available tarot cards except the primary one.
  List<TarotCard> _taroCards = [];

  /// Future that loads all tarot cards from the database.
  late final Future<List<TarotCard>> _loadedTaroCards;

  /// Current card combination interpretation.
  CardCombination? _cardCombination;

  /// Controller used for filtering cards inside the dialog.
  final TextEditingController _searchController = TextEditingController();

  /// Toggles the visibility of the combination section
  /// using an animated expand / collapse effect.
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
    _loadedTaroCards = _readTaroCards();
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Loads the interpretation for the selected
  /// combination of two tarot cards.
  Future<void> _readCardCombination() async {
    if (_secondCard == null) return;

    final result = await TarotCardsDatabase.instance.readCombination(
      widget.taroCard,
      _secondCard!,
      context.read<LocaleBloc>().state.languageCode,
    );

    if (!mounted) return;

    setState(() {
      _cardCombination = result;
    });
  }

  /// Loads all tarot cards from the database,
  /// excluding the primary card, and initializes
  /// the default second card.
  Future<List<TarotCard>> _readTaroCards() async {
    final locale = context.read<LocaleBloc>().state;

    final allCards =
        await TarotCardsDatabase.instance.readAllTaroCards(locale.languageCode);

    allCards.removeWhere((c) => c.cardId == widget.taroCard.cardId);

    _secondCard = allCards.isNotEmpty ? allCards.first : null;

    await _readCardCombination();

    return allCards;
  }

  /// Updates the second card selection and reloads
  /// the corresponding card combination.
  void _changeSecondCard(String? name) {
    if (name == null) return;

    final selected = _taroCards.firstWhere((c) => c.cardName == name);

    setState(() {
      _secondCard = selected;
      _cardCombination = null;
    });

    _readCardCombination();

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      child: FutureBuilder<List<TarotCard>>(
        future: _loadedTaroCards,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          _taroCards = snapshot.data!;

          final names = _taroCards.map((e) => e.cardName).toList();

          return _buildCombination(names);
        },
      ),
    );
  }

  /// Builds the main combination UI layout,
  /// including both cards and their interpretation.
  Widget _buildCombination(List<String> names) {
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
                  onTap: _toggleCard,
                  child: SizedBox(
                    height: 60,
                    child: Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: Text(
                              AppLocalizations.of(context)
                                  .combinationOfTwoCards,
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
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildCard(
                          AppLocalizations.of(context).firstCard,
                          widget.taroCard.cardName,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 5.0),
                          child: Image.asset(
                            'assets/icons/add.png',
                            width: 25,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            if (_secondCard != null) {
                              _buildCardCombinationDialog(
                                context,
                                names,
                                _secondCard!,
                              );
                            }
                          },
                          child: _buildCard(
                            AppLocalizations.of(context).secondCard,
                            _secondCard?.cardName ?? '...',
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 5.0),
                          child: Image.asset(
                            'assets/icons/equals.png',
                            width: 25,
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 10),
                              child: Text(
                                AppLocalizations.of(context).meaning,
                              ),
                            ),
                            ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: 50,
                              ),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Center(
                                  child: _cardCombination == null
                                      ? const SizedBox(
                                          height: 30,
                                          width: 30,
                                          child: CircularProgressIndicator(),
                                        )
                                      : Text(
                                          _cardCombination!.value,
                                          textAlign: TextAlign.center,
                                        ),
                                ),
                              ),
                            ),
                          ],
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

  /// Builds a card display block with a title and value.
  Widget _buildCard(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Text(title),
        ),
        Container(
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Center(child: Text(value)),
        ),
      ],
    );
  }

  /// Builds a dialog allowing the user to select
  /// the second tarot card from a searchable list.
  Future<void> _buildCardCombinationDialog(
      BuildContext context, List<String> taroCardsNames, TarotCard secondCard) {
    List<String> duplicateTaroCardsNames = [];
    duplicateTaroCardsNames.addAll(taroCardsNames);
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
          return SizedBox(
            height: 500,
            width: 250,
            child: Column(
              children: [
                SizedBox(
                  height: 50,
                  child: TextField(
                    onChanged: (searchText) {
                      List<String> dummySearchList = [];
                      dummySearchList.addAll(duplicateTaroCardsNames);
                      if (searchText.isNotEmpty) {
                        List<String> dummyListData = [];
                        for (var item in dummySearchList) {
                          if (item.toLowerCase().contains(searchText)) {
                            dummyListData.add(item);
                          }
                        }
                        setState(() {
                          taroCardsNames.clear();
                          taroCardsNames.addAll(dummyListData);
                        });
                        return;
                      } else {
                        setState(() {
                          taroCardsNames.clear();
                          taroCardsNames.addAll(duplicateTaroCardsNames);
                        });
                      }
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      suffixIcon: const Icon(
                        Icons.search,
                        color: Colors.black38,
                      ),
                      focusedBorder: OutlineInputBorder(
                          borderSide:
                              const BorderSide(color: Colors.white, width: 1),
                          borderRadius: BorderRadius.circular(35)),
                      enabledBorder: OutlineInputBorder(
                        borderSide:
                            const BorderSide(color: Colors.white, width: 1),
                        borderRadius: BorderRadius.circular(35),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: SizedBox(
                      height: 450,
                      child: taroCardsNames.isEmpty
                          ? Center(
                              child: Text(
                                AppLocalizations.of(context).noSuchCards,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              itemCount: taroCardsNames.length,
                              itemBuilder: (ctx, index) {
                                return GestureDetector(
                                  onTap: () {
                                    _changeSecondCard(taroCardsNames[index]);
                                  },
                                  child: Column(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: SizedBox(
                                            height: 30,
                                            child: Text(
                                              taroCardsNames[index],
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium,
                                            )),
                                      ),
                                      Image.asset(
                                        'assets/icons/divider.png',
                                        width: 10,
                                        height: 10,
                                      ),
                                    ],
                                  ),
                                );
                              }),
                    ),
                  ),
                )
              ],
            ),
          );
        }));
      },
    );
  }
}
