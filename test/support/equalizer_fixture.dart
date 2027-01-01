import 'package:musixflow/core/audio/equalizer_settings.dart';

extension BandGains on List<EqualizerBand> {
  List<double> get gains => [for (final band in this) band.gain];
}
