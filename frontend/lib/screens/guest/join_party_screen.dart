import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/party_provider.dart';
import '../../providers/guest_provider.dart';
import '../../models/guest.dart';
import '../shared/party_details_screen.dart';

class JoinPartyScreen extends StatefulWidget {
  final String partyId;

  const JoinPartyScreen({super.key, required this.partyId});

  @override
  State<JoinPartyScreen> createState() => _JoinPartyScreenState();
}

class _JoinPartyScreenState extends State<JoinPartyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadParty();
  }

  Future<void> _loadParty() async {
    final partyProvider = Provider.of<PartyProvider>(context, listen: false);
    await partyProvider.loadPartyById(widget.partyId);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _joinParty() async {
    if (!_formKey.currentState!.validate()) return;

    final guest = Guest(
      partyId: widget.partyId,
      name: _nameController.text,
      email: _emailController.text.isNotEmpty ? _emailController.text : null,
    );

    final guestProvider = Provider.of<GuestProvider>(context, listen: false);
    final success = await guestProvider.joinParty(widget.partyId, guest);

    if (success && mounted) {
      final partyProvider = Provider.of<PartyProvider>(context, listen: false);
      final party = partyProvider.currentParty;
      if (party != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => PartyDetailsScreen(party: party),
          ),
        );
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(guestProvider.error ?? 'Failed to join party'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Join Party'),
      ),
      body: Consumer<PartyProvider>(
        builder: (context, partyProvider, child) {
          if (partyProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final party = partyProvider.currentParty;
          if (party == null) {
            return const Center(child: Text('Party not found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            party.name,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          if (party.description.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(party.description),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Your Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email (Optional)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 32),
                  Consumer<GuestProvider>(
                    builder: (context, guestProvider, child) {
                      if (guestProvider.isLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return ElevatedButton(
                        onPressed: _joinParty,
                        child: const Text('Join Party'),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
