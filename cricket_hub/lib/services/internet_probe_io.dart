import 'dart:async';
import 'dart:io';

/// The host the app cannot work without. If its name does not resolve, there
/// is no usable internet, whatever the Wi-Fi icon says.
const String _host = 'firestore.googleapis.com';

/// True when the internet is really reachable, not just "Wi-Fi connected".
///
/// A phone joined to a router with no uplink still reports a network, so the
/// network type alone is not enough.
Future<bool> canReachInternet() async {
  // The local Firebase emulators work on a LAN with no internet at all.
  if (const bool.fromEnvironment('USE_EMULATOR')) return true;
  try {
    final found = await InternetAddress.lookup(_host)
        .timeout(const Duration(seconds: 5));
    return found.isNotEmpty && found.first.rawAddress.isNotEmpty;
  } on SocketException {
    return false;
  } on TimeoutException {
    return false;
  }
}
