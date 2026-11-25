/// A lightweight, type-safe union type for returning either a successful value or a failure.
sealed class Result<S, E> {
  const Result();

  bool get isSuccess => this is Success<S, E>;
  bool get isFailure => this is Failure<S, E>;

  S? get dataOrNull => switch (this) {
        Success(data: final d) => d,
        Failure() => null,
      };

  E? get errorOrNull => switch (this) {
        Success() => null,
        Failure(error: final e) => e,
      };

  R when<R>({
    required R Function(S data) success,
    required R Function(E error) failure,
  }) {
    return switch (this) {
      Success(data: final d) => success(d),
      Failure(error: final e) => failure(e),
    };
  }
}

final class Success<S, E> extends Result<S, E> {
  final S data;
  const Success(this.data);
}

final class Failure<S, E> extends Result<S, E> {
  final E error;
  const Failure(this.error);
}
