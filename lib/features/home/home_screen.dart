
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:test_app/features/authentication/screens/profile_screen.dart';
import 'package:test_app/features/chat/chat_list_screen.dart';
import 'package:test_app/features/home/search_users.dart';
import 'package:test_app/service/notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final Color primaryTeal = const Color(0xFF1F7A6E);
  final Color darkTeal = const Color(0xFF13463F);
  final Color background = const Color(0xFFF4FBF8);

  final TextEditingController _searchController =
  TextEditingController();

  final List<String> _titles = [
    'Family App',
    'Chats',
    'Family Groups',
    'My Profile',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    final String username =
        user?.displayName ??
            user?.email?.split('@').first ??
            'Family Member';

    return Scaffold(
      backgroundColor: background,

      appBar: _selectedIndex == 1
          ? null
          : AppBar(
        backgroundColor: background,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          _titles[_selectedIndex],
          style: TextStyle(
            color: darkTeal,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileScreen(),
                  ),
                );
                if (mounted) {
                  setState(() {});
                }
              },
              child: CircleAvatar(
                backgroundColor: const Color(0xFFD5E7E1),
                child: Icon(
                  Icons.person,
                  color: primaryTeal,
                ),
              ),
            ),
          ),
        ],
      ),

      body: _selectedIndex == 0
          ? _buildHome(username)
          : _selectedIndex == 1
          ? const ChatListScreen()
          : _selectedIndex == 3
          ? const ProfileScreen(showAppBar: false)
          : _buildPlaceholder(),

      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFD5E7E1),
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Chats',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Groups',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildHome(String username) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Welcome section
          Text(
            'Hello, $username!',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: darkTeal,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Stay connected with your loved ones.',
            style: TextStyle(
              fontSize: 15,
              color: const Color(0xFF567D77),
            ),
          ),

          const SizedBox(height: 25),

          // Search bar
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFD5E7E1),
              ),
            ),
            child: TextField(
              controller: _searchController,
              readOnly: true,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SearchUsersScreen(),
                  ),
                );
              },
              decoration: InputDecoration(
                hintText: 'Search family members...',
                hintStyle: const TextStyle(
                  color: Color(0xFF8AA9A2),
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: primaryTeal,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 17,
                ),
              ),
            ),
          ),

          const SizedBox(height: 35),

          // Welcome card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: primaryTeal.withOpacity(0.08),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [

                // Illustration icon
                Container(
                  height: 115,
                  width: 115,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F4EF),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.diversity_3,
                    size: 65,
                    color: primaryTeal,
                  ),
                ),

                const SizedBox(height: 25),

                Text(
                  'Find your family here!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: darkTeal,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Connect with your loved ones and '
                      'make every moment special.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    color: Color(0xFF567D77),
                  ),
                ),

                // const SizedBox(height: 25),
                //
                // // Find family button
                // SizedBox(
                //   width: double.infinity,
                //   height: 52,
                //   child: ElevatedButton.icon(
                //     onPressed: () {
                //       // Firebase user search will be added here.
                //     },
                //     icon: const Icon(
                //       Icons.search,
                //       color: Colors.white,
                //     ),
                //     label: const Text(
                //       'Find Family Members',
                //       style: TextStyle(
                //         fontSize: 16,
                //         fontWeight: FontWeight.w600,
                //         color: Colors.white,
                //       ),
                //     ),
                //     style: ElevatedButton.styleFrom(
                //       backgroundColor: primaryTeal,
                //       elevation: 0,
                //       shape: RoundedRectangleBorder(
                //         borderRadius: BorderRadius.circular(14),
                //       ),
                //     ),
                //   ),
                // ),
              ],
            ),
          ),

          const SizedBox(height: 25),


      const SizedBox(height: 25),

// // Temporary notification test button
//       SizedBox(
//         width: double.infinity,
//         height: 52,
//         child: ElevatedButton.icon(
//           onPressed: () async {
//             try {
//               await NotificationService.showTestNotification();
//
//               if (!mounted) return;
//
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content: Text('Test notification triggered!'),
//                 ),
//               );
//             } catch (e) {
//               if (!mounted) return;
//
//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(content: Text('Notification error: $e')),
//               );
//             }
//           },
//           icon: const Icon(Icons.notifications_active),
//           label: const Text(
//             'Test Notification',
//             style: TextStyle(fontSize: 16),
//           ),
//           style: ElevatedButton.styleFrom(
//             backgroundColor: primaryTeal,
//             foregroundColor: Colors.white,
//             elevation: 0,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(14),
//             ),
//           ),
//         ),
//       ),
//
//       const SizedBox(height: 25),

        // Bottom welcome message
          Center(
            child: Text(
              'Family is where love begins ❤️',
              style: TextStyle(
                color: const Color(0xFF567D77),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    final icons = [
      Icons.home,
      Icons.chat_bubble_outline,
      Icons.groups_outlined,
      Icons.person_outline,
    ];

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icons[_selectedIndex],
            size: 65,
            color: primaryTeal,
          ),
          const SizedBox(height: 15),
          Text(
            _titles[_selectedIndex],
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: darkTeal,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Coming soon!',
            style: TextStyle(
              color: Color(0xFF567D77),
            ),
          ),
        ],
      ),
    );
  }
}
