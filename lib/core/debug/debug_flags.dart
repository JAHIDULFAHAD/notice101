import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'debug_flags.g.dart';

/// Small switches so we can show the error and rollback states on purpose.
/// Each "fail" flag is used once and then turns itself off.
class DebugFlags {
  bool failNextLoad = false;
  bool failNextSave = false;
  bool emptyResponse = false;
}

@Riverpod(keepAlive: true)
DebugFlags debugFlags(Ref ref) => DebugFlags();
