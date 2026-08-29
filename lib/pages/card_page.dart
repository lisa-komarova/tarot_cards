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
import '../s.dart';

/// A page that displays detailed information about a tarot card,
/// including its image, basic characteristics, meanings,
/// yearly spread, combinations, and source link.
class CardPage extends StatefulWidget {
  /// Unique identifier of the tarot card.
  final int cardId;

  const CardPage({super.key, required this.cardId});
  @override
  State createState() => _CardPageState();
}

class _CardPageState extends State<CardPage> {
  late TarotCard taroCard;
  late CardValue cardValue;

  @override
  void initState() {
    super.initState();
  }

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

  /// Builds the main scrollable content of the tarot card page,
  /// including image, characteristics, meanings, combinations,
  /// advertisement, and source link.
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
                // Виджет, который будет обтекаться текстом
                Floatable(
                  float: FCFloat.left,

                  margin: const EdgeInsets.only(
                      right: 10.0, bottom: 10.0), // Отступы от текста
                  child: _buildTaroCardImage(),
                ),
                // Элементы текста идут последовательно, а не в Column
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

  /// Builds a labeled text block representing a single
  /// tarot card characteristic (e.g. category, meaning).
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

  /// Builds a styled container with the tarot card image
  /// loaded from network and cached locally.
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
              color: Colors.black.withOpacity(0.1),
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
              onTap: () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return Dialog(
                      backgroundColor: Colors.transparent,
                      insetPadding: const EdgeInsets.all(20),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          InteractiveViewer(
                            child: CachedNetworkImage(
                              imageUrl: taroCard.imagePath,
                              fit: BoxFit.contain,
                              errorWidget: (context, url, error) =>
                                  const SizedBox(),
                            ),
                          ),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: IconButton(
                              icon: const Icon(Icons.close,
                                  color: Colors.white, size: 30),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
              child: Container(
                width: double.infinity,
                height: 300,
                margin: const EdgeInsets.only(
                    left: 10, right: 10, top: 10, bottom: 10),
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
            )),
          ],
        ),
      ),
    );
  }
}
