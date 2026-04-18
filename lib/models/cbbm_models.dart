import 'package:cloud_firestore/cloud_firestore.dart';

DateTime _toDateTime(dynamic value) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  return DateTime.now();
}

class SiteContent {
  final String homeTitle;
  final String homeSubtitle;
  final String homeVerse;
  final String homeVerseReference;
  final String aboutIntro;
  final String aboutMissionVision;
  final String aboutHistory;
  final String aboutBeliefs;
  final String contactAddress;
  final String contactPhone;
  final String contactEmail;
  final List<String> officeHours;
  final String facebookUrl;
  final String youtubeUrl;
  final String instagramUrl;
  final String tiktokUrl;

  const SiteContent({
    required this.homeTitle,
    required this.homeSubtitle,
    required this.homeVerse,
    required this.homeVerseReference,
    required this.aboutIntro,
    required this.aboutMissionVision,
    required this.aboutHistory,
    required this.aboutBeliefs,
    required this.contactAddress,
    required this.contactPhone,
    required this.contactEmail,
    required this.officeHours,
    required this.facebookUrl,
    required this.youtubeUrl,
    required this.instagramUrl,
    required this.tiktokUrl,
  });

  factory SiteContent.defaults() {
    return const SiteContent(
      homeTitle: 'Compañerismo Bíblico Bautista de México',
      homeSubtitle:
          'Unidos para fortalecer iglesias, servir a nuestros misioneros y llevar el Evangelio a todas las naciones.',
      homeVerse: '"La justicia, la justicia seguirás"',
      homeVerseReference: 'Deuteronomio 16:20',
      aboutIntro:
          'El Compañerismo Bíblico Bautista de México (CBBM) es un grupo de iglesias bautistas independientes comprometidas con la doctrina bíblica, la unidad ministerial y el cumplimiento de la Gran Comisión.',
      aboutMissionVision:
          'Nuestra misión es promover la unidad ministerial, la firmeza doctrinal y el trabajo conjunto entre iglesias bautistas independientes para cumplir la Gran Comisión. Nuestra visión es ver iglesias fuertes, misioneros respaldados y un testimonio fiel de Cristo en México y más allá.',
      aboutHistory:
          'El CBBM nace del legado doctrinal y misionero de iglesias bautistas fundamentales comprometidas con plantar iglesias, equipar pastores y sostener la obra misionera con bases bíblicas claras.',
      aboutBeliefs:
          'Creemos en las Sagradas Escrituras como la Palabra infalible de Dios; en la Trinidad; en la deidad, muerte, resurrección y regreso de Cristo; en la iglesia local autónoma; y en la responsabilidad misionera de anunciar el Evangelio.',
      contactAddress: 'Ciudad de México, México',
      contactPhone: '(55) 1234-5678',
      contactEmail: 'info@cbbmx.org',
      officeHours: [
        'Lunes a Viernes: 9:00 AM - 6:00 PM',
        'Sábado: 9:00 AM - 2:00 PM',
        'Domingo: Cerrado',
      ],
      facebookUrl: 'https://www.facebook.com/',
      youtubeUrl: 'https://www.youtube.com/CBBMx',
      instagramUrl: 'https://www.instagram.com/cbb.mx',
      tiktokUrl: 'https://www.tiktok.com/cbbmx',
    );
  }

  factory SiteContent.fromMap(Map<String, dynamic>? data) {
    final defaults = SiteContent.defaults();
    final values = data ?? <String, dynamic>{};
    return SiteContent(
      homeTitle: values['homeTitle'] ?? defaults.homeTitle,
      homeSubtitle: values['homeSubtitle'] ?? defaults.homeSubtitle,
      homeVerse: values['homeVerse'] ?? defaults.homeVerse,
      homeVerseReference:
          values['homeVerseReference'] ?? defaults.homeVerseReference,
      aboutIntro: values['aboutIntro'] ?? defaults.aboutIntro,
      aboutMissionVision:
          values['aboutMissionVision'] ?? defaults.aboutMissionVision,
      aboutHistory: values['aboutHistory'] ?? defaults.aboutHistory,
      aboutBeliefs: values['aboutBeliefs'] ?? defaults.aboutBeliefs,
      contactAddress: values['contactAddress'] ?? defaults.contactAddress,
      contactPhone: values['contactPhone'] ?? defaults.contactPhone,
      contactEmail: values['contactEmail'] ?? defaults.contactEmail,
      officeHours: (values['officeHours'] as List<dynamic>? ?? defaults.officeHours)
          .map((item) => item.toString())
          .toList(),
      facebookUrl: values['facebookUrl'] ?? defaults.facebookUrl,
      youtubeUrl: values['youtubeUrl'] ?? defaults.youtubeUrl,
      instagramUrl: values['instagramUrl'] ?? defaults.instagramUrl,
      tiktokUrl: values['tiktokUrl'] ?? defaults.tiktokUrl,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'homeTitle': homeTitle,
      'homeSubtitle': homeSubtitle,
      'homeVerse': homeVerse,
      'homeVerseReference': homeVerseReference,
      'aboutIntro': aboutIntro,
      'aboutMissionVision': aboutMissionVision,
      'aboutHistory': aboutHistory,
      'aboutBeliefs': aboutBeliefs,
      'contactAddress': contactAddress,
      'contactPhone': contactPhone,
      'contactEmail': contactEmail,
      'officeHours': officeHours,
      'facebookUrl': facebookUrl,
      'youtubeUrl': youtubeUrl,
      'instagramUrl': instagramUrl,
      'tiktokUrl': tiktokUrl,
    };
  }
}

class ChurchRecord {
  final String id;
  final String name;
  final String pastorName;
  final String state;
  final String city;
  final String address;
  final List<String> schedules;
  final String photoUrl;
  final String moreInfo;
  final String mapsUrl;
  final String ownerId;
  final String ownerRole;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ChurchRecord({
    required this.id,
    required this.name,
    required this.pastorName,
    required this.state,
    required this.city,
    required this.address,
    required this.schedules,
    required this.photoUrl,
    required this.moreInfo,
    required this.mapsUrl,
    required this.ownerId,
    required this.ownerRole,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChurchRecord.empty() {
    final now = DateTime.now();
    return ChurchRecord(
      id: '',
      name: '',
      pastorName: '',
      state: '',
      city: '',
      address: '',
      schedules: const [],
      photoUrl: '',
      moreInfo: '',
      mapsUrl: '',
      ownerId: '',
      ownerRole: '',
      status: 'pending',
      createdAt: now,
      updatedAt: now,
    );
  }

  factory ChurchRecord.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return ChurchRecord(
      id: doc.id,
      name: data['name'] ?? '',
      pastorName: data['pastorName'] ?? '',
      state: data['state'] ?? '',
      city: data['city'] ?? '',
      address: data['address'] ?? '',
      schedules: (data['schedules'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      photoUrl: data['photoUrl'] ?? '',
      moreInfo: data['moreInfo'] ?? '',
      mapsUrl: data['mapsUrl'] ?? '',
      ownerId: data['ownerId'] ?? '',
      ownerRole: data['ownerRole'] ?? '',
      status: data['status'] ?? 'pending',
      createdAt: _toDateTime(data['createdAt']),
      updatedAt: _toDateTime(data['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'pastorName': pastorName,
      'state': state,
      'city': city,
      'address': address,
      'schedules': schedules,
      'photoUrl': photoUrl,
      'moreInfo': moreInfo,
      'mapsUrl': mapsUrl,
      'ownerId': ownerId,
      'ownerRole': ownerRole,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}

class ManagedUserRecord {
  final String id;
  final String email;
  final String role;
  final String name;
  final String church;
  final String field;
  final String bio;
  final String photoUrl;
  final String startDate;
  final String supportedBy;
  final String phone;
  final bool isActive;
  final String monthlyUpdate;

  const ManagedUserRecord({
    required this.id,
    required this.email,
    required this.role,
    required this.name,
    required this.church,
    required this.field,
    required this.bio,
    required this.photoUrl,
    required this.startDate,
    required this.supportedBy,
    required this.phone,
    required this.isActive,
    required this.monthlyUpdate,
  });

  factory ManagedUserRecord.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return ManagedUserRecord(
      id: doc.id,
      email: data['email'] ?? '',
      role: data['role'] ?? 'user',
      name: data['name'] ?? '',
      church: data['church'] ?? '',
      field: data['field'] ?? '',
      bio: data['bio'] ?? '',
      photoUrl: data['photoUrl'] ?? '',
      startDate: data['startDate'] ?? '',
      supportedBy: data['supportedBy'] ?? '',
      phone: data['phone'] ?? '',
      isActive: data['isActive'] ?? true,
      monthlyUpdate: data['monthlyUpdate'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'role': role,
      'name': name,
      'church': church,
      'field': field,
      'bio': bio,
      'photoUrl': photoUrl,
      'startDate': startDate,
      'supportedBy': supportedBy,
      'phone': phone,
      'isActive': isActive,
      'monthlyUpdate': monthlyUpdate,
    };
  }
}

class PublicationRecord {
  final String id;
  final String userId;
  final String userName;
  final String userRole;
  final String text;
  final String imageUrl;
  final String videoUrl;
  final bool isPinned;
  final String status;
  final DateTime createdAt;

  const PublicationRecord({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userRole,
    required this.text,
    required this.imageUrl,
    required this.videoUrl,
    required this.isPinned,
    required this.status,
    required this.createdAt,
  });

  factory PublicationRecord.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return PublicationRecord(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Usuario',
      userRole: data['userRole'] ?? 'user',
      text: data['text'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      videoUrl: data['videoUrl'] ?? '',
      isPinned: data['isPinned'] ?? false,
      status: data['status'] ?? 'published',
      createdAt: _toDateTime(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'userRole': userRole,
      'text': text,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'isPinned': isPinned,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

class ContactMessageRecord {
  final String id;
  final String name;
  final String email;
  final String subject;
  final String message;
  final String status;
  final DateTime createdAt;

  const ContactMessageRecord({
    required this.id,
    required this.name,
    required this.email,
    required this.subject,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  factory ContactMessageRecord.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return ContactMessageRecord(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      subject: data['subject'] ?? '',
      message: data['message'] ?? '',
      status: data['status'] ?? 'new',
      createdAt: _toDateTime(data['createdAt']),
    );
  }
}

class OfferingRecord {
  final String id;
  final String pastorId;
  final String pastorName;
  final String missionaryId;
  final String missionaryName;
  final double amount;
  final String status;
  final DateTime date;

  const OfferingRecord({
    required this.id,
    required this.pastorId,
    required this.pastorName,
    required this.missionaryId,
    required this.missionaryName,
    required this.amount,
    required this.status,
    required this.date,
  });

  factory OfferingRecord.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return OfferingRecord(
      id: doc.id,
      pastorId: data['pastorId'] ?? '',
      pastorName: data['pastorName'] ?? '',
      missionaryId: data['missionaryId'] ?? '',
      missionaryName: data['missionaryName'] ?? '',
      amount: (data['amount'] as num?)?.toDouble() ?? 0,
      status: data['status'] ?? 'pending',
      date: _toDateTime(data['date']),
    );
  }
}

class MonthlyUpdateRecord {
  final String id;
  final String missionaryId;
  final String missionaryName;
  final String content;
  final String status;
  final DateTime date;

  const MonthlyUpdateRecord({
    required this.id,
    required this.missionaryId,
    required this.missionaryName,
    required this.content,
    required this.status,
    required this.date,
  });

  factory MonthlyUpdateRecord.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return MonthlyUpdateRecord(
      id: doc.id,
      missionaryId: data['missionaryId'] ?? '',
      missionaryName: data['missionaryName'] ?? '',
      content: data['content'] ?? '',
      status: data['status'] ?? 'pending',
      date: _toDateTime(data['date']),
    );
  }
}
