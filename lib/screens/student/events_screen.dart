import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/event.dart';
import '../../services/event_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/event_card.dart';
import 'event_detail_screen.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final EventService _eventService = EventService();
  final TextEditingController _searchController = TextEditingController();

  List _events = [];
  List _filteredEvents = [];
  bool _isLoading = true;

  String _selectedFilter = 'All';
  final List _filters = ['All', 'Upcoming', 'My Events', 'Past'];

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future _loadEvents() async {
    try {
      final events = await _eventService.getAllEvents();
      setState(() {
        _events = events;
        _filteredEvents = events;
        _isLoading = false;
      });
      _filterEvents();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading events: $e')),
        );
      }
    }
  }

  void _filterEvents() {
    String searchTerm = _searchController.text.toLowerCase();
    final authService = Provider.of<AuthService>(context, listen: false);
    final currentUser = authService.currentUser;

    setState(() {
      _filteredEvents = _events.where((event) {
        bool matchesSearch = event.title.toLowerCase().contains(searchTerm) ||
            (event.description?.toLowerCase().contains(searchTerm) ?? false) ||
            (event.location?.toLowerCase().contains(searchTerm) ?? false);

        bool matchesFilter = true;
        switch (_selectedFilter) {
          case 'All':
            matchesFilter = true;
            break;
          case 'Upcoming':
            matchesFilter = event.date.isAfter(DateTime.now());
            break;
          case 'My Events':
            matchesFilter = currentUser?.registeredEvents.contains(event.id) ?? false;
            break;
          case 'Past':
            matchesFilter = event.date.isBefore(DateTime.now());
            break;
        }
        return matchesSearch && matchesFilter;
      }).toList();

      _filteredEvents.sort((a, b) => a.date.compareTo(b.date));
    });
  }

  Future _registerForEvent(Event event) async {
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final currentUser = authService.currentUser;
      if (currentUser == null) return;

      await _eventService.registerForEvent(event.id, currentUser.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registered for ${event.title}!')),
        );
        _loadEvents();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to register: $e')),
        );
      }
    }
  }

  Future _unregisterFromEvent(Event event) async {
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final currentUser = authService.currentUser;
      if (currentUser == null) return;

      await _eventService.unregisterFromEvent(event.id, currentUser.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unregistered from ${event.title}')),
        );
        _loadEvents();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to unregister: $e')),
        );
      }
    }
  }

  bool _isUserRegistered(Event event) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final currentUser = authService.currentUser;
    return currentUser?.registeredEvents.contains(event.id) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Events'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search and Filter Section
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade50,
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search events...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(25)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onChanged: (_) => _filterEvents(),
                ),
                const SizedBox(height: 12),
                // Filter Chips
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _filters.length,
                    itemBuilder: (context, index) {
                      final filter = _filters[index];
                      final isSelected = _selectedFilter == filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(filter),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedFilter = filter;
                            });
                            _filterEvents();
                          },
                          selectedColor: Colors.blue.shade100,
                          checkmarkColor: Colors.blue.shade600,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          // Events List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
              onRefresh: _loadEvents,
              child: _filteredEvents.isEmpty
                  ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.event_busy, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('No events found'),
                    Text('Try adjusting your search or filters',
                        style: TextStyle(color: Colors.grey)),
                  ],
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _filteredEvents.length,
                itemBuilder: (context, index) {
                  final event = _filteredEvents[index];
                  final isRegistered = _isUserRegistered(event);
                  final isPastEvent = event.date.isBefore(DateTime.now());

                  return EventCard(
                    event: event,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                EventDetailScreen(event: event)),
                      );
                    },
                    trailing: isPastEvent
                        ? null
                        : ElevatedButton(
                      onPressed: () {
                        if (isRegistered) {
                          _unregisterFromEvent(event);
                        } else {
                          _registerForEvent(event);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isRegistered
                            ? Colors.red.shade400
                            : Colors.green.shade600,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(80, 32),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        isRegistered ? 'Unregister' : 'Register',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
