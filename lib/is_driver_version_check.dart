/// Which version (commit and config) a connected driver is actually
/// running, read from the kernel rather than trusted from the driver's own
/// say-so; and the body of the logbook's `driver-version-expected` entry.
library;

export 'src/driver_version.dart';
export 'src/driver_version_expected_body.dart';
export 'src/driver_version_of.dart';
export 'src/peer_state.dart' hide peerStateFromKernel;
export 'src/pidfd.dart';
