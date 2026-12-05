import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_client.dart';
import '../../food/models/food_model.dart';
import '../../order/data/order_repository.dart';
import '../../order/models/order_model.dart';
import '../models/cart_item_model.dart';
import '../models/voucher_model.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final ApiClient _apiClient;
  final OrderRepository _orderRepository;

  CartCubit({ApiClient? apiClient, OrderRepository? orderRepository})
      : _apiClient = apiClient ?? ApiClient(),
        _orderRepository = orderRepository ?? OrderRepository(),
        super(const CartState());

  // Thêm món vào giỏ hàng
  void addItem({
    required FoodModel food,
    FoodOption? size,
    List<FoodOption> toppings = const [],
    int quantity = 1,
    String note = '',
  }) {
    final List<CartItemModel> updated = List.from(state.items);

    // Kiểm tra xem đã có món giống hệt (cùng món, cùng size, cùng topping) trong giỏ chưa
    final existingIndex = updated.indexWhere((item) =>
        item.food.id == food.id &&
        item.selectedSize?.id == size?.id &&
        _isSameToppings(item.selectedToppings, toppings));

    if (existingIndex >= 0) {
      final existing = updated[existingIndex];
      updated[existingIndex] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
    } else {
      updated.add(CartItemModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        food: food,
        selectedSize: size,
        selectedToppings: toppings,
        quantity: quantity,
        note: note,
      ));
    }

    emit(state.copyWith(items: updated));
  }

  // Tăng số lượng
  void incrementQuantity(String cartItemId) {
    final updated = state.items.map((item) {
      if (item.id == cartItemId) {
        return item.copyWith(quantity: item.quantity + 1);
      }
      return item;
    }).toList();
    emit(state.copyWith(items: updated));
  }

  // Giảm số lượng (nếu = 1 thì xóa khỏi giỏ)
  void decrementQuantity(String cartItemId) {
    final List<CartItemModel> updated = [];
    for (final item in state.items) {
      if (item.id == cartItemId) {
        if (item.quantity > 1) {
          updated.add(item.copyWith(quantity: item.quantity - 1));
        }
      } else {
        updated.add(item);
      }
    }
    emit(state.copyWith(items: updated));
  }

  // Xóa món
  void removeItem(String cartItemId) {
    final updated = state.items.where((i) => i.id != cartItemId).toList();
    emit(state.copyWith(items: updated));
  }

  // Bật/tắt dụng cụ ăn (muỗng, nĩa, đũa)
  void toggleCutlery(bool? val) {
    emit(state.copyWith(needCutlery: val ?? !state.needCutlery));
  }

  // Áp dụng voucher
  void applyVoucher(VoucherModel voucher) {
    emit(state.copyWith(appliedVoucher: voucher));
  }

  // Gỡ voucher
  void removeVoucher() {
    emit(state.copyWith(clearVoucher: true));
  }

  // Cập nhật địa chỉ giao hàng
  void updateDeliveryAddress({
    required String address,
    required String tag,
    String note = '',
  }) {
    emit(
      state.copyWith(
        deliveryAddress: address,
        addressTag: tag,
        deliveryNote: note,
      ),
    );
  }

  // Cập nhật phương thức thanh toán
  void updatePaymentMethod(String method) {
    emit(state.copyWith(paymentMethod: method));
  }

  // Kiểm tra & áp dụng voucher thật qua POST /api/vouchers/apply
  Future<String?> applyVoucherCode(String code) async {
    try {
      final response = await _apiClient.dio.post(
        '/vouchers/apply',
        data: {
          'code': code.trim(),
          'orderAmount': state.subtotal,
        },
      );
      if (response.statusCode == 200 && response.data['data'] != null) {
        final data = response.data['data'] as Map<String, dynamic>;
        emit(
          state.copyWith(
            appliedVoucher: VoucherModel(
              code: data['code'] ?? code.toUpperCase(),
              title: data['title'] ?? 'Mã giảm giá',
              discountAmount: (data['discountAmount'] ?? 0).toDouble(),
            ),
          ),
        );
        return null; // null = thành công không có lỗi
      }
      return response.data['message'] ?? 'Không thể áp dụng mã';
    } on DioException catch (e) {
      return e.response?.data?['message'] ?? 'Mã voucher không hợp lệ';
    } catch (_) {
      return 'Lỗi kết nối khi kiểm tra voucher';
    }
  }

  // Đặt đơn hàng thật qua POST /api/orders
  Future<OrderModel?> placeOrder({
    required String address,
    String addressTag = 'Nhà riêng',
    String addressNote = '',
    String paymentMethod = 'momo',
  }) async {
    if (state.items.isEmpty) return null;
    emit(state.copyWith(isPlacingOrder: true));

    final String apiPaymentMethod;
    switch (paymentMethod) {
      case 'Tiền mặt (COD)':
        apiPaymentMethod = 'cash';
        break;
      case 'ZaloPay':
        apiPaymentMethod = 'zalopay';
        break;
      case 'VietQR / Thẻ quốc tế':
        apiPaymentMethod = 'banking';
        break;
      default:
        apiPaymentMethod = 'momo';
    }

    final payload = {
      'items': state.items.map((item) => {
            'food': item.food.id,
            'name': item.food.name,
            'image': item.food.imageUrl,
            'price': item.food.price,
            'quantity': item.quantity,
            'size': {
              'name': item.selectedSize?.name ?? '',
              'price': item.selectedSize?.price ?? 0,
            },
            'toppings': item.selectedToppings
                .map((t) => {'name': t.name, 'price': t.price})
                .toList(),
          }).toList(),
      'deliveryAddress': {
        'address': address,
        'tag': addressTag,
        'note': addressNote,
      },
      'needCutlery': state.needCutlery,
      'subtotal': state.subtotal,
      'shippingFee': state.shippingFee,
      'serviceFee': state.serviceFee,
      'discountAmount': state.discountAmount,
      'voucherCode': state.appliedVoucher?.code ?? '',
      'totalAmount': state.grandTotal,
      'paymentMethod': apiPaymentMethod,
    };

    final createdOrder = await _orderRepository.createOrder(payload);
    if (createdOrder != null) {
      emit(const CartState()); // Xóa sạch giỏ hàng sau khi đặt thành công
    } else {
      emit(state.copyWith(isPlacingOrder: false));
    }
    return createdOrder;
  }

  bool _isSameToppings(List<FoodOption> a, List<FoodOption> b) {
    if (a.length != b.length) return false;
    final setA = a.map((e) => e.id).toSet();
    final setB = b.map((e) => e.id).toSet();
    return setA.containsAll(setB);
  }
}
