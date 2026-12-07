import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/globalSearch/data/mock_data.dart';
import 'package:volt/features/globalSearch/presentation/bloc/global_search_event.dart';
import 'package:volt/features/globalSearch/presentation/bloc/global_search_state.dart';
import 'package:volt/features/globalSearch/repository/global_search_repo.dart';

class GlobalSearchBloc extends Bloc<GlobalSearchEvent, GlobalSearchState> {
  final GlobalSearchRepository repository;

  GlobalSearchBloc({required this.repository}) : super(GlobalSearchState()) {
    on<onTapSearchEvent>(_onStarted);
  }


  /// On Tap of Search Button receiving this bloc
  Future<MockData> _onStarted(
      onTapSearchEvent event,
      Emitter<GlobalSearchState> emit,) async {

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
