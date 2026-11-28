import 'package:bookia/core/routes/app_routes.dart';
import 'package:bookia/core/services/locale/locale_helper.dart';
import 'package:bookia/core/theme/app_text_styles.dart';
import 'package:bookia/core/utils/app_constants.dart';
import 'package:bookia/core/widgets/app_botton.dart';
import 'package:bookia/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class ProfileAppBar extends StatelessWidget {
  const ProfileAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Text("Profile", style: AppTextStyles.screensAppBar),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: InkWell(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text("Do you want to log out?"),
                  content: IntrinsicHeight(
                    child: Row(
                      children: [
                        Expanded(
                          child: AppBotton(
                            title: "Cancel",
                            onTap: () {
                              Navigator.pop(context);
                            },
                          ),
                        ),
                        10.horizontalSpace,
                        Expanded(
                          child: AppBotton(
                            title: "Log Out",
                            bgColor: Colors.transparent,
                            titleColor: Colors.black,
                            onTap: () {
                              LocaleHerper.prefs?.remove(
                                AppConstants.userToken,
                              );
                              Navigator.pushNamedAndRemoveUntil(
                                context,
                                AppRoutes.welcomeScreen,
                                (e) => false,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
            child: SvgPicture.asset(
              Assets.icons.logoutIcon,
              width: 25.w,
              height: 25.h,
            ),
          ),
        ),
      ],
    );
  }
}
