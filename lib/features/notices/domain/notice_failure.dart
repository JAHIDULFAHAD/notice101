/// The only error type the UI sees. We never show the raw Dio error.
class NoticeFailure implements Exception {
  const NoticeFailure(this.reason);

  final String reason;

  @override
  String toString() => 'NoticeFailure($reason)';
}
