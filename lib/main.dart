
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ApnaHostalApp());
}

class ApnaHostalApp extends StatelessWidget {
  const ApnaHostalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Apna Hostal',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  final List<Widget> screens = const [
    HomeScreen(),
    SearchScreen(),
    AddRoomScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            label: 'Add Room',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// HOME SCREEN

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Apna Hostal',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [
          Icon(Icons.location_on, color: Colors.green),
          SizedBox(width: 15),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Apne shehar mein room khojein',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            decoration: InputDecoration(
              hintText: 'City ya hostel search karein',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            onSubmitted: (value) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SearchScreen(initialCity: value),
                ),
              );
            },
          ),
          const SizedBox(height: 25),
          const Text(
            'Room Categories',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              category(Icons.girl, 'Girls Hostel'),
              category(Icons.hotel, 'Guest Room'),
              category(Icons.family_restroom, 'Family Room'),
            ],
          ),
          const SizedBox(height: 25),
          const Text(
            'Available Rooms',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const RoomList(),
        ],
      ),
    );
  }

  Widget category(IconData icon, String name) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 3),
          child: Column(
            children: [
              Icon(icon, size: 30, color: Colors.green),
              const SizedBox(height: 8),
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// SEARCH SCREEN

class SearchScreen extends StatefulWidget {
  final String initialCity;

  const SearchScreen({super.key, this.initialCity = ''});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late TextEditingController searchController;
  String categoryFilter = 'All';

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController(text: widget.initialCity);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Rooms')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'City, hostel ya room search karein',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'Girls Hostel', 'Guest Room', 'Family Room']
                  .map((item) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(item),
                          selected: categoryFilter == item,
                          onSelected: (_) {
                            setState(() => categoryFilter = item);
                          },
                        ),
                      ))
                  .toList(),
            ),
          ),
          Expanded(
            child: RoomList(
              city: searchController.text,
              category: categoryFilter,
            ),
          ),
        ],
      ),
    );
  }
}

// ROOM LIST FROM FIREBASE

class RoomList extends StatelessWidget {
  final String city;
  final String category;

  const RoomList({
    super.key,
    this.city = '',
    this.category = 'All',
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('rooms')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Data load nahi hua.'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final rooms = snapshot.data?.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final cityName = (data['city'] ?? '').toString().toLowerCase();
          final roomName = (data['name'] ?? '').toString().toLowerCase();
          final type = (data['category'] ?? '').toString();

          final matchesCity = city.isEmpty ||
              cityName.contains(city.toLowerCase()) ||
              roomName.contains(city.toLowerCase());

          final matchesCategory =
              category == 'All' || type == category;

          return matchesCity && matchesCategory;
        }).toList() ?? [];

        if (rooms.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(25),
              child: Text('Abhi koi room available nahi hai.'),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: rooms.length,
          itemBuilder: (context, index) {
            final data = rooms[index].data() as Map<String, dynamic>;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE8F5E9),
                  child: Icon(Icons.hotel, color: Colors.green),
                ),
                title: Text(
                  data['name'] ?? 'Hostel',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${data['city'] ?? ''} • ${data['category'] ?? ''}\n'
                  'Contact: ${data['phone'] ?? ''}',
                ),
                isThreeLine: true,
                trailing: Text(
                  '₹${data['rent'] ?? 0}/mo',
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ADD ROOM SCREEN

class AddRoomScreen extends StatefulWidget {
  const AddRoomScreen({super.key});

  @override
  State<AddRoomScreen> createState() => _AddRoomScreenState();
}

class _AddRoomScreenState extends State<AddRoomScreen> {
  final nameController = TextEditingController();
  final cityController = TextEditingController();
  final rentController = TextEditingController();
  final phoneController = TextEditingController();

  String category = 'Boys Hostel';
  bool loading = false;

  Future<void> saveRoom() async {
    if (nameController.text.trim().isEmpty ||
        cityController.text.trim().isEmpty ||
        rentController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sabhi details bharein')),
      );
      return;
    }

    if (phoneController.text.trim().length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('10 digit mobile number dalein')),
      );
      return;
    }

    setState(() => loading = true);

    try {
      await FirebaseFirestore.instance.collection('rooms').add({
        'name': nameController.text.trim(),
        'city': cityController.text.trim(),
        'rent': int.parse(rentController.text.trim()),
        'phone': phoneController.text.trim(),
        'category': category,
        'createdAt': FieldValue.serverTimestamp(),
      });

      nameController.clear();
      cityController.clear();
      rentController.clear();
      phoneController.clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Room successfully add ho gaya!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    cityController.dispose();
    rentController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Your Room')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.add_home_work,
                size: 65, color: Colors.green),
            const SizedBox(height: 20),
            input(nameController, 'Hostel / Room Name'),
            input(cityController, 'City'),
            input(rentController, 'Monthly Rent ₹',
                type: TextInputType.number),
            input(phoneController, 'Contact Number',
                type: TextInputType.phone),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: category,
              decoration: const InputDecoration(
                labelText: 'Room Category',
                border: OutlineInputBorder(),
              ),
              items: [
                'Boys Hostel',
                'Girls Hostel',
                'Guest Room',
                'Family Room',
              ].map((value) {
                return DropdownMenuItem(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) setState(() => category = value);
              },
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: loading ? null : saveRoom,
                child: loading
                    ? const CircularProgressIndicator()
                    : const Text('Submit Room'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget input(
    TextEditingController controller,
    String hint, {
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: hint,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

// PROFILE SCREEN

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 45,
              child: Icon(Icons.person, size: 55),
            ),
            SizedBox(height: 15),
            Text(
              'Apna Hostal User',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text('Room Search and Hostel Booking'),
          ],
        ),
      ),
    );
  }
}
