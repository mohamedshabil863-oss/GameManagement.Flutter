import 'package:management_app/import_bindings.dart';

/// Frame for the read-only profile pages: loading / error / content,
/// the "set by" note and a Back button.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.title, required this.builder});

  final String title;
  final List<Widget> Function(MyProfile profile, UserLimits limits) builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, s) {
        final cubit = context.read<ProfileCubit>();
        final List<Widget> children;
        if (s.error != null) {
          children = [EmptyState.error(message: s.error, onRetry: cubit.load)];
        } else if (!s.isReady) {
          children = [
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppStyles.spacing48.h),
              child: const Center(child: CircularProgressIndicator()),
            ),
          ];
        } else {
          children = [
            ...builder(s.profile!, s.limits!),
            AppStyles.spacing16.verticalSpace,
            ReadOnlyNote(parentLabel: s.profile!.parentLabel),
          ];
        }

        return GameScreen(
          title: title,
          bottom: Button.outlined(
            title: 'Back to Profile',
            icon: Icons.arrow_back_rounded,
            onTap: () => Navigator.of(context).maybePop(),
          ),
          body: ListView(
            padding: EdgeInsets.fromLTRB(
              AppStyles.screenGutter.w,
              AppStyles.spacing12.h,
              AppStyles.screenGutter.w,
              AppStyles.spacing24.h,
            ),
            children: children,
          ),
        );
      },
    );
  }
}