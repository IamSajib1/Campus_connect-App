import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/club.dart';

class ClubService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get all approved clubs
  Future<List<Club>> getAllClubs({String? universityId}) async {
    try {
      var query = _supabase
          .from('clubs')
          .select()
          .eq('is_approved', true);

      if (universityId != null) {
        query = query.eq('university_id', universityId);
      }

      final response = await query;
      return response.map<Club>((data) => Club.fromMap(data)).toList();
    } catch (e) {
      throw Exception('Failed to fetch clubs: \$e');
    }
  }

  // Get club by ID
  Future<Club?> getClubById(String clubId) async {
    try {
      final response = await _supabase
          .from('clubs')
          .select()
          .eq('id', clubId)
          .single();

      return Club.fromMap(response);
    } catch (e) {
      return null;
    }
  }

  // Create club
  Future<Club> createClub(Club club) async {
    try {
      final response = await _supabase
          .from('clubs')
          .insert(club.toMap())
          .select()
          .single();

      return Club.fromMap(response);
    } catch (e) {
      throw Exception('Failed to create club: \$e');
    }
  }

  // Join club
  Future<void> joinClub(String clubId, String userId) async {
    try {
      final club = await getClubById(clubId);
      if (club == null) throw Exception('Club not found');

      final updatedMembers = List<String>.from(club.members);
      if (!updatedMembers.contains(userId)) {
        updatedMembers.add(userId);

        await _supabase
            .from('clubs')
            .update({'members': updatedMembers})
            .eq('id', clubId);

        // Update user's joined_clubs
        final user = await _supabase
            .from('users')
            .select('joined_clubs')
            .eq('id', userId)
            .single();

        final joinedClubs = List<String>.from(user['joined_clubs'] ?? []);
        if (!joinedClubs.contains(clubId)) {
          joinedClubs.add(clubId);
          await _supabase
              .from('users')
              .update({'joined_clubs': joinedClubs})
              .eq('id', userId);
        }
      }
    } catch (e) {
      throw Exception('Failed to join club: \$e');
    }
  }

  // Leave club
  Future<void> leaveClub(String clubId, String userId) async {
    try {
      final club = await getClubById(clubId);
      if (club == null) throw Exception('Club not found');

      final updatedMembers = List<String>.from(club.members);
      updatedMembers.remove(userId);

      await _supabase
          .from('clubs')
          .update({'members': updatedMembers})
          .eq('id', clubId);

      // Update user's joined_clubs
      final user = await _supabase
          .from('users')
          .select('joined_clubs')
          .eq('id', userId)
          .single();

      final joinedClubs = List<String>.from(user['joined_clubs'] ?? []);
      joinedClubs.remove(clubId);
      await _supabase
          .from('users')
          .update({'joined_clubs': joinedClubs})
          .eq('id', userId);
    } catch (e) {
      throw Exception('Failed to leave club: \$e');
    }
  }

  // Search clubs
  Future<List<Club>> searchClubs(String searchTerm) async {
    try {
      final response = await _supabase
          .from('clubs')
          .select()
          .ilike('name', '%\$searchTerm%')
          .eq('is_approved', true);

      return response.map<Club>((data) => Club.fromMap(data)).toList();
    } catch (e) {
      throw Exception('Failed to search clubs: \$e');
    }
  }
}
