part of 'five_tab_artwork.dart';

/// Exposes the shared fabric around each original illustration, including
/// irregular hanji edges and the spaces beside the roof and drawer.
class _IllustrationContour extends CustomClipper<Path> {
  const _IllustrationContour(this.outline);

  final Path outline;

  static Path pathFrom(List<dynamic> polygons) {
    final path = Path();
    for (final points in polygons.cast<List<dynamic>>()) {
      path.addPolygon([
        for (var i = 0; i < points.length; i += 2)
          Offset(
            (points[i] as num).toDouble(),
            (points[i + 1] as num).toDouble(),
          ),
      ], true);
    }
    return path;
  }

  @override
  Path getClip(Size size) => outline.transform(
    Matrix4.diagonal3Values(size.width / 540, size.height / 1080, 1).storage,
  );

  @override
  bool shouldReclip(_IllustrationContour oldClipper) =>
      oldClipper.outline != outline;
}
