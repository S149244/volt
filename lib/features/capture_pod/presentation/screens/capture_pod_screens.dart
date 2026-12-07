import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/capture_pod/presentation/bloc/capture_pod_bloc.dart';
import 'package:volt/features/capture_pod/presentation/bloc/capture_pod_event.dart';
import 'package:volt/features/capture_pod/presentation/bloc/capture_pod_state.dart';

class CapturePodScreens extends StatelessWidget {
  const CapturePodScreens({
    super.key,
    this.role,
    this.shipmentId,
    this.orderId,
    this.product,
    this.shippedQuantity,
    this.receivedQuantity,
    this.affectedQuantity,
    this.discrepancy,
  });

  final DemoRole? role;
  final String? shipmentId;
  final String? orderId;
  final String? product;
  final String? shippedQuantity;
  final String? receivedQuantity;
  final String? affectedQuantity;
  final String? discrepancy;

  @override
  Widget build(BuildContext context) {
    final activeRole =
        role ?? DemoUserSession.instance.activeRole ?? DemoRole.transporter;
    return BlocConsumer<CapturePodBloc, CapturePodState>(
      listener: (context, state) {
        if (state.message == 'DONE') context.pop();
      },
      builder: (context, state) {
        final mode = state.submissionMode ?? 'Electronic POD';
        final isElectronic = mode == 'Electronic POD';
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, activeRole),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                    children: [
                      Text('Proof of delivery', style: AppTypography.section),
                      const SizedBox(height: 16),
                      _buildModeSelector(context, mode),
                      const SizedBox(height: 16),
                      _buildShipmentCard(),
                      const SizedBox(height: 16),
                      _buildSubmitterCard(),
                      if (isElectronic) ...[
                        const SizedBox(height: 16),
                        _buildProductDetails(),
                        const SizedBox(height: 16),
                        _buildDeliveryFields(context, state),
                        const SizedBox(height: 16),
                        _buildReceiverFields(context, state),
                        const SizedBox(height: 16),
                        _buildSignatureCard(context, state),
                        const SizedBox(height: 16),
                        _buildPhotoCard(context, state),
                        if (state.signatureCaptured) ...[
                          const SizedBox(height: 16),
                          _buildApproverNotice(),
                        ],
                      ] else ...[
                        const SizedBox(height: 12),
                        _buildPhysicalUpload(context, state),
                      ],
                      if (state.message != null && state.message != 'DONE') ...[
                        const SizedBox(height: 10),
                        _messageBanner(
                          state.message!,
                          success: state.isSubmitted,
                        ),
                      ],
                    ],
                  ),
                ),
                _buildFooter(context, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, DemoRole activeRole) {
    return Container(
      height: 96,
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
              size: 19,
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Capture POD', style: AppTypography.title),
                const SizedBox(height: 2),
                Text(
                  activeRole == DemoRole.transporter
                      ? 'Transporter'
                      : activeRole.displayName,
                  style: _detailStyle,
                ),
              ],
            ),
          ),
          // const Icon(Icons.search, color: AppColors.navy, size: 22),
          const SizedBox(width: 14),
        ],
      ),
    );
  }

  Widget _buildModeSelector(BuildContext context, String mode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Submission mode', style: AppTypography.label),
        const SizedBox(height: 8),
        _modeButton(
          context,
          title: 'Electronic POD',
          selected: mode == 'Electronic POD',
          action: CapturePodAction.selectElectronicMode,
        ),
        const SizedBox(height: 8),
        _modeButton(
          context,
          title: 'Signed Physical POD Upload',
          selected: mode == 'Signed Physical POD Upload',
          action: CapturePodAction.selectSignedPhysicalMode,
        ),
      ],
    );
  }

  Widget _modeButton(
    BuildContext context, {
    required String title,
    required bool selected,
    required CapturePodAction action,
  }) {
    return Material(
      color: selected ? AppColors.primary : AppColors.white,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: () => _dispatch(context, action),
        child: Container(
          height: 62,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.primary, width: 1.2),
          ),
          child: Text(
            title,
            style: AppTypography.label.copyWith(
              fontSize: 16,
              color: selected ? AppColors.white : AppColors.navy,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShipmentCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${shipmentId ?? 'SHP-100245'} · Jaipur Hub',
            style: AppTypography.label.copyWith(
              fontSize: 18,
              color: AppColors.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (orderId != null) ...[
            const SizedBox(height: 6),
            Text('Order ID: $orderId', style: _detailStyle),
          ],
          const SizedBox(height: 16),
          Text(
            'HR 55 AB 1234 · assigned Driver Rakesh Kumar',
            style: _detailStyle,
          ),
          const SizedBox(height: 6),
          Text('Greater Noida  ·  Jaipur Hub', style: _detailStyle),
        ],
      ),
    );
  }

  Widget _buildSubmitterCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Submitter / assigned Driver',
            style: AppTypography.label.copyWith(
              fontSize: 16,
              color: AppColors.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Actual Transporter submitter is retained separately from assigned Driver',
            style: _detailStyle,
          ),
        ],
      ),
    );
  }

  Widget _buildProductDetails() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product ?? 'PEP750 · Pepsi PET 750 ml',
            style: AppTypography.label.copyWith(fontSize: 16),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _productMetric('Shipped', shippedQuantity ?? '120'),
              _productMetric('Received', receivedQuantity ?? '116'),
              _productMetric('Affected', affectedQuantity ?? '4'),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            discrepancy ?? 'Shortage · 4 cases missing at delivery',
            style: _detailStyle,
          ),
        ],
      ),
    );
  }

  Widget _productMetric(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _detailStyle),
          const SizedBox(height: 5),
          Text(value, style: AppTypography.label),
        ],
      ),
    );
  }

  Widget _buildDeliveryFields(BuildContext context, CapturePodState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _textField(
          context,
          label: 'Received quantity',
          value: state.receivedQuantity,
          fieldName: 'receivedQuantity',
          hint: 'User-entered line quantity',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 10),
        Text('Enter the quantity received for this SKU.', style: _detailStyle),
        const SizedBox(height: 15),
        DropdownButtonFormField<String>(
          initialValue: state.discrepancyType,
          decoration: _inputDecoration('Discrepancy type'),
          items: const [
            DropdownMenuItem(value: 'None', child: Text('None')),
            DropdownMenuItem(value: 'Shortage', child: Text('Shortage')),
            DropdownMenuItem(value: 'Damaged', child: Text('Damaged')),
          ],
          onChanged: (value) {
            if (value != null) {
              _dispatch(
                context,
                CapturePodAction.updateFormField,
                fieldName: 'discrepancyType',
                fieldValue: value,
              );
            }
          },
        ),
        const SizedBox(height: 20),
        _textField(
          context,
          label: 'Affected quantity · cases',
          value: state.affectedQuantity,
          fieldName: 'affectedQuantity',
          hint: '4',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 20),
        _textField(
          context,
          label: 'SKU remarks',
          value: state.skuRemarks,
          fieldName: 'skuRemarks',
          hint: 'Add remarks',
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _buildReceiverFields(BuildContext context, CapturePodState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _textField(
          context,
          label: 'Receiver name',
          value: state.receiverName,
          fieldName: 'receiverName',
          hint: 'Receiver entered by submitter',
        ),
        const SizedBox(height: 10),
        _textField(
          context,
          label: 'Receiver contact',
          value: state.receiverContact,
          fieldName: 'receiverContact',
          hint: 'Masked receiver contact',
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 3),
        Text('Required for Electronic POD', style: _detailStyle),
      ],
    );
  }

  Widget _buildSignatureCard(BuildContext context, CapturePodState state) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Receiver signature — mandatory for ePOD',
            style: AppTypography.label.copyWith(
              fontSize: 15,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 92,
            decoration: BoxDecoration(
              color: AppColors.mist,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: AppColors.grey,
                style: BorderStyle.solid,
              ),
            ),
            padding: const EdgeInsets.all(12),
            child: Align(
              alignment: Alignment.center,
              child: state.signatureImage == null
                  ? Text('Capture receiver signature', style: _detailStyle)
                  : Image.memory(
                      state.signatureImage!,
                      fit: BoxFit.contain,
                      width: double.infinity,
                      height: double.infinity,
                    ),
            ),
          ),
          const SizedBox(height: 8),
          _outlinedAction(
            label: state.signatureCaptured
                ? 'Clear before submission'
                : 'Capture signature',
            onPressed: state.signatureCaptured
                ? () => _dispatch(context, CapturePodAction.clearSignature)
                : () => _openSignatureCapture(context),
          ),
        ],
      ),
    );
  }

  Future<void> _openSignatureCapture(BuildContext context) async {
    final signatureImage = await showDialog<Uint8List>(
      context: context,
      barrierColor: AppColors.navy.withValues(alpha: 0.24),
      builder: (_) => const _SignatureCaptureDialog(),
    );
    if (!context.mounted || signatureImage == null) return;
    context.read<CapturePodBloc>().add(
      CapturePodActionEvent(
        CapturePodAction.captureSignature,
        signatureImage: signatureImage,
      ),
    );
  }

  Widget _buildPhotoCard(BuildContext context, CapturePodState state) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.camera_alt_outlined,
                color: AppColors.navy,
                size: 19,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Optional ePOD photo evidence',
                  style: AppTypography.label.copyWith(
                    fontSize: 15,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Add a clear photo if needed.', style: _detailStyle),
          const SizedBox(height: 10),
          _primaryAction(
            label: state.photoCaptured ? 'Photo captured' : 'Capture photo',
            onPressed: () => context.push(
              '/CapturePhotoFile',
            ), //_dispatch(context, CapturePodAction.capturePhoto),
          ),
          const SizedBox(height: 9),
          Text(
            'Camera access is requested when you capture a photo.',
            style: _detailStyle,
          ),
        ],
      ),
    );
  }

  Widget _buildApproverNotice() {
    return _card(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Submitter determines final approver',
                  style: AppTypography.label.copyWith(
                    fontSize: 15,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Driver/Transporter submission → Distributor final approval. '
                  'Transporter is view-only on Driver POD.',
                  style: _detailStyle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhysicalUpload(BuildContext context, CapturePodState state) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Signed Physical POD Upload',
            style: AppTypography.label.copyWith(
              fontSize: 15,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.mist,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.grey),
            ),
            child: Center(
              child: Text(
                state.physicalPodUploaded
                    ? 'Signed POD attached'
                    : 'Upload signed POD document',
                style: AppTypography.label,
              ),
            ),
          ),
          const SizedBox(height: 8),
          _outlinedAction(
            label: state.physicalPodUploaded
                ? 'Document attached'
                : 'Upload document',
            onPressed: () =>
                _dispatch(context, CapturePodAction.attachPhysicalPod),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, CapturePodState state) {
    return Container(
      width: double.infinity,
      color: AppColors.mist,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _primaryAction(
            label: state.isLoading ? 'Submitting…' : 'Submit POD',
            onPressed: state.isLoading || state.isSubmitted
                ? null
                : () => _dispatch(context, CapturePodAction.submitPod),
          ),
          const SizedBox(height: 10),
          _secondaryAction(
            label: 'Back to trip',
            onPressed: () => _dispatch(context, CapturePodAction.backToTrip),
          ),
          const SizedBox(height: 10),
          Text(
            'POD may be submitted before or after Destination Gate-Out. '
            'The three-calendar-day submission deadline is calculated from '
            'the original Destination Gate-Out event timestamp.',
            style: _detailStyle.copyWith(fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _textField(
    BuildContext context, {
    required String label,
    required String value,
    required String fieldName,
    required String hint,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      initialValue: value.isEmpty ? null : value,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: AppTypography.label.copyWith(fontSize: 15, height: 1.4),
      decoration: _inputDecoration(label).copyWith(hintText: hint),
      onChanged: (value) => _dispatch(
        context,
        CapturePodAction.updateFormField,
        fieldName: fieldName,
        fieldValue: value,
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: _detailStyle.copyWith(color: AppColors.charcoal),
      filled: true,
      fillColor: AppColors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: AppColors.grey),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: AppColors.grey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      isDense: true,
    );
  }

  Widget _outlinedAction({
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          side: const BorderSide(color: AppColors.navy, width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        child: Text(label, style: AppTypography.label.copyWith(fontSize: 15)),
      ),
    );
  }

  Widget _primaryAction({
    required String label,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      height: 60,
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        child: Text(
          label,
          style: AppTypography.label.copyWith(
            fontSize: 16,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }

  Widget _secondaryAction({
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 60,
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.navy,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        child: Text(label, style: AppTypography.label.copyWith(fontSize: 16)),
      ),
    );
  }

  Widget _messageBanner(String message, {required bool success}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: success ? const Color(0xFFE8F5F2) : const Color(0xFFFFF3E8),
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Text(
        message,
        style: _detailStyle.copyWith(
          color: success ? AppColors.teal : const Color(0xFF9A4D00),
        ),
      ),
    );
  }

  TextStyle get _detailStyle =>
      AppTypography.caption.copyWith(fontSize: 16, height: 1.4);

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFDCE4EC)),
      ),
      child: child,
    );
  }

  void _dispatch(
    BuildContext context,
    CapturePodAction action, {
    String? fieldName,
    String? fieldValue,
  }) {
    context.read<CapturePodBloc>().add(
      CapturePodActionEvent(
        action,
        fieldName: fieldName,
        fieldValue: fieldValue,
      ),
    );
  }
}

class _SignatureCaptureDialog extends StatefulWidget {
  const _SignatureCaptureDialog();

  @override
  State<_SignatureCaptureDialog> createState() =>
      _SignatureCaptureDialogState();
}

class _SignatureCaptureDialogState extends State<_SignatureCaptureDialog> {
  final _signatureKey = GlobalKey();
  final List<Offset?> _points = [];
  bool _isCapturing = false;

  bool get _hasSignature => _points.any((point) => point != null);

  Future<void> _captureSignature() async {
    final renderObject = _signatureKey.currentContext?.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) {
      throw StateError('Could not render the signature for capture.');
    }

    setState(() => _isCapturing = true);
    try {
      final image = await renderObject.toImage(pixelRatio: 3);
      try {
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData == null) {
          throw StateError('Could not encode the signature as a PNG image.');
        }
        if (mounted) {
          Navigator.of(context).pop(
            byteData.buffer.asUint8List(
              byteData.offsetInBytes,
              byteData.lengthInBytes,
            ),
          );
        }
      } finally {
        image.dispose();
      }
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Receiver signature', style: AppTypography.title),
              const SizedBox(height: 8),
              Text(
                'Sign in the box below, then capture the signature.',
                style: AppTypography.caption,
              ),
              const SizedBox(height: 12),
              RepaintBoundary(
                key: _signatureKey,
                child: Container(
                  height: 190,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    border: Border.all(color: AppColors.grey),
                    borderRadius: BorderRadius.circular(AppRadii.field),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.field),
                    child: LayoutBuilder(
                      builder: (context, constraints) => GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onPanStart: (details) =>
                            setState(() => _points.add(details.localPosition)),
                        onPanUpdate: (details) =>
                            setState(() => _points.add(details.localPosition)),
                        onPanEnd: (_) => setState(() => _points.add(null)),
                        child: CustomPaint(
                          size: Size(
                            constraints.maxWidth,
                            constraints.maxHeight,
                          ),
                          painter: _SignaturePainter(List.of(_points)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isCapturing
                          ? null
                          : () => setState(_points.clear),
                      child: const Text('Clear'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: !_hasSignature || _isCapturing
                          ? null
                          : _captureSignature,
                      child: _isCapturing
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Capture signature'),
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: _isCapturing
                    ? null
                    : () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  const _SignaturePainter(this.points);

  final List<Offset?> points;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.navy
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (var index = 0; index < points.length - 1; index++) {
      final current = points[index];
      final next = points[index + 1];
      if (current != null && next != null) {
        canvas.drawLine(current, next, paint);
      } else if (current != null) {
        canvas.drawPoints(ui.PointMode.points, [current], paint);
      }
    }
    if (points.isNotEmpty && points.last != null) {
      canvas.drawPoints(ui.PointMode.points, [points.last!], paint);
    }
  }

  @override
  bool shouldRepaint(_SignaturePainter oldDelegate) =>
      oldDelegate.points != points;
}
