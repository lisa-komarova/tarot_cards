import 'package:cached_network_image/cached_network_image.dart';
import 'package:float_column/float_column.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taro_cards/bloc/tarot_card_event.dart';
import 'package:taro_cards/bloc/tarot_card_state.dart';
import 'package:taro_cards/models/card_value.dart';
import 'package:taro_cards/models/tarot_card.dart';
import 'package:taro_cards/theme/theme.dart';
import 'package:taro_cards/widgets/ad_widget.dart';
import 'package:taro_cards/widgets/card_value_button_animated.dart';
import 'package:taro_cards/widgets/combination_widget.dart';
import 'package:taro_cards/widgets/spread_card_interpretation.dart';

import '../bloc/locale_bloc.dart';
import '../bloc/tarot_card_bloc.dart';
import '../database/cards_database.dart';
import '../l10n/app_localizations.dart';
import '../models/card_symbol_model.dart';
import '../s.dart';
import '../widgets/glowing_symbol_dot.dart';

/// A page that displays detailed information about a tarot card,
/// including its image, basic characteristics, meanings,
/// yearly spread, combinations, and source link.
class CardPage extends StatefulWidget {
  final int cardId;

  const CardPage({super.key, required this.cardId});
  @override
  State createState() => _CardPageState();
}

class _CardPageState extends State<CardPage> {
  late TarotCard taroCard;
  late CardValue cardValue;
  bool _areSymbolsVisible = true;

  /// Initializes the page state.
  @override
  void initState() {
    super.initState();
  }

  /// Builds the page and reacts to tarot card loading states.
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.read<TarotCardBloc>().add(LoadCardsByCategory(
            taroCard.category, context.read<LocaleBloc>().state.languageCode));
        Navigator.of(context).pop();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: SafeArea(
        child: Container(
          color: AppColors.background,
          width: double.infinity,
          child: BlocBuilder<TarotCardBloc, TarotCardState>(
              builder: (context, state) {
            if (state is TarotCardLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is TarotCardDetailFullLoaded) {
              taroCard = state.card;
              return buildTaroCard();
            } else {
              return SizedBox.shrink();
            }
          }),
        ),
      ),
    );
  }

  /// Builds the scrollable content of the tarot card details page.
  Widget buildTaroCard() {
    return SingleChildScrollView(
      child: Column(
        children: [
          AppBar(
            title: Align(
              alignment: Alignment.centerLeft,
              child: Text(S.of(context).cardMeaningTitle.toUpperCase(),
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryDark)),
            ),
            backgroundColor: AppColors.background,
            leading: IconButton(
              onPressed: () {
                context.read<TarotCardBloc>().add(LoadCardsByCategory(
                    taroCard.category,
                    context.read<LocaleBloc>().state.languageCode));
                Navigator.of(context).pop();
                FocusManager.instance.primaryFocus?.unfocus();
              },
              icon: Image.asset('assets/icons/back.png',
                  color: AppColors.primaryDark),
            ),
          ),
          const SizedBox(
            width: double.infinity,
            height: 10,
          ),
          BannerAdvertisement(
            screenWidth: MediaQuery.of(context).size.width.round(),
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: FloatColumn(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Floatable(
                  float: FCFloat.left,
                  margin: const EdgeInsets.only(right: 10.0, bottom: 10.0),
                  child: _buildTaroCardImage(),
                ),
                _buildCardCharacteristic(
                    AppLocalizations.of(context).cardName, taroCard.cardName),
                _buildCardCharacteristic(
                    AppLocalizations.of(context).category, taroCard.category),
                if (taroCard.category ==
                    AppLocalizations.of(context).majorArcana)
                  _buildCardCharacteristic(AppLocalizations.of(context).number,
                      (taroCard.cardId - 1).toString()),
                _buildCardCharacteristic(
                    AppLocalizations.of(context).uprigthCapital,
                    taroCard.upward),
                _buildCardCharacteristic(
                    AppLocalizations.of(context).reversedCapital,
                    taroCard.downward),
              ],
            ),
          ),
          Column(
            children: [
              CardValueButtonAnimated(
                title: AppLocalizations.of(context).theGeneralMeaning,
                taroCard: taroCard,
              ),
              CardValueButtonAnimated(
                title: AppLocalizations.of(context).loveMeaning,
                taroCard: taroCard,
              ),
              CardValueButtonAnimated(
                title: AppLocalizations.of(context).situationOrQuestion,
                taroCard: taroCard,
              ),
              CardValueButtonAnimated(
                title: AppLocalizations.of(context).health,
                taroCard: taroCard,
              ),
              CardValueButtonAnimated(
                title: AppLocalizations.of(context).cardOfTheDay,
                taroCard: taroCard,
              ),
              CardValueButtonAnimated(
                title: AppLocalizations.of(context).advice,
                taroCard: taroCard,
              ),
              CardValueButtonAnimated(
                title: AppLocalizations.of(context).yesOrNo,
                taroCard: taroCard,
              ),
              SpreadCardInterpretationWidget(
                title: AppLocalizations.of(context).celticCross,
                spreadFuture: TarotCardsDatabase.instance.readSpread(
                  'celtic_cross',
                  Localizations.localeOf(context).languageCode,
                ),
                future: TarotCardsDatabase.instance
                    .readSpreadReading(
                        spreadKey: 'celtic_cross',
                        cardId: taroCard.cardId,
                        locale: context.read<LocaleBloc>().state.languageCode)
                    .then((value) => value ?? []),
              ),
              SpreadCardInterpretationWidget(
                title: AppLocalizations.of(context).horseshoe,
                spreadFuture: TarotCardsDatabase.instance.readSpread(
                  'horseshoe',
                  Localizations.localeOf(context).languageCode,
                ),
                future: TarotCardsDatabase.instance
                    .readSpreadReading(
                        spreadKey: 'horseshoe',
                        cardId: taroCard.cardId,
                        locale: context.read<LocaleBloc>().state.languageCode)
                    .then((value) => value ?? []),
              ),
              SpreadCardInterpretationWidget(
                title: AppLocalizations.of(context).thougthsFeelingsActions,
                spreadFuture: TarotCardsDatabase.instance.readSpread(
                  'thoughts_feelings_actions',
                  Localizations.localeOf(context).languageCode,
                ),
                future: TarotCardsDatabase.instance
                    .readSpreadReading(
                        spreadKey: 'thoughts_feelings_actions',
                        cardId: taroCard.cardId,
                        locale: context.read<LocaleBloc>().state.languageCode)
                    .then((value) => value ?? []),
              ),
              SpreadCardInterpretationWidget(
                title: AppLocalizations.of(context).forkInTheRoad,
                spreadFuture: TarotCardsDatabase.instance.readSpread(
                  'fork_in_the_road',
                  Localizations.localeOf(context).languageCode,
                ),
                future: TarotCardsDatabase.instance
                    .readSpreadReading(
                        spreadKey: 'fork_in_the_road',
                        cardId: taroCard.cardId,
                        locale: context.read<LocaleBloc>().state.languageCode)
                    .then((value) => value ?? []),
              ),
              SpreadCardInterpretationWidget(
                title: AppLocalizations.of(context).situation3,
                spreadFuture: TarotCardsDatabase.instance.readSpread(
                  'situation_3',
                  Localizations.localeOf(context).languageCode,
                ),
                future: TarotCardsDatabase.instance
                    .readSpreadReading(
                        spreadKey: 'situation_3',
                        cardId: taroCard.cardId,
                        locale: context.read<LocaleBloc>().state.languageCode)
                    .then((value) => value ?? []),
              ),
              SpreadCardInterpretationWidget(
                title: AppLocalizations.of(context).stationForTwo,
                spreadFuture: TarotCardsDatabase.instance.readSpread(
                  'station_for_two',
                  Localizations.localeOf(context).languageCode,
                ),
                future: TarotCardsDatabase.instance
                    .readSpreadReading(
                        spreadKey: 'station_for_two',
                        cardId: taroCard.cardId,
                        locale: context.read<LocaleBloc>().state.languageCode)
                    .then((value) => value ?? []),
              ),
              SpreadCardInterpretationWidget(
                title: AppLocalizations.of(context).union,
                spreadFuture: TarotCardsDatabase.instance.readSpread(
                  'union',
                  Localizations.localeOf(context).languageCode,
                ),
                future: TarotCardsDatabase.instance
                    .readSpreadReading(
                        spreadKey: 'union',
                        cardId: taroCard.cardId,
                        locale: context.read<LocaleBloc>().state.languageCode)
                    .then((value) => value ?? []),
              ),
              SpreadCardInterpretationWidget(
                title: AppLocalizations.of(context).career_change,
                spreadFuture: TarotCardsDatabase.instance.readSpread(
                  'career_change',
                  Localizations.localeOf(context).languageCode,
                ),
                future: TarotCardsDatabase.instance
                    .readSpreadReading(
                        spreadKey: 'career_change',
                        cardId: taroCard.cardId,
                        locale: context.read<LocaleBloc>().state.languageCode)
                    .then((value) => value ?? []),
              ),
              SpreadCardInterpretationWidget(
                title: AppLocalizations.of(context).seven_chakras,
                spreadFuture: TarotCardsDatabase.instance.readSpread(
                  'seven_chakras',
                  Localizations.localeOf(context).languageCode,
                ),
                future: TarotCardsDatabase.instance
                    .readSpreadReading(
                        spreadKey: 'seven_chakras',
                        cardId: taroCard.cardId,
                        locale: context.read<LocaleBloc>().state.languageCode)
                    .then((value) => value ?? []),
              ),
              CombinationWidget(
                taroCard: taroCard,
              ),
            ],
          ),
          SizedBox(
            height: 10,
          )
        ],
      ),
    );
  }

  /// Builds a labeled text block for a tarot card characteristic.
  WrappableText _buildCardCharacteristic(String characteristic, String value) {
    return WrappableText(
      text: TextSpan(
        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontSize: 14,
              height: 1.3,
            ),
        children: [
          TextSpan(
            text: '$characteristic\n',
            style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
          ),
          TextSpan(
            text: value,
          ),
        ],
      ),
    );
  }

  /// Builds the tarot card image using network caching.
  Widget _buildTaroCardImage() {
    return SizedBox(
      width: 200,
      height: 345,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              spreadRadius: 3,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: _openFullScreenCard,
                child: Container(
                  width: double.infinity,
                  height: 300,
                  margin: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5E017D),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: CachedNetworkImage(
                      imageUrl: taroCard.imagePath,
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) => const SizedBox(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Opens the full-screen card viewer and loads its symbols from SQLite.
  void _openFullScreenCard() {
    final String locale = Localizations.localeOf(context).languageCode;

    final Future<List<CardSymbol>> symbolsFuture =
        TarotCardsDatabase.instance.readCardSymbols(
      cardId: taroCard.cardId,
      locale: locale,
    );

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.all(20),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 4.0,
                    child: AspectRatio(
                      aspectRatio: 0.58,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: FutureBuilder<List<CardSymbol>>(
                          future: symbolsFuture,
                          builder: (context, snapshot) {
                            final symbols = snapshot.data ?? [];

                            return _buildFullScreenCardWithSymbols(
                              _areSymbolsVisible ? symbols : [],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            _areSymbolsVisible
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: Colors.white,
                            size: 28,
                          ),
                          onPressed: () {
                            setDialogState(() {
                              _areSymbolsVisible = !_areSymbolsVisible;
                            });
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 30,
                          ),
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                            setState(() {
                              _areSymbolsVisible = true;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Renders the card image with interactive symbol markers.
  Widget _buildFullScreenCardWithSymbols(List<CardSymbol> symbols) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        const double hitAreaSize = 32.0;

        return Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: taroCard.imagePath,
              fit: BoxFit.fill,
              errorWidget: (context, url, error) => const SizedBox(),
            ),
            ...symbols.map((symbol) {
              return Positioned(
                left: (symbol.x * width) - (hitAreaSize / 2),
                top: (symbol.y * height) - (hitAreaSize / 2),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _showSymbolDetails(symbol),
                  child: const SizedBox(
                    width: hitAreaSize,
                    height: hitAreaSize,
                    child: Center(
                      child: GlowingSymbolDot(isLarge: true),
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  /// Displays the selected symbol's title and meaning in a bottom sheet.
  void _showSymbolDetails(CardSymbol symbol) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E132B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Icon(
                    Icons.star_rounded,
                    size: 22,
                    color: AppColors.lavenderLight,
                    shadows: [
                      const Shadow(
                        color: AppColors.primary,
                        blurRadius: 2.0,
                      ),
                      Shadow(
                        color: AppColors.lavenderLight.withValues(alpha: 0.8),
                        blurRadius: 8.0,
                      ),
                      Shadow(
                        color: AppColors.primary.withValues(alpha: 0.45),
                        blurRadius: 14.0,
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      symbol.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                symbol.meaning,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
