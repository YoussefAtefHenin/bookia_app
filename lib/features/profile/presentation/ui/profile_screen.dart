import 'package:bookia/features/profile/presentation/ui/widget/profile_app_bar.dart';
import 'package:bookia/features/profile/presentation/ui/widget/profile_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          // mainAxisAlignment: MainAxisAlignment.center,
          // crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            12.verticalSpace,
            ProfileAppBar(),
            12.verticalSpace,
            ProfileInfo(),

            // Center(child: Text("Profile"))
          ],
        ),
      ),
    );
  }
}
