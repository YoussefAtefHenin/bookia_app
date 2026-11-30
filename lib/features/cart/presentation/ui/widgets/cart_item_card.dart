import 'package:bookia/core/routes/app_routes.dart';
import 'package:bookia/core/theme/app_colors.dart';
import 'package:bookia/features/cart/data/model/cart_response.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CartItemCard extends StatelessWidget {
  final CartItem item;
  final bool isUpdating;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;
  final VoidCallback? onReturnedFromDetails;

  const CartItemCard({
    super.key,
    required this.item,
    required this.isUpdating,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    this.onReturnedFromDetails,
  });

  @override
  Widget build(BuildContext context) {
    final bool canDecrement = item.quantity > 1 && !isUpdating;
    final bool canIncrement =
        (item.productStock == 0 || item.quantity < item.productStock) &&
        !isUpdating;

    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.borderSideColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Book Cover Thumbnail
          GestureDetector(
            onTap: () => _openBookDetails(context),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: Container(
                    height: 112.h,
                    width: 84.w,
                    color: AppColors.bgColor,
                    child: item.productImage.isNotEmpty
                        ? Image.network(
                            item.productImage,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _imageFallback(),
                          )
                        : _imageFallback(),
                  ),
                ),
                if (item.hasDiscount)
                  Positioned(
                    top: 6.h,
                    left: 6.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        "-${item.productDiscount}%",
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.whiteColor,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          14.horizontalSpace,

          // Book Info & Controls
          Expanded(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: 112.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Title + Remove Button
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _openBookDetails(context),
                          child: Text(
                            item.productName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w500,
                              color: AppColors.darkColor,
                              height: 1.25,
                            ),
                          ),
                        ),
                      ),
                      8.horizontalSpace,
                      InkWell(
                        onTap: isUpdating ? null : onRemove,
                        borderRadius: BorderRadius.circular(8.r),
                        child: Container(
                          height: 30.r,
                          width: 30.r,
                          decoration: BoxDecoration(
                            color: AppColors.bgColor,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: isUpdating
                              ? Padding(
                                  padding: EdgeInsets.all(7.r),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.primaryColor,
                                  ),
                                )
                              : Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18.sp,
                                  color: AppColors.darkGrayColor,
                                ),
                        ),
                      ),
                    ],
                  ),
                  8.verticalSpace,

                  // Unit Price Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: Text(
                          "£${item.unitPrice.toStringAsFixed(2)}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkColor,
                          ),
                        ),
                      ),
                      if (item.hasDiscount) ...[
                        6.horizontalSpace,
                        Flexible(
                          child: Text(
                            "£${item.productPrice.toStringAsFixed(2)}",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.sp,
                              decoration: TextDecoration.lineThrough,
                              color: AppColors.hintGrayColor,
                            ),
                          ),
                        ),
                      ],
                      if (item.productStock > 0 && item.productStock <= 5) ...[
                        8.horizontalSpace,
                        Text(
                          "${item.productStock} left",
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: AppColors.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                  10.verticalSpace,

                  // Quantity Stepper + Item Total
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 3.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bgColor,
                          borderRadius: BorderRadius.circular(9.r),
                          border: Border.all(color: AppColors.borderSideColor),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _StepperButton(
                              icon: Icons.remove,
                              enabled: canDecrement,
                              onTap: onDecrement,
                            ),
                            Container(
                              constraints: BoxConstraints(minWidth: 28.w),
                              alignment: Alignment.center,
                              child: Text(
                                "${item.quantity}",
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkColor,
                                ),
                              ),
                            ),
                            _StepperButton(
                              icon: Icons.add,
                              enabled: canIncrement,
                              onTap: onIncrement,
                            ),
                          ],
                        ),
                      ),
                      8.horizontalSpace,
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerEnd,
                          child: Text(
                            "£${item.total.toStringAsFixed(2)}",
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openBookDetails(BuildContext context) {
    if (item.productId <= 0) return;
    Navigator.pushNamed(
      context,
      AppRoutes.bookDetailsScreen,
      arguments: item.productId,
    ).then((_) => onReturnedFromDetails?.call());
  }

  Widget _imageFallback() {
    return Center(
      child: Icon(
        Icons.menu_book_rounded,
        size: 30.sp,
        color: AppColors.hintGrayColor,
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _StepperButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(7.r),
      child: Container(
        height: 26.r,
        width: 26.r,
        decoration: BoxDecoration(
          color: enabled ? AppColors.whiteColor : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(7.r),
        ),
        child: Icon(
          icon,
          size: 15.sp,
          color: enabled ? AppColors.darkColor : Colors.grey.shade400,
        ),
      ),
    );
  }
}
