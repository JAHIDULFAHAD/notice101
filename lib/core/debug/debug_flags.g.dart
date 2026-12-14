// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debug_flags.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(debugFlags)
final debugFlagsProvider = DebugFlagsProvider._();

final class DebugFlagsProvider
    extends $FunctionalProvider<DebugFlags, DebugFlags, DebugFlags>
    with $Provider<DebugFlags> {
  DebugFlagsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'debugFlagsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$debugFlagsHash();

  @$internal
  @override
  $ProviderElement<DebugFlags> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DebugFlags create(Ref ref) {
    return debugFlags(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DebugFlags value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DebugFlags>(value),
    );
  }
}

String _$debugFlagsHash() => r'4aa7e2468a36dff67843a0a792241bf29d3a59c2';
