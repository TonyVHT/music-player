import 'package:flutter/widgets.dart';

import '../../../shared/localization.dart';

String frequencyLabel(BuildContext context, double hertz) => hertz < 1000
    ? context.l10n.frequencyInHertz(hertz)
    : context.l10n.frequencyInKilohertz(hertz / 1000);

/// The sign is shown for boosts too, and never for zero.
String gainLabel(BuildContext context, double gain) => context.l10n
    .signedGainInDecibels(gain > 0 ? '+' : '', gain == 0 ? 0 : gain);
