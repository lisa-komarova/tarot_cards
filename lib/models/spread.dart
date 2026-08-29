import 'package:taro_cards/models/spread_position.dart';

/// Name of the database table that stores general information about spreads.
const String tableSpreads = 'Spreads';

/// Contains column names used in the Spreads table.
///
/// Provides lists of fields for general and English-only queries.
class SpreadsFields {
  /// All available table columns.
  static final List<String> values = [
    spreadId,
    spreadKey,
    title,
    description,
    imageUrl,
    usage,
    spreadAdvice,
  ];

  /// Subset of columns used for English localization.
  static final List<String> valuesEn = [
    spreadId,
    spreadKey,
    titleEn,
    descriptionEn,
    imageUrl,
    usageEn,
    spreadAdviceEn,
  ];

  /// Unique identifier of the spread record.
  static const spreadId = 'spreadId';

  /// String key for internal system matching.
  static const spreadKey = 'spreadKey';

  /// Title of the spread in the local language.
  static const title = 'title';

  /// Title of the spread in English.
  static const titleEn = 'titleEn';

  /// Description of the spread in the local language.
  static const description = 'description';

  /// Description of the spread in English.
  static const descriptionEn = 'descriptionEn';

  /// Image URL or asset path illustrating the spread scheme.
  static const imageUrl = 'imageUrl';

  /// Recommended use cases in the local language.
  static const usage = 'usage';

  /// Recommended use cases in English.
  static const usageEn = 'usageEn';

  /// Advice for interpretation in the local language.
  static const spreadAdvice = 'spreadAdvice';

  /// Advice for interpretation in English.
  static const spreadAdviceEn = 'spreadAdviceEn';
}

/// Represents general metadata and descriptions for a specific tarot spread.
class Spread {
  /// Unique identifier of the spread record.
  final int? spreadId;

  /// String key for internal system matching.
  final String spreadKey;

  /// Title of the spread.
  final String title;

  /// Detailed description of the spread.
  final String description;

  /// Image URL or asset path illustrating the spread scheme.
  final String? imageUrl;

  /// Recommended use cases for when to apply this spread.
  final String usage;

  /// Practical advice or rules for reading this spread.
  final String spreadAdvice;

  /// List of positions included in this spread (One-to-Many relation).
  final List<SpreadPosition> positions;

  const Spread({
    this.spreadId,
    required this.spreadKey,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.usage,
    required this.spreadAdvice,
    this.positions = const [],
  });

  /// Converts this spread into a JSON-compatible map.
  Map<String, Object?> toJson() => {
        SpreadsFields.spreadId: spreadId,
        SpreadsFields.spreadKey: spreadKey,
        SpreadsFields.title: title,
        SpreadsFields.description: description,
        SpreadsFields.imageUrl: imageUrl,
        SpreadsFields.usage: usage,
        SpreadsFields.spreadAdvice: spreadAdvice,
      };

  /// Creates a [Spread] instance from a JSON map.
  ///
  /// Uses English fallback if the localized text is not available.
  static Spread fromJson(Map<String, Object?> json,
      {List<SpreadPosition> positions = const []}) {
    return Spread(
      spreadId: json[SpreadsFields.spreadId] as int?,
      spreadKey: json[SpreadsFields.spreadKey] as String? ?? "",
      title: json[SpreadsFields.title] != null
          ? json[SpreadsFields.title] as String? ?? ''
          : json[SpreadsFields.titleEn] as String? ?? '',
      description: json[SpreadsFields.description] != null
          ? json[SpreadsFields.description] as String? ?? ''
          : json[SpreadsFields.descriptionEn] as String? ?? '',
      imageUrl: json[SpreadsFields.imageUrl] as String?,
      usage: json[SpreadsFields.usage] != null
          ? json[SpreadsFields.usage] as String? ?? ''
          : json[SpreadsFields.usageEn] as String? ?? '',
      spreadAdvice: json[SpreadsFields.spreadAdvice] != null
          ? json[SpreadsFields.spreadAdvice] as String? ?? ''
          : json[SpreadsFields.spreadAdviceEn] as String? ?? '',
      positions: positions,
    );
  }

  /// Creates a copy of this spread with optional updated fields.
  Spread copy({
    int? spreadId,
    String? spreadKey,
    String? title,
    String? description,
    String? imageUrl,
    String? usage,
    String? spreadAdvice,
    List<SpreadPosition>? positions,
  }) =>
      Spread(
        spreadId: spreadId ?? this.spreadId,
        spreadKey: spreadKey ?? this.spreadKey,
        title: title ?? this.title,
        description: description ?? this.description,
        imageUrl: imageUrl ?? this.imageUrl,
        usage: usage ?? this.usage,
        spreadAdvice: spreadAdvice ?? this.spreadAdvice,
        positions: positions ?? this.positions,
      );
}
