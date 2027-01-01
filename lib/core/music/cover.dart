/// Flat designs drawn by the app. Names are stored: never rename them.
enum CoverDesign { disc, arcs, bars, horizon, diagonal, dots }

/// Colors offered for a [DesignedCover]. Names are stored: never rename them.
enum CoverColor {
  gray,
  red,
  orange,
  yellow,
  green,
  teal,
  blue,
  indigo,
  purple,
  pink,
}

/// A cover the Listener chose for an album or a playlist.
sealed class Cover {
  const Cover();
}

class DesignedCover extends Cover {
  const DesignedCover(this.design, this.color);
  final CoverDesign design;
  final CoverColor color;

  @override
  bool operator ==(Object other) =>
      other is DesignedCover && other.design == design && other.color == color;

  @override
  int get hashCode => Object.hash(design, color);
}

/// A copy of one of the Listener's images, kept by the app.
class ImageCover extends Cover {
  const ImageCover(this.imageId);
  final int imageId;

  @override
  bool operator ==(Object other) =>
      other is ImageCover && other.imageId == imageId;

  @override
  int get hashCode => imageId.hashCode;
}
