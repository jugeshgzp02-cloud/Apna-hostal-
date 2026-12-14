
import 'package:flutter/material.dart';

void main() {
  runApp(const ApnaHostal());
}

class ApnaHostal extends StatelessWidget {
  const ApnaHostal({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Apna Hostal',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Apna Hostal'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: 'City ya hotel search karein',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Available Rooms',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            roomCard('Sree Hostal', '4500'),
            roomCard('Apna Hostal', '4000'),
            roomCard('Students Hostel', '3500'),
          ],
        ),
      ),
    );
  }

  Widget roomCard(String name, String price) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.hotel, size: 35),
        title: Text(name),
        subtitle: Text('Monthly Rent: ₹$price'),
        trailing: const Icon(Icons.arrow_forward_ios),
      ),
    );
  }
}
