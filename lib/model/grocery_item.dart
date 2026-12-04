/// Grocery list item එකක data model එක
class GroceryItem {
  const GroceryItem({
    required this.id,
    required this.name,
    required this.quantity,
    this.isDone = false,
  });

  final String id;
  final String name;
  final String quantity;
  final bool isDone;

  GroceryItem copyWith({String? name, String? quantity, bool? isDone}) => GroceryItem(
    id: id,
    name: name ?? this.name,
    quantity: quantity ?? this.quantity,
    isDone: isDone ?? this.isDone,
  );

  Map<String, dynamic> toMap() => {'name': name, 'quantity': quantity, 'isDone': isDone};

  factory GroceryItem.fromMap(Map<String, dynamic> map, String id) => GroceryItem(
    id: id,
    name: (map['name'] ?? '') as String,
    quantity: (map['quantity'] ?? '') as String,
    isDone: map['isDone'] == true,
  );
}