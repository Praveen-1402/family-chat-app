//
//
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
//
// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({
//     super.key,
//     this.showAppBar = true,
//   });
//
//   final bool showAppBar;
//
//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }
//
// class _ProfileScreenState extends State<ProfileScreen> {
//   static const Color bgColor = Color(0xFFF4FBF8);
//   static const Color primaryTeal = Color(0xFF1F7A6E);
//   static const Color darkTeal = Color(0xFF13463F);
//   static const Color mutedTeal = Color(0xFF567D77);
//   static const Color borderColor = Color(0xFFD5E7E1);
//
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore =
//       FirebaseFirestore.instance;
//
//   bool _isSaving = false;
//
//   DocumentReference<Map<String, dynamic>> get _userDocument {
//     final uid = _auth.currentUser!.uid;
//     return _firestore.collection('users').doc(uid);
//   }
//
//   Future<void> _editProfile(
//       Map<String, dynamic> userData,
//       ) async {
//     final nameController = TextEditingController(
//       text: userData['fullName'] ?? '',
//     );
//
//     final phoneController = TextEditingController(
//       text: userData['phone'] ?? '',
//     );
//
//     final formKey = GlobalKey<FormState>();
//
//     final result = await showDialog<bool>(
//       context: context,
//       builder: (dialogContext) {
//         return AlertDialog(
//           backgroundColor: Colors.white,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(22),
//           ),
//           title: const Text(
//             'Edit Profile',
//             style: TextStyle(
//               color: darkTeal,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           content: Form(
//             key: formKey,
//             child: SingleChildScrollView(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   TextFormField(
//                     controller: nameController,
//                     decoration: InputDecoration(
//                       labelText: 'Full Name',
//                       prefixIcon: const Icon(
//                         Icons.person_outline,
//                         color: primaryTeal,
//                       ),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     validator: (value) {
//                       if (value == null ||
//                           value.trim().isEmpty) {
//                         return 'Please enter your name';
//                       }
//                       return null;
//                     },
//                   ),
//
//                   const SizedBox(height: 16),
//
//                   TextFormField(
//                     controller: phoneController,
//                     keyboardType: TextInputType.phone,
//                     decoration: InputDecoration(
//                       labelText: 'Phone Number',
//                       prefixIcon: const Icon(
//                         Icons.phone_outlined,
//                         color: primaryTeal,
//                       ),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     validator: (value) {
//                       if (value != null &&
//                           value.trim().isNotEmpty &&
//                           !RegExp(r'^\+?[0-9]{10,15}$')
//                               .hasMatch(value.trim())) {
//                         return 'Enter a valid phone number';
//                       }
//                       return null;
//                     },
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(dialogContext, false);
//               },
//               child: const Text(
//                 'Cancel',
//                 style: TextStyle(color: mutedTeal),
//               ),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 if (formKey.currentState!.validate()) {
//                   Navigator.pop(dialogContext, true);
//                 }
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: primaryTeal,
//                 foregroundColor: Colors.white,
//               ),
//               child: const Text('Save'),
//             ),
//           ],
//         );
//       },
//     );
//
//     if (result == true && mounted) {
//       await _saveProfile(
//         nameController.text.trim(),
//         phoneController.text.trim(),
//       );
//     }
//
//     nameController.dispose();
//     phoneController.dispose();
//   }
//
//
//   Future<void> _saveProfile(
//       String fullName,
//       String phone,
//       ) async {
//     if (_isSaving) return;
//
//     setState(() {
//       _isSaving = true;
//     });
//
//     try {
//       final user = _auth.currentUser;
//
//       if (user == null) {
//         throw Exception('User not logged in');
//       }
//
//       final String email = user.email ?? '';
//
//       // Reference to both Firestore documents
//       final userDoc = _firestore
//           .collection('users')
//           .doc(user.uid);
//
//       final publicProfileDoc = _firestore
//           .collection('publicProfiles')
//           .doc(user.uid);
//
//       // Update both collections together
//       final batch = _firestore.batch();
//
//       // Update private user information
//       batch.set(
//         userDoc,
//         {
//           'uid': user.uid,
//           'fullName': fullName,
//           'email': email,
//           'phone': phone,
//           'updatedAt': FieldValue.serverTimestamp(),
//         },
//         SetOptions(merge: true),
//       );
//
//       // Update searchable public profile
//       batch.set(
//         publicProfileDoc,
//         {
//           'uid': user.uid,
//           'fullName': fullName,
//           'email': email,
//           'searchName': fullName.toLowerCase(),
//           'updatedAt': FieldValue.serverTimestamp(),
//         },
//         SetOptions(merge: true),
//       );
//
//       await batch.commit();
//
//       // Update Firebase Authentication display name
//       await user.updateDisplayName(fullName);
//
//       if (!mounted) return;
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Profile updated successfully!'),
//           backgroundColor: primaryTeal,
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//     } catch (e) {
//       if (!mounted) return;
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Failed to update profile: $e'),
//           backgroundColor: Colors.red,
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isSaving = false;
//         });
//       }
//     }
//   }
//
//
//   Widget _buildInfoCard({
//     required IconData icon,
//     required String title,
//     required String value,
//   }) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 14),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: borderColor),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(11),
//             decoration: BoxDecoration(
//               color: const Color(0xFFE6F4EF),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Icon(
//               icon,
//               color: primaryTeal,
//               size: 23,
//             ),
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: const TextStyle(
//                     fontSize: 13,
//                     color: mutedTeal,
//                   ),
//                 ),
//                 const SizedBox(height: 5),
//                 Text(
//                   value.isEmpty ? 'Not provided' : value,
//                   style: const TextStyle(
//                     fontSize: 15,
//                     color: darkTeal,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildProfileContent(Map<String, dynamic> data) {
//     final user = _auth.currentUser!;
//
//     final fullName =
//         data['fullName'] ?? user.displayName ?? 'Family Member';
//
//     final email = data['email'] ?? user.email ?? '';
//
//     final phone = data['phone'] ?? '';
//
//     final photoUrl = data['photoUrl'] ?? '';
//
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(20),
//       child: Column(
//         children: [
//           const SizedBox(height: 15),
//
//           // Profile picture
//           CircleAvatar(
//             radius: 58,
//             backgroundColor: const Color(0xFFD5E7E1),
//             backgroundImage: photoUrl.toString().isNotEmpty
//                 ? NetworkImage(photoUrl.toString())
//                 : null,
//             child: photoUrl.toString().isEmpty
//                 ? const Icon(
//               Icons.person,
//               size: 65,
//               color: primaryTeal,
//             )
//                 : null,
//           ),
//
//           const SizedBox(height: 15),
//
//           Text(
//             fullName.toString(),
//             style: const TextStyle(
//               fontSize: 23,
//               fontWeight: FontWeight.bold,
//               color: darkTeal,
//             ),
//           ),
//
//           const SizedBox(height: 5),
//
//           Text(
//             email.toString(),
//             style: const TextStyle(
//               fontSize: 14,
//               color: mutedTeal,
//             ),
//           ),
//
//           const SizedBox(height: 25),
//
//           // Edit button
//           SizedBox(
//             width: double.infinity,
//             height: 50,
//             child: ElevatedButton.icon(
//               onPressed: _isSaving
//                   ? null
//                   : () => _editProfile(data),
//               icon: const Icon(Icons.edit_outlined),
//               label: Text(
//                 _isSaving ? 'Saving...' : 'Edit Profile',
//               ),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: primaryTeal,
//                 foregroundColor: Colors.white,
//                 elevation: 0,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(14),
//                 ),
//               ),
//             ),
//           ),
//
//           const SizedBox(height: 30),
//
//           Align(
//             alignment: Alignment.centerLeft,
//             child: Text(
//               'Personal Information',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//                 color: darkTeal,
//               ),
//             ),
//           ),
//
//           const SizedBox(height: 16),
//
//           _buildInfoCard(
//             icon: Icons.person_outline,
//             title: 'Full Name',
//             value: fullName.toString(),
//           ),
//
//           _buildInfoCard(
//             icon: Icons.email_outlined,
//             title: 'Email Address',
//             value: email.toString(),
//           ),
//
//           _buildInfoCard(
//             icon: Icons.phone_outlined,
//             title: 'Phone Number',
//             value: phone.toString(),
//           ),
//
//           const SizedBox(height: 15),
//
//           Text(
//             'Family is where love begins ❤️',
//             style: TextStyle(
//               color: mutedTeal,
//               fontSize: 14,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final Widget body;
//
//     if (_auth.currentUser == null) {
//       body = const Center(
//         child: Text('Please login to view your profile'),
//       );
//     } else {
//       body = StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
//         stream: _userDocument.snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(
//               child: CircularProgressIndicator(
//                 color: primaryTeal,
//               ),
//             );
//           }
//
//           if (snapshot.hasError) {
//             return const Center(
//               child: Text('Unable to load profile information'),
//             );
//           }
//
//           final data = snapshot.data?.data() ?? {};
//
//           return _buildProfileContent(data);
//         },
//       );
//     }
//
//     if (!widget.showAppBar) {
//       return body;
//     }
//
//     return Scaffold(
//       backgroundColor: bgColor,
//       appBar: AppBar(
//         backgroundColor: bgColor,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(
//             Icons.arrow_back,
//             color: darkTeal,
//           ),
//           onPressed: () {
//             Navigator.pop(context);
//           },
//         ),
//         title: const Text(
//           'My Profile',
//           style: TextStyle(
//             color: darkTeal,
//             fontSize: 22,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//       ),
//       body: body,
//     );
//   }
// }




import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:test_app/features/authentication/screens/splash_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.showAppBar = true,
  });

  final bool showAppBar;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color bgColor = Color(0xFFF4FBF8);
  static const Color primaryTeal = Color(0xFF1F7A6E);
  static const Color darkTeal = Color(0xFF13463F);
  static const Color mutedTeal = Color(0xFF567D77);
  static const Color borderColor = Color(0xFFD5E7E1);

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  bool _isSaving = false;
  bool _isLoggingOut = false;

  DocumentReference<Map<String, dynamic>> get _userDocument {
    final uid = _auth.currentUser!.uid;
    return _firestore.collection('users').doc(uid);
  }

  // Logout function
  Future<void> _logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (shouldLogout != true) return;

    try {
      await _auth.signOut();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const SplashScreen(),
        ),
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }
  // Edit profile
  Future<void> _editProfile(
      Map<String, dynamic> userData,
      ) async {
    final nameController = TextEditingController(
      text: userData['fullName'] ?? '',
    );

    final phoneController = TextEditingController(
      text: userData['phone'] ?? '',
    );

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Edit Profile',
            style: TextStyle(
              color: darkTeal,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: const Icon(
                        Icons.person_outline,
                        color: primaryTeal,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null ||
                          value.trim().isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: const Icon(
                        Icons.phone_outlined,
                        color: primaryTeal,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value != null &&
                          value.trim().isNotEmpty &&
                          !RegExp(r'^\+?[0-9]{10,15}$')
                              .hasMatch(value.trim())) {
                        return 'Enter a valid phone number';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: mutedTeal),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryTeal,
                foregroundColor: Colors.white,
              ),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (result == true && mounted) {
      await _saveProfile(
        nameController.text.trim(),
        phoneController.text.trim(),
      );
    }

    nameController.dispose();
    phoneController.dispose();
  }

  // Save profile
  Future<void> _saveProfile(
      String fullName,
      String phone,
      ) async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final user = _auth.currentUser;

      if (user == null) {
        throw Exception('User not logged in');
      }

      final String email = user.email ?? '';

      final userDoc = _firestore
          .collection('users')
          .doc(user.uid);

      final publicProfileDoc = _firestore
          .collection('publicProfiles')
          .doc(user.uid);

      final batch = _firestore.batch();

      // Update private user information
      batch.set(
        userDoc,
        {
          'uid': user.uid,
          'fullName': fullName,
          'email': email,
          'phone': phone,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      // Update searchable public profile
      batch.set(
        publicProfileDoc,
        {
          'uid': user.uid,
          'fullName': fullName,
          'email': email,
          'searchName': fullName.toLowerCase(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      await batch.commit();

      await user.updateDisplayName(fullName);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: primaryTeal,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update profile: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // Information card
  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F4EF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: primaryTeal,
              size: 23,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: mutedTeal,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value.isEmpty ? 'Not provided' : value,
                  style: const TextStyle(
                    fontSize: 15,
                    color: darkTeal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Profile content
  Widget _buildProfileContent(
      Map<String, dynamic> data,
      ) {
    final user = _auth.currentUser!;

    final fullName =
        data['fullName'] ?? user.displayName ?? 'Family Member';

    final email = data['email'] ?? user.email ?? '';

    final phone = data['phone'] ?? '';

    final photoUrl = data['photoUrl'] ?? '';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 15),

          // Profile picture
          CircleAvatar(
            radius: 58,
            backgroundColor: const Color(0xFFD5E7E1),
            backgroundImage: photoUrl.toString().isNotEmpty
                ? NetworkImage(photoUrl.toString())
                : null,
            child: photoUrl.toString().isEmpty
                ? const Icon(
              Icons.person,
              size: 65,
              color: primaryTeal,
            )
                : null,
          ),

          const SizedBox(height: 15),

          Text(
            fullName.toString(),
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: darkTeal,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            email.toString(),
            style: const TextStyle(
              fontSize: 14,
              color: mutedTeal,
            ),
          ),

          const SizedBox(height: 25),

          // Edit button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _isSaving
                  ? null
                  : () => _editProfile(data),
              icon: const Icon(Icons.edit_outlined),
              label: Text(
                _isSaving ? 'Saving...' : 'Edit Profile',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryTeal,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

          const SizedBox(height: 30),

          // Personal information heading
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Personal Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: darkTeal,
              ),
            ),
          ),

          const SizedBox(height: 16),

          _buildInfoCard(
            icon: Icons.person_outline,
            title: 'Full Name',
            value: fullName.toString(),
          ),

          _buildInfoCard(
            icon: Icons.email_outlined,
            title: 'Email Address',
            value: email.toString(),
          ),

          _buildInfoCard(
            icon: Icons.phone_outlined,
            title: 'Phone Number',
            value: phone.toString(),
          ),

          const SizedBox(height: 30),

          // Logout button - LAST
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: _isLoggingOut ? null : _logout,
              icon: const Icon(Icons.logout),
              label: Text(
                _isLoggingOut ? 'Logging out...' : 'Logout',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

          const SizedBox(height: 15),

          // Family quote
          const Text(
            'Family is where love begins ❤️',
            style: TextStyle(
              color: mutedTeal,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget body;

    if (_auth.currentUser == null) {
      body = const Center(
        child: Text('Please login to view your profile'),
      );
    } else {
      body = StreamBuilder<
          DocumentSnapshot<Map<String, dynamic>>>(
        stream: _userDocument.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryTeal,
              ),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Unable to load profile information',
              ),
            );
          }

          final data = snapshot.data?.data() ?? {};

          return _buildProfileContent(data);
        },
      );
    }

    if (!widget.showAppBar) {
      return body;
    }

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: darkTeal,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: darkTeal,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: body,
    );
  }
}
