class GpsState {
  final bool isGpsEnabled;
  final String? location;
  final String? error;

  GpsState({
    required this.isGpsEnabled,
    this.location,
    this.error,
  });

  GpsState copyWith({
    bool? isGpsEnabled,
    String? location,
    String? error,
  }) {
    return GpsState(
      isGpsEnabled: isGpsEnabled ?? this.isGpsEnabled,
      location: location ?? this.location,
      error: error ?? this.error,
    );
  }

  factory GpsState.initial() => GpsState(isGpsEnabled: false);
}