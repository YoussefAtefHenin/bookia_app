import 'package:bookia/core/theme/app_colors.dart';
import 'package:bookia/core/widgets/app_botton.dart';
import 'package:bookia/features/cart/data/model/cart_response.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CartSummaryBar extends StatelessWidget {
  final CartData cartData;
  final bool isBusy;
  final VoidCallback onCheckout;

  const CartSummaryBar({
    super.key,
    required this.cartData,
    required this.isBusy,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "Total (${cartData.totalItemsCount} ${cartData.totalItemsCount == 1 ? 'book' : 'books'})",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkGrayColor,
                  ),
                ),
              ),
              12.horizontalSpace,
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    "£${cartData.total.toStringAsFixed(2)}",
                    style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
          14.verticalSpace,
          Opacity(
            opacity: isBusy ? 0.65 : 1.0,
            child: AbsorbPointer(
              absorbing: isBusy,
              child: AppBotton(
                title: "Checkout",
                onTap: onCheckout,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
