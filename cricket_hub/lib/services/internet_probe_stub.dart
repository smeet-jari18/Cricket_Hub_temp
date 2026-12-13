/// Web has no DNS lookup; the browser's own online flag (read through
/// connectivity_plus) is all there is, so there is nothing more to probe.
Future<bool> canReachInternet() async => true;
