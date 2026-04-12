class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  String? _userLabel;

  String? get userLabel => _userLabel;
  bool get isSignedIn => _userLabel != null;

  Future<void> signInDemo() async {
    _userLabel = 'ব্যবহারকারী';
  }

  Future<void> signOut() async {
    _userLabel = null;
  }
}
