// In lib/screens/invoice_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:tailor_sync_app/screens/add_invoice_screen.dart';
import 'package:tailor_sync_app/screens/invoice_detail_screen.dart'; // Import the new screen

class InvoiceScreen extends StatelessWidget {
  const InvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text('Please log in to view invoices.'));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Invoices')),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('invoices')
            .where('userId', isEqualTo: user.uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Something went wrong.'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'No invoices yet.',
                    style: TextStyle(
                      fontStyle: FontStyle.italic,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text('Tap the "+" button to create your first invoice.'),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final invoice = snapshot.data!.docs[index];
              final invoiceData = invoice.data() as Map<String, dynamic>;
              final dueDate = (invoiceData['dueDate'] as Timestamp?)?.toDate();
              final formattedDate = dueDate != null
                  ? DateFormat('MMMd, yyyy').format(dueDate)
                  : 'No Date';

              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  title: Text(invoiceData['title'] ?? 'No Title'),
                  subtitle: Text(
                    'Client: ${invoiceData['clientName'] ?? 'N/A'}\nDue: $formattedDate',
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  isThreeLine: true,
                  onTap: () {
                    // Navigate to the detail screen, passing the selected invoice document
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            InvoiceDetailScreen(invoice: invoice),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const AddInvoiceScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
