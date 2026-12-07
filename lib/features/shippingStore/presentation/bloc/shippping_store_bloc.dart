import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/shippingStore/presentation/bloc/shippping_store_event.dart';
import 'package:volt/features/shippingStore/presentation/bloc/shippping_store_state.dart';
import 'package:volt/features/shippingStore/repository/shippping_store_repo.dart';

class ShippingStoreBloc extends Bloc<ShippingStoreEvent, ShippingStoreState> {
  ShippingStoreBloc({required this.repository})
    : super(const ShippingStoreState()) {
    on<ShippingStoreActionEvent>(_onAction);
  }

  final ShippingStoreRepo repository;

  Future<void> _onAction(
    ShippingStoreActionEvent event,
    Emitter<ShippingStoreState> emit,
  ) async {
    switch (event.action) {
      case ShippingStoreAction.toggleReceipt:
        if (state.status == ShippingStoreConfirmationStatus.ready) {
          emit(state.copyWith(receiptChecked: !state.receiptChecked));
        }
      case ShippingStoreAction.confirmReceipt:
        if (state.status == ShippingStoreConfirmationStatus.ready &&
            state.receiptChecked) {
          emit(
            state.copyWith(
              status: ShippingStoreConfirmationStatus.receivedByMiddleware,
            ),
          );
        }
      case ShippingStoreAction.refreshStatus:
        emit(state.copyWith(isLoading: true, clearMessage: true));
        await Future<void>.delayed(const Duration(milliseconds: 700));
        if (!emit.isDone) {
          emit(
            state.copyWith(
              isLoading: false,
              status:
                  state.status ==
                      ShippingStoreConfirmationStatus.receivedByMiddleware
                  ? ShippingStoreConfirmationStatus.acknowledged
                  : null,
            ),
          );
        }
      case ShippingStoreAction.retryConfirmation:
        if (state.status == ShippingStoreConfirmationStatus.failed) {
          emit(
            state.copyWith(
              status: ShippingStoreConfirmationStatus.receivedByMiddleware,
            ),
          );
        }
      case ShippingStoreAction.backToWork:
        emit(state.copyWith(message: 'DONE'));
    }
  }
}
