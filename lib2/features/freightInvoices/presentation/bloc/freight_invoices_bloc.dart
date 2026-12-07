import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volt/features/freightInvoices/presentation/bloc/freight_invoices_event.dart';
import 'package:volt/features/freightInvoices/presentation/bloc/freight_invoices_state.dart';
import 'package:volt/features/freightInvoices/repository/freight_invoices_repo.dart';

class FreightInvoicesBloc
    extends Bloc<FreightInvoicesEvent, FreightInvoicesState> {
  FreightInvoicesBloc({required this.repository})
    : super(const FreightInvoicesState()) {
    on<FreightInvoicesActionEvent>(_onAction);
  }

  final FreightInvoicesRepo repository;

  Future<void> _onAction(
    FreightInvoicesActionEvent event,
    Emitter<FreightInvoicesState> emit,
  ) async {
    switch (event.action) {
      case FreightInvoicesAction.openFilters:
        emit(state.copyWith(showFilters: true));
      case FreightInvoicesAction.selectFilter:
        final value = event.filterValue;
        if (value == null) {
          throw ArgumentError.value(
            value,
            'filterValue',
            'A filter value is required.',
          );
        }
        switch (event.filterName) {
          case 'screen':
            emit(state.copyWith(currentScreen: value, clearMessage: true));
          case 'selectedInvoiceId':
            emit(state.copyWith(selectedInvoiceId: value));
          case 'shipment':
            emit(state.copyWith(shipmentNumber: value));
          case 'invoice':
            emit(state.copyWith(invoiceNumber: value));
          case 'amount':
            emit(state.copyWith(amount: value));
          case 'date':
            emit(state.copyWith(date: value));
          default:
            throw ArgumentError.value(
              event.filterName,
              'filterName',
              'Unsupported invoice field.',
            );
        }
      case FreightInvoicesAction.applyFilters:
        emit(state.copyWith(showFilters: false));
      case FreightInvoicesAction.submitPlacement:
        emit(state.copyWith(isLoading: true, clearMessage: true));
        await Future<void>.delayed(const Duration(milliseconds: 600));
        if (emit.isDone) return;
        emit(
          state.copyWith(
            isLoading: false,
            placementAcknowledged: true,
            currentScreen: 'submitted',
          ),
        );
      case FreightInvoicesAction.backToOverview:
        if (state.currentScreen != 'list' || state.placementAcknowledged) {
          emit(
            state.copyWith(
              currentScreen: 'list',
              placementAcknowledged: false,
              showFilters: false,
              clearMessage: true,
            ),
          );
        } else {
          emit(state.copyWith(message: 'DONE'));
        }
      case FreightInvoicesAction.refreshStatus:
        emit(
          state.copyWith(
            currentScreen: 'list',
            placementAcknowledged: false,
            clearMessage: true,
          ),
        );
    }
  }
}
