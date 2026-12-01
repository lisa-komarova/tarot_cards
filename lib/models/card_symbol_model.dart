class CardSymbol {
  final int id;
  final int cardId;
  final int symbolId;
  final double x;
  final double y;
  final String title;
  final String meaning;

  const CardSymbol({
    required this.id,
    required this.cardId,
    required this.symbolId,
    required this.x,
    required this.y,
    required this.title,
    required this.meaning,
  });

  factory CardSymbol.fromJson(Map<String, dynamic> json) {
    return CardSymbol(
      id: json['id'] as int,
      cardId: json['cardId'] as int,
      symbolId: json['symbolId'] as int,
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      title: json['title'] as String,
      meaning: (json['meaning'] as String?) ?? '',
    );
  }
}
