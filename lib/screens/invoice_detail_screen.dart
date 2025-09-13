import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class InvoiceDetailScreen extends StatelessWidget {
  final DocumentSnapshot invoice;

  const InvoiceDetailScreen({super.key, required this.invoice});

  double _calculateTotal(List<dynamic> items) {
    double total = 0.0;
    for (var item in items) {
      if (item is Map<String, dynamic> && item.containsKey('amount')) {
        total += (item['amount'] as num).toDouble();
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final invoiceData = invoice.data() as Map<String, dynamic>;
    final dueDate = (invoiceData['dueDate'] as Timestamp?)?.toDate();
    final formattedDueDate = dueDate != null
        ? DateFormat('MMMd, yyyy').format(dueDate)
        : 'No Due Date';
    final items = (invoiceData['items'] as List<dynamic>?) ?? [];
    final totalAmount = _calculateTotal(items);

    return Scaffold(
      appBar: AppBar(title: Text(invoiceData['title'] ?? 'Invoice Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'To: ${invoiceData['clientName'] ?? 'N/A'}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Due Date: $formattedDueDate',
              style: const TextStyle(fontSize: 16),
            ),
            const Divider(height: 32),
            const Text(
              'Items',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...items.map((item) {
              if (item is Map<String, dynamic>) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item['description'] ?? 'No description',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                      Text(
                        '\$${(item['amount'] ?? 0.0).toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            }).toList(),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total:',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(
                  '\$${totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
