/// Shared screen-space geometry for the three-lane track.
class TrackGeometry {
  const TrackGeometry(this.width, this.height);

  static const int laneCount = 3;

  final double width;
  final double height;

  double get roadWidth => width * 0.76;
  double get roadLeft => (width - roadWidth) / 2;
  double get roadRight => roadLeft + roadWidth;
  double get laneWidth => roadWidth / laneCount;
  double get playerY => height * 0.78;

  /// Accepts both integer lane indices and fractional positions in transit.
  double laneCenter(double lane) => roadLeft + (lane + 0.5) * laneWidth;
}
