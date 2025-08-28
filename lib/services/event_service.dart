import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/event.dart';

class EventService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get all approved events
  Future<List<Event>> getAllEvents({String? universityId}) async {
    try {
      var query = _supabase
          .from('events')
          .select()
          .eq('is_approved', true)
          .gte('date', DateTime.now().toIso8601String());

      final response = await query.order('date');
      return response.map<Event>((data) => Event.fromMap(data)).toList();
    } catch (e) {
      throw Exception('Failed to fetch events: \$e');
    }
  }

  // Get event by ID
  Future<Event?> getEventById(String eventId) async {
    try {
      final response = await _supabase
          .from('events')
          .select()
          .eq('id', eventId)
          .single();

      return Event.fromMap(response);
    } catch (e) {
      return null;
    }
  }

  // Create event
  Future<Event> createEvent(Event event) async {
    try {
      final response = await _supabase
          .from('events')
          .insert(event.toMap())
          .select()
          .single();

      return Event.fromMap(response);
    } catch (e) {
      throw Exception('Failed to create event: \$e');
    }
  }

  // Register for event
  Future<void> registerForEvent(String eventId, String userId) async {
    try {
      final event = await getEventById(eventId);
      if (event == null) throw Exception('Event not found');

      final updatedAttendees = List<String>.from(event.attendees);
      if (!updatedAttendees.contains(userId)) {
        updatedAttendees.add(userId);

        await _supabase
            .from('events')
            .update({'attendees': updatedAttendees})
            .eq('id', eventId);

        // Update user's registered_events
        final user = await _supabase
            .from('users')
            .select('registered_events')
            .eq('id', userId)
            .single();

        final registeredEvents = List<String>.from(user['registered_events'] ?? []);
        if (!registeredEvents.contains(eventId)) {
          registeredEvents.add(eventId);
          await _supabase
              .from('users')
              .update({'registered_events': registeredEvents})
              .eq('id', userId);
        }
      }
    } catch (e) {
      throw Exception('Failed to register for event: \$e');
    }
  }

  // Unregister from event
  Future<void> unregisterFromEvent(String eventId, String userId) async {
    try {
      final event = await getEventById(eventId);
      if (event == null) throw Exception('Event not found');

      final updatedAttendees = List<String>.from(event.attendees);
      updatedAttendees.remove(userId);

      await _supabase
          .from('events')
          .update({'attendees': updatedAttendees})
          .eq('id', eventId);

      // Update user's registered_events
      final user = await _supabase
          .from('users')
          .select('registered_events')
          .eq('id', userId)
          .single();

      final registeredEvents = List<String>.from(user['registered_events'] ?? []);
      registeredEvents.remove(eventId);
      await _supabase
          .from('users')
          .update({'registered_events': registeredEvents})
          .eq('id', userId);
    } catch (e) {
      throw Exception('Failed to unregister from event: \$e');
    }
  }

  // Get events by club
  Future<List<Event>> getEventsByClub(String clubId) async {
    try {
      final response = await _supabase
          .from('events')
          .select()
          .eq('club_id', clubId)
          .eq('is_approved', true)
          .order('date');

      return response.map<Event>((data) => Event.fromMap(data)).toList();
    } catch (e) {
      throw Exception('Failed to fetch club events: \$e');
    }
  }
}
