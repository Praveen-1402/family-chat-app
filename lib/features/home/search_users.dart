  import 'package:cloud_firestore/cloud_firestore.dart';
  import 'package:firebase_auth/firebase_auth.dart';
  import 'package:flutter/foundation.dart';
  import 'package:flutter/material.dart';
  import 'package:test_app/features/chat/chat_screen.dart';
  import 'package:test_app/features/models/user_model.dart';

  class SearchUsersScreen extends StatefulWidget {
    const SearchUsersScreen({
      super.key,
      this.initialQuery = '',
    });

    final String initialQuery;

    @override
    State<SearchUsersScreen> createState() =>
        _SearchUsersScreenState();
  }

  class _SearchUsersScreenState extends State<SearchUsersScreen> {
    static const Color _bgColor = Color(0xFFF4FBF8);
    static const Color _primaryTeal = Color(0xFF1F7A6E);
    static const Color _darkTeal = Color(0xFF13463F);
    static const Color _mutedTeal = Color(0xFF567D77);
    static const Color _coralAccent = Color(0xFFF2674A);
    static const Color _borderColor = Color(0xFFD5E7E1);

    late final TextEditingController _searchController;

    String _searchQuery = '';
    bool _isSeeding = false;

    @override
    void initState() {
      super.initState();

      _searchQuery = widget.initialQuery.trim().toLowerCase();

      _searchController = TextEditingController(
        text: widget.initialQuery,
      );
    }

    @override
    void dispose() {
      _searchController.dispose();
      super.dispose();
    }

    // Filter users using name and email.
    List<AppUser> _filterUsers(
        List<AppUser> publicProfiles,
        String? currentUid,
        ) {
      final query = _searchQuery.trim().toLowerCase();

      // Don't display users until something is searched.
      if (query.isEmpty) {
        return [];
      }

      final users = publicProfiles.where((user) {
        if (user.uid.isEmpty || user.uid == currentUid) {
          return false;
        }

        final fullName = user.fullName.toLowerCase();
        final searchName = user.searchName.toLowerCase();
        final email = user.email.toLowerCase();

        return fullName.contains(query) ||
            searchName.contains(query) ||
            email.contains(query);
      }).toList();

      users.sort(
            (a, b) => a.fullName.toLowerCase().compareTo(
          b.fullName.toLowerCase(),
        ),
      );

      return users;
    }

    // Add sample users for development testing.
    Future<void> _seedSampleUsers() async {
      if (_isSeeding) return;

      setState(() {
        _isSeeding = true;
      });

      try {
        final firestore = FirebaseFirestore.instance;
        final batch = firestore.batch();

        const sampleUsers = [
          {
            'uid': 'sample_family_ananya_001',
            'fullName': 'Ananya Sharma',
            'email': 'ananya@gmail.com',
            'phone': '',
          },
          {
            'uid': 'sample_family_rahul_002',
            'fullName': 'Rahul Verma',
            'email': 'rahul@gmail.com',
            'phone': '',
          },
          {
            'uid': 'sample_family_meera_003',
            'fullName': 'Meera Nair',
            'email': 'meera@gmail.com',
            'phone': '',
          },
          {
            'uid': 'sample_family_karthik_004',
            'fullName': 'Karthik Kumar',
            'email': 'karthik@gmail.com',
            'phone': '',
          },
        ];

        for (final user in sampleUsers) {
          final uid = user['uid']!;
          final fullName = user['fullName']!;
          final email = user['email']!;
          final phone = user['phone']!;

          batch.set(
            firestore.collection('publicProfiles').doc(uid),
            {
              'uid': uid,
              'fullName': fullName,
              'email': email,
              'photoUrl': '',
              'searchName': fullName.toLowerCase(),
              'createdAt': FieldValue.serverTimestamp(),
              'updatedAt': FieldValue.serverTimestamp(),
            },
          );

          batch.set(
            firestore.collection('users').doc(uid),
            {
              'uid': uid,
              'fullName': fullName,
              'email': email,
              'phone': phone,
              'photoUrl': '',
              'createdAt': FieldValue.serverTimestamp(),
              'updatedAt': FieldValue.serverTimestamp(),
            },
          );
        }

        await batch.commit();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '4 sample family profiles added to Firestore!',
            ),
            backgroundColor: _primaryTeal,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } on FirebaseException catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.code == 'permission-denied'
                  ? 'Firestore rules block adding sample users. Register another account or add test documents using Firebase Console.'
                  : 'Failed to add sample profiles: ${e.message}',
            ),
            backgroundColor: _coralAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to add sample profiles: $e'),
            backgroundColor: _coralAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } finally {
        if (mounted) {
          setState(() {
            _isSeeding = false;
          });
        }
      }
    }

    @override
    Widget build(BuildContext context) {
      final String? currentUid =
          FirebaseAuth.instance.currentUser?.uid;

      return Scaffold(
        backgroundColor: _bgColor,

        appBar: AppBar(
          backgroundColor: _bgColor,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back,
              color: _darkTeal,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Search Family',
            style: TextStyle(
              color: _darkTeal,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          // actions: [
          //   if (kDebugMode)
          //     IconButton(
          //       tooltip: 'Add sample family profiles',
          //       onPressed: _isSeeding ? null : _seedSampleUsers,
          //       icon: _isSeeding
          //           ? const SizedBox(
          //         width: 20,
          //         height: 20,
          //         child: CircularProgressIndicator(
          //           strokeWidth: 2,
          //           color: _primaryTeal,
          //         ),
          //       )
          //           : const Icon(
          //         Icons.group_add_outlined,
          //         color: _primaryTeal,
          //       ),
          //     ),
          // ],
        ),

        body: Column(
          children: [
            // Search field.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: _primaryTeal.withValues(alpha: 0.06),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value.trim().toLowerCase();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search by name or email...',
                    hintStyle: const TextStyle(
                      color: Color(0xFF8AA9A2),
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: _primaryTeal,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                      icon: const Icon(
                        Icons.close,
                        color: _mutedTeal,
                      ),
                      onPressed: () {
                        _searchController.clear();

                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 16,
                    ),
                  ),
                ),
              ),
            ),

            // Firestore users stream.
            Expanded(
              child: StreamBuilder<
                  QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('publicProfiles')
                    .snapshots(),

                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: _primaryTeal,
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Unable to search family members right now.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _mutedTeal,
                          ),
                        ),
                      ),
                    );
                  }

                  final docs = snapshot.data?.docs ?? [];

                  final publicUsers = docs
                      .map(AppUser.fromDocument)
                      .toList();

                  final allOtherUsers = publicUsers
                      .where(
                        (user) =>
                    user.uid.isNotEmpty &&
                        user.uid != currentUid,
                  )
                      .toList();

                  final filteredUsers = _filterUsers(
                    publicUsers,
                    currentUid,
                  );

                  // No other users available.
                  if (_searchQuery.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_rounded,
                            size: 55,
                            color: _mutedTeal,
                          ),
                          SizedBox(height: 14),
                          Text(
                            'Find Your Family',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: _darkTeal,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Search by name or email to find family members.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _mutedTeal,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  // Search produced no results.
                  if (filteredUsers.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.search_off_rounded,
                              size: 54,
                              color: _mutedTeal,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No match for "${_searchController.text.trim()}"',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: _darkTeal,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Try searching with a different name or email.',
                              style: TextStyle(
                                color: _mutedTeal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Display matching users.
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      4,
                      20,
                      20,
                    ),
                    itemCount: filteredUsers.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 12),

                    itemBuilder: (context, index) {
                      final user = filteredUsers[index];

                      final String initial =
                      user.fullName.trim().isNotEmpty
                          ? user.fullName.trim()[0].toUpperCase()
                          : '?';

                      return Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChatScreen(
                                  receiverUser: user,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: _borderColor,
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 26,
                                  backgroundColor:
                                  const Color(0xFFD5E7E1),
                                  backgroundImage:
                                  user.hasValidPhotoUrl
                                      ? NetworkImage(user.photoUrl)
                                      : null,
                                  child: !user.hasValidPhotoUrl
                                      ? Text(
                                    initial,
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold,
                                      color: _primaryTeal,
                                    ),
                                  )
                                      : null,
                                ),

                                const SizedBox(width: 14),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user.fullName.isEmpty
                                            ? 'Family Member'
                                            : user.fullName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: _darkTeal,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        user.email,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: _mutedTeal,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Container(
                                  padding: const EdgeInsets.all(9),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE6F4EF),
                                    borderRadius:
                                    BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 19,
                                    color: _primaryTeal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      );
    }
  }
