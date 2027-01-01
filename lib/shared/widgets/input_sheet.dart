import 'package:material_ui/material_ui.dart';

import '../../core/text/name_policy.dart';
import '../localization.dart';
import 'common.dart';

Future<String?> askName(
  BuildContext context, {
  required String title,
  String initialValue = '',
  Iterable<String> existingNames = const [],
}) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  enableDrag: false,
  builder: (_) => _NameSheet(
    title: title,
    initialValue: initialValue,
    existingNames: existingNames.toList(),
  ),
);

class _NameSheet extends StatefulWidget {
  const _NameSheet({
    required this.title,
    required this.initialValue,
    required this.existingNames,
  });
  final String title, initialValue;
  final List<String> existingNames;
  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  late final _controller = TextEditingController(text: widget.initialValue);
  final _focus = FocusNode();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    try {
      final name = validatedName(
        _controller.text,
        existingNames: widget.existingNames,
      );
      Navigator.of(context).pop(name);
    } on NameFailure catch (failure) {
      final l = context.l10n;
      setState(
        () => _error = switch (failure) {
          NameFailure.empty => l.emptyName,
          NameFailure.invalid => l.invalidName,
          NameFailure.duplicate => l.duplicateName,
        },
      );
      _focus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom > 0;
    return PopScope<String>(
      canPop: !keyboard,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && keyboard) closeKeyboard();
      },
      child: Padding(
        padding: EdgeInsets.only(
          bottom: media.viewInsets.bottom + media.padding.bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              TextField(
                key: const ValueKey('name-input'),
                controller: _controller,
                focusNode: _focus,
                autofocus: true,
                maxLength: 25,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: context.l10n.name,
                  errorText: _error,
                  errorMaxLines: 3,
                ),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              OverflowBar(
                alignment: MainAxisAlignment.end,
                spacing: 12,
                overflowSpacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(context.l10n.cancel),
                  ),
                  FilledButton(
                    key: const ValueKey('save-name'),
                    onPressed: _submit,
                    child: Text(context.l10n.save),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<bool> confirmAction(
  BuildContext context,
  String title,
  String body,
) async {
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.delete),
            ),
          ],
        ),
      ) ??
      false;
}

Future<T?> chooseOption<T>(
  BuildContext context,
  String title,
  List<({T value, String label, IconData icon})> options,
) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (context) => SafeArea(
    top: false,
    child: ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        for (final option in options)
          ListTile(
            key: ValueKey('option-${option.value}'),
            leading: Icon(option.icon),
            title: Text(option.label),
            onTap: () => Navigator.pop(context, option.value),
          ),
      ],
    ),
  ),
);
