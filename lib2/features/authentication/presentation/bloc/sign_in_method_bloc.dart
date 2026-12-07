import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:volt/features/authentication/domain/entities/sign_in_method.dart';

abstract class SignInMethodEvent {
  const SignInMethodEvent();
}

class SignInMethodSelectionChanged extends SignInMethodEvent {
  const SignInMethodSelectionChanged(this.method);

  final SignInMethod method;
}

class SignInMethodState {
  const SignInMethodState({this.selectedMethod});

  final SignInMethod? selectedMethod;

  bool get canContinue => selectedMethod != null;
}

class SignInMethodBloc
    extends Bloc<SignInMethodEvent, SignInMethodState> {
  SignInMethodBloc() : super(const SignInMethodState()) {
    on<SignInMethodSelectionChanged>((event, emit) {
      print('SignInMethodSelectionChanged:  ${event.method}');
      emit(SignInMethodState(selectedMethod: event.method));
    });
  }
}
