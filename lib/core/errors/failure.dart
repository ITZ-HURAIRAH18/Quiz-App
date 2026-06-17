sealed class Either<L, R> {
  const Either();

  bool get isLeft => this is Left<L, R>;
  bool get isRight => this is Right<L, R>;

  L get left => (this as Left<L, R>).value;
  R get right => (this as Right<L, R>).value;

  R getOrElse(R Function(L) orElse) =>
      isRight ? right : orElse(left);

  Either<L, R2> map<R2>(R2 Function(R) fn) =>
      isRight ? Right<L, R2>(fn(right)) : Left<L, R2>(left);

  Either<L, R2> flatMap<R2>(Either<L, R2> Function(R) fn) =>
      isRight ? fn(right) : Left<L, R2>(left);

  T fold<T>(T Function(L) leftFn, T Function(R) rightFn) =>
      isRight ? rightFn(right) : leftFn(left);
}

class Left<L, R> extends Either<L, R> {
  final L value;
  const Left(this.value);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Left && value == other.value);

  @override
  int get hashCode => value.hashCode;
}

class Right<L, R> extends Either<L, R> {
  final R value;
  const Right(this.value);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Right && value == other.value);

  @override
  int get hashCode => value.hashCode;
}

class Failure {
  final String message;
  final String? code;
  final StackTrace? stackTrace;

  const Failure({required this.message, this.code, this.stackTrace});

  @override
  String toString() =>
      'Failure: $message${code != null ? ' ($code)' : ''}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Failure &&
          message == other.message &&
          code == other.code);

  @override
  int get hashCode => Object.hash(message, code);
}

class AuthFailure extends Failure {
  const AuthFailure({
    required super.message,
    super.code,
    super.stackTrace,
  });
}

class DatabaseFailure extends Failure {
  const DatabaseFailure({
    required super.message,
    super.code,
    super.stackTrace,
  });
}

class NetworkFailure extends Failure {
  const NetworkFailure({
    required super.message,
    super.code,
    super.stackTrace,
  });
}

class CacheFailure extends Failure {
  const CacheFailure({
    required super.message,
    super.code,
    super.stackTrace,
  });
}

class ValidationFailure extends Failure {
  const ValidationFailure({
    required super.message,
    super.code,
    super.stackTrace,
  });
}

class QuizGenerationFailure extends Failure {
  const QuizGenerationFailure({
    required super.message,
    super.code,
    super.stackTrace,
  });
}
