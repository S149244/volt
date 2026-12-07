import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/core/theme/app_colors.dart';
import 'package:volt/core/theme/app_radii.dart';
import 'package:volt/core/theme/app_typography.dart';
import 'package:volt/features/profileAndAbout/presentation/bloc/profile_and_search_bloc.dart';
import 'package:volt/features/profileAndAbout/presentation/bloc/profile_and_search_event.dart';
import 'package:volt/features/profileAndAbout/presentation/bloc/profile_and_search_state.dart';

class ProfileAndAboutScreen extends StatefulWidget {
  const ProfileAndAboutScreen({super.key});

  @override
  State<ProfileAndAboutScreen> createState() => _ProfileAndAboutScreenState();
}

class _ProfileAndAboutScreenState extends State<ProfileAndAboutScreen> {
  bool _showAbout = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileAndSearchBloc, ProfileAndSearchState>(
        listener: (context, state) {
          if (state.message == "DONE") {
            context.pop();
          }
        },
      builder: (context, state) {
        final bool unavailable =
            !state.isLoading &&
            state.message != null &&
            state.message!.isNotEmpty &&
            state.message != 'DONE';

        return Scaffold(
          backgroundColor: AppColors.mist,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: _showAbout
                      ? _buildAboutPage()
                      : state.isLoading
                      ? _buildProfileStatus(
                          icon: Icons.schedule_outlined,
                          title: 'Loading your profile',
                          showProgress: true,
                        )
                      : unavailable
                      ? _buildProfileStatus(
                          icon: Icons.warning_amber_outlined,
                          title: 'Profile unavailable',
                          showProgress: false,
                        )
                      : _buildProfilePage(),
                ),
                _buildBottomButton(
                  context,
                  isStatusPage: !_showAbout && (state.isLoading || unavailable),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 60,
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: () {
              if (_showAbout) {
                setState(() => _showAbout = false);
              } else {
                context.pop();
              }
            },
            icon: const Icon(
              Icons.arrow_back_ios_new,
              size: 18,
              color: AppColors.navy,
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Profile and About', style: AppTypography.title),
                const SizedBox(height: 4),
                Text('OTM-authorised access', style: AppTypography.caption),
              ],
            ),
          ),
          /*IconButton(
            tooltip: 'Global search',
            onPressed: () => context.push('/global-search'),
            icon: const Icon(Icons.search, color: AppColors.navy, size: 24),
          ),*/
        ],
      ),
    );
  }

  Widget _buildProfilePage() {
    return _PageContent(
      title: 'Your profile',
      children: [
        _whiteCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline, size: 17, color: AppColors.navy),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Read-only profile', style: AppTypography.label),
                    const SizedBox(height: 8),
                    Text(
                      'Account and scope changes are managed by the '
                      'authorised OTM administrator.',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          outlined: true,
        ),
        _profileField('Name', 'Rakesh Kumar'),
        _profileField(
          'Authorised role(s)',
          'Shipping / Store\nTransportation Planner',
        ),
        _profileField(
          'Carrier / plant / location scope',
          'Greater Noida Plant · Assigned operating scope',
        ),
      ],
    );
  }

  Widget _buildAboutPage() {
    return _PageContent(
      title: 'About VOLT',
      children: [
        _profileField('App version', '1.0.0 (100)'),
        _profileField(
          'About information',
          'Approved VBL About content pending confirmation.',
        ),
        _whiteCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('VBL website', style: AppTypography.label),
                    const SizedBox(height: 8),
                    Text(
                      'www.varunbeverages.com',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.navy, size: 22),
            ],
          ),
          outlined: true,
        ),
        _profileField('Social links', 'Contact VBL support for assistance.'),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            '© 2025 Varun Beverages Limited',
            style: AppTypography.caption,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileStatus({
    required IconData icon,
    required String title,
    required bool showProgress,
  }) {
    return _PageContent(
      title: 'Your profile',
      children: [
        _whiteCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 18, color: AppColors.navy),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: AppTypography.label.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Contact your administrator to update account details.',
                style: AppTypography.label.copyWith(color: AppColors.slate),
              ),
              if (showProgress) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(
                  minHeight: 2,
                  color: AppColors.primary,
                  backgroundColor: AppColors.mist,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomButton(
    BuildContext context, {
    required bool isStatusPage,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: OutlinedButton(
          onPressed: () {
            if (isStatusPage) {
              context.read<ProfileAndSearchBloc>().add(
                onTapSearchEvent(0, const []),
              );
            } else {
              setState(() => _showAbout = !_showAbout);
            }
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.navy,
            side: const BorderSide(color: AppColors.navy, width: 1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.field),
            ),
            textStyle: AppTypography.caption.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Text(
            isStatusPage
                ? 'Retry'
                : _showAbout
                ? 'Back to profile'
                : 'About VOLT',
          ),
        ),
      ),
    );
  }

  Widget _profileField(String label, String value) {
    return _whiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.caption.copyWith(color: AppColors.navy),
          ),
          const SizedBox(height: 8),
          Text(value, style: AppTypography.caption),
        ],
      ),
    );
  }

  Widget _whiteCard({required Widget child, bool outlined = false}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: outlined ? Border.all(color: AppColors.grey, width: 0.8) : null,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: child,
    );
  }
}

class _PageContent extends StatelessWidget {
  const _PageContent({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: AppColors.mist,
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
          child: Text(
            title,
            style: AppTypography.label.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
            children: children,
          ),
        ),
      ],
    );
  }
}
