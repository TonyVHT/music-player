import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/error_reporting.dart';
import '../../../app/theme.dart';
import '../../../core/music/cover.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/cover_art.dart';
import '../../../shared/widgets/designed_cover.dart';
import '../../../shared/widgets/input_sheet.dart';
import '../application/cover_chooser.dart';
import '../domain/cover_images.dart';

enum _CoverOption { image, design, remove }

/// Lets the Listener replace the cover of an album or a playlist. [onChanged]
/// receives null when they go back to the original one.
Future<void> changeCover(
  BuildContext context,
  WidgetRef ref, {
  required Cover? current,
  required ValueChanged<Cover?> onChanged,
}) async {
  final l = context.l10n;
  final chooser = ref.read(coverChooserProvider);
  final option = await chooseOption(context, l.changeCover, [
    if (chooser != null)
      (
        value: _CoverOption.image,
        label: l.chooseCoverImage,
        icon: Icons.image_outlined,
      ),
    (
      value: _CoverOption.design,
      label: l.chooseCoverDesign,
      icon: Icons.palette_outlined,
    ),
    if (current != null)
      (
        value: _CoverOption.remove,
        label: l.removeCover,
        icon: Icons.undo_rounded,
      ),
  ]);
  if (!context.mounted) return;
  switch (option) {
    case null:
      return;
    case _CoverOption.image:
      try {
        final image = await chooser!.chooseImage();
        if (image != null) onChanged(image);
      } catch (error, stack) {
        reportError(error, stack, 'while choosing a cover image');
        if (!context.mounted) return;
        notice(
          context,
          error is CoverImageFailure ? l.coverImageFailed : l.storageSaveFailed,
        );
      }
    case _CoverOption.design:
      final design = await showModalBottomSheet<DesignedCover>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => _DesignSheet(
          initial: current is DesignedCover
              ? current
              : const DesignedCover(CoverDesign.disc, CoverColor.gray),
        ),
      );
      if (design != null) onChanged(design);
    case _CoverOption.remove:
      onChanged(null);
  }
}

/// The cover heading a page, which opens the ways to change it.
class EditableCover extends StatelessWidget {
  const EditableCover({super.key, required this.cover, required this.onTap});
  final CoverArt cover;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: context.l10n.changeCover,
    child: Stack(
      children: [
        cover,
        Positioned.fill(
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              key: const ValueKey('tap-cover'),
              borderRadius: BorderRadius.circular(surfaceRadius),
              onTap: onTap,
            ),
          ),
        ),
      ],
    ),
  );
}

class _DesignSheet extends StatefulWidget {
  const _DesignSheet({required this.initial});
  final DesignedCover initial;

  @override
  State<_DesignSheet> createState() => _DesignSheetState();
}

class _DesignSheetState extends State<_DesignSheet> {
  late CoverDesign _design = widget.initial.design;
  late CoverColor _color = widget.initial.color;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final heading = Theme.of(context).textTheme.titleMedium;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.chooseCoverDesign,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Text(l.coverDesign, style: heading),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final design in CoverDesign.values)
                  _Choice(
                    key: ValueKey('cover-design-${design.name}'),
                    label: l.coverDesignName(design.name),
                    isSelected: design == _design,
                    size: 88,
                    radius: 12,
                    onTap: () => setState(() => _design = design),
                    child: DesignedCoverArt(
                      design: design,
                      color: _color.value,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(l.coverColor, style: heading),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final color in CoverColor.values)
                  _Choice(
                    key: ValueKey('cover-color-${color.name}'),
                    label: l.coverColorName(color.name),
                    isSelected: color == _color,
                    size: 48,
                    radius: 24,
                    onTap: () => setState(() => _color = color),
                    child: ColoredBox(color: color.value),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: 12,
              overflowSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l.cancel),
                ),
                FilledButton(
                  key: const ValueKey('save-cover'),
                  onPressed: () =>
                      Navigator.pop(context, DesignedCover(_design, _color)),
                  child: Text(l.save),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A check mark and a thin outline show the selection, and a thick outline the
/// keyboard focus, so neither depends on color.
class _Choice extends StatefulWidget {
  const _Choice({
    super.key,
    required this.label,
    required this.isSelected,
    required this.size,
    required this.radius,
    required this.onTap,
    required this.child,
  });
  final String label;
  final bool isSelected;
  final double size, radius;
  final VoidCallback onTap;
  final Widget child;

  @override
  State<_Choice> createState() => _ChoiceState();
}

class _ChoiceState extends State<_Choice> {
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      selected: widget.isSelected,
      label: widget.label,
      child: Tooltip(
        message: widget.label,
        excludeFromSemantics: true,
        child: InkWell(
          onTap: widget.onTap,
          onFocusChange: (isFocused) => setState(() => _isFocused = isFocused),
          borderRadius: BorderRadius.circular(widget.radius),
          child: Container(
            width: widget.size,
            height: widget.size,
            padding: const EdgeInsets.all(5),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.radius),
              border: _isFocused || widget.isSelected
                  ? Border.all(
                      width: _isFocused ? 4 : 2,
                      color: Theme.of(context).colorScheme.onSurface,
                    )
                  : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(widget.radius - 5),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  widget.child,
                  if (widget.isSelected)
                    const Icon(Icons.check_rounded, color: Colors.white),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
