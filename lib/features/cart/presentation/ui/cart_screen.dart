import 'package:bookia/core/theme/app_colors.dart';
import 'package:bookia/core/widgets/app_botton.dart';
import 'package:bookia/features/cart/data/model/cart_response.dart';
import 'package:bookia/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:bookia/features/cart/presentation/ui/widgets/cart_app_bar.dart';
import 'package:bookia/features/cart/presentation/ui/widgets/cart_empty_view.dart';
import 'package:bookia/features/cart/presentation/ui/widgets/cart_error_view.dart';
import 'package:bookia/features/cart/presentation/ui/widgets/cart_item_card.dart';
import 'package:bookia/features/cart/presentation/ui/widgets/cart_skeleton.dart';
import 'package:bookia/features/cart/presentation/ui/widgets/cart_summary_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocConsumer<CartCubit, CartState>(
        listenWhen: (_, current) =>
            current is CartActionError || current is CartActionSuccess,
        listener: (context, state) {
          final bool isError = state is CartActionError;
          final String message = state is CartActionError
              ? state.message
              : (state as CartActionSuccess).message;

          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(
                    isError
                        ? Icons.error_outline_rounded
                        : Icons.check_circle_rounded,
                    color: Colors.white,
                  ),
                  10.horizontalSpace,
                  Expanded(
                    child: Text(
                      message,
                      style: TextStyle(fontSize: 13.sp),
                    ),
                  ),
                ],
              ),
              backgroundColor: isError
                  ? const Color(0xFFD32F2F)
                  : AppColors.darkColor,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
          );
        },
        buildWhen: (_, current) =>
            current is CartInitial ||
            current is GetCartDataLoading ||
            current is GetCartDataSuccess ||
            current is GetCartDataError,
        builder: (context, state) {
          final int itemCount = state is GetCartDataSuccess
              ? state.cartData.totalItemsCount
              : 0;

          return Column(
            children: [
              12.verticalSpace,
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 19.w),
                child: CartAppBar(itemCount: itemCount),
              ),
              12.verticalSpace,
              Expanded(child: _buildBody(context, state)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, CartState state) {
    if (state is GetCartDataLoading || state is CartInitial) {
      return const CartSkeleton();
    }

    if (state is GetCartDataSuccess) {
      final cartData = state.cartData;
      if (cartData.cartItems.isEmpty) {
        return CartEmptyView(
          onRefresh: () => context.read<CartCubit>().getCartData(),
        );
      }

      return Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primaryColor,
              onRefresh: () =>
                  context.read<CartCubit>().getCartData(showLoading: false),
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: EdgeInsets.symmetric(horizontal: 19.w, vertical: 8.h),
                itemCount: cartData.cartItems.length,
                separatorBuilder: (_, _) => 14.verticalSpace,
                itemBuilder: (context, index) {
                  final item = cartData.cartItems[index];
                  final isUpdating = state.updatingItemId == item.itemId;
                  return CartItemCard(
                    item: item,
                    isUpdating: isUpdating,
                    onIncrement: () => context
                        .read<CartCubit>()
                        .updateQuantity(item, item.quantity + 1),
                    onDecrement: () => context
                        .read<CartCubit>()
                        .updateQuantity(item, item.quantity - 1),
                    onRemove: () => context.read<CartCubit>().removeItem(item),
                    onReturnedFromDetails: () => context
                        .read<CartCubit>()
                        .getCartData(showLoading: false),
                  );
                },
              ),
            ),
          ),
          CartSummaryBar(
            cartData: cartData,
            isBusy: state.updatingItemId != null,
            onCheckout: () => _showCheckoutSheet(context, cartData),
          ),
        ],
      );
    }

    return CartErrorView(
      onRetry: () => context.read<CartCubit>().getCartData(),
    );
  }

  void _showCheckoutSheet(BuildContext context, CartData cartData) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 20.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColors.borderSideColor,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
                18.verticalSpace,
                Text(
                  "Order Summary",
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkColor,
                  ),
                ),
                14.verticalSpace,
                if (cartData.user.userName.isNotEmpty) ...[
                  _summaryRow("Customer", cartData.user.userName),
                  8.verticalSpace,
                ],
                _summaryRow(
                  "Books",
                  "${cartData.totalItemsCount} ${cartData.totalItemsCount == 1 ? 'item' : 'items'}",
                ),
                8.verticalSpace,
                _summaryRow(
                  "Total Amount",
                  "£${cartData.total.toStringAsFixed(2)}",
                  isHighlighted: true,
                ),
                20.verticalSpace,
                AppBotton(
                  title: "Done",
                  onTap: () => Navigator.pop(sheetContext),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _summaryRow(String label, String value, {bool isHighlighted = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.darkGrayColor,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isHighlighted ? 18.sp : 14.sp,
            fontWeight: isHighlighted ? FontWeight.w700 : FontWeight.w600,
            color: isHighlighted ? AppColors.primaryColor : AppColors.darkColor,
          ),
        ),
      ],
    );
  }
}
