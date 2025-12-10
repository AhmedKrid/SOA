import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/party.dart';
import '../../providers/photo_provider.dart';
import '../../providers/guest_provider.dart';
import '../../services/storage_service.dart';
import '../../utils/date_formatter.dart';
import '../guest/camera_screen.dart';
import 'gallery_screen.dart';
import 'guest_list_screen.dart';

class PartyDetailsScreen extends StatefulWidget {
  final Party party;

  const PartyDetailsScreen({super.key, required this.party});

  @override
  State<PartyDetailsScreen> createState() => _PartyDetailsScreenState();
}

class _PartyDetailsScreenState extends State<PartyDetailsScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final photoProvider = Provider.of<PhotoProvider>(context, listen: false);
    await photoProvider.loadPhotosByParty(widget.party.id!);
  }

  Future<void> _openCamera() async {
    final guestId = StorageService.getGuestId();
    if (guestId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Guest ID not found')),
      );
      return;
    }

    // Get guest name from provider
    final guestProvider = Provider.of<GuestProvider>(context, listen: false);
    final guest = guestProvider.currentGuest;
    final guestName = guest?.name ?? 'Guest';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CameraScreen(
          partyId: widget.party.id!,
          guestId: guestId,
          guestName: guestName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.party.name),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildOverviewTab(),
          GalleryScreen(partyId: widget.party.id!),
          GuestListScreen(partyId: widget.party.id!),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.info),
            label: 'Overview',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.photo_library),
            label: 'Photos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Guests',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCamera,
        child: const Icon(Icons.camera_alt),
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.party.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (widget.party.description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(widget.party.description),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Start Time'),
              subtitle: Text(
                DateFormatter.formatDateTime(widget.party.startTime),
              ),
            ),
          ),
          if (widget.party.endTime != null) ...[
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('End Time'),
                subtitle: Text(
                  DateFormatter.formatDateTime(widget.party.endTime!),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Consumer<PhotoProvider>(
            builder: (context, photoProvider, child) {
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('Photos'),
                  subtitle: Text('${photoProvider.photos.length} photos'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

