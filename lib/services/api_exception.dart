/// One error type for the whole app.
///
/// The UI shows [message]. It shows a Retry button only when [canRetry] is
/// true: a bad API key or a daily quota will not fix itself by retrying.
class ApiException implements Exception {
  const ApiException(this.message, {this.canRetry = true});

  final String message;
  final bool canRetry;

  @override
  String toString() => message;
}
