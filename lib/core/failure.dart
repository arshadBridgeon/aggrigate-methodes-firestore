class MainFailure {
  final String errMsg;
  const MainFailure(this.errMsg);

  factory MainFailure.generalFailure({required String errMsg}) {
    return MainFailure(errMsg);
  }
}
