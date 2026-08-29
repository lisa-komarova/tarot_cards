/// Name of the database table that stores positions data for specific spreads.
const String tableSpreadPositions = 'SpreadPositions';

/// Contains column names used in the SpreadPositions table.
///
/// Provides lists of fields for general and English-only queries.
class SpreadPositionsFields {
  /// All available table columns.
  static final List<String> values = [
    positionId,
    spreadId,
    positionKey,
    title,
    orderIndex,
    spreadPositionIndex,
    description,
  ];

  /// Subset of columns used for English localization.
  static final List<String> valuesEn = [
    positionId,
    spreadId,
    positionKey,
    titleEn,
    orderIndex,
    spreadPositionIndex,
    descriptionEn,
  ];

  /// Unique identifier of the position record.
  static const positionId = 'positionId';

  /// Foreign key linking to a spread.
  static const spreadId = 'spreadId';

  /// String key for internal system matching.
  static const positionKey = 'positionKey';

  /// Title of the position in the local language.
  static const title = 'title';

  /// Title of the position in English.
  static const titleEn = 'titleEn';

  /// The sequence order index of the position inside the layout explanation.
  static const orderIndex = 'orderIndex';

  /// Description of the position meaning in the local language.
  static const description = 'description';

  /// Description of the position meaning in English.
  static const descriptionEn = 'descriptionEn';

  /// The sequence order index of the position inside the layout scheme.
  static const spreadPositionIndex = 'spreadPositionIndex';
}

/// Represents a specific slot/position within a tarot spread.
class SpreadPosition {
  /// Unique identifier of the position record.
  final int? positionId;

  /// Identifier of the spread this position belongs to.
  final int spreadId;

  /// String key for internal system matching.
  final String positionKey;

  /// Title or role name of the position.
  final String title;

  /// Sequential layout description indicator.
  final int orderIndex;

  /// Sequential layout step indicator.
  final int spreadPositionIndex;

  /// Text explanation of what card in this slot implies.
  final String description;

  const SpreadPosition({
    this.positionId,
    required this.spreadId,
    required this.positionKey,
    required this.title,
    required this.orderIndex,
    required this.spreadPositionIndex,
    required this.description,
  });

  /// Converts this position into a JSON-compatible map.
  Map<String, Object?> toJson() => {
        SpreadPositionsFields.positionId: positionId,
        SpreadPositionsFields.spreadId: spreadId,
        SpreadPositionsFields.positionKey: positionKey,
        SpreadPositionsFields.title: title,
        SpreadPositionsFields.orderIndex: orderIndex,
        SpreadPositionsFields.spreadPositionIndex: spreadPositionIndex,
        SpreadPositionsFields.description: description,
      };

  /// Creates a [SpreadPosition] instance from a JSON map.
  ///
  /// Uses English fallback if the localized text is not available.
  static SpreadPosition fromJson(Map<String, Object?> json) {
    return SpreadPosition(
      positionId: json[SpreadPositionsFields.positionId] as int?,
      spreadId: json[SpreadPositionsFields.spreadId] as int? ?? 0,
      positionKey: json[SpreadPositionsFields.positionKey] as String? ?? "",
      title: json[SpreadPositionsFields.title] != null
          ? json[SpreadPositionsFields.title] as String? ?? ''
          : json[SpreadPositionsFields.titleEn] as String? ?? '',
      orderIndex: json[SpreadPositionsFields.orderIndex] as int? ?? 0,
      spreadPositionIndex:
          json[SpreadPositionsFields.spreadPositionIndex] as int? ?? 0,
      description: json[SpreadPositionsFields.description] != null
          ? json[SpreadPositionsFields.description] as String? ?? ''
          : json[SpreadPositionsFields.descriptionEn] as String? ?? '',
    );
  }

  /// Creates a copy of this position with optional updated fields.
  SpreadPosition copy({
    int? positionId,
    int? spreadId,
    String? positionKey,
    String? title,
    int? orderIndex,
    int? spreadPositionIndex,
    String? description,
  }) =>
      SpreadPosition(
        positionId: positionId ?? this.positionId,
        spreadId: spreadId ?? this.spreadId,
        positionKey: positionKey ?? this.positionKey,
        title: title ?? this.title,
        orderIndex: orderIndex ?? this.orderIndex,
        spreadPositionIndex: spreadPositionIndex ?? this.spreadPositionIndex,
        description: description ?? this.description,
      );
}
