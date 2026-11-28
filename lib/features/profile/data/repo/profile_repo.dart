import 'package:bookia/core/networking/api_endpoints.dart';
import 'package:bookia/core/networking/dio_factory.dart';
import 'package:bookia/features/profile/data/model/profile_model.dart';

class ProfileRepo {
  static Future<ProfileModel?>? getProfileData() async {
    try {
      final response = await DioFactory.dio?.get(ApiEndpoints.profile);
      if (response?.statusCode == 200) {
        ProfileModel profileData = ProfileModel.fromJson(response?.data);
        return profileData;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }
}
