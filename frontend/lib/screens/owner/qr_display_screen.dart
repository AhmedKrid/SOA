import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/party_provider.dart';
import '../../widgets/qr_code_widget.dart';
import '../shared/party_details_screen.dart';

class QRDisplayScreen extends StatelessWidget {
  const QRDisplayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PartyProvider>(
      builder: (context, partyProvider, child) {
        final party = partyProvider.currentParty;
        if (party == null) {
          return const Scaffold(
            body: Center(child: Text('Party not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Party QR Code'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Text(
                  'Share this QR code with your guests',
                  style: TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                if (party.qrCode != null)
                  QRCodeWidget(
                    data: party.qrCode!,
                    size: 250,
                  )
                else
                  const Text('QR code not available'),
                const SizedBox(height: 32),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.info),
                    title: const Text('Party Name'),
                    subtitle: Text(party.name),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PartyDetailsScreen(party: party),
                      ),
                    );
                  },
                  child: const Text('Go to Party'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
