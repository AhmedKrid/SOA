import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/party_provider.dart';
import '../../models/party.dart';
import '../../services/soap_service.dart';
import 'qr_display_screen.dart';

class CreatePartyScreen extends StatefulWidget {
  const CreatePartyScreen({super.key});

  @override
  State<CreatePartyScreen> createState() => _CreatePartyScreenState();
}

class _CreatePartyScreenState extends State<CreatePartyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime? _startTime;
  DateTime? _endTime;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectStartTime() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (time != null && mounted) {
        setState(() {
          _startTime = DateTime(
            picked.year,
            picked.month,
            picked.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _selectEndTime() async {
    if (_startTime == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select start time first')),
        );
      }
      return;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startTime!,
      firstDate: _startTime!,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (time != null && mounted) {
        setState(() {
          _endTime = DateTime(
            picked.year,
            picked.month,
            picked.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _createParty() async {
    if (!_formKey.currentState!.validate()) return;
    if (_startTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select start time')),
      );
      return;
    }

    final party = Party(
      name: _nameController.text,
      description: _descriptionController.text,
      startTime: _startTime!,
      endTime: _endTime,
    );

    final partyProvider = Provider.of<PartyProvider>(context, listen: false);
    final success = await partyProvider.createParty(party);

    if (success && mounted) {
      final createdParty = partyProvider.currentParty;
      if (createdParty != null && createdParty.id != null) {
        // Generate QR code
        try {
          final qrCode = await SoapService.generateQRCode(createdParty.id!);
          final partyWithQR = createdParty.copyWith(qrCode: qrCode);
          await partyProvider.updateParty(partyWithQR);

          // Navigate to QR display screen
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const QRDisplayScreen(),
              ),
            );
          }
        } catch (e) {
          // Continue even if QR generation fails
          if (mounted) {
            Navigator.pop(context);
          }
        }
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(partyProvider.error ?? 'Failed to create party')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Party'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Party Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter party name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Start Time'),
                subtitle: Text(
                  _startTime != null
                      ? '${_startTime!.toLocal()}'
                      : 'Not selected',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: _selectStartTime,
              ),
              const SizedBox(height: 8),
              ListTile(
                title: const Text('End Time (Optional)'),
                subtitle: Text(
                  _endTime != null ? '${_endTime!.toLocal()}' : 'Not selected',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: _selectEndTime,
              ),
              const SizedBox(height: 32),
              Consumer<PartyProvider>(
                builder: (context, partyProvider, child) {
                  if (partyProvider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return ElevatedButton(
                    onPressed: _createParty,
                    child: const Text('Create Party'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
