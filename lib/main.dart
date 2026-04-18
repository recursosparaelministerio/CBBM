import 'dart:ui';

import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'screens/cbbm_workspaces.dart';
import 'services/auth_service.dart';

class Publication {
  final String id;
  final String userId;
  final String userName;
  final String userRole;
  final String? text;
  final String? imageUrl;
  final String? videoUrl;
  final Timestamp createdAt;
  final bool isPinned;

  Publication({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userRole,
    this.text,
    this.imageUrl,
    this.videoUrl,
    required this.createdAt,
    required this.isPinned,
  });

  factory Publication.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Publication(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Usuario',
      userRole: data['userRole'] ?? 'user',
      text: data['text'],
      imageUrl: data['imageUrl'],
      videoUrl: data['videoUrl'],
      createdAt: data['createdAt'] ?? Timestamp.now(),
      isPinned: data['isPinned'] ?? false,
    );
  }
}

// SHARED DIALOG FOR CREATING PUBLICATIONS
Future<void> _showCreatePublicationDialog(BuildContext context) async {
  final textController = TextEditingController();
  final imageUrlController = TextEditingController();
  final videoUrlController = TextEditingController();
  final authService = AuthService();
  final currentUser = await authService.getCurrentUser();

  if (currentUser == null) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes iniciar sesión para publicar')),
      );
    }
    return;
  }

  if (!context.mounted) return;
  showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Crear Publicación'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: textController,
                decoration: const InputDecoration(
                  labelText: 'Texto',
                  hintText: '¿Qué estás pensando?',
                  border: OutlineInputBorder(),
                ),
                maxLines: 5,
              ),
              const SizedBox(height: 15),
              TextField(
                controller: imageUrlController,
                decoration: const InputDecoration(
                  labelText: 'URL de la Imagen (opcional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.image),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: videoUrlController,
                decoration: const InputDecoration(
                  labelText: 'URL del Video (opcional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.videocam),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final text = textController.text;
              final imageUrl = imageUrlController.text;
              final videoUrl = videoUrlController.text;

              if (text.isEmpty && imageUrl.isEmpty && videoUrl.isEmpty) {
                return;
              }

              try {
                await FirebaseFirestore.instance.collection('publications').add({
                  'userId': currentUser.id,
                  'userName': currentUser.name ?? currentUser.email,
                  'userRole': currentUser.role,
                  'text': text.isNotEmpty ? text : null,
                  'imageUrl': imageUrl.isNotEmpty ? imageUrl : null,
                  'videoUrl': videoUrl.isNotEmpty ? videoUrl : null,
                  'createdAt': FieldValue.serverTimestamp(),
                  'isPinned': false,
                });

                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Publicación creada con éxito')),
                  );
                }
              } catch (e) {
                if (dialogContext.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error al publicar: $e')),
                  );
                }
              }
            },
            child: const Text('Publicar'),
          ),
        ],
      );
    },
  );
}

class _YoutubePlayerDialog extends StatefulWidget {
  final String videoId;
  const _YoutubePlayerDialog({required this.videoId});

  @override
  State<_YoutubePlayerDialog> createState() => _YoutubePlayerDialogState();
}

class _YoutubePlayerDialogState extends State<_YoutubePlayerDialog> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: YoutubePlayer(
        controller: _controller,
        showVideoProgressIndicator: true,
        progressIndicatorColor: const Color(0xFFBD9E65),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class PublicationCard extends StatelessWidget {
  final Publication publication;
  const PublicationCard({super.key, required this.publication});

  Future<void> _deletePublication(BuildContext context) async {
    final bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: const Text('¿Estás seguro de que quieres eliminar esta publicación?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance.collection('publications').doc(publication.id).delete();
        // 'context' is captured and should be checked with 'mounted' but this is a StatelessWidget.
        // In a real app, this should be handled more carefully, maybe by not using context after an async gap.
        // For this case, it's likely fine.
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Publicación eliminada')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al eliminar: $e')),
          );
        }
      }
    }
  }

  void _launchURL(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      throw 'Could not launch $url';
    }
  }

  void _showVideoPlayerDialog(BuildContext context, String videoId) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          contentPadding: EdgeInsets.zero,
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: _YoutubePlayerDialog(videoId: videoId),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final videoUrl = publication.videoUrl;
    String? videoId;
    if (videoUrl != null && videoUrl.isNotEmpty) {
      videoId = YoutubePlayer.convertUrlToId(videoUrl);
    }

    // Nota: Llamar a AuthService().getCurrentUser() en un método de construcción es ineficiente.
    // En una aplicación real, esto debería manejarse con una solución de gestión de estado como Provider.
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFBD9E65),
                  child: Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        publication.userName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        '${publication.userRole} - ${publication.createdAt.toDate().day}/${publication.createdAt.toDate().month}/${publication.createdAt.toDate().year}',
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                if (publication.isPinned)
                  const Icon(Icons.push_pin, color: Color(0xFFBD9E65), size: 20),
                FutureBuilder<AppUser?>(
                  future: AuthService().getCurrentUser(),
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data != null) {
                      final appUser = snapshot.data!;
                      if (appUser.id == publication.userId || appUser.role == 'admin') {
                        return IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.grey),
                          onPressed: () => _deletePublication(context),
                        );
                      }
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),
          if (publication.imageUrl != null && publication.imageUrl!.isNotEmpty)
            Image.network(
              publication.imageUrl!,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[200],
                  padding: const EdgeInsets.all(20),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.broken_image, size: 50, color: Colors.grey),
                      SizedBox(height: 10),
                      Text(
                        'No se pudo cargar la imagen.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                      Text(
                        '(Asegúrate de que sea un enlace directo a la imagen, no a una página web)',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                );
              },
            ),
          if (videoId != null)
            GestureDetector(
              onTap: () => _showVideoPlayerDialog(context, videoId!),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Image.network(
                    YoutubePlayer.getThumbnail(videoId: videoId),
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 200,
                      color: Colors.black,
                      child: const Center(child: Icon(Icons.videocam, color: Colors.white)),
                    ),
                  ),
                  Container(
                    height: 200,
                    color: Colors.black.withValues(alpha: 0.2),
                  ),
                  const Icon(
                    Icons.play_circle_fill,
                    color: Colors.white,
                    size: 60,
                    shadows: [Shadow(color: Colors.black54, blurRadius: 10)],
                  ),
                ],
              ),
            )
          else if (publication.videoUrl != null && publication.videoUrl!.isNotEmpty)
            GestureDetector(
              onTap: () => _launchURL(publication.videoUrl!),
              child: Container(
                color: Colors.black,
                height: 200,
                width: double.infinity,
                child: const Center(
                  child: Icon(Icons.play_circle_fill, color: Colors.white, size: 60),
                ),
              ),
            ),
          if (publication.text != null && publication.text!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(15),
              child: Text(
                publication.text!,
                style: const TextStyle(fontSize: 15, height: 1.4),
              ),
            ),
        ],
      ),
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Compañerismo Bíblico Bautista de México',
      theme: ThemeData(
        colorScheme: const ColorScheme.light(
          primary: Color(0xFFBD9E65),
          surface: Colors.white,
          onSurface: Colors.black,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  final List<Widget>? pages;

  const MainPage({super.key, this.pages});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  List<Widget> get _pages => widget.pages ??
      const [
        PublicHomeView(),
        AboutContentView(),
        ChurchDirectoryView(),
        MissionaryDirectoryView(),
        ContactSectionView(),
      ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _launchURL(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      throw 'Could not launch $url';
    }
  }

  void _openLoginScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final showDesktopNavigation = screenWidth >= 1100;
    final useCompactSocialMenu = !showDesktopNavigation && screenWidth < 640;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFBD9E65),
        elevation: 2,
        shadowColor: Colors.black26,
        title: Row(
          children: [
            Image.asset('assets/images/logo.png', height: 32),
            const SizedBox(width: 12),
            const Text(
              'CBBM',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: showDesktopNavigation ? [
          // Navigation buttons for landscape
          _buildNavButton('Inicio', 0),
          _buildNavButton('¿Quiénes Somos?', 1),
          _buildNavButton('Iglesias', 2),
          _buildNavButton('Misioneros', 3),
          _buildNavButton('Contacto', 4),
          const SizedBox(width: 10),
          // Access button
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            child: TextButton(
              onPressed: _openLoginScreen,
              style: TextButton.styleFrom(
                backgroundColor: Colors.white.withAlpha(51),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Acceso',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          ..._buildSocialIconButtons(),
        ] : [
          if (useCompactSocialMenu)
            _buildSocialMenuButton()
          else
            ..._buildSocialIconButtons(),
        ],
      ),
      drawer: showDesktopNavigation ? null : _buildDrawer(context),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF5F5F5), Color(0xFFE0E0E0)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _pages[_selectedIndex],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Container(
        color: const Color(0xFFBD9E65),
        child: SafeArea(
          child: Column(
            children: [
              // Header del drawer
              Container(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Image.asset('assets/images/logo.png', height: 40),
                    const SizedBox(width: 12),
                    const Text(
                      'CBBM',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(color: Colors.white24),

              // Navigation items
              _buildDrawerItem(
                context,
                icon: Icons.home,
                title: 'Inicio',
                index: 0,
              ),
              _buildDrawerItem(
                context,
                icon: Icons.info,
                title: '¿Quiénes Somos?',
                index: 1,
              ),
              _buildDrawerItem(
                context,
                icon: Icons.location_on,
                title: 'Iglesias',
                index: 2,
              ),
              _buildDrawerItem(
                context,
                icon: Icons.people,
                title: 'Misioneros',
                index: 3,
              ),
              _buildDrawerItem(
                context,
                icon: Icons.contact_mail,
                title: 'Contacto',
                index: 4,
              ),

              const Divider(color: Colors.white24),

              // Access button in drawer
              Container(
                margin: const EdgeInsets.all(16),
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close drawer
                    _openLoginScreen();
                  },
                  icon: const Icon(Icons.login, color: Color(0xFFBD9E65)),
                  label: const Text(
                    'Acceso',
                    style: TextStyle(
                      color: Color(0xFFBD9E65),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),

              const Spacer(),

              // Footer
              Container(
                padding: const EdgeInsets.all(16),
                child: const Text(
                  '"La justicia, la justicia seguirás"',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerItem(BuildContext context, {required IconData icon, required String title, required int index}) {
    final isSelected = _selectedIndex == index;
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? Colors.white : Colors.white70,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.white70,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onTap: () {
        _onItemTapped(index);
        Navigator.of(context).pop(); // Close drawer
      },
      tileColor: isSelected ? Colors.white.withAlpha(25) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Widget _buildNavButton(String title, int index) {
    final isSelected = _selectedIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: TextButton(
        onPressed: () => _onItemTapped(index),
        style: TextButton.styleFrom(
          backgroundColor: isSelected ? Colors.white.withAlpha(51) : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSocialIconButtons() {
    return [
      IconButton(
        icon: const FaIcon(FontAwesomeIcons.facebook, color: Colors.white, size: 20),
        onPressed: () => _launchURL('https://www.facebook.com/'),
        tooltip: 'Facebook',
      ),
      IconButton(
        icon: const FaIcon(FontAwesomeIcons.youtube, color: Colors.white, size: 20),
        onPressed: () => _launchURL('https://www.youtube.com/CBBMx'),
        tooltip: 'YouTube',
      ),
      IconButton(
        icon: const FaIcon(FontAwesomeIcons.instagram, color: Colors.white, size: 20),
        onPressed: () => _launchURL('https://www.instagram.com/cbb.mx'),
        tooltip: 'Instagram',
      ),
      IconButton(
        icon: const FaIcon(FontAwesomeIcons.tiktok, color: Colors.white, size: 20),
        onPressed: () => _launchURL('https://www.tiktok.com/cbbmx'),
        tooltip: 'TikTok',
      ),
    ];
  }

  Widget _buildSocialMenuButton() {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: Colors.white),
      tooltip: 'Redes sociales',
      onSelected: _launchURL,
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: 'https://www.facebook.com/',
          child: Text('Facebook'),
        ),
        PopupMenuItem(
          value: 'https://www.youtube.com/CBBMx',
          child: Text('YouTube'),
        ),
        PopupMenuItem(
          value: 'https://www.instagram.com/cbb.mx',
          child: Text('Instagram'),
        ),
        PopupMenuItem(
          value: 'https://www.tiktok.com/cbbmx',
          child: Text('TikTok'),
        ),
      ],
    );
  }
}

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  final Stream<QuerySnapshot> _publicationsStream = FirebaseFirestore.instance
      .collection('publications')
      .orderBy('isPinned', descending: true)
      .orderBy('createdAt', descending: true)
      .snapshots();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Hero Section - Welcome
          Container(
            height: MediaQuery.of(context).size.height * 0.7,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage('https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?ixid=M3wzOTE5Mjl8MHwxfHNlYXJjaHwxMXx8Y2h1cmNofGVufDB8fHx8MTc1NTUxNjg2N3ww&ixlib=rb-4.1.0&w=1366&q=70&auto=format&fit=crop&w=1950&q=80'),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(Colors.black38, BlendMode.darken),
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Bienvenido al',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w300,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Compañerismo Bíblico Bautista de México',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black45,
                          offset: Offset(2, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    '"La justicia, la justicia seguirás"',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w300,
                      color: Colors.white,
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Color.fromRGBO(189, 158, 101, 0.9),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: const Text(
                      'Deuteronomio 16:20',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Mission Section
          Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFBD9E65), Color(0xFF8B7355)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 15,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.church,
                    color: Colors.white,
                    size: 50,
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Nuestra Misión',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Promover la unidad ministerial, la firmeza doctrinal y el trabajo conjunto entre iglesias bautistas independientes para cumplir la Gran Comisión de llevar el Evangelio de Jesucristo a todas las naciones.',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),

          // Publications Feed
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 30.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Publicaciones Recientes',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFBD9E65),
                  ),
                ),
                const SizedBox(height: 20),
                StreamBuilder<QuerySnapshot>(
                  stream: _publicationsStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      // Muestra el error real, que suele contener el enlace para crear el índice
                      return SelectableText('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red));
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.data!.docs.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20.0),
                          child: Text(
                            'Aún no hay publicaciones.',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: snapshot.data!.docs.length,
                      itemBuilder: (context, index) {
                        final doc = snapshot.data!.docs[index];
                        final publication = Publication.fromFirestore(doc);
                        return PublicationCard(
                          key: ValueKey(publication.id),
                          publication: publication,
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),

          // Footer
          Container(
            margin: const EdgeInsets.only(top: 30),
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFBD9E65), Color(0xFF8B7355)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: const Column(
              children: [
                Text(
                  '¡Bienvenido a nuestra familia!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 10),
                Text(
                  'Conectamos iglesias, apoyamos misioneros y promovemos el crecimiento espiritual en toda la República Mexicana.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 15),
                Text(
                  '"Bendito sea Jehová, día tras día nos lleva la carga"',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 5),
                Text(
                  'Salmos 68:19',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class QuienesSomosContent extends StatelessWidget {
  const QuienesSomosContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with glass effect
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFBD9E65).withAlpha(204),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withAlpha(51)),
                ),
                padding: const EdgeInsets.all(20),
                child: const Text(
                  '¿Quiénes Somos?',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Introduction
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(230),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(25),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Text(
              'El Compañerismo Bíblico Bautista de México (CBBM) es un grupo de Iglesias Bautistas Independientes identificadas con la Doctrina Bíblica vertida en los Artículos de Fe y cuyo propósito es cumplir la Gran Comisión promoviendo la unidad ministerial, la firmeza doctrinal y el trabajo conjunto para llevar el Evangelio de Jesucristo a todas las naciones.',
              style: TextStyle(fontSize: 16, height: 1.5),
            ),
          ),
          const SizedBox(height: 20),
          // Misión y Visión
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFBD9E65), Color(0xFF8B7355)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.white.withAlpha(77)),
                ),
                padding: const EdgeInsets.all(20),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Misión y Visión',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Nuestra misión es promover la unidad ministerial, la firmeza doctrinal y el trabajo conjunto entre iglesias bautistas independientes para cumplir la Gran Comisión de llevar el Evangelio de Jesucristo a todas las naciones. Aspiramos a ser un faro de verdad bíblica, equipando a las iglesias con recursos, formación y apoyo mutuo para expandir el Reino de Dios en México y más allá.',
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Historia y Fundación
          const Text(
            'Historia y Fundación',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFFBD9E65),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F0F0),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFBD9E65).withAlpha(77)),
            ),
            child: const Text(
              'Las Raíces del Compañerismo Bautista Bíblico Internacional (BBFI)\n\n'
              'En mayo de 1950, aproximadamente 100 pastores y misioneros fueron guiados por Dios para iniciar un nuevo movimiento fundamental, misionero y bautista, que enfatizaría el ministerio de plantar iglesias en todo el mundo.\n\n'
              'El CBBM o Compañerismo Bíblico Bautista de México es el resultado del ministerio, enseñanza y filosofía bíblica de los misioneros enviados por las Iglesias del BBFI de EUA.\n\n'
              'La Filosofía de Misiones del BBFI cree fuertemente en iglesias autónomas e indígenas.',
              style: TextStyle(fontSize: 16, height: 1.5),
            ),
          ),
          const SizedBox(height: 20),
          // Nuestras Creencias
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(242),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: const Color(0xFFBD9E65).withAlpha(77)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(25),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nuestras Creencias - Artículos de Fe',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFBD9E65),
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Creemos en las Sagradas Escrituras como Palabra infalible de Dios, en la Trinidad, en el nacimiento virginal de Cristo, en Su muerte expiatoria, en Su resurrección, en la seguridad eterna del creyente, en la iglesia local autónoma, en las ordenanzas del bautismo y la cena del Señor, en la segunda venida premilenial de Cristo, y en la responsabilidad misionera de llevar el Evangelio a todas las naciones.',
                      style: TextStyle(fontSize: 16, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class NuestrasIglesiasContent extends StatefulWidget {
  const NuestrasIglesiasContent({super.key});

  @override
  State<NuestrasIglesiasContent> createState() => _NuestrasIglesiasContentState();
}

class _NuestrasIglesiasContentState extends State<NuestrasIglesiasContent> {
  // Load from Firestore - initially empty
  final Map<String, Map<String, List<Church>>> churchData = {};

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFBD9E65).withAlpha(204),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withAlpha(51)),
                ),
                padding: const EdgeInsets.all(20),
                child: const Text(
                  'Nuestras Iglesias',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(230),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(25),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Text(
              'Contamos con iglesias afiliadas en diversas ciudades de México, cada una autónoma pero unida en la fe y misión. Explora por estado y ciudad para encontrar la iglesia más cercana.',
              style: TextStyle(fontSize: 16, height: 1.5),
            ),
          ),
          const SizedBox(height: 20),
          // List of states
          if (churchData.isEmpty)
            Container(
              padding: const EdgeInsets.all(40),
              alignment: Alignment.center,
              child: Column(
                children: [
                  Icon(Icons.church, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 20),
                  Text(
                    'No hay iglesias registradas aún',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Las iglesias aparecerán aquí cuando sean agregadas desde el panel de administración.',
                    style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...churchData.keys.map((state) {
              if (churchData[state]!.isEmpty) {
                return ExpansionTile(
                  title: Text(
                    state,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFBD9E65),
                    ),
                  ),
                  children: const [
                    ListTile(
                      title: Text('Aun no hay registro de iglesias en este estado'),
                    ),
                  ],
                );
              }
              return ExpansionTile(
                title: Text(
                  state,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFBD9E65),
                  ),
                ),
                children: churchData[state]!.keys.map((city) {
                  return ExpansionTile(
                    title: Text(
                      city,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    children: churchData[state]![city]!.map((church) {
                      return ListTile(
                        leading: Image.network(
                          church.photoUrl,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.church, size: 40),
                        ),
                        title: Text(church.name),
                        subtitle: Text('Pastor: ${church.pastor}'),
                        onTap: () {
                          debugPrint('Church tapped: ${church.name}');
                          _showChurchDetails(context, church);
                        },
                      );
                    }).toList(),
                  );
                }).toList(),
              );
            }),
          const SizedBox(height: 20),
          // Note about adding churches
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F0F0),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFBD9E65).withAlpha(77)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¿Quieres agregar tu iglesia?',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFBD9E65),
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Si eres pastor de una iglesia bautista independiente y deseas afiliarte al CBBM, contacta a nuestra oficina central para el proceso de afiliación.',
                  style: TextStyle(fontSize: 14, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showChurchDetails(BuildContext context, Church church) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(church.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.network(
                church.photoUrl,
                width: double.infinity,
                height: 150,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.church, size: 100),
              ),
              const SizedBox(height: 10),
              Text('Pastor: ${church.pastor}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text('Horarios de Servicio:', style: TextStyle(fontWeight: FontWeight.bold)),
              ...church.schedules.map((schedule) => Padding(
                padding: const EdgeInsets.only(left: 10, top: 5),
                child: Text('• $schedule'),
              )),
              const SizedBox(height: 10),
              const Text('Información:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(church.moreInfo),
              if (church.mapsUrl != null) ...[
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () => _launchURL(church.mapsUrl!),
                  icon: const Icon(Icons.map),
                  label: const Text('Ver ubicación'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFBD9E65),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _launchURL(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      throw 'Could not launch $url';
    }
  }
}

class Church {
  final String name;
  final String pastor;
  final List<String> schedules;
  final String photoUrl;
  final String moreInfo;
  final String? mapsUrl;

  Church({
    required this.name,
    required this.pastor,
    required this.schedules,
    required this.photoUrl,
    required this.moreInfo,
    this.mapsUrl,
  });
}

class NuestrosMisionerosContent extends StatefulWidget {
  const NuestrosMisionerosContent({super.key});

  @override
  State<NuestrosMisionerosContent> createState() => _NuestrosMisionerosContentState();
}

class _NuestrosMisionerosContentState extends State<NuestrosMisionerosContent> {
  // Load from Firestore
  List<Map<String, dynamic>> missionaries = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMissionaries();
  }

  Future<void> _loadMissionaries() async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('users')
          .where('role', isEqualTo: 'missionary')
          .get();

      setState(() {
        missionaries = snapshot.docs.map((doc) => {
          'id': doc.id,
          ...doc.data(),
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      debugPrint('Error loading missionaries: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with glass effect
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFBD9E65).withAlpha(204),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withAlpha(51)),
                ),
                padding: const EdgeInsets.all(20),
                child: const Text(
                  'Nuestros Misioneros',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(230),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(25),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Text(
              'Apoyamos a misioneros dedicados a llevar el Evangelio a diferentes partes del mundo. Cada uno sirve fielmente en su campo misionero, impactando comunidades con el amor de Cristo.',
              style: TextStyle(fontSize: 16, height: 1.5),
            ),
          ),
          const SizedBox(height: 30),
          // Missionaries Grid
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (missionaries.isEmpty)
            Container(
              padding: const EdgeInsets.all(40),
              alignment: Alignment.center,
              child: Column(
                children: [
                  Icon(Icons.people, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 20),
                  Text(
                    'No hay misioneros registrados aún',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Los misioneros aparecerán aquí cuando sean agregados desde el panel de administración.',
                    style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            LayoutBuilder(builder: (context, constraints) {
              int crossAxisCount = 2;
              if (constraints.maxWidth > 1200) {
                crossAxisCount = 5;
              } else if (constraints.maxWidth > 900) {
                crossAxisCount = 4;
              } else if (constraints.maxWidth > 600) {
                crossAxisCount = 3;
              }

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 0.7,
                ),
                itemCount: missionaries.length,
                itemBuilder: (context, index) {
                final missionary = missionaries[index];
                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MissionaryProfilePage(missionary: missionary),
                    ),
                  ),
                  child: Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        gradient: LinearGradient(
                          colors: [Colors.white, const Color(0xFFF5F5F5)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Photo
                          ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(15),
                              topRight: Radius.circular(15),
                            ),
                            child: Container(
                              height: 120,
                              width: double.infinity,
                              color: const Color(0xFFBD9E65),
                              child: const Icon(Icons.person, size: 60, color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Name
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              missionary['name'] ?? 'Sin nombre',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFBD9E65),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Field
                          Text(
                            missionary['field'] ?? 'Campo no especificado',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Since year
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFBD9E65).withAlpha(25),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Misionero registrado',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFBD9E65),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              );
            }),
          const SizedBox(height: 20),
          // Support section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFBD9E65), Color(0xFF8B7355)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Apoya Nuestra Obra Misionera',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 10),
                Text(
                  'Tus oraciones y ofrendas hacen posible que el Evangelio llegue a los confines de la tierra. Únete a nosotros en esta gran comisión.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ContactanosContent extends StatelessWidget {
  const ContactanosContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFBD9E65).withAlpha(204),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withAlpha(51)),
                ),
                padding: const EdgeInsets.all(20),
                child: const Text(
                  'Contáctanos',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          const SizedBox(height: 30),

          // Contact Information Cards
          Row(
            children: [
              Expanded(
                child: _buildContactCard(
                  context,
                  'Dirección',
                  'Ciudad de México, México',
                  Icons.location_on,
                  Colors.red,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: _buildContactCard(
                  context,
                  'Teléfono',
                  '(55) 1234-5678',
                  Icons.phone,
                  Colors.green,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: _buildContactCard(
                  context,
                  'Email',
                  'info@cbbmx.org',
                  Icons.email,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: _buildContactCard(
                  context,
                  'Redes Sociales',
                  'Síguenos',
                  Icons.share,
                  Colors.purple,
                ),
              ),
            ],
          ),

          const SizedBox(height: 30),

          // Contact Form
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(25),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Envíanos un Mensaje',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFBD9E65),
                  ),
                ),
                const SizedBox(height: 20),

                // Name Field
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Nombre',
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                ),
                const SizedBox(height: 15),

                // Email Field
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Correo Electrónico',
                    prefixIcon: const Icon(Icons.email),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 15),

                // Subject Field
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Asunto',
                    prefixIcon: const Icon(Icons.subject),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                ),
                const SizedBox(height: 15),

                // Message Field
                TextField(
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: 'Mensaje',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                ),
                const SizedBox(height: 20),

                // Send Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Implementar envío de mensaje
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Mensaje enviado exitosamente')),
                      );
                    },
                    icon: const Icon(Icons.send),
                    label: const Text('Enviar Mensaje'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFBD9E65),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // Social Media Links
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFBD9E65), Color(0xFF8B7355)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                const Text(
                  'Síguenos en Redes Sociales',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () => _launchURL('https://www.facebook.com/'),
                      icon: const FaIcon(FontAwesomeIcons.facebook, color: Colors.white, size: 30),
                      tooltip: 'Facebook',
                    ),
                    IconButton(
                      onPressed: () => _launchURL('https://www.youtube.com/'),
                      icon: const FaIcon(FontAwesomeIcons.youtube, color: Colors.white, size: 30),
                      tooltip: 'YouTube',
                    ),
                    IconButton(
                      onPressed: () => _launchURL('https://www.instagram.com/'),
                      icon: const FaIcon(FontAwesomeIcons.instagram, color: Colors.white, size: 30),
                      tooltip: 'Instagram',
                    ),
                    IconButton(
                      onPressed: () => _launchURL('https://www.tiktok.com/'),
                      icon: const FaIcon(FontAwesomeIcons.tiktok, color: Colors.white, size: 30),
                      tooltip: 'TikTok',
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // Office Hours
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFBD9E65).withAlpha(77)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Horario de Oficina',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFBD9E65),
                  ),
                ),
                SizedBox(height: 15),
                Text('Lunes a Viernes: 9:00 AM - 6:00 PM', style: TextStyle(fontSize: 16)),
                Text('Sábado: 9:00 AM - 2:00 PM', style: TextStyle(fontSize: 16)),
                Text('Domingo: Cerrado', style: TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(BuildContext context, String title, String subtitle, IconData icon, Color color) {
    return GestureDetector(
      onTap: () {
        // Implementar acción según el tipo de contacto
        if (title == 'Teléfono') {
          _launchURL('tel:+525512345678');
        } else if (title == 'Email') {
          _launchURL('mailto:info@cbbmx.org');
        }
      },
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(25),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
          border: Border.all(color: const Color(0xFFBD9E65).withAlpha(77)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 30, color: color),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFFBD9E65),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _launchURL(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      throw 'Could not launch $url';
    }
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  Route<void> _buildDashboardRoute(AppUser user) {
    return MaterialPageRoute<void>(
      builder: (routeContext) {
        Future<void> logout() async {
          await _authService.logout();
          if (!routeContext.mounted) return;
          Navigator.pushAndRemoveUntil(
            routeContext,
            MaterialPageRoute(builder: (_) => const MainPage()),
            (route) => false,
          );
        }

        if (user.role == 'admin') {
          return AdminDashboardWorkspace(onLogout: () {
            logout();
          });
        }
        if (user.role == 'missionary') {
          return MissionaryDashboardWorkspace(
            currentUser: user,
            onLogout: () {
              logout();
            },
          );
        }
        return PastorDashboardWorkspace(
          currentUser: user,
          onLogout: () {
            logout();
          },
        );
      },
    );
  }

  Future<void> _resetPassword() async {
    if (_emailController.text.trim().isEmpty) {
      setState(() {
        _errorMessage =
            'Escribe tu correo para enviarte el enlace de recuperación.';
      });
      return;
    }
    try {
      await _authService.sendPasswordResetEmail(_emailController.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Te enviamos un correo para restablecer tu contraseña.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  Future<void> _login() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = await _authService.login(
        _emailController.text,
        _passwordController.text,
      );

      if (user != null) {
        debugPrint('Login successful for user: ${user.email}, role: ${user.role}');
        if (!mounted) return;
        Navigator.pushReplacement(context, _buildDashboardRoute(user));
      } else {
        setState(() {
          _errorMessage = 'Usuario no encontrado o no autorizado';
        });
      }
    } catch (e) {
      if (mounted) {
        debugPrint('Login error: $e');
        setState(() {
          _errorMessage = 'Error de autenticación: ${e.toString()}';
          // Limpiamos el mensaje para que no muestre "Exception:"
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Acceso'),
        backgroundColor: const Color(0xFFBD9E65),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Card(
              elevation: 8,
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Iniciar Sesión',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFBD9E65),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Email Field
                    TextField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Correo Electrónico',
                        prefixIcon: const Icon(Icons.email),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 15),

                    // Password Field
                    TextField(
                      controller: _passwordController,
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: const Icon(Icons.lock),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      obscureText: _obscurePassword,
                      onSubmitted: (_) => _login(),
                    ),
                    const SizedBox(height: 20),

                    // Error Message
                    if (_errorMessage != null)
                      Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),

                    const SizedBox(height: 10),

                    // Login Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFBD9E65),
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text(
                                'Iniciar Sesión',
                                style: TextStyle(fontSize: 16, color: Colors.white),
                              ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Forgot Password
                    TextButton(
                      onPressed: _resetPassword,
                      child: const Text(
                        '¿Olvidaste tu contraseña?',
                        style: TextStyle(color: Color(0xFFBD9E65)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminDashboardWorkspace(
      onLogout: () => _logout(context),
    );
  }
}

// User Management Screen
class UserManagementScreen extends StatelessWidget {
  const UserManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const UserManagementWorkspace();
  }
}

// Placeholder screens for other admin functions
class PublicationsScreen extends StatelessWidget {
  const PublicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PublicationManagementWorkspace();
  }
}

class ChurchesManagementScreen extends StatelessWidget {
  const ChurchesManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ChurchManagementWorkspace();
  }
}

class MissionariesManagementScreen extends StatelessWidget {
  const MissionariesManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const MissionaryManagementWorkspace();
  }
}

class OfferingsScreen extends StatelessWidget {
  const OfferingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const OfferingManagementWorkspace();
  }
}

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ReportsWorkspace();
  }
}

class PastorDashboard extends StatefulWidget {
  const PastorDashboard({super.key});

  @override
  State<PastorDashboard> createState() => _PastorDashboardState();
}

class _PastorDashboardState extends State<PastorDashboard> {
  final AuthService _authService = AuthService();

  void _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppUser?>(
      future: _authService.getCurrentUser(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final currentUser = snapshot.data;
        if (currentUser == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const MainPage()),
            );
          });

          return const Scaffold(
            body: Center(child: Text('Sesión no disponible. Redirigiendo...')),
          );
        }

        return PastorDashboardWorkspace(
          currentUser: currentUser,
          onLogout: _logout,
        );
      },
    );
  }
}

class MissionaryDashboard extends StatefulWidget {
  const MissionaryDashboard({super.key});

  @override
  State<MissionaryDashboard> createState() => _MissionaryDashboardState();
}

class _MissionaryDashboardState extends State<MissionaryDashboard> {
  final AuthService _authService = AuthService();
  final _monthlyUpdateController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Load existing monthly update if available
    _loadCurrentUpdate();
  }

  Future<void> _loadCurrentUpdate() async {
    try {
      final currentUser = await _authService.getCurrentUser();
      if (currentUser != null) {
        // In production, load from Firestore
        // For demo, we can load from local storage or keep empty
      }
    } catch (e) {
      debugPrint('Error loading current update: $e');
    }
  }

  Future<void> _submitMonthlyUpdate() async {
    if (_monthlyUpdateController.text.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor escribe tu actualización mensual')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final currentUser = await _authService.getCurrentUser();
      if (currentUser != null) {
        // Save to Firestore
        await FirebaseFirestore.instance.collection('monthly_updates').add({
          'missionaryId': currentUser.id,
          'missionaryName': currentUser.name ?? 'Misionero',
          'content': _monthlyUpdateController.text,
          'date': FieldValue.serverTimestamp(),
          'status': 'pending', // Admin needs to approve
        });

        _monthlyUpdateController.clear();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Actualización enviada exitosamente')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al enviar actualización: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppUser?>(
      future: _authService.getCurrentUser(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final currentUser = snapshot.data;
        if (currentUser == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const MainPage()),
            );
          });

          return const Scaffold(
            body: Center(child: Text('Sesión no disponible. Redirigiendo...')),
          );
        }

        return MissionaryDashboardWorkspace(
          currentUser: currentUser,
          onLogout: _logout,
        );
      },
    );

    // ignore: dead_code
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Misionero'),
        backgroundColor: const Color(0xFFBD9E65),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFBD9E65), Color(0xFF8B7355)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '¡Bienvenido Misionero!',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Comparte el progreso de tu ministerio con la iglesia',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Monthly Update Section
                const Text(
                  'Actualización Mensual',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFBD9E65),
                  ),
                ),

                const SizedBox(height: 15),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(25),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Comparte lo que Dios ha hecho este mes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFBD9E65),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Describe las actividades, conversiones, desafios y necesidades de tu ministerio.',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _monthlyUpdateController,
                        maxLines: 8,
                        decoration: const InputDecoration(
                          hintText: 'Escribe tu actualización mensual aquí...',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Color(0xFFF5F5F5),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _isLoading ? null : _submitMonthlyUpdate,
                          icon: const Icon(Icons.send, color: Colors.white),
                          label: const Text('Enviar Actualización', style: TextStyle(color: Colors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFBD9E65),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Create Publication Section
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(25),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Crear Publicación Rápida',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFBD9E65),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Comparte una foto, un video o un breve texto con la comunidad.',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _showCreatePublicationDialog(context),
                          icon: const Icon(Icons.add_comment, color: Colors.white),
                          label: const Text('Crear Publicación', style: TextStyle(color: Colors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFBD9E65),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Prayer Requests Section
                const Text(
                  'Peticiones de Oración',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFBD9E65),
                  ),
                ),

                const SizedBox(height: 15),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(25),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Necesidades de Oración',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFBD9E65),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Las iglesias están orando por ti. Comparte tus peticiones específicas.',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      const SizedBox(height: 20),
                      // Example prayer requests - in production, load from Firestore
                      _buildPrayerRequest(
                        'Salud y Protección',
                        'Ora por la salud de mi familia durante esta temporada de lluvias.',
                        'Hace 3 días',
                      ),
                      const Divider(),
                      _buildPrayerRequest(
                        'Finanzas',
                        'Necesitamos fondos adicionales para el proyecto de construcción.',
                        'Hace 1 semana',
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            if (!mounted) return;
                            // Navigate to add prayer request
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Usa el panel actualizado para agregar peticiones.')),
                            );
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Agregar Petición'),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFBD9E65)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Support Received Section
                const Text(
                  'Apoyo Recibido',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFBD9E65),
                  ),
                ),

                const SizedBox(height: 15),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFBD9E65), Color(0xFF8B7355)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.favorite,
                        color: Colors.white,
                        size: 40,
                      ),
                      SizedBox(height: 15),
                      Text(
                        'Gracias por tu Servicio',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'La iglesia valora tu dedicación y sacrificio. ¡Sigue adelante!',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrayerRequest(String title, String description, String time) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
            const Icon(Icons.church, color: Color(0xFFBD9E65), size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                time,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.only(left: 28),
            child: Text(
              description,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}

class MissionaryProfilePage extends StatelessWidget {
  final Map<String, dynamic> missionary;

  const MissionaryProfilePage({super.key, required this.missionary});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Cover photo and basic info
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    missionary['photoUrl'] ?? 'https://via.placeholder.com/400',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: const Color(0xFFBD9E65),
                      child: const Icon(Icons.person, size: 100, color: Colors.white),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, Colors.black.withAlpha(179)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          missionary['name'] ?? 'Sin nombre',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFBD9E65).withAlpha(230),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Campo Misionero: ${missionary['field'] ?? 'No especificado'}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),

          // Profile content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Bio section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(25),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.person, color: Color(0xFFBD9E65)),
                            const SizedBox(width: 10),
                            const Text(
                              'Biografía',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFBD9E65),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Text(
                          missionary['bio'] ?? 'Información no disponible',
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.6,
                          ),
                          textAlign: TextAlign.justify,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Monthly update section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFBD9E65), Color(0xFF8B7355)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, color: Colors.white),
                            const SizedBox(width: 10),
                            const Text(
                              'Actualización del Último Mes',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Text(
                          missionary['monthlyUpdate'] ?? 'Actualización no disponible',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            height: 1.6,
                          ),
                          textAlign: TextAlign.justify,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Service info
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: const Color(0xFFBD9E65).withAlpha(77)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.timeline, color: Color(0xFFBD9E65)),
                            const SizedBox(width: 10),
                            const Text(
                              'Información de Servicio',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFBD9E65),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            const Icon(Icons.calendar_month, color: Color(0xFFBD9E65)),
                            const SizedBox(width: 10),
                            Text(
                              'Sirviendo desde: ${missionary['startDate'] ?? 'No especificado'}',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(Icons.church, color: Color(0xFFBD9E65)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Apoyado por: ${missionary['supportedBy'] ?? 'Compañerismo Bautista'}',
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Support call to action
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFBD9E65), Color(0xFF8B7355)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.favorite,
                          color: Colors.white,
                          size: 40,
                        ),
                        SizedBox(height: 15),
                        Text(
                          'Apoya esta Obra Misionera',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Tus oraciones y ofrendas hacen posible que el Evangelio llegue a más vidas. Considera apoyar este ministerio.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
