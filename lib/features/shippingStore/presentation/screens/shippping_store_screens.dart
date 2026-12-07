import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/shippingStore/presentation/bloc/shippping_store_bloc.dart';
import 'package:volt/features/shippingStore/presentation/bloc/shippping_store_event.dart';
import 'package:volt/features/shippingStore/presentation/bloc/shippping_store_state.dart';

class ShippingStoreScreens extends StatelessWidget {
  const ShippingStoreScreens({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ShippingStoreBloc, ShippingStoreState>(
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
      },
      builder: (context, state) {
        final receiptMessage = switch (state.status) {
          ShippingStoreConfirmationStatus.ready => 'Please confirm that you have received the dispatch documents listed above.',
          ShippingStoreConfirmationStatus.receivedByMiddleware =>
            'Your confirmation has been submitted and is being processed.',
          ShippingStoreConfirmationStatus.acknowledged =>
            'Your confirmation has been acknowledged.',
          ShippingStoreConfirmationStatus.missingMandatoryDocument =>
            'A mandatory dispatch document is unavailable.',
          ShippingStoreConfirmationStatus.failed =>
            'Your confirmation could not be processed. Please retry.',
          ShippingStoreConfirmationStatus.confirmed =>
            'Dispatch documents are confirmed.',
        };
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                    children: [
                      Text(
                        // 'Confirm dispatch documents',
                        'Confirm document receipt',
                        style: AppTypography.section.copyWith(
                          color: AppColors.navy,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _shipmentCard(),
                      _documentCard(state),
                      if (state.status == ShippingStoreConfirmationStatus.ready)
                        _receiptCheckbox(context, state),
                      if (state.status != ShippingStoreConfirmationStatus.ready)
                        _statusCard(state),
                      _actorCard(state),
                      const SizedBox(height: 2),
                      Text(
                        receiptMessage,
                        style: AppTypography.label.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                _footer(context, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 72,
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: () => context.pop(),
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: AppColors.navy,
              size: 20,
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Dispatch documents', style: AppTypography.title),
                const SizedBox(height: 4),
                Text(
                  'Shipping / Store • Greater Noida',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Search',
            onPressed: () => context.push('/global-search'),
            icon: const Icon(Icons.search, color: AppColors.navy, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _shipmentCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SHP-100245', style: _cardTitle),
          const SizedBox(height: 10),
          Text('HR 55 AB 1234 • Rakesh Kumar', style: _smallText),
          Text('Greater Noida → Jaipur Hub', style: _smallText),
        ],
      ),
    );
  }

  Widget _documentCard(ShippingStoreState state) {
    final isMissing =
        state.status ==
        ShippingStoreConfirmationStatus.missingMandatoryDocument;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('DC-2026-0245', style: _cardTitle),
          const SizedBox(height: 10),
          Text(
            isMissing
                ? 'Mandatory document unavailable'
                // : 'Delivery challan DC-2026-0245 · Ready',
                : 'Delivery challan DC-2026-0245 · Ready to confirm',
            style: _smallText,
          ),
        ],
      ),
    );
  }

  Widget _receiptCheckbox(BuildContext context, ShippingStoreState state) {
    return _card(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: InkWell(
        onTap: () => context.read<ShippingStoreBloc>().add(
          const ShippingStoreActionEvent(ShippingStoreAction.toggleReceipt),
        ),
        child: Row(
          children: [
            Checkbox(
              value: state.receiptChecked,
              onChanged: (_) => context.read<ShippingStoreBloc>().add(
                const ShippingStoreActionEvent(
                  ShippingStoreAction.toggleReceipt,
                ),
              ),
              activeColor: AppColors.primary,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            Expanded(
              child: Text(
                // 'I confirm physical receipt / availability',
                'I confirm that I have received these documents',
                style: AppTypography.label.copyWith(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusCard(ShippingStoreState state) {
    final (
      IconData icon,
      String title,
      String message,
    ) = switch (state.status) {
      ShippingStoreConfirmationStatus.missingMandatoryDocument => (
        Icons.lock_outline,
        'Gate-Out readiness is blocked',
        'A mandatory dispatch document has not been confirmed.',
      ),
      ShippingStoreConfirmationStatus.receivedByMiddleware => (
        Icons.info_outline,
        // 'Received by middleware',
        'Confirmation submitted',
        'Your confirmation is being processed. Refresh to check the latest status.',
        // 'Wait for the required source acknowledgement.',
      ),
      ShippingStoreConfirmationStatus.acknowledged => (
        Icons.check_circle_outline,
        // 'Document receipt acknowledged',
        'Document receipt confirmed',
        // 'Readiness can refresh using this authoritative document status.',
        'The document status has been updated. Refresh to see the latest status.',
      ),
      ShippingStoreConfirmationStatus.failed => (
        Icons.change_circle_outlined,
        'Document confirmation failed',
        'Receipt confirmation failed. Please retry.',
      ),
      ShippingStoreConfirmationStatus.confirmed => (
        Icons.lock_outline,
        'Dispatch readiness',
        'Documents confirmed · Read-only',
      ),
      ShippingStoreConfirmationStatus.ready => (Icons.info_outline, '', ''),
    };

    return _card(
      outlined: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: AppColors.navy),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _bodyText),
                if (message.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(message, style: _smallText),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actorCard(ShippingStoreState state) {
    final actor = state.status == ShippingStoreConfirmationStatus.confirmed
        ? 'Amit Verma · 13 Nov 2026, 11:05 IST'
        // : 'Actual Shipping/Store user • assigned Driver remains Rakesh Kumar';
        : 'Confirmed as: Shipping / Store · Assigned driver: Rakesh Kumar';
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Text('Confirming actor / time', style: _cardTitle),
          Text(' Confirmation details', style: _cardTitle),
          const SizedBox(height: 10),
          Text(actor, style: _smallText),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context, ShippingStoreState state) {
    final bloc = context.read<ShippingStoreBloc>();
    final isReady = state.status == ShippingStoreConfirmationStatus.ready;
    final canConfirm = isReady && state.receiptChecked;
    final primaryLabel = switch (state.status) {
      ShippingStoreConfirmationStatus.ready ||
      ShippingStoreConfirmationStatus.missingMandatoryDocument =>
        'Confirm received',
      ShippingStoreConfirmationStatus.receivedByMiddleware ||
      ShippingStoreConfirmationStatus.acknowledged =>
        state.isLoading ? 'Refreshing status' : 'Refresh status',
      ShippingStoreConfirmationStatus.failed => 'Retry confirmation',
      ShippingStoreConfirmationStatus.confirmed =>
        state.isLoading ? 'Refreshing readiness' : 'Refresh readiness',
    };
    final onPrimary = switch (state.status) {
      ShippingStoreConfirmationStatus.ready =>
        canConfirm
            ? () => bloc.add(
                const ShippingStoreActionEvent(
                  ShippingStoreAction.confirmReceipt,
                ),
              )
            : null,
      ShippingStoreConfirmationStatus.receivedByMiddleware ||
      ShippingStoreConfirmationStatus.acknowledged ||
      ShippingStoreConfirmationStatus.confirmed =>
        state.isLoading
            ? null
            : () => bloc.add(
                const ShippingStoreActionEvent(
                  ShippingStoreAction.refreshStatus,
                ),
              ),
      ShippingStoreConfirmationStatus.failed => () => bloc.add(
        const ShippingStoreActionEvent(ShippingStoreAction.retryConfirmation),
      ),
      ShippingStoreConfirmationStatus.missingMandatoryDocument => null,
    };
    final isRefresh =
        state.status == ShippingStoreConfirmationStatus.receivedByMiddleware ||
        state.status == ShippingStoreConfirmationStatus.acknowledged ||
        state.status == ShippingStoreConfirmationStatus.confirmed;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      color: AppColors.mist,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 48,
            child: isRefresh
                ? OutlinedButton(
                    onPressed: onPrimary,
                    style: _outlinedButtonStyle(),
                    child: state.isLoading
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(primaryLabel),
                  )
                : ElevatedButton(
                    onPressed: onPrimary,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      disabledBackgroundColor: AppColors.mist,
                      disabledForegroundColor: AppColors.slate,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.field),
                      ),
                      textStyle: AppTypography.label.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child:
                        !canConfirm && isReady ||
                            state.status ==
                                ShippingStoreConfirmationStatus
                                    .missingMandatoryDocument
                        ? const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.lock_outline, size: 18),
                              SizedBox(width: 8),
                              Text('Confirm received'),
                            ],
                          )
                        : Text(primaryLabel),
                  ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () => bloc.add(
                const ShippingStoreActionEvent(ShippingStoreAction.backToWork),
              ),
              style: _outlinedButtonStyle(),
              child: const Text('Back to my tasks'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({
    required Widget child,
    bool outlined = false,
    EdgeInsetsGeometry padding = const EdgeInsets.all(14),
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.white,
        border: outlined ? Border.all(color: AppColors.grey) : null,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: child,
    );
  }

  TextStyle get _cardTitle => AppTypography.title.copyWith(fontSize: 14);
  TextStyle get _bodyText => AppTypography.body.copyWith(fontSize: 13);
  TextStyle get _smallText => AppTypography.caption.copyWith(fontSize: 11);

  ButtonStyle _outlinedButtonStyle() {
    return OutlinedButton.styleFrom(
      foregroundColor: AppColors.navy,
      side: const BorderSide(color: AppColors.navy, width: 1.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      textStyle: AppTypography.label.copyWith(fontWeight: FontWeight.w700),
    );
  }
}
