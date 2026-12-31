import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

enum UserRole { homeowner, sitter, both, admin }

enum VerificationStatus { unverified, pending, verified }

extension VerificationStatusLabel on VerificationStatus {
  String get label => switch (this) {
        VerificationStatus.unverified => 'Unverified',
        VerificationStatus.pending => 'Pending Review',
        VerificationStatus.verified => 'Verified',
      };
}

extension UserRoleLabel on UserRole {
  String get label => switch (this) {
        UserRole.homeowner => 'Homeowner',
        UserRole.sitter => 'Sitter',
        UserRole.both => 'Homeowner & Sitter',
        UserRole.admin => 'Admin',
      };

  bool get canManageHome =>
      this == UserRole.homeowner ||
      this == UserRole.both ||
      this == UserRole.admin;
  bool get canApplyToSit => this == UserRole.sitter || this == UserRole.both;
  bool get isAdmin => this == UserRole.admin;
}

class AuthAccount {
  final String id;
  final String displayName;
  final String email;
  final UserRole role;
  final String salt;
  final String passwordHash;
  final String photoUrl;
  final String bio;
  final String neighbourhood;
  final String experience;
  final String availability;
  final List<String> plantCareSkills;
  final List<String> petCareSkills;
  final VerificationStatus verificationStatus;
  final String verificationNote;

  const AuthAccount({
    required this.id,
    required this.displayName,
    required this.email,
    required this.role,
    required this.salt,
    required this.passwordHash,
    this.photoUrl = '',
    this.bio = '',
    this.neighbourhood = '',
    this.experience = '',
    this.availability = '',
    this.plantCareSkills = const [],
    this.petCareSkills = const [],
    this.verificationStatus = VerificationStatus.unverified,
    this.verificationNote = '',
  });

  AuthAccount copyWith({
    String? displayName,
    UserRole? role,
    String? photoUrl,
    String? bio,
    String? neighbourhood,
    String? experience,
    String? availability,
    List<String>? plantCareSkills,
    List<String>? petCareSkills,
    VerificationStatus? verificationStatus,
    String? verificationNote,
  }) =>
      AuthAccount(
        id: id,
        displayName: displayName ?? this.displayName,
        email: email,
        role: role ?? this.role,
        salt: salt,
        passwordHash: passwordHash,
        photoUrl: photoUrl ?? this.photoUrl,
        bio: bio ?? this.bio,
        neighbourhood: neighbourhood ?? this.neighbourhood,
        experience: experience ?? this.experience,
        availability: availability ?? this.availability,
        plantCareSkills: plantCareSkills ?? this.plantCareSkills,
        petCareSkills: petCareSkills ?? this.petCareSkills,
        verificationStatus: verificationStatus ?? this.verificationStatus,
        verificationNote: verificationNote ?? this.verificationNote,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'displayName': displayName,
        'email': email,
        'role': role.name,
        'salt': salt,
        'passwordHash': passwordHash,
        'photoUrl': photoUrl,
        'bio': bio,
        'neighbourhood': neighbourhood,
        'experience': experience,
        'availability': availability,
        'plantCareSkills': plantCareSkills,
        'petCareSkills': petCareSkills,
        'verificationStatus': verificationStatus.name,
        'verificationNote': verificationNote,
      };

  factory AuthAccount.fromJson(Map<String, dynamic> json) => AuthAccount(
        id: json['id'] as String,
        displayName: json['displayName'] as String,
        email: json['email'] as String,
        role: UserRole.values.byName(json['role'] as String? ?? 'both'),
        salt: json['salt'] as String,
        passwordHash: json['passwordHash'] as String,
        photoUrl: json['photoUrl'] as String? ?? '',
        bio: json['bio'] as String? ?? '',
        neighbourhood: json['neighbourhood'] as String? ?? '',
        experience: json['experience'] as String? ?? '',
        availability: json['availability'] as String? ?? '',
        plantCareSkills:
            List<String>.from(json['plantCareSkills'] ?? const []),
        petCareSkills: List<String>.from(json['petCareSkills'] ?? const []),
        verificationStatus: VerificationStatus.values.byName(
          json['verificationStatus'] as String? ?? 'unverified',
        ),
        verificationNote: json['verificationNote'] as String? ?? '',
      );
}

class AuthResult {
  final bool success;
  final String? error;
  final AuthAccount? account;

  const AuthResult.ok(this.account)
      : success = true,
        error = null;

  const AuthResult.fail(this.error)
      : success = false,
        account = null;
}

/// Local authentication service storing salted, stretched password hashes
/// in SharedPreferences. Never stores plaintext passwords.
class AuthService {
  static const _accountsKey = 'homesitter_auth_accounts_v1';
  static const _currentUserKey = 'homesitter_auth_current_user_v1';
  static const _iterations = 1024;

  static final Random _secureRandom = Random.secure();

  Future<AuthAccount?> loadCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final currentId = prefs.getString(_currentUserKey);
    if (currentId == null) return null;
    final accounts = await _loadAccounts(prefs);
    for (final account in accounts) {
      if (account.id == currentId) return account;
    }
    return null;
  }

  Future<AuthResult> signUp({
    required String displayName,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    final cleanName = displayName.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanName.isEmpty) {
      return const AuthResult.fail('Please enter your display name.');
    }
    if (!cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      return const AuthResult.fail('Please enter a valid email address.');
    }
    if (password.length < 8) {
      return const AuthResult.fail('Password must be at least 8 characters.');
    }

    final prefs = await SharedPreferences.getInstance();
    final accounts = await _loadAccounts(prefs);
    if (accounts.any((a) => a.email == cleanEmail)) {
      return const AuthResult.fail('An account with that email already exists.');
    }

    final salt = _generateSalt();
    final hash = _hashPassword(password, salt);
    final account = AuthAccount(
      id: 'acct-${DateTime.now().microsecondsSinceEpoch}',
      displayName: cleanName,
      email: cleanEmail,
      role: role,
      salt: salt,
      passwordHash: hash,
    );

    accounts.add(account);
    await _saveAccounts(prefs, accounts);
    await prefs.setString(_currentUserKey, account.id);
    return AuthResult.ok(account);
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || password.isEmpty) {
      return const AuthResult.fail('Email and password are required.');
    }

    final prefs = await SharedPreferences.getInstance();
    final accounts = await _loadAccounts(prefs);
    for (final account in accounts) {
      if (account.email == cleanEmail) {
        final candidateHash = _hashPassword(password, account.salt);
        if (_constantTimeEquals(candidateHash, account.passwordHash)) {
          await prefs.setString(_currentUserKey, account.id);
          return AuthResult.ok(account);
        }
        return const AuthResult.fail('Invalid email or password.');
      }
    }
    return const AuthResult.fail('Invalid email or password.');
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  Future<AuthResult> updateProfile(AuthAccount updated) async {
    if (updated.displayName.trim().isEmpty) {
      return const AuthResult.fail('Display name cannot be empty.');
    }

    final prefs = await SharedPreferences.getInstance();
    final accounts = await _loadAccounts(prefs);
    final index = accounts.indexWhere((a) => a.id == updated.id);
    if (index == -1) {
      return const AuthResult.fail('Account not found.');
    }

    final saved = updated.copyWith(displayName: updated.displayName.trim());
    accounts[index] = saved;
    await _saveAccounts(prefs, accounts);
    return AuthResult.ok(saved);
  }

  /// Submits a verification request without collecting government ID numbers.
  Future<AuthResult> requestVerification({
    required AuthAccount account,
    required String note,
  }) async {
    if (note.trim().isEmpty) {
      return const AuthResult.fail(
        'Please include a short neighbour reference or introduction note.',
      );
    }
    final updated = account.copyWith(
      verificationStatus: VerificationStatus.pending,
      verificationNote: note.trim(),
    );
    return updateProfile(updated);
  }

  /// Lists all accounts (admin only).
  Future<List<AuthAccount>> listPendingVerifications(AuthAccount actor) async {
    if (!actor.role.isAdmin) return const [];
    final prefs = await SharedPreferences.getInstance();
    final accounts = await _loadAccounts(prefs);
    return accounts
        .where((a) => a.verificationStatus == VerificationStatus.pending)
        .toList();
  }

  /// Approves or rejects a verification request. Only admins may call this.
  Future<AuthResult> reviewVerification({
    required AuthAccount actor,
    required String targetUserId,
    required bool approve,
  }) async {
    if (!actor.role.isAdmin) {
      return const AuthResult.fail('Only admins can approve verifications.');
    }
    final prefs = await SharedPreferences.getInstance();
    final accounts = await _loadAccounts(prefs);
    final index = accounts.indexWhere((a) => a.id == targetUserId);
    if (index == -1) {
      return const AuthResult.fail('Account not found.');
    }
    final updated = accounts[index].copyWith(
      verificationStatus:
          approve ? VerificationStatus.verified : VerificationStatus.unverified,
    );
    accounts[index] = updated;
    await _saveAccounts(prefs, accounts);
    return AuthResult.ok(updated);
  }

  Future<List<AuthAccount>> _loadAccounts(SharedPreferences prefs) async {
    final raw = prefs.getString(_accountsKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => AuthAccount.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveAccounts(
    SharedPreferences prefs,
    List<AuthAccount> accounts,
  ) async {
    await prefs.setString(
      _accountsKey,
      jsonEncode(accounts.map((a) => a.toJson()).toList()),
    );
  }

  String _generateSalt() {
    final bytes = List<int>.generate(16, (_) => _secureRandom.nextInt(256));
    return base64UrlEncode(bytes);
  }

  /// Pure-Dart salted iterated hash (FNV-1a 64-bit mixing stretched across
  /// rounds; replace with Argon2id/PBKDF2 from a server or audited crypto
  /// package when adding a backend).
  String _hashPassword(String password, String salt) {
    var state = utf8.encode('$salt:$password');
    var h1 = 0xcbf29ce484222325;
    var h2 = 0x84222325cbf29ce4;
    const prime = 0x100000001b3;
    const mask = 0xffffffffffffffff;

    for (var round = 0; round < _iterations; round++) {
      for (final b in state) {
        h1 = ((h1 ^ b) * prime) & mask;
        h2 = ((h2 ^ (b + round)) * prime) & mask;
      }
      state = utf8.encode('$h1:$h2:$salt:$round');
    }
    return '${h1.toRadixString(16).padLeft(16, '0')}${h2.toRadixString(16).padLeft(16, '0')}';
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
