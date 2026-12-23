import 'package:management_app/import_bindings.dart';

/// Cancel and Save buttons for the result entry pages.
class ResultFormActions extends StatelessWidget {
  const ResultFormActions({
    super.key,
    required this.onSave,
    this.isSaving = false,
    this.saveLabel = 'Save',
  });

  final VoidCallback onSave;
  final bool isSaving;
  final String saveLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Button.outlined(
            title: 'Cancel',
            icon: Icons.close_rounded,
            isDisabled: isSaving,
            onTap: () => Navigator.of(context).maybePop(),
          ),
        ),
        AppStyles.spacing12.horizontalSpace,
        Expanded(
          child: Button.filled(
            title: saveLabel,
            icon: Icons.check_circle_outline_rounded,
            isLoading: isSaving,
            onTap: onSave,
          ),
        ),
      ],
    );
  }
}