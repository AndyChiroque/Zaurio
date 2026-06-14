class AuthFailure {
  final String code;
  final String message;

  const AuthFailure(this.code, this.message);
}

class AuthResult<T> {
  final T? data;
  final AuthFailure? failure;

  bool get isSuccess => failure == null;

  const AuthResult._({this.data, this.failure});

  factory AuthResult.success([T? data]) => AuthResult._(data: data);

  factory AuthResult.failure(AuthFailure failure) =>
      AuthResult._(failure: failure);
}
