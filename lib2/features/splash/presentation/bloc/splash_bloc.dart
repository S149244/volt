import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/startup_configuration_repository.dart';

enum SplashStatus {
  startup,
  retrying,
  configurationFailed,
  mandatoryUpdate,
  completed,
}

enum SplashPreviewMode {
  none,
  startup,
  retrying,
  failed,
  mandatoryUpdate;

  static const String _previewValue =
      String.fromEnvironment('VOLT_SPLASH_PREVIEW');

  static SplashPreviewMode fromEnvironment() {
    switch (_previewValue) {
      case 'startup':
        return SplashPreviewMode.startup;
      case 'retrying':
        return SplashPreviewMode.retrying;
      case 'failed':
        return SplashPreviewMode.failed;
      case 'mandatory-update':
        return SplashPreviewMode.mandatoryUpdate;
      default:
        return SplashPreviewMode.none;
    }
  }
}

abstract class SplashEvent {
  const SplashEvent();
}

class SplashStarted extends SplashEvent {
  const SplashStarted();
}

class SplashRetryRequested extends SplashEvent {
  const SplashRetryRequested();
}

class SplashState {
  final SplashStatus status;

  const SplashState({required this.status});

  factory SplashState.initial() =>
      const SplashState(status: SplashStatus.startup);
}

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  final StartupConfigurationRepository _repository;
  final SplashPreviewMode _previewMode;

  SplashBloc({
    required this._repository,
    required this._previewMode,
  }) : super(SplashState.initial()) {
    on<SplashStarted>(_onStarted);
    on<SplashRetryRequested>(_onRetryRequested);
  }

  Future<void> _onStarted(
    SplashStarted event,
    Emitter<SplashState> emit,
  ) async {
    switch (_previewMode) {
      case SplashPreviewMode.startup:
        emit(const SplashState(status: SplashStatus.startup));
        return;
      case SplashPreviewMode.retrying:
        emit(const SplashState(status: SplashStatus.retrying));
        return;
      case SplashPreviewMode.failed:
        emit(const SplashState(
          status: SplashStatus.configurationFailed,
        ));
        return;
      case SplashPreviewMode.mandatoryUpdate:
        emit(const SplashState(status: SplashStatus.mandatoryUpdate));
        return;
      case SplashPreviewMode.none:
        await _performStartupCheck(emit);
    }
  }

  Future<void> _onRetryRequested(
    SplashRetryRequested event,
    Emitter<SplashState> emit,
  ) async {
    emit(const SplashState(status: SplashStatus.retrying));

    await Future.delayed(const Duration(milliseconds: 1000));

    if (_previewMode == SplashPreviewMode.failed) {
      emit(const SplashState(
        status: SplashStatus.configurationFailed,
      ));
      return;
    }

    if (_previewMode == SplashPreviewMode.mandatoryUpdate) {
      emit(const SplashState(status: SplashStatus.mandatoryUpdate));
      return;
    }

    await _performStartupCheck(emit);
  }

  Future<void> _performStartupCheck(
    Emitter<SplashState> emit,
  ) async {
    try {
      final result = await _repository.checkStartupConfiguration();

      if (result.mandatoryUpdateRequired) {
        emit(const SplashState(status: SplashStatus.mandatoryUpdate));
        return;
      }

      if (result.configurationLoaded) {
        emit(const SplashState(status: SplashStatus.completed));
        return;
      }

      emit(const SplashState(
        status: SplashStatus.configurationFailed,
      ));
    } catch (_) {
      emit(const SplashState(
        status: SplashStatus.configurationFailed,
      ));
    }
  }
}
