import 'package:management_app/import_bindings.dart';

/// Bottom sheet for the Dealer to pick a Sub Dealer (or Myself).
abstract final class SubDealerPicker {
  /// Returns the picked user, `null` for "Myself", or [current] when dismissed.
  static Future<ManagedUser?> show(BuildContext context, {ManagedUser? current}) async {
    final users = (await UsersRepo.instance.fetch(UserRole.subDealer)).where((u) => !u.isBlocked).toList();
    if (!context.mounted) return current;

    final result = await showModalBottomSheet<_Pick>(
      context: context,
      backgroundColor: AppColors.white,
      showDragHandle: true,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppStyles.radiusBottomSheet.r))),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.6),
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
            children: [
              const SectionLabel('Book for'),
              ListTile(
                leading: const Icon(Icons.person_rounded),
                title: const Text('Myself'),
                trailing: current == null ? Icon(Icons.check_rounded, color: AppColors.primary) : null,
                onTap: () => Navigator.of(ctx).pop(const _Pick(null)),
              ),
              const Divider(height: 1, color: AppColors.borderNeutral),
              for (final u in users)
                ListTile(
                  leading: UserAvatar(user: u, size: 34),
                  title: Text(u.username),
                  trailing: current?.id == u.id ? Icon(Icons.check_rounded, color: AppColors.primary) : null,
                  onTap: () => Navigator.of(ctx).pop(_Pick(u)),
                ),
            ],
          ),
        ),
      ),
    );
    return result == null ? current : result.user;
  }
}

class _Pick {
  const _Pick(this.user);
  final ManagedUser? user;
}
