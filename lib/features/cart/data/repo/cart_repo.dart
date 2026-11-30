import 'package:bookia/core/networking/api_endpoints.dart';
import 'package:bookia/core/networking/dio_factory.dart';
import 'package:bookia/features/cart/data/model/cart_response.dart';

class CartRepo {
  static Future<CartData?> getCartData() async {
    try {
      final response = await DioFactory.dio?.get(ApiEndpoints.cart);
      if (response?.statusCode == 200 &&
          response?.data is Map<String, dynamic>) {
        final cart = CartResponse.fromJson(
          response!.data as Map<String, dynamic>,
        );
        return cart.data ?? CartData.empty();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<CartData?>? getCartDate() => getCartData();

  static Future<CartData?> addToCart({
    required int productId,
    int quantity = 1,
  }) async {
    try {
      final response = await DioFactory.dio?.post(
        ApiEndpoints.addToCart,
        data: {"product_id": productId, "quantity": quantity},
      );
      if ((response?.statusCode == 200 || response?.statusCode == 201) &&
          response?.data is Map<String, dynamic>) {
        final cart = CartResponse.fromJson(
          response!.data as Map<String, dynamic>,
        );
        final cartData = cart.data;
        if (cartData != null && quantity > 1) {
          final matchingItems = cartData.cartItems.where(
            (item) => item.productId == productId,
          );
          if (matchingItems.isNotEmpty) {
            final addedItem = matchingItems.first;
            if (addedItem.quantity < quantity) {
              return await updateCart(
                    cartItemId: addedItem.itemId,
                    quantity: quantity,
                  ) ??
                  cartData;
            }
          }
        }
        return cartData ?? CartData.empty();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<CartData?> updateCart({
    required int cartItemId,
    required int quantity,
  }) async {
    try {
      final response = await DioFactory.dio?.post(
        ApiEndpoints.updateCart,
        data: {"cart_item_id": cartItemId, "quantity": quantity},
      );
      if ((response?.statusCode == 200 || response?.statusCode == 201) &&
          response?.data is Map<String, dynamic>) {
        final cart = CartResponse.fromJson(
          response!.data as Map<String, dynamic>,
        );
        return cart.data ?? CartData.empty();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<CartData?> removeFromCart({required int cartItemId}) async {
    try {
      final response = await DioFactory.dio?.post(
        ApiEndpoints.removeFromCart,
        data: {"cart_item_id": cartItemId},
      );
      if ((response?.statusCode == 200 || response?.statusCode == 201) &&
          response?.data is Map<String, dynamic>) {
        final cart = CartResponse.fromJson(
          response!.data as Map<String, dynamic>,
        );
        return cart.data ?? CartData.empty();
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
