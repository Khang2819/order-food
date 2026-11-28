import '../../food/models/food_model.dart';

class CartItemModel {
  final String id;
  final FoodModel food;
  final FoodOption? selectedSize;
  final List<FoodOption> selectedToppings;
  final int quantity;
  final String note;

  const CartItemModel({
    required this.id,
    required this.food,
    this.selectedSize,
    this.selectedToppings = const [],
    this.quantity = 1,
    this.note = '',
  });

  // Giá đơn vị = giá món gốc + giá size + tổng giá toppings
  double get unitPrice {
    double price = food.price;
    if (selectedSize != null) {
      price += selectedSize!.price;
    }
    for (final top in selectedToppings) {
      price += top.price;
    }
    return price;
  }

  // Tổng tiền món này = giá đơn vị * số lượng
  double get totalPrice => unitPrice * quantity;

  // Chuỗi tóm tắt topping/size
  String get optionsSummary {
    final List<String> list = [];
    if (selectedSize != null && selectedSize!.name.isNotEmpty) {
      list.add(selectedSize!.name);
    }
    for (final t in selectedToppings) {
      list.add(t.name);
    }
    return list.isEmpty ? 'Món tiêu chuẩn' : 'Topping: ${list.join(', ')}';
  }

  CartItemModel copyWith({
    String? id,
    FoodModel? food,
    FoodOption? selectedSize,
    List<FoodOption>? selectedToppings,
    int? quantity,
    String? note,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      food: food ?? this.food,
      selectedSize: selectedSize ?? this.selectedSize,
      selectedToppings: selectedToppings ?? this.selectedToppings,
      quantity: quantity ?? this.quantity,
      note: note ?? this.note,
    );
  }
}
