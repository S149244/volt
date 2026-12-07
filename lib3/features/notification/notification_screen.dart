import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/session/demo_user_session.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/notification/presentation/bloc/notification_bloc.dart';
import 'package:volt/features/notification/presentation/bloc/notification_event.dart';
import 'package:volt/features/notification/presentation/bloc/notification_state.dart';
import 'package:volt/features/notification/repository/notification_repo.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NotificationBloc, NotificationState>(
      listener: (context, state) {
        switch (state.message) {
          case 'OPEN_RELATED_RECORD':
            final role = DemoUserSession.instance.activeRole;
            if (state.selectedNotificationId == 'tender-reminder') {
              context.push('/TenderIntent');
            } else {
              context.push('/PendingPOD', extra: role);
            }
          case 'REFRESHED':
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Notifications refreshed')),
            );
          case 'NOTIFICATION_NOT_FOUND':
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Notification is unavailable')),
            );
          default:
            break;
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, state),
                Expanded(child: _buildContent(context, state)),
                _buildFooter(context, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, NotificationState state) {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: SizedBox(
        height: 68,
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
              child: state.showSearch
                  ? TextField(
                      autofocus: true,
                      onChanged: (value) =>
                          _dispatch(context, SearchNotifications(value)),
                      decoration: const InputDecoration(
                        hintText: 'Search notifications',
                        border: InputBorder.none,
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Notifications', style: _headerTitle),
                        const SizedBox(height: 4),
                        Text(
                          'Authorised notification user',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
            ),
            IconButton(
              tooltip: 'Search notifications',
              onPressed: () => _dispatch(
                context,
                ToggleNotificationSearch(!state.showSearch),
              ),
              icon: Icon(
                state.showSearch ? Icons.close : Icons.search,
                color: AppColors.navy,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, NotificationState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(19, 16, 16, 16),
      children: [
        Text('Notifications', style: _sectionTitle),
        const SizedBox(height: 14),
        if (state.isLoading && state.notifications.isEmpty)
          const Padding(
            padding: EdgeInsets.all(28),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (state.filteredNotifications.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Text(
              'No notifications match your search.',
              style: _bodyText,
            ),
          )
        else
          ...state.filteredNotifications.map(
            (item) => _notificationCard(context, item, state),
          ),
        if (state.filteredNotifications.isNotEmpty) ...[
          const SizedBox(height: 0),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: state.isLoading
                  ? null
                  : () =>
                        _dispatch(context, const OpenAuthorisedRelatedRecord()),
              style: _outlinedButtonStyle(),
              child: const Text('Open authorised related record'),
            ),
          ),
          const SizedBox(height: 16),
          Text('Last 10 days · 4–13 Nov 2026', style: _bodyText),
        ],
      ],
    );
  }

  Widget _notificationCard(
    BuildContext context,
    NotificationItem item,
    NotificationState state,
  ) {
    final selected = state.selectedNotificationId == item.id;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: InkWell(
          onTap: () => _dispatch(context, SelectNotification(item.id)),
          borderRadius: BorderRadius.circular(AppRadii.card),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: selected ? Border.all(color: AppColors.white) : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${item.status} • ${item.title}', style: _cardTitle),
                const SizedBox(height: 16),
                Text('${item.reference} • ${item.details}', style: _mutedText),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context, NotificationState state) {
    return Container(
      color: AppColors.mist,
      padding: const EdgeInsets.fromLTRB(19, 8, 16, 16),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: OutlinedButton(
          onPressed: state.isLoading
              ? null
              : () => _dispatch(context, const RefreshNotifications()),
          style: _outlinedButtonStyle(),
          child: state.isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Refresh notifications'),
        ),
      ),
    );
  }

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

  void _dispatch(BuildContext context, NotificationEvent event) {
    context.read<NotificationBloc>().add(event);
  }

  static final _headerTitle = AppTypography.title.copyWith(fontSize: 16);
  static final _sectionTitle = AppTypography.section.copyWith(
    color: AppColors.navy,
    fontSize: 20,
  );
  static final _cardTitle = AppTypography.title.copyWith(fontSize: 16);
  static final _bodyText = AppTypography.body.copyWith(fontSize: 14);
  static final _mutedText = AppTypography.caption.copyWith(
    fontSize: 14,
    height: 20 / 14,
  );
}
