import 'dart:io';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:taro_cards/models/card_combination.dart';
import '../models/card_symbol_model.dart';
import '../models/card_value.dart';
import '../models/spread.dart';
import '../models/spread_card_interpretation.dart';
import '../models/spread_position.dart';
import '../models/tarot_card.dart';

/// Singleton class that manages the Tarot cards database.
///
/// Handles initialization, queries, and closing of the database.
/// Stores tarot cards, their values, combinations, and yearly readings.
class TarotCardsDatabase {
  /// Single shared instance of [TarotCardsDatabase].
  static final TarotCardsDatabase instance = TarotCardsDatabase._internal();

  factory TarotCardsDatabase() => instance;

  TarotCardsDatabase._internal();

  Database? _db;

  /// Initializes the database by copying it from assets if needed.
  ///
  /// Deletes any existing database at the path and replaces it
  /// with the bundled `cards.db` from assets.
  Future<void> init() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'cards.db');

    // Remove existing database
    await deleteDatabase(path);

    // Load database from assets
    ByteData data = await rootBundle.load("assets/cards.db");
    List<int> bytes =
        await data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);

    await File(path).writeAsBytes(bytes);

    // Open the database
    _db = await openDatabase(
      path,
      version: 1,
    );
  }

  /// Returns an initialized database instance.
  ///
  /// Throws an [Exception] if `init()` was not called first.
  Future<Database> get database async {
    if (_db == null) {
      throw Exception('Database not initialized. Call init() first.');
    }
    return _db!;
  }

  /// Retrieves a tarot card by its [id].
  ///
  /// [locale] determines whether Russian or English columns are used.
  Future<TarotCard?> readTarotCard(int id, String locale) async {
    final db = await database;
    final maps = await db.query(
      tableTaroCards,
      columns:
          locale == 'ru' ? TarotCardsFields.values : TarotCardsFields.valuesEn,
      where: '${TarotCardsFields.cardId} = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return TarotCard.fromJson(maps.first);
    } else {
      return null;
    }
  }

  /// Retrieves all values (meanings) for a specific tarot card.
  ///
  /// [id] is the card ID, [locale] determines language selection.
  Future<List<CardValue?>> readTarotCardValues(int id, String locale) async {
    final db = await database;
    final result = await db.query(
      tableCardValues,
      columns:
          locale == 'ru' ? CardValuesFields.values : CardValuesFields.valuesEn,
      where: '${CardValuesFields.cardId} = ?',
      whereArgs: [id],
    );
    return result.map((json) => CardValue.fromJson(json)).toList();
  }

  /// Retrieves all tarot cards.
  ///
  /// [locale] determines whether Russian or English columns are used.
  Future<List<TarotCard>> readAllTaroCards(String locale) async {
    final db = await database;
    final result = await db.query(
      tableTaroCards,
      columns:
          locale == 'ru' ? TarotCardsFields.values : TarotCardsFields.valuesEn,
    );
    return result.map((json) => TarotCard.fromJson(json)).toList();
  }

  /// Retrieves the meaning of a combination of two tarot cards.
  ///
  /// [firstCard] and [secondCard] are the cards to combine,
  /// [locale] determines language selection.
  Future<CardCombination?> readCombination(
      TarotCard firstCard, TarotCard secondCard, String locale) async {
    final db = await database;
    final result = await db.query(
      tableCardCombination,
      columns: locale == 'ru'
          ? CardCombinationFields.values
          : CardCombinationFields.valuesEn,
      where:
          '${CardCombinationFields.firstCardId} = ? AND ${CardCombinationFields.secondCardId} = ?',
      whereArgs: [firstCard.cardId, secondCard.cardId],
    );
    if (result.isNotEmpty) {
      return CardCombination.fromJson(result.first);
    } else {
      return null;
    }
  }

  /// Retrieves a card interpretation reading for any specific spread.
  ///
  /// Pass the corresponding [spreadKey] (e.g., 'celtic_cross', 'year_reading',
  /// 'fork_in_the_road'), alongside the [cardId] and [locale].
  ///
  /// Returns a list of [SpreadCardInterpretation] objects for each position
  /// in the spread, ordered by the position's display index.
  Future<List<SpreadCardInterpretation>?> readSpreadReading({
    required String spreadKey,
    required int cardId,
    required String locale,
  }) async {
    final db = await database;
    final isEn = locale == 'en';

    final result = await db.rawQuery('''
      SELECT 
        sci.id,
        sci.spreadId,
        ${isEn ? 'sp.titleEn' : 'sp.title'} AS positionTitle,
        sci.cardId,
        ${isEn ? 'sci.textEn' : 'sci.text'} AS text,
        sci.orientation
      FROM SpreadCardInterpretations sci
      JOIN Spreads s ON s.spreadId = sci.spreadId
      JOIN SpreadPositions sp ON sp.positionId = sci.positionId
      WHERE s.spreadKey = ?
        AND sci.cardId = ?
      ORDER BY sp.orderIndex ASC
    ''', [spreadKey, cardId]);

    if (result.isNotEmpty) {
      return result
          .map((json) => SpreadCardInterpretation.fromJson(json))
          .toList();
    } else {
      return null;
    }
  }

  /// Retrieves all cards belonging to a specific category.
  ///
  /// [category] is the name of the category (e.g., "Major Arcana"),
  /// [locale] determines the language of the column used for filtering.
  Future<List<TarotCard>> readAllCardsByCategory(
      String category, String locale) async {
    final db = await database;
    final whereString =
        '${locale == 'ru' ? TarotCardsFields.category : TarotCardsFields.categoryEn} = ?';
    final result = await db.query(
      tableTaroCards,
      columns:
          locale == 'ru' ? TarotCardsFields.values : TarotCardsFields.valuesEn,
      where: whereString,
      whereArgs: [category],
    );
    return result.map((json) => TarotCard.fromJson(json)).toList();
  }

  /// Retrieves a specific spread by its [spreadKey] along with all its positions.
  ///
  /// [locale] determines whether Russian or English columns are used.
  /// Positions are automatically sorted by their [orderIndex] in ascending order.
  Future<Spread?> readSpread(String spreadKey, String locale) async {
    final db = await database;
    final isEn = locale == 'en';

    final spreadMaps = await db.query(
      tableSpreads,
      columns: isEn ? SpreadsFields.valuesEn : SpreadsFields.values,
      where: '${SpreadsFields.spreadKey} = ?',
      whereArgs: [spreadKey],
    );

    if (spreadMaps.isEmpty) return null;

    final int spreadId = spreadMaps.first[SpreadsFields.spreadId] as int;

    final positionMaps = await db.query(
      tableSpreadPositions,
      columns:
          isEn ? SpreadPositionsFields.valuesEn : SpreadPositionsFields.values,
      where: '${SpreadPositionsFields.spreadId} = ?',
      whereArgs: [spreadId],
      orderBy: '${SpreadPositionsFields.orderIndex} ASC',
    );

    final positions =
        positionMaps.map((json) => SpreadPosition.fromJson(json)).toList();

    return Spread.fromJson(spreadMaps.first, positions: positions);
  }

  /// Retrieves all interactive symbols and their normalized coordinates
  /// for a specific tarot card.
  ///
  /// [cardId] is the ID of the card, [locale] determines whether Russian
  /// or English titles and meanings are returned.
  Future<List<CardSymbol>> readCardSymbols({
    required int cardId,
    required String locale,
  }) async {
    final db = await database;
    final isEn = locale == 'en';

    final result = await db.rawQuery('''
            SELECT 
              cs.id,
              cs.cardId,
              cs.symbolId,
              cs.x,
              cs.y,
              ${isEn ? 's.titleEn' : 's.titleRu'} AS title,
              ${isEn ? 'COALESCE(cs.customMeaningEn, s.baseMeaningEn)' : 'COALESCE(cs.customMeaningRu, s.baseMeaningRu)'} AS meaning
            FROM CardSymbols cs
            JOIN Symbols s ON cs.symbolId = s.symbolId
            WHERE cs.cardId = ?
          ''', [cardId]);

    return result.map((json) => CardSymbol.fromJson(json)).toList();
  }

  /// Closes the database.
  Future close() async {
    final db = await instance.database;
    await db.close();
  }
}
