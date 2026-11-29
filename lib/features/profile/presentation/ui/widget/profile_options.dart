import 'package:bookia/features/profile/presentation/ui/widget/profile_option.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProfileOptions extends StatelessWidget {
  const ProfileOptions({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 10.h,
      children: [
        ProfileOption(nameOption: "My Orders", onTap: () {}),
        ProfileOption(nameOption: "Edit Profile", onTap: () {}),
        ProfileOption(nameOption: "Reset Password", onTap: () {}),
        ProfileOption(nameOption: "FAQ", onTap: () {}),
        ProfileOption(nameOption: "Contact Us", onTap: () {}),
        ProfileOption(nameOption: "Privacy & Terms", onTap: () {}),
      ],
    );
  }
}
