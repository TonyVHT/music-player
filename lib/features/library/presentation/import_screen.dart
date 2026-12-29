import 'package:material_ui/material_ui.dart';

import '../../../app/session_page.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';

class ImportScreen extends StatelessWidget {
  const ImportScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    return SessionPage(
      title: l.importMusic,
      child: EmptyStatePage(
        title: ios ? l.importIos : l.scanLocalLibrary,
        body: l.libraryIntegrationPending,
        icon: Icons.library_add_outlined,
        action: OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.goBack),
        ),
      ),
    );
  }
}
