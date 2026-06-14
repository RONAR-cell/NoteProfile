import 'failure.dart';

sealed class Result<T> {
  const Result();
}

class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

class ErrorResult<T> extends Result<T> {
  const ErrorResult(this.failure);
  final Failure failure;
}
