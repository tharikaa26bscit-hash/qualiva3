import 'dart:convert';
import 'dart:math';

class AuthResult {
  const AuthResult({
    required this.success,
    this.errorMessage,
    this.userName,
    this.userEmail,
  });

  final bool success;
  final String? errorMessage;
  final String? userName;
  final String? userEmail;
}

class _StoredUser {
  const _StoredUser({
    required this.name,
    required this.email,
    required this.salt,
    required this.passwordHash,
  });

  final String name;
  final String email;
  final String salt;
  final String passwordHash;
}

/// Local authentication service with salted password hashing.
///
/// Replace the in-memory store with a secure backend API and encrypted
/// token storage (e.g., flutter_secure_storage) for production deployments.
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final Map<String, _StoredUser> _users = <String, _StoredUser>{};
  String? _currentUserName;
  String? _currentUserEmail;

  String? get currentUserName => _currentUserName;
  String? get currentUserEmail => _currentUserEmail;
  bool get isSignedIn => _currentUserEmail != null;

  AuthResult register({
    required String name,
    required String email,
    required String password,
  }) {
    final String normalizedEmail = email.trim().toLowerCase();
    if (_users.containsKey(normalizedEmail)) {
      return const AuthResult(
        success: false,
        errorMessage: 'An account with this email already exists.',
      );
    }

    final String salt = _generateSalt();
    final String hash = _hashPassword(password, salt);

    _users[normalizedEmail] = _StoredUser(
      name: name.trim(),
      email: normalizedEmail,
      salt: salt,
      passwordHash: hash,
    );

    _currentUserName = name.trim();
    _currentUserEmail = normalizedEmail;

    return AuthResult(
      success: true,
      userName: _currentUserName,
      userEmail: _currentUserEmail,
    );
  }

  AuthResult login({
    required String email,
    required String password,
  }) {
    final String normalizedEmail = email.trim().toLowerCase();
    final _StoredUser? user = _users[normalizedEmail];
    if (user == null) {
      return const AuthResult(
        success: false,
        errorMessage: 'No account found for this email.',
      );
    }

    final String candidateHash = _hashPassword(password, user.salt);
    if (!_constantTimeEquals(candidateHash, user.passwordHash)) {
      return const AuthResult(
        success: false,
        errorMessage: 'Incorrect password. Please try again.',
      );
    }

    _currentUserName = user.name;
    _currentUserEmail = user.email;

    return AuthResult(
      success: true,
      userName: user.name,
      userEmail: user.email,
    );
  }

  void signOut() {
    _currentUserName = null;
    _currentUserEmail = null;
  }

  String _generateSalt() {
    final Random random = Random.secure();
    final List<int> bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  /// Key-stretched digest using pure Dart (zero external dependencies).
  String _hashPassword(String password, String salt) {
    List<int> data = utf8.encode('$salt::$password');
    int h1 = 0x811c9dc5;
    int h2 = 0x9e3779b9;
    for (int round = 0; round < 1024; round++) {
      for (final int byte in data) {
        h1 = ((h1 ^ byte) * 0x01000193) & 0xFFFFFFFF;
        h2 = ((h2 + byte + (h1 << 3)) ^ (h1 >> 2)) & 0xFFFFFFFF;
      }
      data = utf8.encode('$h1:$h2:$salt:$round');
    }
    return '${h1.toRadixString(16).padLeft(8, '0')}'
        '${h2.toRadixString(16).padLeft(8, '0')}';
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) {
      return false;
    }
    int diff = 0;
    for (int i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
