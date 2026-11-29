import 'package:bookia/core/theme/app_colors.dart';
import 'package:bookia/core/theme/app_text_styles.dart';
import 'package:bookia/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class ProfileOption extends StatelessWidget {
  final String nameOption;
  final void Function() onTap;
  const ProfileOption({
    super.key,
    required this.nameOption,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54.h,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(6.r),
        border: Border.all(width: 1.r, color: AppColors.borderSideColor),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 0, 5.w, 0),
        child: Row(
          children: [
            Expanded(
              child: Text(
                nameOption,
                style: AppTextStyles.bookTitleStyle.copyWith(
                  color: Color(0xff606060),
                ),
              ),
            ),
            InkWell(
              onTap: onTap,
              child: SvgPicture.asset(Assets.icons.arrowForward, width: 30.r),
            ),
          ],
        ),
      ),
    );
  }
}
