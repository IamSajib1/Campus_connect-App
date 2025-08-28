import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/club.dart';
import '../../models/event.dart';
import '../../models/user.dart';
import '../../services/auth_service.dart';
import '../../services/club_service.dart';
import '../../services/event_service.dart';
import '../../screens/student/clubs_screen.dart';
import '../../screens/student/events_screen.dart';
import '../../screens/student/profile_screen.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  final ClubService _clubService = ClubService();
  final EventService _eventService = EventService();

  List<Club> _joinedClubs = [];
  List<Club> _allClubs = [];
  List<Event> _registeredEvents = [];
  List<Event> _allEvents = [];
  bool _isLoading = true;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final auth = Provider.of<AuthService>(context, listen: false);
      final user = auth.currentUser;

      if (user != null) {
        final allClubs = await _clubService.getAllClubs();
        final allEvents = await _eventService.getAllEvents();

        final joined = allClubs.where((c) => c.members.contains(user.id)).toList();
        final registered = allEvents.where((e) => e.attendees.contains(user.id)).toList();

        if (mounted) {
          setState(() {
            _allClubs = allClubs;
            _joinedClubs = joined;
            _allEvents = allEvents;
            _registeredEvents = registered;
            _isLoading = false;
          });
        }
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  Future<void> _enrollInClub(Club club) async {
    final auth = Provider.of<AuthService>(context, listen: false);
    final user = auth.currentUser;
    if (user == null) return;

    if (_clubService.joinClub != null) {
      await _clubService.joinClub(club.id, user.id);
    }
    await _loadData();
  }

  Future<void> _enrollInEvent(Event event) async {
    final auth = Provider.of<AuthService>(context, listen: false);
    final user = auth.currentUser;
    if (user == null) return;

    await _eventService.registerForEvent(event.id, user.id);
    await _loadData();
  }

  Future<void> _leaveEvent(Event event) async {
    final auth = Provider.of<AuthService>(context, listen: false);
    final user = auth.currentUser;
    if (user == null) return;

    await _eventService.unregisterFromEvent(event.id, user.id);
    await _loadData();
  }

  Widget _statCard(int count, String label, IconData icon, Color color) {
    return Expanded(
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 22),
          child: Column(
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 10),
              Text("$count",
                  style: TextStyle(
                      fontSize: 28, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHomeScreen() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    final User? user = Provider.of<AuthService>(context).currentUser;

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(
                colors: [Colors.indigo.shade800, Colors.purple.shade500],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                    color: Colors.indigo.shade100.withOpacity(0.5),
                    blurRadius: 12,
                    spreadRadius: 2),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Welcome, ${user?.name ?? 'User'}! 👋",
                          style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      const SizedBox(height: 8),
                      Text("${user?.email ?? 'Email Unknown'}",
                          style: const TextStyle(fontSize: 16, color: Colors.white70)),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: _loadData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    side: const BorderSide(color: Colors.white70),
                    foregroundColor: Colors.white70,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text("REFRESH"),
                )
              ],
            ),
          ),
          const SizedBox(height: 26),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _statCard(_joinedClubs.length, "My Clubs", Icons.group, Colors.indigo.shade400),
              _statCard(_registeredEvents.length, "Registered Events", Icons.event, Colors.pink.shade400),
              _statCard(_allClubs.length, "Available Clubs", Icons.group_work, Colors.teal.shade400),
              _statCard(_allEvents.length, "Available Events", Icons.event_available, Colors.cyan.shade400),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [Icons.home, Icons.group, Icons.event, Icons.person];
    final labels = ['Home', 'Clubs', 'Events', 'Profile'];
    final screens = [
      _buildHomeScreen(),
      const ClubsScreen(),
      const EventsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('UniConnect - Clubs & Events'),
        backgroundColor: Colors.blue.shade700,
        actions: [
          TextButton(
            onPressed: () async {
              final auth = Provider.of<AuthService>(context, listen: false);
              await auth.signOut();
              if (mounted) {
                Navigator.of(context)
                    .pushNamedAndRemoveUntil('/prelogin', (route) => false);
              }
            },
            child: const Text('LOGOUT', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.blue.shade700,
        unselectedItemColor: Colors.grey.shade400,
        items: List.generate(
          tabs.length,
              (index) => BottomNavigationBarItem(icon: Icon(tabs[index]), label: labels[index]),
        ),
      ),
    );
  }
}
