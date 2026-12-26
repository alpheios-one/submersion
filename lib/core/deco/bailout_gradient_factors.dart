import 'dart:math' as math;

/// The gradient factors (0-100) an open-circuit bailout is calculated at,
/// from the [low] and [high] asked for (issue #5924).
///
/// The low is never below the dive's own [normalLow]: the bailout would then
/// owe deeper stops than the loop it leaves, which may already be above them.
/// It never passes the high either, and is held to it, the more conservative
/// of the two readings.
({int low, int high}) heldBailoutGf({
  required int low,
  required int high,
  required int normalLow,
}) {
  final heldHigh = math.max(high, normalLow);
  return (low: low.clamp(normalLow, heldHigh), high: heldHigh);
}
