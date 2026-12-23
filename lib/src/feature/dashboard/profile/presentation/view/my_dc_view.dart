import 'package:management_app/import_bindings.dart';

/// Read-only: my DC per result type + category (same table as Set DC).
class MyDcView extends StatelessWidget {
  const MyDcView({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfilePage(
      title: 'My DC',
      builder: (profile, limits) => [DcTable(values: limits.dc)],
    );
  }
}