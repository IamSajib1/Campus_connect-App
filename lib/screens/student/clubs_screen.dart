import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/club.dart';
import '../../services/club_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/club_card.dart';
import 'club_detail_screen.dart';

class ClubsScreen extends StatefulWidget {
  const ClubsScreen({super.key});

  @override
  State createState() => _ClubsScreenState();
}

class _ClubsScreenState extends State<ClubsScreen> {
  final ClubService _clubService = ClubService();
  final TextEditingController _searchController = TextEditingController();

  List _clubs = [];
  List _filteredClubs = [];
  bool _isLoading = true;

  String _selectedCategory = 'All';
  final List _categories = [
    'All',
    'Academic',
    'Sports',
    'Cultural',
    'Technical',
    'Social Service',
    'Arts',
    'Music',
    'Drama',
    'Literature',
    'Science',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    _loadClubs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future _loadClubs() async {
    try {
      final clubs = await _clubService.getAllClubs();
      setState(() {
        _clubs = clubs;
        _filteredClubs = clubs;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading clubs: $e')),
        );
      }
    }
  }

  void _filterClubs() {
    String searchTerm = _searchController.text.toLowerCase();
    setState(() {
      _filteredClubs = _clubs.where((club) {
        bool matchesSearch = club.name.toLowerCase().contains(searchTerm) ||
            (club.description?.toLowerCase().contains(searchTerm) ?? false);
        bool matchesCategory =
            _selectedCategory == 'All' || club.category == _selectedCategory;
        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  Future _joinClub(Club club) async {
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final currentUser = authService.currentUser;
      if (currentUser == null) return;
      await _clubService.joinClub(club.id, currentUser.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Joined ${club.name} successfully!')),
        );
        _loadClubs();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to join club: $e')),
        );
      }
    }
  }

  Future _leaveClub(Club club) async {
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final currentUser = authService.currentUser;
      if (currentUser == null) return;
      await _clubService.leaveClub(club.id, currentUser.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Left ${club.name}')),
        );
        _loadClubs();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to leave club: $e')),
        );
      }
    }
  }

  bool _isUserMember(Club club) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final currentUser = authService.currentUser;
    return currentUser?.joinedClubs.contains(club.id) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clubs'),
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
                    hintText: 'Search clubs...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onChanged: (_) => _filterClubs(),
                ),
                const SizedBox(height: 12),
                // Category Filter
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final isSelected = _selectedCategory == category;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(category),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategory = category;
                            });
                            _filterClubs();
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
          // Clubs List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
              onRefresh: _loadClubs,
              child: _filteredClubs.isEmpty
                  ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.group_off, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('No clubs found'),
                    Text('Try adjusting your search or filters',
                        style: TextStyle(color: Colors.grey)),
                  ],
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _filteredClubs.length,
                itemBuilder: (context, index) {
                  final club = _filteredClubs[index];
                  final isMember = _isUserMember(club);
                  return ClubCard(
                    club: club,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ClubDetailScreen(club: club),
                        ),
                      );
                    },
                    trailing: ElevatedButton(
                      onPressed: () {
                        if (isMember) {
                          _leaveClub(club);
                        } else {
                          _joinClub(club);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isMember
                            ? Colors.red.shade400
                            : Colors.blue.shade600,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(80, 32),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        isMember ? 'Leave' : 'Join',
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
