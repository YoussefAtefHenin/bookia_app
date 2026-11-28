import 'package:bloc/bloc.dart';
import 'package:bookia/features/profile/data/model/profile_model.dart';
import 'package:bookia/features/profile/data/repo/profile_repo.dart';
// import 'package:dio/dio.dart';
import 'package:meta/meta.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileInitial());

  Future<void> getProfileData() async {
    emit(GetProfileLoading());
    // ignore: non_constant_identifier_names
    final Response = await ProfileRepo.getProfileData();
    if (Response is ProfileModel) {
      emit(GetProfileSuccess(Response));
    } else {
      emit(GetProfileError());
    }
  }
}
