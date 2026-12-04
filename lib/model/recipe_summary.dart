/// Recipe card එකකට අවශ්‍ය data model එක (Cook today & Recipes වලට)
class RecipeSummary {
  const RecipeSummary({
    required this.id,
    required this.title,
    required this.prepMinutes,
    required this.matchedItemsCount,
    this.imageUrl,
  });

  final String id;
  final String title;
  final int prepMinutes;
  final int matchedItemsCount;
  final String? imageUrl;

  factory RecipeSummary.fromMap(Map<String, dynamic> map, String id) => RecipeSummary(
    id: id,
    title: (map['title'] ?? '') as String,
    prepMinutes: (map['prepMinutes'] as num?)?.toInt() ?? 0,
    matchedItemsCount: (map['matchedItemsCount'] as num?)?.toInt() ?? 0,
    imageUrl: map['imageUrl'] as String?,
  );
}