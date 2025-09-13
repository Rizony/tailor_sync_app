import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tailor_sync_app/screens/add_client_screen.dart';
import 'package:tailor_sync_app/screens/add_measurement_screen.dart';
import 'package:tailor_sync_app/screens/add_order_screen.dart';
import 'package:intl/intl.dart';

class ClientDetailScreen extends StatelessWidget {
  final DocumentSnapshot client;

  const ClientDetailScreen({super.key, required this.client});

  Future<void> _deleteClient(BuildContext context) async {
    final clientData = client.data() as Map<String, dynamic>;
    final clientName = clientData['name'];

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Client'),
        content: Text(
          'Are you sure you want to delete $clientName? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop(false);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop(true);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      await FirebaseFirestore.instance
          .collection('clients')
          .doc(client.id)
          .delete();
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Client deleted successfully!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final clientData = client.data() as Map<String, dynamic>;

    return Scaffold(
      appBar: AppBar(
        title: Text(clientData['name'] ?? 'Client Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => AddClientScreen(client: client),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deleteClient(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Contact Information',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.phone),
              title: const Text('Phone Number'),
              subtitle: Text(clientData['phone'] ?? 'Not provided'),
            ),
            ListTile(
              leading: const Icon(Icons.email),
              title: const Text('Email Address'),
              subtitle: Text(clientData['email'] ?? 'Not provided'),
            ),
            const SizedBox(height: 32),
            const Text(
              'Measurements',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection('clients')
                    .doc(client.id)
                    .collection('measurements')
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
                      child: Text(
                        'No measurements added yet.',
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          color: Colors.grey,
                        ),
                      ),
                    );
                  }

                  final measurements =
                      snapshot.data!.docs.first.data() as Map<String, dynamic>;
                  return ListView(
                    children: [
                      ListTile(
                        title: const Text('Shoulder'),
                        trailing: Text(measurements['shoulder'] + ' in'),
                      ),
                      ListTile(
                        title: const Text('Chest'),
                        trailing: Text(measurements['chest'] + ' in'),
                      ),
                      ListTile(
                        title: const Text('Waist'),
                        trailing: Text(measurements['waist'] + ' in'),
                      ),
                      ListTile(
                        title: const Text('Neck'),
                        trailing: Text(measurements['neck'] + ' in'),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Orders',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection('clients')
                    .doc(client.id)
                    .collection('orders')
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
                      child: Text(
                        'No orders added yet.',
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          color: Colors.grey,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, index) {
                      final order = snapshot.data!.docs[index];
                      final orderData = order.data() as Map<String, dynamic>;
                      final dueDate = (orderData['dueDate'] as Timestamp?)
                          ?.toDate();
                      final formattedDate = dueDate != null
                          ? DateFormat('MMMd').format(dueDate)
                          : 'No Date';

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 4,
                        ),
                        child: ListTile(
                          title: Text(orderData['title'] ?? 'No Title'),
                          subtitle: Text('Due: $formattedDate'),
                          onTap: () {
                            // Navigation to a detailed order screen will go here
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'addOrder',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => AddOrderScreen(clientId: client.id),
                ),
              );
            },
            label: const Text('Add Order'),
            icon: const Icon(Icons.add_shopping_cart),
          ),
          const SizedBox(height: 10),
          FloatingActionButton.extended(
            heroTag: 'addMeasurement',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      AddMeasurementScreen(clientId: client.id),
                ),
              );
            },
            label: const Text('Add Measurement'),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
