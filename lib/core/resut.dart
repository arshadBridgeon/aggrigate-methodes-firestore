import 'failure.dart';

abstract class Either<L, R> {
  T fold<T>(T Function(L l) leftF, T Function(R r) rightF);
}

class Left<L, R> extends Either<L, R> {
  final L value;
  Left(this.value);

  @override
  T fold<T>(T Function(L l) leftF, T Function(R r) rightF) => leftF(value);
}

class Right<L, R> extends Either<L, R> {
  final R value;
  Right(this.value);

  @override
  T fold<T>(T Function(L l) leftF, T Function(R r) rightF) => rightF(value);
}

Either<L, R> left<L, R>(L l) => Left(l);
Either<L, R> right<L, R>(R r) => Right(r);

typedef FutureResult<T> = Future<Either<MainFailure, T>>;
