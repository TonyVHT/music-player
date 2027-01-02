import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../localization.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onPressed,
  });
  final bool isFavorite;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: isFavorite
        ? context.l10n.removeFavorite
        : context.l10n.addFavorite,
    onPressed: onPressed,
    icon: Icon(
      isFavorite ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
      color: isFavorite ? Theme.of(context).colorScheme.favorite : null,
    ),
  );
}
