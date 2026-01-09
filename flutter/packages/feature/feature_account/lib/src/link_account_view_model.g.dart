// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'link_account_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LinkAccountViewModel)
final linkAccountViewModelProvider = LinkAccountViewModelProvider._();

final class LinkAccountViewModelProvider
    extends $NotifierProvider<LinkAccountViewModel, UiState> {
  LinkAccountViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'linkAccountViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$linkAccountViewModelHash();

  @$internal
  @override
  LinkAccountViewModel create() => LinkAccountViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UiState>(value),
    );
  }
}

String _$linkAccountViewModelHash() =>
    r'4af0787b21984cd3756c091cbfd1f2a16d659efd';

abstract class _$LinkAccountViewModel extends $Notifier<UiState> {
  UiState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<UiState, UiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<UiState, UiState>,
              UiState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
