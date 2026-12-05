import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/admin/models/admin_user_model.dart';
import 'package:mobile/features/cart/cubit/cart_cubit.dart';
import 'package:mobile/features/food/models/food_model.dart';
import 'package:mobile/features/review/models/review_model.dart';

void main() {
  group('CartCubit Unit Tests', () {
    const sampleFood = FoodModel(
      id: 'food_1',
      name: 'Cơm Tấm Sườn Bì Chả',
      restaurantName: 'Bếp Việt',
      price: 55000,
      imageUrl: '',
    );

    const sizeLarge = FoodOption(id: 'sz_l', name: 'Lớn', price: 10000);
    const toppingEgg = FoodOption(id: 'top_1', name: 'Trứng ốp la', price: 8000);

    test('Thêm món và gộp số lượng khi cùng món, size và topping', () {
      final cubit = CartCubit();

      cubit.addItem(
        food: sampleFood,
        size: sizeLarge,
        toppings: const [toppingEgg],
        quantity: 1,
      );
      cubit.addItem(
        food: sampleFood,
        size: sizeLarge,
        toppings: const [toppingEgg],
        quantity: 2,
      );

      expect(cubit.state.items.length, 1);
      expect(cubit.state.items.first.quantity, 3);
      // (55000 + 10000 + 8000) * 3 = 219000
      expect(cubit.state.subtotal, 219000);

      cubit.close();
    });

    test('Tăng, giảm và xóa món khỏi giỏ hàng', () {
      final cubit = CartCubit();
      cubit.addItem(food: sampleFood, quantity: 2);
      final itemId = cubit.state.items.first.id;

      cubit.incrementQuantity(itemId);
      expect(cubit.state.items.first.quantity, 3);

      cubit.decrementQuantity(itemId);
      expect(cubit.state.items.first.quantity, 2);

      cubit.removeItem(itemId);
      expect(cubit.state.items, isEmpty);

      cubit.close();
    });

    test('Bật/tắt dụng cụ ăn', () {
      final cubit = CartCubit();
      final initial = cubit.state.needCutlery;
      cubit.toggleCutlery(!initial);
      expect(cubit.state.needCutlery, !initial);
      cubit.close();
    });
  });

  group('Defensive Model Parsing Tests', () {
    test('ReviewModel.fromJson xử lý an toàn khi thiếu field hoặc dùng _id', () {
      final review = ReviewModel.fromJson({
        '_id': 'rev_123',
        'user': {'_id': 'u_1', 'name': 'An'},
        'food': 'food_1',
        'order': 'ord_1',
        'rating': 5,
        'comment': 'Rất ngon',
      });

      expect(review.id, 'rev_123');
      expect(review.userName, 'An');
      expect(review.rating, 5);
      expect(review.comment, 'Rất ngon');
    });

    test('AdminUserModel.fromJson lấy đúng địa chỉ mặc định và số món yêu thích', () {
      final user = AdminUserModel.fromJson({
        '_id': 'u_99',
        'name': 'Nguyễn Văn A',
        'email': 'a@example.com',
        'phone': '0901234567',
        'role': 'user',
        'favorites': ['f1', 'f2'],
        'addresses': [
          {'title': 'Công ty', 'address': 'Quận 3', 'isDefault': false},
          {'title': 'Nhà riêng', 'address': 'Quận 1', 'isDefault': true},
        ],
      });

      expect(user.id, 'u_99');
      expect(user.isAdmin, false);
      expect(user.favoriteCount, 2);
      expect(user.defaultAddressText, 'Quận 1');
    });
  });
}
