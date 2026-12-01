import 'package:auto_size_text/auto_size_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taro_cards/models/tarot_card.dart';
import 'package:yandex_mobileads/mobile_ads.dart';
import '../bloc/locale_bloc.dart';
import '../bloc/tarot_card_bloc.dart';
import '../bloc/tarot_card_event.dart';
import '../pages/card_page.dart';

/// Displays a grid of tarot cards.
///
/// Each card shows its image and title and navigates
/// to the detailed card page when tapped.
class TaroCardsList extends StatefulWidget {
  /// List of tarot cards to be displayed in the grid.
  final List<TarotCard> taroCards;

  /// Controller used to clear the search field
  /// when a card is selected.
  final TextEditingController editingController;

  const TaroCardsList(
      {super.key, required this.taroCards, required this.editingController});

  @override
  State createState() => _CardPageListState();
}

class _CardPageListState extends State<TaroCardsList> {
  /// Interstitial ad instance displayed after
  /// a certain number of card openings.
  InterstitialAd? _interstitialAd;

  /// Loader responsible for creating and loading interstitial ads.
  final _adLoader = InterstitialAdLoader();

  /// SharedPreferences key used to store
  /// the number of opened cards.
  static const _keyCards = 'numberOfCardsOpened';

  /// Index of the last tapped card to ensure correct navigation
  /// after an ad is dismissed.
  int _lastSelectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return buildTaroCards();
  }

  /// Initializes the ad loader and triggers the first ad load.
  @override
  void initState() {
    super.initState();
    _loadInterstitialAd();
  }

  @override
  void dispose() {
    _interstitialAd?.destroy();
    _interstitialAd = null;
    super.dispose();
  }

  /// Builds a grid view displaying tarot card previews.
  ///
  /// Each card is tappable and triggers navigation
  /// to the detailed card screen.
  Widget buildTaroCards() => GridView.builder(
      key: PageStorageKey<String>(
        'tarot_cards_${widget.taroCards.isNotEmpty ? widget.taroCards.first.category : 'empty'}',
      ),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        childAspectRatio: 1 / 1.72,
        crossAxisSpacing: 5,
        mainAxisSpacing: 5,
      ),
      itemCount: widget.taroCards.length,
      itemBuilder: (BuildContext ctx, index) {
        return GestureDetector(
          onTap: () {
            _handleTap(index);
          },
          child: Container(
            margin: const EdgeInsets.all(10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(10),
                  blurRadius: 10,
                  spreadRadius: 3,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    height: 300,
                    margin: const EdgeInsets.only(
                      left: 10,
                      right: 10,
                      top: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF5E017D),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: CachedNetworkImage(
                        imageUrl: widget.taroCards[index].imagePath,
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) => const SizedBox(),
                      ),
                    ),
                  ),
                ),
                Container(
                    height: 40,
                    padding:
                        const EdgeInsets.only(left: 10, bottom: 5, right: 10),
                    child: Align(
                        alignment: Alignment.center,
                        child: AutoSizeText(widget.taroCards[index].cardName,
                            maxLines: 2,
                            minFontSize: 10,
                            style: Theme.of(context).textTheme.titleLarge)))
              ],
            ),
          ),
        );
      });

  /// Loads an interstitial advertisement.
  Future<void> _loadInterstitialAd() async {
    try {
      _interstitialAd = await _adLoader.loadAd(
        adRequest: AdRequest(adUnitId: 'R-M-14552552-2'),
      );
    } on AdRequestError catch (_) {
      // Ad failed to load with AdRequestError.
      // Attempting to load a new ad from the error handler is strongly discouraged.
    }
  }

  /// Saves the number of opened cards
  /// to persistent storage.
  static Future<void> setNumberOfCardsShown(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyCards, value);
  }

  /// Returns the number of opened cards
  /// from persistent storage.
  static Future<int> getNumberOfCardsShown() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyCards) ?? 0;
  }

  /// Increments the stored number of opened cards.
  static Future<void> incrementCardsShown() async {
    int current = await getNumberOfCardsShown();
    if (current > 1000) {
      current = 0;
    }
    await setNumberOfCardsShown(current + 1);
  }

  /// Navigates to the detailed card page and updates the TarotCardBloc.
  ///
  /// This method is called either directly when a card is tapped,
  /// or after an interstitial ad has been dismissed/failed to show.
  /// It uses [_lastSelectedIndex] to identify which card was selected.
  void _navigateToCard() {
    if (!mounted) return;

    widget.editingController.clear();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CardPage(
          cardId: widget.taroCards[_lastSelectedIndex].cardId,
        ),
      ),
    );

    context.read<TarotCardBloc>().add(
          LoadTarotCardWithValues(
            widget.taroCards[_lastSelectedIndex].cardId,
            context.read<LocaleBloc>().state.languageCode,
          ),
        );
  }

  /// Handles the tap event on a card, increments the counter,
  /// and decides whether to show an ad or navigate directly.
  /// Handles card selection and displays an interstitial ad when needed.
  Future<void> _handleTap(int index) async {
    _lastSelectedIndex = index;

    await incrementCardsShown();
    final number = await getNumberOfCardsShown();

    if (number % 4 == 0 && _interstitialAd != null) {
      final ad = _interstitialAd!;

      await ad.setAdEventListener(
        eventListener: InterstitialAdEventListener(
          onAdDismissed: () {
            _navigateToCard();
            ad.destroy();
            _interstitialAd = null;
            _loadInterstitialAd();
          },
          onAdFailedToShow: (error) {
            _navigateToCard();
            ad.destroy();
            _interstitialAd = null;
            _loadInterstitialAd();
          },
        ),
      );

      await ad.show();
      await ad.waitForDismiss();
    } else {
      _navigateToCard();

      if (number % 4 == 0) {
        _loadInterstitialAd();
      }
    }
  }
}
