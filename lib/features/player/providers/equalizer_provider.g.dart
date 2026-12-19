// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'equalizer_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(EqualizerNotifier)
final equalizerProvider = EqualizerNotifierProvider._();

final class EqualizerNotifierProvider
    extends $NotifierProvider<EqualizerNotifier, EqualizerState> {
  EqualizerNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'equalizerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$equalizerNotifierHash();

  @$internal
  @override
  EqualizerNotifier create() => EqualizerNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EqualizerState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EqualizerState>(value),
    );
  }
}

String _$equalizerNotifierHash() => r'b13bb664a8b71ceef11d01befbe7d99955512c4d';

abstract class _$EqualizerNotifier extends $Notifier<EqualizerState> {
  EqualizerState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<EqualizerState, EqualizerState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<EqualizerState, EqualizerState>,
              EqualizerState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
