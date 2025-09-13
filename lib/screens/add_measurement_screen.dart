// In lib/screens/add_measurement_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddMeasurementScreen extends StatefulWidget {
  final String clientId;

  const AddMeasurementScreen({super.key, required this.clientId});

  @override
  State<AddMeasurementScreen> createState() => _AddMeasurementScreenState();
}

class _AddMeasurementScreenState extends State<AddMeasurementScreen> {
  final _shoulderController = TextEditingController();
  final _chestController = TextEditingController();
  final _waistController = TextEditingController();
  final _neckController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _shoulderController.dispose();
    _chestController.dispose();
    _waistController.dispose();
    _neckController.dispose();
    super.dispose();
  }

  Future<void> _saveMeasurements() async {
    if (_formKey.currentState!.validate()) {
      // Save data to Firestore subcollection
      await FirebaseFirestore.instance
          .collection('clients')
          .doc(widget.clientId)
          .collection('measurements')
          .add({
            'shoulder': _shoulderController.text,
            'chest': _chestController.text,
            'waist': _waistController.text,
            'neck': _neckController.text,
            'createdAt': Timestamp.now(),
          });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Measurements saved successfully!')),
        );
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Measurements')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _shoulderController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Shoulder (in)'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a value.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _chestController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Chest (in)'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a value.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _waistController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Waist (in)'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a value.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _neckController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Neck (in)'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a value.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveMeasurements,
                child: const Text('Save Measurements'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
