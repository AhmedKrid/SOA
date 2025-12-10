import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/guest_provider.dart';
import '../../widgets/guest_avatar.dart';
import '../../widgets/loading_indicator.dart';
import '../../utils/date_formatter.dart';

class GuestListScreen extends StatefulWidget {
  final String partyId;

  const GuestListScreen({super.key, required this.partyId});

  @override
  State<GuestListScreen> createState() => _GuestListScreenState();
}

class _GuestListScreenState extends State<GuestListScreen> {
  @override
  void initState() {
    super.initState();
    _loadGuests();
  }

  Future<void> _loadGuests() async {
    final guestProvider = Provider.of<GuestProvider>(context, listen: false);
    await guestProvider.loadGuestsByParty(widget.partyId);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GuestProvider>(
      builder: (context, guestProvider, child) {
        if (guestProvider.isLoading) {
          return const LoadingIndicator(message: 'Loading guests...');
        }

        if (guestProvider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(guestProvider.error!),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadGuests,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (guestProvider.guests.isEmpty) {
          return const Center(
            child: Text('No guests yet'),
          );
        }

        return RefreshIndicator(
          onRefresh: _loadGuests,
          child: ListView.builder(
            itemCount: guestProvider.guests.length,
            itemBuilder: (context, index) {
              final guest = guestProvider.guests[index];
              return ListTile(
                leading: GuestAvatar(
                  name: guest.name,
                  avatarUrl: guest.avatarUrl,
                  isOwner: guest.isOwner ?? false,
                ),
                title: Text(guest.name),
                subtitle: guest.joinedAt != null
                    ? Text(
                        'Joined ${DateFormatter.formatRelativeTime(guest.joinedAt!)}',
                      )
                    : null,
                trailing: guest.isOwner == true
                    ? const Chip(
                        label: Text('Owner'),
                        labelStyle: TextStyle(fontSize: 12),
                      )
                    : null,
              );
            },
          ),
        );
      },
    );
  }
}

