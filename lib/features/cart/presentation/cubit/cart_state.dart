part of 'cart_cubit.dart';

@immutable
sealed class CartState {}

final class CartInitial extends CartState {}

final class GetCartDataLoading extends CartState {}

final class GetCartDataError extends CartState {}

final class GetCartDataSuccess extends CartState {
  final CartData cartData;
  final int? updatingItemId;

  GetCartDataSuccess(this.cartData, {this.updatingItemId});
}

final class CartActionSuccess extends CartState {
  final String message;

  CartActionSuccess(this.message);
}

final class CartActionError extends CartState {
  final String message;

  CartActionError(this.message);
}
