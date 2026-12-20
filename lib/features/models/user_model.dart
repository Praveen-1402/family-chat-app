import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.fullName,
    required this.email,
    this.photoUrl = '',
    this.searchName = '',
    this.phone = '',
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String fullName;
  final String email;
  final String photoUrl;
  final String searchName;
  final String phone;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  bool get hasValidPhotoUrl =>
      photoUrl.startsWith('http://') || photoUrl.startsWith('https://');

  factory AppUser.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
  }) {
    final fullName = (map['fullName'] ?? '').toString().trim();
    final rawSearchName =
        (map['searchName'] ?? '').toString().trim().toLowerCase();
    final rawPhoto =
        (map['photoUrl'] ?? map['photourl'] ?? '').toString().trim();
    final cleanedPhoto =
        (rawPhoto == '""' || rawPhoto == "''") ? '' : rawPhoto;

    return AppUser(
      uid: (map['uid'] ?? documentId ?? '').toString().trim(),
      fullName: fullName,
      email: (map['email'] ?? '').toString().trim(),
      photoUrl: cleanedPhoto,
      searchName:
          rawSearchName.isNotEmpty ? rawSearchName : fullName.toLowerCase(),
      phone: (map['phone'] ?? '').toString().trim(),
      createdAt: map['createdAt'] is Timestamp
          ? map['createdAt'] as Timestamp
          : null,
      updatedAt: map['updatedAt'] is Timestamp
          ? map['updatedAt'] as Timestamp
          : null,
    );
  }

  factory AppUser.fromDocument(DocumentSnapshot<Map<String, dynamic>> doc) {
    return AppUser.fromMap(doc.data() ?? {}, documentId: doc.id);
  }
}
