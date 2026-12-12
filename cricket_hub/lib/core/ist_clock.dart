/// Slot times are Indian Standard Time on the server, so "today" and "has
/// this slot started" must not depend on the phone's own time zone.
///
/// Returns a [DateTime] whose fields (year … minute) read as the wall clock
/// in India right now.
DateTime istNow([DateTime? now]) {
  final shifted =
      (now ?? DateTime.now()).toUtc().add(const Duration(hours: 5, minutes: 30));
  return DateTime(
    shifted.year,
    shifted.month,
    shifted.day,
    shifted.hour,
    shifted.minute,
    shifted.second,
  );
}

/// Midnight of the current day in India.
DateTime istToday([DateTime? now]) {
  final n = istNow(now);
  return DateTime(n.year, n.month, n.day);
}
