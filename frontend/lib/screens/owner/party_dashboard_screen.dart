import 'package:flutter/material.dart';
import '../../models/party.dart';
import '../../providers/party_provider.dart';
import '../../providers/guest_provider.dart';
import '../../providers/photo_provider.dart';
import 'package:provider/provider.dart';
import '../shared/gallery_screen.dart';
import '../shared/guest_list_screen.dart';
import '../../widgets/countdown_timer.dart';

class PartyDashboardScreen extends StatefulWidget {
  final Party party;

  const PartyDashboardScreen({Key? key, required this.party}) : super(key: key);

  @override
  State<PartyDashboardScreen> createState() => _PartyDashboardScreenState();
}

class _PartyDashboardScreenState extends State<PartyDashboardScreen> {
  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final guestProvider = Provider.of<GuestProvider>(context, listen: false);
    final photoProvider = Provider.of<PhotoProvider>(context, listen: false);
    
    await guestProvider.fetchGuests(widget.party.id!);
    await photoProvider.fetchPhotos(widget.party.id!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.party.name} Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardData,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboardData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Party Info Card
              _buildPartyInfoCard(),
              const SizedBox(height: 20),
              
              // Countdown Timer
              _buildCountdownSection(),
              const SizedBox(height: 20),
              
              // Statistics Cards
              _buildStatisticsRow(),
              const SizedBox(height: 20),
              
              // Quick Actions
              _buildQuickActions(),
              const SizedBox(height: 20),
              
              // Recent Photos Preview
              _buildRecentPhotosSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPartyInfoCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.celebration, size: 32, color: Colors.purple),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.party.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Host: ${widget.party.hostName}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Event Date: ${_formatDate(widget.party.eventDate)}',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCountdownSection() {
    return Card(
      elevation: 4,
      color: Colors.purple.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Time Until Photo Reveal',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            CountdownTimer(
              partyId: widget.party.id!,
              targetTime: widget.party.eventDate,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsRow() {
    return Consumer2<GuestProvider, PhotoProvider>(
      builder: (context, guestProvider, photoProvider, child) {
        final guestCount = guestProvider.guests.length;
        final photoCount = photoProvider.photos.length;
        
        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Guests',
                guestCount.toString(),
                Icons.people,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Photos',
                photoCount.toString(),
                Icons.photo_library,
                Colors.green,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GuestListScreen(partyId: widget.party.id!),
                    ),
                  );
                },
                icon: const Icon(Icons.people),
                label: const Text('View Guests'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GalleryScreen(partyId: widget.party.id!),
                    ),
                  );
                },
                icon: const Icon(Icons.photo_album),
                label: const Text('View Gallery'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentPhotosSection() {
    return Consumer<PhotoProvider>(
      builder: (context, photoProvider, child) {
        final recentPhotos = photoProvider.photos.take(6).toList();
        
        if (recentPhotos.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.photo_library_outlined, 
                         size: 64, 
                         color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'No photos yet',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Photos',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => GalleryScreen(partyId: widget.party.id!),
                      ),
                    );
                  },
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: recentPhotos.length,
              itemBuilder: (context, index) {
                final photo = recentPhotos[index];
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    photo.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.broken_image),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
