import 'package:equatable/equatable.dart';

class ShippingStoreEvent extends Equatable {
  const ShippingStoreEvent();

  @override
  List<Object> get props => [];
}

enum ShippingStoreAction {
  toggleReceipt,
  confirmReceipt,
  refreshStatus,
  retryConfirmation,
  backToWork,
}

class ShippingStoreActionEvent extends ShippingStoreEvent {
  const ShippingStoreActionEvent(this.action);

  final ShippingStoreAction action;

  @override
  List<Object> get props => [action];
}
