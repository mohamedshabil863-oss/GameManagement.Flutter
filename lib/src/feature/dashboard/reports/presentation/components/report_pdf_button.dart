import 'package:management_app/import_bindings.dart';

/// "Download PDF" button under the report.
class ReportPdfButton extends StatelessWidget {
  const ReportPdfButton({super.key, required this.state});

  final ReportState state;

  Future<void> _export(BuildContext context) async {
    final error = await context.read<ReportCubit>().exportPdf();
    if (error != null && context.mounted) AppSnack.show(context, error);
  }

  @override
  Widget build(BuildContext context) {
    return Button.tonal(
      title: 'Download PDF',
      icon: Icons.picture_as_pdf_outlined,
      color: state.filter.game.dark,
      isLoading: state.isExporting,
      isDisabled: !state.canExport,
      onTap: () => _export(context),
    );
  }
}