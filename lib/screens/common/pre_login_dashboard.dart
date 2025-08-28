import 'package:flutter/material.dart';
import '../../models/club.dart';
import '../../models/event.dart';
import '../../services/club_service.dart';
import '../../services/event_service.dart';
import '../../widgets/club_card.dart';
import '../../widgets/event_card.dart';
import '../auth/login_screen.dart';

class PreLoginDashboard extends StatefulWidget {
  const PreLoginDashboard({super.key});

  @override
  State<PreLoginDashboard> createState() => _PreLoginDashboardState();
}

class _PreLoginDashboardState extends State<PreLoginDashboard> {
  final ClubService _clubService = ClubService();
  final EventService _eventService = EventService();

  List<Club> _featuredClubs = [];
  List<Event> _upcomingEvents = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final clubs = await _clubService.getAllClubs();
      final events = await _eventService.getAllEvents();

      setState(() {
        _featuredClubs = clubs.take(6).toList();
        _upcomingEvents = events.take(6).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final featuredCardWidth = screenWidth * 0.7;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: screenWidth * 0.56,
            floating: false,
            pinned: true,
            backgroundColor: Colors.blue.shade600,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Campus Connect',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.blue.shade400, Colors.blue.shade800],
                  ),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 50),
                      Icon(
                        Icons.school,
                        size: 60,
                        color: Colors.white,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Discover Campus Life',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
                child: const Text(
                  'Login',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          if (_isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Featured Clubs Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Featured Clubs',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: _showLoginDialog,
                          child: const Text('View All'),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    if (_featuredClubs.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Center(
                            child: Text('No clubs available'),
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        height: featuredCardWidth * 0.6,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _featuredClubs.length,
                          itemBuilder: (context, index) {
                            final club = _featuredClubs[index];
                            // Clone club with empty members to avoid displaying member counts
                            final clubWithoutMembers = Club(
                              id: club.id,
                              name: club.name,
                              description: club.description,
                              category: club.category,
                              universityId: club.universityId,
                              isApproved: club.isApproved,
                              createdAt: club.createdAt,
                              members: [],
                              admins: club.admins,
                              announcements: club.announcements,
                            );
                            return Container(
                              width: featuredCardWidth,
                              margin: EdgeInsets.only(
                                right: index == _featuredClubs.length - 1 ? 0 : 16,
                              ),
                              child: ClubCard(
                                club: clubWithoutMembers,
                                onTap: _showLoginDialog,
                              ),
                            );
                          },
                        ),
                      ),

                    const SizedBox(height: 32),

                    // Upcoming Events Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Upcoming Events',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: _showLoginDialog,
                          child: const Text('View All'),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    if (_upcomingEvents.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Center(
                            child: Text('No events available'),
                          ),
                        ),
                      )
                    else
                      Column(
                        children: _upcomingEvents.map((event) {
                          final eventWithoutAttendees = Event(
                            id: event.id,
                            title: event.title,
                            date: event.date,
                            location: event.location,
                            capacity: event.capacity,
                            description: event.description,
                            clubId: event.clubId,
                            isApproved: event.isApproved,
                            createdAt: event.createdAt,
                            attendees: [],
                            ratings: event.ratings,
                            reviews: event.reviews,
                            images: event.images,
                            documents: event.documents,
                          );
                          return EventCard(
                            event: eventWithoutAttendees,
                            onTap: _showLoginDialog,
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showLoginDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Login Required'),
        content: const Text('Please login to interact with clubs and events.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
            child: const Text('Login'),
          ),
        ],
      ),
    );
  }
}
