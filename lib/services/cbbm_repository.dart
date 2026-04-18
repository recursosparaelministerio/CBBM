import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/cbbm_models.dart';

class CbbmRepository {
  CbbmRepository({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');
  CollectionReference<Map<String, dynamic>> get _churches =>
      _firestore.collection('churches');
  CollectionReference<Map<String, dynamic>> get _publications =>
      _firestore.collection('publications');
  CollectionReference<Map<String, dynamic>> get _monthlyUpdates =>
      _firestore.collection('monthly_updates');
  CollectionReference<Map<String, dynamic>> get _offerings =>
      _firestore.collection('offerings');
  CollectionReference<Map<String, dynamic>> get _messages =>
      _firestore.collection('contact_messages');
  DocumentReference<Map<String, dynamic>> get _siteContent =>
      _firestore.collection('app_content').doc('site_content');

  Stream<SiteContent> watchSiteContent() {
    return _siteContent.snapshots().map((doc) => SiteContent.fromMap(doc.data()));
  }

  Future<void> saveSiteContent(SiteContent content) async {
    await _siteContent.set(
      {
        ...content.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Stream<List<PublicationRecord>> watchPublications({
    bool publishedOnly = false,
  }) {
    return _publications
        .orderBy('isPinned', descending: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      final records =
          snapshot.docs.map(PublicationRecord.fromDoc).toList(growable: false);
      if (!publishedOnly) {
        return records;
      }
      return records
          .where((record) => record.status == 'published')
          .toList(growable: false);
    });
  }

  Future<void> savePublication({
    String? publicationId,
    required String userId,
    required String userName,
    required String userRole,
    required String text,
    required String imageUrl,
    required String videoUrl,
    String status = 'published',
    bool isPinned = false,
  }) async {
    final data = {
      'userId': userId,
      'userName': userName,
      'userRole': userRole,
      'text': text.trim(),
      'imageUrl': imageUrl.trim(),
      'videoUrl': videoUrl.trim(),
      'status': status,
      'isPinned': isPinned,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (publicationId == null || publicationId.isEmpty) {
      await _publications.add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return;
    }

    await _publications.doc(publicationId).set(data, SetOptions(merge: true));
  }

  Future<void> deletePublication(String id) async {
    await _publications.doc(id).delete();
  }

  Future<void> updatePublicationStatus(
    String id, {
    required String status,
    bool? isPinned,
  }) async {
    await _publications.doc(id).update({
      'status': status,
      if (isPinned != null) 'isPinned': isPinned,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<ChurchRecord>> watchChurches({
    String? ownerId,
    bool onlyApproved = false,
  }) {
    return _churches.orderBy('state').orderBy('city').snapshots().map((snapshot) {
      var churches =
          snapshot.docs.map(ChurchRecord.fromDoc).toList(growable: false);
      if (ownerId != null && ownerId.isNotEmpty) {
        churches = churches
            .where((church) => church.ownerId == ownerId)
            .toList(growable: false);
      }
      if (onlyApproved) {
        churches = churches
            .where((church) => church.status == 'approved')
            .toList(growable: false);
      }
      return churches;
    });
  }

  Future<void> saveChurch(ChurchRecord church) async {
    final now = DateTime.now();
    final data = {
      'name': church.name.trim(),
      'pastorName': church.pastorName.trim(),
      'state': church.state.trim(),
      'city': church.city.trim(),
      'address': church.address.trim(),
      'schedules': church.schedules
          .map((schedule) => schedule.trim())
          .where((schedule) => schedule.isNotEmpty)
          .toList(),
      'photoUrl': church.photoUrl.trim(),
      'moreInfo': church.moreInfo.trim(),
      'mapsUrl': church.mapsUrl.trim(),
      'ownerId': church.ownerId,
      'ownerRole': church.ownerRole,
      'status': church.status,
      'updatedAt': Timestamp.fromDate(now),
    };

    if (church.id.isEmpty) {
      await _churches.add({
        ...data,
        'createdAt': Timestamp.fromDate(now),
      });
      return;
    }

    await _churches.doc(church.id).set(data, SetOptions(merge: true));
  }

  Future<void> deleteChurch(String churchId) async {
    await _churches.doc(churchId).delete();
  }

  Stream<List<ManagedUserRecord>> watchUsers({String? role}) {
    return _users.snapshots().map((snapshot) {
      var users =
          snapshot.docs.map(ManagedUserRecord.fromDoc).toList(growable: false);
      if (role != null && role.isNotEmpty) {
        users = users
            .where((user) => user.role == role)
            .toList(growable: false);
      }
      users.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return users;
    });
  }

  Future<void> updateUserRecord(
    String userId,
    Map<String, dynamic> data,
  ) async {
    await _users.doc(userId).set(
      {
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> setUserActive(String userId, bool isActive) async {
    await updateUserRecord(userId, {'isActive': isActive});
  }

  Stream<List<ContactMessageRecord>> watchContactMessages() {
    return _messages.orderBy('createdAt', descending: true).snapshots().map(
          (snapshot) =>
              snapshot.docs.map(ContactMessageRecord.fromDoc).toList(),
        );
  }

  Future<void> createContactMessage({
    required String name,
    required String email,
    required String subject,
    required String message,
  }) async {
    await _messages.add({
      'name': name.trim(),
      'email': email.trim(),
      'subject': subject.trim(),
      'message': message.trim(),
      'status': 'new',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateContactMessageStatus(String id, String status) async {
    await _messages.doc(id).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<OfferingRecord>> watchOfferings({
    String? pastorId,
    String? missionaryId,
  }) {
    return _offerings.orderBy('date', descending: true).snapshots().map(
      (snapshot) {
        var offerings = snapshot.docs.map(OfferingRecord.fromDoc).toList();
        if (pastorId != null && pastorId.isNotEmpty) {
          offerings = offerings
              .where((offering) => offering.pastorId == pastorId)
              .toList();
        }
        if (missionaryId != null && missionaryId.isNotEmpty) {
          offerings = offerings
              .where((offering) => offering.missionaryId == missionaryId)
              .toList();
        }
        return offerings;
      },
    );
  }

  Future<void> submitOffering({
    required String pastorId,
    required String pastorName,
    required String missionaryId,
    required String missionaryName,
    required double amount,
  }) async {
    await _offerings.add({
      'pastorId': pastorId,
      'pastorName': pastorName,
      'missionaryId': missionaryId,
      'missionaryName': missionaryName,
      'amount': amount,
      'status': 'pending',
      'date': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateOfferingStatus(String offeringId, String status) async {
    await _offerings.doc(offeringId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<MonthlyUpdateRecord>> watchMonthlyUpdates({
    String? missionaryId,
    bool approvedOnly = false,
  }) {
    return _monthlyUpdates.orderBy('date', descending: true).snapshots().map(
      (snapshot) {
        var updates = snapshot.docs.map(MonthlyUpdateRecord.fromDoc).toList();
        if (missionaryId != null && missionaryId.isNotEmpty) {
          updates = updates
              .where((update) => update.missionaryId == missionaryId)
              .toList();
        }
        if (approvedOnly) {
          updates = updates
              .where((update) => update.status == 'approved')
              .toList();
        }
        return updates;
      },
    );
  }

  Future<void> saveMonthlyUpdate({
    String? updateId,
    required String missionaryId,
    required String missionaryName,
    required String content,
    String status = 'pending',
  }) async {
    final data = {
      'missionaryId': missionaryId,
      'missionaryName': missionaryName,
      'content': content.trim(),
      'status': status,
      'date': FieldValue.serverTimestamp(),
    };

    if (updateId == null || updateId.isEmpty) {
      await _monthlyUpdates.add(data);
      return;
    }

    await _monthlyUpdates.doc(updateId).set(data, SetOptions(merge: true));
  }

  Future<void> approveMonthlyUpdate(MonthlyUpdateRecord record) async {
    await _monthlyUpdates.doc(record.id).update({
      'status': 'approved',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await updateUserRecord(record.missionaryId, {
      'monthlyUpdate': record.content,
    });
  }

  Future<void> rejectMonthlyUpdate(String updateId) async {
    await _monthlyUpdates.doc(updateId).update({
      'status': 'rejected',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
