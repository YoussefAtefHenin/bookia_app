import 'package:bookia/core/theme/app_colors.dart';
import 'package:bookia/core/theme/app_text_styles.dart';
import 'package:bookia/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ProfileInfo extends StatelessWidget {
  const ProfileInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        if (state is GetProfileLoading) {
          return Skeletonizer(
            enabled: true,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 40.r,
                  //  backgroundColor: Color(0xffDADADA),
                  backgroundImage: Image.network(
                    "https://i.pinimg.com/736x/e6/53/e8/e653e80cb8fff749db4559bfb4b351ca.jpg",
                  ).image,
                ),
                20.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Youssef",
                        style: AppTextStyles.welcomeStyle.copyWith(
                          color: AppColors.blackColor,
                        ),
                      ),
                      3.verticalSpace,
                      Text(
                        "Email",
                        style: AppTextStyles.hintTextStyle.copyWith(
                          color: AppColors.grayColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        } else if (state is GetProfileSuccess) {
          return Row(
            children: [
              CircleAvatar(
                radius: 40.r,
                //  backgroundColor: Color(0xffDADADA),
                backgroundImage: Image.network(
                  state.profileData?.data?.image ?? "",
                ).image,
              ),
              20.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.profileData?.data?.name ?? "",
                      style: AppTextStyles.welcomeStyle.copyWith(
                        color: AppColors.blackColor,
                      ),
                    ),
                    3.verticalSpace,
                    Text(
                      state.profileData?.data?.email ?? "",
                      style: AppTextStyles.hintTextStyle.copyWith(
                        color: AppColors.grayColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        } else {
          return Text("Error");
        }
      },
    );
  }
}
