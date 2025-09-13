// In lib/screens/add_invoice_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import Firebase Auth

class AddInvoiceScreen extends StatefulWidget {
  final DocumentSnapshot? client;

  const AddInvoiceScreen({super.key, this.client});

  @override
  State<AddInvoiceScreen> createState() => _AddInvoiceScreenState();
}

class _AddInvoiceScreenState extends State<AddInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _clientNameController = TextEditingController();
  DateTime? _selectedDueDate;

  final List<Map<String, dynamic>> _invoiceItems = [];

  @override
  void initState() {
    super.initState();
    if (widget.client != null) {
      final clientData = widget.client!.data() as Map<String, dynamic>;
      _clientNameController.text = clientData['name'] ?? '';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _clientNameController.dispose();
    super.dispose();
  }

  Future<void> _selectDueDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null && pickedDate != _selectedDueDate) {
      setState(() {
        _selectedDueDate = pickedDate;
      });
    }
  }

  void _addInvoiceItem() {
    setState(() {
      _invoiceItems.add({'description': '', 'amount': 0.0});
    });
  }

  void _removeInvoiceItem(int index) {
    setState(() {
      _invoiceItems.removeAt(index);
    });
  }

  Future<void> _saveInvoice() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You must be logged in to create an invoice.'),
          ),
        );
      }
      return;
    }

    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      // Save the invoice to Firestore
      await FirebaseFirestore.instance.collection('invoices').add({
        'title': _titleController.text.trim(),
        'clientName': _clientNameController.text.trim(),
        'clientId': widget.client?.id,
        'dueDate': _selectedDueDate != null
            ? Timestamp.fromDate(_selectedDueDate!)
            : null,
        'items': _invoiceItems, // Save the list of items
        'userId': user.uid,
        'createdAt': Timestamp.now(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invoice saved successfully!')),
        );
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Invoice')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Invoice Title'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _clientNameController,
                decoration: const InputDecoration(labelText: 'Client Name'),
                readOnly: widget.client != null,
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text(
                  _selectedDueDate == null
                      ? 'Select Due Date'
                      : 'Due Date: ${_selectedDueDate!.toLocal().toString().split(' ')[0]}',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _selectDueDate(context),
              ),
              const SizedBox(height: 32),
              const Text(
                'Items',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ..._invoiceItems.asMap().entries.map((entry) {
                int index = entry.key;
                Map<String, dynamic> item = entry.value;
                return Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        initialValue: item['description'],
                        decoration: const InputDecoration(
                          labelText: 'Description',
                        ),
                        onChanged: (value) => item['description'] = value,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 1,
                      child: TextFormField(
                        initialValue: item['amount'].toString(),
                        decoration: const InputDecoration(labelText: 'Amount'),
                        keyboardType: TextInputType.number,
                        onChanged: (value) =>
                            item['amount'] = double.tryParse(value) ?? 0.0,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _removeInvoiceItem(index),
                    ),
                  ],
                );
              }).toList(),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: _addInvoiceItem,
                icon: const Icon(Icons.add),
                label: const Text('Add Item'),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveInvoice,
                child: const Text('Save Invoice'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
