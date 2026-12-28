abstract final class RefreshSchedule {
  /// Auto refresh of the playlists. `hours` 0 = only when the app opens (never due here). No previous sync, or a clock
  /// that jumped back, counts as due.
  /// Coming back to the app. "Only when the app opens" (0) never starts again once the app is merely resumed, so a resume
  /// counts as opening it when the last sync is more than 6 hours old (the iPhone app does the same).
  static bool isDueOnResume({required int hours, required DateTime? lastSync, required DateTime now}) =>
      hours <= 0 && lastSync != null && now.difference(lastSync) > const Duration(hours: 6);

  static bool isDue({required int hours, required DateTime? lastSync, required DateTime now}) {
    if (hours <= 0) return false;
    if (lastSync == null) return true;
    final elapsed = now.difference(lastSync);
    return elapsed.isNegative || elapsed >= Duration(hours: hours);
  }
}
