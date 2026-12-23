import 'package:management_app/import_bindings.dart';

/// Centered "Cancel" text link under a primary Button (pops the screen).
class CancelButton extends StatelessWidget {
  const CancelButton({super.key, this.enabled = true, this.label = 'Cancel'});

  final bool enabled;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: AppStyles.spacing8.h),
      child: Center(
        child: TextButton(
          onPressed: enabled ? () => Navigator.of(context).maybePop() : null,
          child: Text(label, style: AppStyles.text14Px.w600.secondary),
        ),
      ),
    );
  }
}
