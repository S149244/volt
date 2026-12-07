import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/globalSearch/data/mock_data.dart';
import 'package:volt/features/profileAndAbout/presentation/bloc/profile_and_search_event.dart';
import 'package:volt/features/profileAndAbout/presentation/bloc/profile_and_search_state.dart';
import 'package:volt/features/profileAndAbout/repository/profile_and_search_repo.dart';

class ProfileAndSearchBloc extends Bloc<ProfileAndSearchEvent, ProfileAndSearchState> {
  final ProfileAndSearchRepo repository;

  ProfileAndSearchBloc({required this.repository}) : super(ProfileAndSearchState()) {
    on<onTapSearchEvent>(_onStarted);
  }


  /// On Tap of Search Button receiving this bloc
  Future<MockData> _onStarted(
      onTapSearchEvent event,
      Emitter<ProfileAndSearchState> emit,) async {

    emit(state.copyWith(isLoading: true));

    try {
      final response= "";

      /* final response = await repository.callApi(
          taskId: event.taskId,
          selectedTextList: event.enteredText);*/
      log("here Call Search API  Complete.. worked..");
      emit(
        state.copyWith(
          isLoading: false,
          message: "",//response.message,
          // response: response,
        ),
      );
      return MockData(
        statusCode: 500,
        message: "Worked --  ",
        response: null,
      );
    } catch (e) {
      log("here it is inside the exception. ==> ${e.toString()}");
      emit(state.copyWith(isLoading: false, message: e.toString()));
      return MockData(
        statusCode: 500,
        message: "Failed ${e.toString()}",
        response: null,
      );
    }
  }


}
