import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user.dart' as UserModel;

class AuthService extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  UserModel.User? _currentUser;

  UserModel.User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  /// Signup
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required String role,
    String? universityId,
  }) async {
    User? authUser;
    try {
      debugPrint('🔄 Signing up user: $email');

      // Step 1: Create auth account
      final authResponse = await _supabase.auth.signUp(email: email, password: password);
      authUser = authResponse.user;
      if (authUser == null) throw Exception('Failed to create auth account.');

      debugPrint('✅ Auth account created: ${authUser.id}');

      // Step 2: Insert into users table
      final userData = {
        'id': authUser.id,
        'email': email,
        'name': name.trim(),
        'role': role,
        'university_id': universityId,
      };

      debugPrint('📝 Inserting into users table: $userData');

      final insertedUser = await _supabase.from('users').insert(userData).select().single();
      debugPrint('✅ User inserted: $insertedUser');

      // Step 3: Load current user
      await _loadCurrentUser(authUser.id);
    } catch (e) {
      debugPrint('❌ Signup error: $e');
      if (authUser != null) {
        debugPrint('❌ Deleting auth user due to database insert failure: ${authUser.id}');
        try {
          await _supabase.auth.admin.deleteUser(authUser.id);
          debugPrint('✅ Auth user deleted successfully.');
        } catch (deleteError) {
          debugPrint('❌ Failed to delete auth user: $deleteError');
        }
      }
      throw Exception(_parseErrorMessage(e.toString()));
    }
  }

  /// Signin
  Future<void> signIn({required String email, required String password}) async {
    try {
      debugPrint('🔄 Signing in: $email');

      final response = await _supabase.auth.signInWithPassword(email: email, password: password);
      final authUser = response.user;

      if (authUser == null) throw Exception('Invalid credentials.');
      debugPrint('✅ Login successful: ${authUser.id}');

      await _loadCurrentUser(authUser.id);
    } catch (e) {
      debugPrint('❌ Signin error: $e');
      throw Exception(_parseErrorMessage(e.toString()));
    }
  }

  /// Signout
  Future<void> signOut() async {
    try {
      debugPrint('🔄 Signing out');
      await _supabase.auth.signOut();
      _currentUser = null;
      notifyListeners();
      debugPrint('✅ Signed out');
    } catch (e) {
      debugPrint('❌ Signout error: $e');
      _currentUser = null;
      notifyListeners();
      throw Exception('Signout failed: ${e.toString()}');
    }
  }

  /// Load current user from `users` table
  Future<void> _loadCurrentUser(String userId) async {
    try {
      debugPrint('🔄 Loading user from users table for userId: $userId');
      final response = await _supabase.from('users').select().eq('id', userId);

      // Check if the response is a list and not empty
      if (response is List && response.isNotEmpty) {
        final userData = response.first;
        if (userData is Map<String, dynamic>) {
          try {
            _currentUser = UserModel.User.fromMap(userData);
            debugPrint('✅ Current user set: ${_currentUser?.name ?? "No name found"}');
          } catch (e) {
            debugPrint('❌ Error parsing user data: $e');
            _currentUser = null;
          }
        } else {
          _currentUser = null;
          debugPrint('⚠️ User data found but not a valid map.');
        }
      } else {
        _currentUser = null;
        debugPrint('⚠️ No user found in DB for id: $userId');
      }
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Load current user error: $e');
      _currentUser = null;
      notifyListeners();
    }
  }

  /// Update profile
  Future<void> updateProfile({String? name, String? universityId}) async {
    if (_currentUser == null) throw Exception('No user logged in.');
    try {
      debugPrint('🔄 Updating profile for ${_currentUser!.id}');
      final updateData = <String, dynamic>{};
      if (name != null) updateData['name'] = name.trim();
      if (universityId != null) updateData['university_id'] = universityId;
      if (updateData.isEmpty) return;

      await _supabase.from('users').update(updateData).eq('id', _currentUser!.id);

      await _loadCurrentUser(_currentUser!.id);
      debugPrint('✅ Profile updated');
    } catch (e) {
      debugPrint('❌ Update profile error: $e');
      throw Exception('Profile update failed: ${e.toString()}');
    }
  }

  /// Update user password
  Future<void> updatePassword(String newPassword) async {
    if (_currentUser == null) {
      throw Exception('User not authenticated.');
    }
    try {
      debugPrint('🔄 Updating password for ${_currentUser!.id}');
      final response = await _supabase.auth.updateUser(UserAttributes(
        password: newPassword,
      ));
      if (response.user == null) {
        throw Exception('Password update failed.');
      }
      debugPrint('✅ Password updated successfully');
    } catch (e) {
      debugPrint('❌ Update password error: $e');
      throw Exception(_parseErrorMessage(e.toString()));
    }
  }

  /// Initialize AuthService (load current user if session exists)
  Future<void> initialize() async {
    try {
      debugPrint('🔄 Initializing AuthService...');
      final session = _supabase.auth.currentSession;
      if (session?.user != null) await _loadCurrentUser(session!.user.id);
      debugPrint('✅ Initialization complete');
    } catch (e) {
      debugPrint('⚠️ Initialization error: $e');
    }
  }

  /// Parse Supabase/Postgres error messages
  String _parseErrorMessage(String error) {
    final e = error.toLowerCase();
    if (e.contains('duplicate key value')) return 'Email already exists.';
    if (e.contains('check constraint')) return 'Invalid role.';
    if (e.contains('foreign key')) return 'Invalid university.';
    if (e.contains('null value')) return 'Missing required fields.';
    if (e.contains('invalid syntax')) return 'Invalid data entered.';
    if (e.contains('email not confirmed')) return 'Please check your email to confirm your account before logging in.';
    if (e.contains('invalid login credentials')) return 'Invalid email or password.';
    if (e.contains('user not found')) return 'User not found.';
    if (e.contains('not a valid password')) return 'Password must be at least 6 characters long.';
    return 'An unexpected error occurred. Please try again.';
  }
}
