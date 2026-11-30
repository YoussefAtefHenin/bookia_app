import 'package:bookia/features/cart/data/model/cart_response.dart';
import 'package:bookia/features/cart/data/repo/cart_repo.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartInitial());

  CartData? _currentCart;
  int? _updatingItemId;

  Future<void> getCartData({bool showLoading = true}) async {
    if (showLoading || _currentCart == null) {
      emit(GetCartDataLoading());
    }
    final response = await CartRepo.getCartData();
    if (isClosed) return;
    if (response != null) {
      _currentCart = response;
      emit(GetCartDataSuccess(response));
    } else if (_currentCart == null) {
      emit(GetCartDataError());
    } else {
      emit(CartActionError("Unable to refresh cart. Please try again."));
      emit(GetCartDataSuccess(_currentCart!));
    }
  }

  Future<void> updateQuantity(CartItem item, int newQuantity) async {
    if (_updatingItemId != null || _currentCart == null) return;
    if (newQuantity < 1) return;
    if (item.productStock > 0 && newQuantity > item.productStock) {
      emit(
        CartActionError(
          "Only ${item.productStock} ${item.productStock == 1 ? 'copy' : 'copies'} available in stock.",
        ),
      );
      emit(GetCartDataSuccess(_currentCart!));
      return;
    }

    _updatingItemId = item.itemId;
    emit(GetCartDataSuccess(_currentCart!, updatingItemId: item.itemId));

    final updated = await CartRepo.updateCart(
      cartItemId: item.itemId,
      quantity: newQuantity,
    );
    if (isClosed) return;

    _updatingItemId = null;
    if (updated != null) {
      _currentCart = updated;
      emit(GetCartDataSuccess(updated));
    } else {
      emit(CartActionError("Failed to update quantity. Please try again."));
      emit(GetCartDataSuccess(_currentCart!));
    }
  }

  Future<void> removeItem(CartItem item) async {
    if (_updatingItemId != null || _currentCart == null) return;

    _updatingItemId = item.itemId;
    emit(GetCartDataSuccess(_currentCart!, updatingItemId: item.itemId));

    final updated = await CartRepo.removeFromCart(cartItemId: item.itemId);
    if (isClosed) return;

    _updatingItemId = null;
    if (updated != null) {
      _currentCart = updated;
      emit(CartActionSuccess("${item.productName} removed from cart"));
      emit(GetCartDataSuccess(updated));
    } else {
      emit(CartActionError("Failed to remove item. Please try again."));
      emit(GetCartDataSuccess(_currentCart!));
    }
  }
}
