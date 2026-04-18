import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../models/cbbm_models.dart';
import '../services/auth_service.dart';
import '../services/cbbm_repository.dart';
import '../utils/cbbm_utils.dart';

Future<void> launchExternalUrl(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) {
    return;
  }
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri);
  }
}

class PublicHomeView extends StatelessWidget {
  const PublicHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = CbbmRepository();
    return StreamBuilder<SiteContent>(
      stream: repository.watchSiteContent(),
      builder: (context, contentSnapshot) {
        final content = contentSnapshot.data ?? SiteContent.defaults();
        return StreamBuilder<List<PublicationRecord>>(
          stream: repository.watchPublications(publishedOnly: true),
          builder: (context, publicationSnapshot) {
            final publications =
                publicationSnapshot.data ?? const <PublicationRecord>[];
            return StreamBuilder<List<MonthlyUpdateRecord>>(
              stream: repository.watchMonthlyUpdates(approvedOnly: true),
              builder: (context, updateSnapshot) {
                final updates =
                    updateSnapshot.data ?? const <MonthlyUpdateRecord>[];
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _HeroBanner(content: content),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final wide = constraints.maxWidth >= 950;
                            return Flex(
                              direction: wide ? Axis.horizontal : Axis.vertical,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _SectionCard(
                                        title: 'Comunidad',
                                        subtitle:
                                            'Publicaciones recientes, recursos y noticias del compañerismo.',
                                        trailing: ElevatedButton.icon(
                                          onPressed: () => showPublicationEditorDialog(
                                            context,
                                          ),
                                          icon: const Icon(
                                            Icons.add_comment,
                                            color: Colors.white,
                                          ),
                                          label: const Text(
                                            'Crear publicación',
                                            style:
                                                TextStyle(color: Colors.white),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xFFBD9E65),
                                          ),
                                        ),
                                        child: publications.isEmpty
                                            ? const _EmptyState(
                                                icon: Icons.article_outlined,
                                                title:
                                                    'Aún no hay publicaciones',
                                                message:
                                                    'Cuando la comunidad publique noticias o avances, aparecerán aquí.',
                                              )
                                            : Column(
                                                children: publications
                                                    .take(6)
                                                    .map(
                                                      (publication) =>
                                                          CommunityPublicationCard(
                                                        publication:
                                                            publication,
                                                      ),
                                                    )
                                                    .toList(),
                                              ),
                                      ),
                                      const SizedBox(height: 20),
                                      _SectionCard(
                                        title: 'Recursos y propósito',
                                        subtitle:
                                            'Un vistazo rápido al enfoque actual del CBBM.',
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: const [
                                            _InfoChipRow(
                                              icon: Icons.groups,
                                              title: 'Iglesias fortalecidas',
                                              description:
                                                  'Promovemos unidad doctrinal, colaboración ministerial y acompañamiento entre iglesias.',
                                            ),
                                            SizedBox(height: 12),
                                            _InfoChipRow(
                                              icon: Icons.public,
                                              title: 'Misión activa',
                                              description:
                                                  'Impulsamos la obra misionera con informes, oración y apoyo financiero organizado.',
                                            ),
                                            SizedBox(height: 12),
                                            _InfoChipRow(
                                              icon: Icons.handshake,
                                              title: 'Conexión pastoral',
                                              description:
                                                  'Los pastores pueden registrar iglesias, enviar ofrendas y acompañar a los misioneros.',
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  width: wide ? 20 : 0,
                                  height: wide ? 0 : 20,
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _SectionCard(
                                        title: 'Actualidad misionera',
                                        subtitle:
                                            'Las actualizaciones aprobadas más recientes.',
                                        child: updates.isEmpty
                                            ? const _EmptyState(
                                                icon: Icons.travel_explore,
                                                title:
                                                    'Sin actualizaciones aprobadas',
                                                message:
                                                    'Cuando un misionero publique avances aprobados, aparecerán aquí.',
                                              )
                                            : Column(
                                                children: updates
                                                    .take(4)
                                                    .map(
                                                      (update) =>
                                                          _UpdateListTile(
                                                        update: update,
                                                      ),
                                                    )
                                                    .toList(),
                                              ),
                                      ),
                                      const SizedBox(height: 20),
                                      _SectionCard(
                                        title: 'Canales oficiales',
                                        subtitle:
                                            'Accesos rápidos para seguir en contacto.',
                                        child: Wrap(
                                          spacing: 10,
                                          runSpacing: 10,
                                          children: [
                                            _SocialActionButton(
                                              label: 'Facebook',
                                              icon:
                                                  FontAwesomeIcons.facebook,
                                              url: content.facebookUrl,
                                            ),
                                            _SocialActionButton(
                                              label: 'YouTube',
                                              icon:
                                                  FontAwesomeIcons.youtube,
                                              url: content.youtubeUrl,
                                            ),
                                            _SocialActionButton(
                                              label: 'Instagram',
                                              icon:
                                                  FontAwesomeIcons.instagram,
                                              url: content.instagramUrl,
                                            ),
                                            _SocialActionButton(
                                              label: 'TikTok',
                                              icon: FontAwesomeIcons.tiktok,
                                              url: content.tiktokUrl,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class AboutContentView extends StatelessWidget {
  const AboutContentView({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SiteContent>(
      stream: CbbmRepository().watchSiteContent(),
      builder: (context, snapshot) {
        final content = snapshot.data ?? SiteContent.defaults();
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _PageHeader(title: '¿Quiénes Somos?'),
              const SizedBox(height: 20),
              _SectionCard(
                title: 'Introducción',
                child: Text(
                  content.aboutIntro,
                  style: const TextStyle(height: 1.6),
                ),
              ),
              const SizedBox(height: 20),
              _SectionCard(
                title: 'Misión y visión',
                child: Text(
                  content.aboutMissionVision,
                  style: const TextStyle(height: 1.6),
                ),
              ),
              const SizedBox(height: 20),
              _SectionCard(
                title: 'Historia',
                child: Text(
                  content.aboutHistory,
                  style: const TextStyle(height: 1.6),
                ),
              ),
              const SizedBox(height: 20),
              _SectionCard(
                title: 'Creencias',
                child: Text(
                  content.aboutBeliefs,
                  style: const TextStyle(height: 1.6),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ChurchDirectoryView extends StatefulWidget {
  const ChurchDirectoryView({super.key});

  @override
  State<ChurchDirectoryView> createState() => _ChurchDirectoryViewState();
}

class _ChurchDirectoryViewState extends State<ChurchDirectoryView> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ChurchRecord>>(
      stream: CbbmRepository().watchChurches(onlyApproved: true),
      builder: (context, snapshot) {
        final allChurches = snapshot.data ?? const <ChurchRecord>[];
        final filtered = allChurches.where((church) {
          final haystack = [
            church.name,
            church.pastorName,
            church.city,
            church.state,
            church.address,
          ].join(' ');
          return matchesSearch(haystack, _query);
        }).toList();
        final grouped = groupChurchesByLocation(filtered);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _PageHeader(title: 'Nuestras Iglesias'),
              const SizedBox(height: 20),
              TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Buscar por nombre, pastor, ciudad o estado',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: 20),
              FutureBuilder<AppUser?>(
                future: AuthService().getCurrentUser(),
                builder: (context, userSnapshot) {
                  final currentUser = userSnapshot.data;
                  if (currentUser == null ||
                      (currentUser.role != 'admin' &&
                          currentUser.role != 'pastor' &&
                          currentUser.role != 'missionary')) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChurchManagementWorkspace(
                              currentUser: currentUser,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit_location_alt),
                      label: const Text('Administrar iglesias'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFBD9E65),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  );
                },
              ),
              if (filtered.isEmpty)
                const _EmptyState(
                  icon: Icons.church_outlined,
                  title: 'No hay iglesias para mostrar',
                  message:
                      'Cuando las iglesias estén aprobadas y activas aparecerán en este directorio.',
                )
              else
                ...grouped.entries.map((stateEntry) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: ExpansionTile(
                      title: Text(
                        stateEntry.key,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFBD9E65),
                        ),
                      ),
                      children: stateEntry.value.entries.map((cityEntry) {
                        return ExpansionTile(
                          title: Text(cityEntry.key),
                          children: cityEntry.value
                              .map(
                                (church) => ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: const Color(0xFFBD9E65),
                                    backgroundImage: church.photoUrl.isNotEmpty
                                        ? NetworkImage(church.photoUrl)
                                        : null,
                                    child: church.photoUrl.isEmpty
                                        ? const Icon(
                                            Icons.church,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                  title: Text(church.name),
                                  subtitle: Text(
                                    '${church.pastorName} · ${church.address}',
                                  ),
                                  onTap: () => showChurchDetailsDialog(
                                    context,
                                    church,
                                  ),
                                ),
                              )
                              .toList(),
                        );
                      }).toList(),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

class MissionaryDirectoryView extends StatefulWidget {
  const MissionaryDirectoryView({super.key});

  @override
  State<MissionaryDirectoryView> createState() =>
      _MissionaryDirectoryViewState();
}

class _MissionaryDirectoryViewState extends State<MissionaryDirectoryView> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ManagedUserRecord>>(
      stream: CbbmRepository().watchUsers(role: 'missionary'),
      builder: (context, snapshot) {
        final missionaries = (snapshot.data ?? const <ManagedUserRecord>[])
            .where((user) => user.isActive)
            .where((user) {
              final haystack =
                  [user.name, user.field, user.supportedBy].join(' ');
              return matchesSearch(haystack, _query);
            })
            .toList();
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _PageHeader(title: 'Nuestros Misioneros'),
              const SizedBox(height: 20),
              TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Buscar por nombre o campo misionero',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: 20),
              if (missionaries.isEmpty)
                const _EmptyState(
                  icon: Icons.travel_explore,
                  title: 'No hay misioneros registrados',
                  message:
                      'Cuando el administrador cree cuentas de misioneros, aparecerán automáticamente aquí.',
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    var crossAxisCount = 1;
                    if (constraints.maxWidth >= 1200) {
                      crossAxisCount = 4;
                    } else if (constraints.maxWidth >= 900) {
                      crossAxisCount = 3;
                    } else if (constraints.maxWidth >= 600) {
                      crossAxisCount = 2;
                    }
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: missionaries.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        childAspectRatio: 0.82,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemBuilder: (context, index) {
                        final missionary = missionaries[index];
                        return _MissionaryCard(record: missionary);
                      },
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

class ContactSectionView extends StatefulWidget {
  const ContactSectionView({super.key});

  @override
  State<ContactSectionView> createState() => _ContactSectionViewState();
}

class _ContactSectionViewState extends State<ContactSectionView> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitMessage() async {
    if (_nameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _subjectController.text.trim().isEmpty ||
        _messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos del mensaje.')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      await CbbmRepository().createContactMessage(
        name: _nameController.text,
        email: _emailController.text,
        subject: _subjectController.text,
        message: _messageController.text,
      );
      _nameController.clear();
      _emailController.clear();
      _subjectController.clear();
      _messageController.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mensaje enviado correctamente.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No fue posible enviar el mensaje: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SiteContent>(
      stream: CbbmRepository().watchSiteContent(),
      builder: (context, snapshot) {
        final content = snapshot.data ?? SiteContent.defaults();
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _PageHeader(title: 'Contáctanos'),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final stacked = constraints.maxWidth < 760;
                  final cards = [
                    _ContactInfoCard(
                      title: 'Dirección',
                      subtitle: content.contactAddress,
                      icon: Icons.location_on,
                      onTap: () => launchExternalUrl(
                        'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(content.contactAddress)}',
                      ),
                    ),
                    _ContactInfoCard(
                      title: 'Teléfono',
                      subtitle: content.contactPhone,
                      icon: Icons.phone,
                      onTap: () => launchExternalUrl(
                        'tel:${content.contactPhone.replaceAll(RegExp(r"[^0-9+]"), "")}',
                      ),
                    ),
                    _ContactInfoCard(
                      title: 'Correo',
                      subtitle: content.contactEmail,
                      icon: Icons.email,
                      onTap: () =>
                          launchExternalUrl('mailto:${content.contactEmail}'),
                    ),
                  ];
                  if (stacked) {
                    return Column(
                      children: cards
                          .map(
                            (card) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: card,
                            ),
                          )
                          .toList(),
                    );
                  }
                  return Row(
                    children: [
                      for (var i = 0; i < cards.length; i++) ...[
                        Expanded(child: cards[i]),
                        if (i < cards.length - 1) const SizedBox(width: 12),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              _SectionCard(
                title: 'Envíanos un mensaje',
                child: Column(
                  children: [
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _subjectController,
                      decoration: const InputDecoration(
                        labelText: 'Asunto',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _messageController,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        labelText: 'Mensaje',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _submitting ? null : _submitMessage,
                        icon: const Icon(Icons.send),
                        label: Text(
                          _submitting ? 'Enviando...' : 'Enviar mensaje',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFBD9E65),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _SectionCard(
                title: 'Horario de oficina',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: content.officeHours
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(item),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class AdminDashboardWorkspace extends StatelessWidget {
  const AdminDashboardWorkspace({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final repository = CbbmRepository();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Administrador'),
        backgroundColor: const Color(0xFFBD9E65),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: onLogout,
          ),
        ],
      ),
      body: StreamBuilder<List<ChurchRecord>>(
        stream: repository.watchChurches(),
        builder: (context, churchSnapshot) {
          final churches = churchSnapshot.data ?? const <ChurchRecord>[];
          return StreamBuilder<List<ManagedUserRecord>>(
            stream: repository.watchUsers(),
            builder: (context, userSnapshot) {
              final users = userSnapshot.data ?? const <ManagedUserRecord>[];
              return StreamBuilder<List<OfferingRecord>>(
                stream: repository.watchOfferings(),
                builder: (context, offeringSnapshot) {
                  final offerings =
                      offeringSnapshot.data ?? const <OfferingRecord>[];
                  return StreamBuilder<List<ContactMessageRecord>>(
                    stream: repository.watchContactMessages(),
                    builder: (context, messageSnapshot) {
                      final messages =
                          messageSnapshot.data ?? const <ContactMessageRecord>[];
                      final missionaries = users
                          .where((user) => user.role == 'missionary')
                          .toList();
                      final activeUsers =
                          users.where((user) => user.isActive).length;
                      final pendingChurches = churches
                          .where((church) => church.status != 'approved')
                          .length;
                      final pendingOfferings = offerings
                          .where((offering) => offering.status == 'pending')
                          .length;
                      final totalOfferings = offerings.fold<double>(
                        0,
                        (sum, offering) => sum + offering.amount,
                      );

                      return SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _DashboardHero(
                              title: 'Gestión integral del CBBM',
                              subtitle:
                                  'Administra usuarios, contenido, iglesias, misioneros, ofrendas y reportes desde un solo panel.',
                            ),
                            const SizedBox(height: 20),
                            Wrap(
                              spacing: 14,
                              runSpacing: 14,
                              children: [
                                _MetricCard(
                                  label: 'Usuarios activos',
                                  value: '$activeUsers',
                                  icon: Icons.people,
                                ),
                                _MetricCard(
                                  label: 'Misioneros',
                                  value: '${missionaries.length}',
                                  icon: Icons.travel_explore,
                                ),
                                _MetricCard(
                                  label: 'Iglesias pendientes',
                                  value: '$pendingChurches',
                                  icon: Icons.church,
                                ),
                                _MetricCard(
                                  label: 'Ofrendas pendientes',
                                  value: '$pendingOfferings',
                                  icon: Icons.volunteer_activism,
                                ),
                                _MetricCard(
                                  label: 'Total ofrendado',
                                  value:
                                      '\$${totalOfferings.toStringAsFixed(0)}',
                                  icon: Icons.attach_money,
                                ),
                                _MetricCard(
                                  label: 'Mensajes nuevos',
                                  value:
                                      '${messages.where((message) => message.status == 'new').length}',
                                  icon: Icons.mail_outline,
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'Módulos administrativos',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFBD9E65),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 14,
                              runSpacing: 14,
                              children: [
                                _AdminActionCard(
                                  title: 'Usuarios',
                                  description:
                                      'Crear, editar, activar y desactivar cuentas.',
                                  icon: Icons.people_alt_outlined,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const UserManagementWorkspace(),
                                    ),
                                  ),
                                ),
                                _AdminActionCard(
                                  title: 'Contenido institucional',
                                  description:
                                      'Editar portada, quiénes somos y contacto.',
                                  icon: Icons.edit_note,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const ContentManagementWorkspace(),
                                    ),
                                  ),
                                ),
                                _AdminActionCard(
                                  title: 'Publicaciones',
                                  description:
                                      'Filtrar, editar, anclar y archivar publicaciones.',
                                  icon: Icons.article_outlined,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const PublicationManagementWorkspace(),
                                    ),
                                  ),
                                ),
                                _AdminActionCard(
                                  title: 'Iglesias',
                                  description:
                                      'Validar y administrar iglesias registradas.',
                                  icon: Icons.church_outlined,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const ChurchManagementWorkspace(),
                                    ),
                                  ),
                                ),
                                _AdminActionCard(
                                  title: 'Misioneros',
                                  description:
                                      'Completar perfiles y revisar informes mensuales.',
                                  icon: Icons.public,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const MissionaryManagementWorkspace(),
                                    ),
                                  ),
                                ),
                                _AdminActionCard(
                                  title: 'Ofrendas',
                                  description:
                                      'Aprobar o rechazar ofrendas enviadas por pastores.',
                                  icon: Icons.account_balance_wallet_outlined,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const OfferingManagementWorkspace(),
                                    ),
                                  ),
                                ),
                                _AdminActionCard(
                                  title: 'Reportes',
                                  description:
                                      'Consultar métricas y exportar un resumen CSV.',
                                  icon: Icons.insights,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const ReportsWorkspace(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            _SectionCard(
                              title: 'Actividad reciente',
                              subtitle:
                                  'Últimos mensajes recibidos por el formulario de contacto.',
                              child: messages.isEmpty
                                  ? const _EmptyState(
                                      icon: Icons.inbox_outlined,
                                      title: 'No hay mensajes',
                                      message:
                                          'Los mensajes enviados desde contacto aparecerán aquí.',
                                    )
                                  : Column(
                                      children: messages
                                          .take(5)
                                          .map(
                                            (message) => ListTile(
                                              contentPadding: EdgeInsets.zero,
                                              title: Text(message.subject),
                                              subtitle: Text(
                                                '${message.name} · ${message.email}',
                                              ),
                                              trailing: Text(message.status),
                                            ),
                                          )
                                          .toList(),
                                    ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.content});

  final SiteContent content;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF8B7355), Color(0xFFBD9E65), Color(0xFFDED2B2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              content.homeTitle,
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              content.homeSubtitle,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '${content.homeVerse} · ${content.homeVerseReference}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFBD9E65),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 28,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFBD9E65),
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        subtitle!,
                        style: const TextStyle(color: Colors.grey, height: 1.4),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 12),
                trailing!,
              ],
            ],
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Icon(icon, size: 58, color: Colors.grey[400]),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(color: Colors.grey, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _InfoChipRow extends StatelessWidget {
  const _InfoChipRow({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFBD9E65).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: const Color(0xFFBD9E65)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(color: Colors.grey, height: 1.45),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UpdateListTile extends StatelessWidget {
  const _UpdateListTile({required this.update});

  final MonthlyUpdateRecord update;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const CircleAvatar(
        backgroundColor: Color(0xFFBD9E65),
        child: Icon(Icons.travel_explore, color: Colors.white),
      ),
      title: Text(update.missionaryName),
      subtitle: Text(
        update.content,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        '${update.date.day}/${update.date.month}/${update.date.year}',
        style: const TextStyle(color: Colors.grey, fontSize: 12),
      ),
    );
  }
}

class _SocialActionButton extends StatelessWidget {
  const _SocialActionButton({
    required this.label,
    required this.icon,
    required this.url,
  });

  final String label;
  final IconData icon;
  final String url;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => launchExternalUrl(url),
      icon: FaIcon(icon, size: 16),
      label: Text(label),
    );
  }
}

class _ContactInfoCard extends StatelessWidget {
  const _ContactInfoCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFBD9E65).withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFFBD9E65), size: 28),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardHero extends StatelessWidget {
  const _DashboardHero({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF8B7355), Color(0xFFBD9E65)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 26,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.white, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFBD9E65)),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFFBD9E65),
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}

class _AdminActionCard extends StatelessWidget {
  const _AdminActionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: const Color(0xFFBD9E65)),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 6),
              Text(description, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}

class _MissionaryCard extends StatelessWidget {
  const _MissionaryCard({required this.record});

  final ManagedUserRecord record;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MissionaryPublicProfileScreen(record: record),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    color: const Color(0xFFBD9E65),
                    child: record.photoUrl.isNotEmpty
                        ? Image.network(
                            record.photoUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(
                              Icons.person,
                              size: 70,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.person,
                            size: 70,
                            color: Colors.white,
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                record.name.isEmpty ? record.email : record.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                record.field.isEmpty ? 'Campo no especificado' : record.field,
                style: const TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MissionaryPublicProfileScreen extends StatelessWidget {
  const MissionaryPublicProfileScreen({super.key, required this.record});

  final ManagedUserRecord record;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(record.name.isEmpty ? 'Perfil misionero' : record.name),
        backgroundColor: const Color(0xFFBD9E65),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Container(
              height: 260,
              color: const Color(0xFFBD9E65),
              child: record.photoUrl.isNotEmpty
                  ? Image.network(
                      record.photoUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.person, size: 120, color: Colors.white),
                    )
                  : const Icon(Icons.person, size: 120, color: Colors.white),
            ),
          ),
          const SizedBox(height: 20),
          _SectionCard(
            title: 'Biografía',
            child: Text(
              record.bio.isEmpty ? 'Información no disponible.' : record.bio,
              style: const TextStyle(height: 1.6),
            ),
          ),
          const SizedBox(height: 20),
          _SectionCard(
            title: 'Servicio',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Campo misionero: ${record.field.isEmpty ? "No especificado" : record.field}'),
                const SizedBox(height: 8),
                Text('Sirviendo desde: ${record.startDate.isEmpty ? "No especificado" : record.startDate}'),
                const SizedBox(height: 8),
                Text('Apoyado por: ${record.supportedBy.isEmpty ? "Compañerismo Bautista" : record.supportedBy}'),
                const SizedBox(height: 8),
                Text('Iglesia: ${record.church.isEmpty ? "No especificada" : record.church}'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SectionCard(
            title: 'Última actualización',
            child: Text(
              record.monthlyUpdate.isEmpty
                  ? 'Aún no hay una actualización pública aprobada.'
                  : record.monthlyUpdate,
              style: const TextStyle(height: 1.6),
            ),
          ),
        ],
      ),
    );
  }
}

class CommunityPublicationCard extends StatelessWidget {
  const CommunityPublicationCard({super.key, required this.publication});

  final PublicationRecord publication;

  @override
  Widget build(BuildContext context) {
    final videoId = publication.videoUrl.isNotEmpty
        ? YoutubePlayer.convertUrlToId(publication.videoUrl)
        : null;
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFBD9E65),
                  child: Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        publication.userName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${publication.userRole} · ${publication.createdAt.day}/${publication.createdAt.month}/${publication.createdAt.year}',
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                if (publication.isPinned)
                  const Icon(Icons.push_pin, color: Color(0xFFBD9E65)),
              ],
            ),
            if (publication.text.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(publication.text, style: const TextStyle(height: 1.5)),
            ],
            if (publication.imageUrl.isNotEmpty) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  publication.imageUrl,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.grey[200],
                    padding: const EdgeInsets.all(24),
                    child: const Center(
                      child: Text('No fue posible cargar la imagen.'),
                    ),
                  ),
                ),
              ),
            ],
            if (videoId != null) ...[
              const SizedBox(height: 14),
              InkWell(
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    contentPadding: EdgeInsets.zero,
                    content: SizedBox(
                      width: 800,
                      child: _YoutubePlayerDialog(videoId: videoId),
                    ),
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        YoutubePlayer.getThumbnail(videoId: videoId),
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 200,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Container(
                      height: 200,
                      color: Colors.black.withValues(alpha: 0.2),
                    ),
                    const Icon(
                      Icons.play_circle_fill,
                      size: 64,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _YoutubePlayerDialog extends StatefulWidget {
  const _YoutubePlayerDialog({required this.videoId});

  final String videoId;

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
      flags: const YoutubePlayerFlags(autoPlay: true, mute: false),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: YoutubePlayer(controller: _controller),
    );
  }
}

Future<void> showChurchDetailsDialog(
  BuildContext context,
  ChurchRecord church,
) async {
  return showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(church.name),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (church.photoUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  church.photoUrl,
                  height: 170,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.church, size: 80),
                ),
              ),
            const SizedBox(height: 12),
            Text('Pastor o responsable: ${church.pastorName}'),
            const SizedBox(height: 8),
            Text('Ubicación: ${church.city}, ${church.state}'),
            const SizedBox(height: 8),
            Text('Dirección: ${church.address}'),
            const SizedBox(height: 12),
            const Text(
              'Horarios',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...church.schedules.map((item) => Text('• $item')),
            if (church.moreInfo.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Más información',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(church.moreInfo),
            ],
          ],
        ),
      ),
      actions: [
        if (church.mapsUrl.isNotEmpty)
          TextButton(
            onPressed: () => launchExternalUrl(church.mapsUrl),
            child: const Text('Ver ubicación'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cerrar'),
        ),
      ],
    ),
  );
}

Future<void> showPublicationEditorDialog(
  BuildContext context, {
  PublicationRecord? publication,
}) async {
  final authService = AuthService();
  final currentUser = await authService.getCurrentUser();
  if (currentUser == null) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes iniciar sesión para crear publicaciones.'),
        ),
      );
    }
    return;
  }
  if (!context.mounted) {
    return;
  }

  final textController = TextEditingController(text: publication?.text ?? '');
  final imageController =
      TextEditingController(text: publication?.imageUrl ?? '');
  final videoController =
      TextEditingController(text: publication?.videoUrl ?? '');
  String status = publication?.status ?? 'published';

  await showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            publication == null ? 'Crear publicación' : 'Editar publicación',
          ),
          content: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: textController,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Texto',
                      hintText: 'Comparte una actualización con la comunidad',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: imageController,
                    decoration: const InputDecoration(
                      labelText: 'URL de imagen',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: videoController,
                    decoration: const InputDecoration(
                      labelText: 'URL de video',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: const InputDecoration(
                      labelText: 'Estado',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'published',
                        child: Text('Publicado'),
                      ),
                      DropdownMenuItem(
                        value: 'archived',
                        child: Text('Archivado'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => status = value);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                final text = textController.text.trim();
                final imageUrl = imageController.text.trim();
                final videoUrl = videoController.text.trim();
                final hasText = text.isNotEmpty;
                final hasImage = imageUrl.isNotEmpty;
                final hasVideo = videoUrl.isNotEmpty;
                if (!hasText && !hasImage && !hasVideo) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Agrega texto, imagen o video.'),
                    ),
                  );
                  return;
                }
                if (hasImage && !_isValidHttpUrl(imageUrl)) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('La URL de la imagen no es válida.'),
                    ),
                  );
                  return;
                }
                if (hasVideo && !_isValidHttpUrl(videoUrl)) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('La URL del video no es válida.'),
                    ),
                  );
                  return;
                }
                await CbbmRepository().savePublication(
                  publicationId: publication?.id,
                  userId: currentUser.id,
                  userName: currentUser.name ?? currentUser.email,
                  userRole: currentUser.role,
                  text: text,
                  imageUrl: imageUrl,
                  videoUrl: videoUrl,
                  status: status,
                  isPinned: publication?.isPinned ?? false,
                );
                if (!dialogContext.mounted) return;
                Navigator.of(dialogContext).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFBD9E65),
                foregroundColor: Colors.white,
              ),
              child: Text(publication == null ? 'Publicar' : 'Guardar'),
            ),
          ],
        ),
      );
    },
  );
}

bool _isValidHttpUrl(String url) {
  final uri = Uri.tryParse(url);
  return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
}

class UserManagementWorkspace extends StatefulWidget {
  const UserManagementWorkspace({super.key});

  @override
  State<UserManagementWorkspace> createState() => _UserManagementWorkspaceState();
}

class _UserManagementWorkspaceState extends State<UserManagementWorkspace> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _churchController = TextEditingController();
  final _fieldController = TextEditingController();
  String _selectedRole = 'pastor';
  bool _creating = false;
  String _query = '';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _churchController.dispose();
    _fieldController.dispose();
    super.dispose();
  }

  Future<void> _createUser() async {
    if (_nameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nombre, correo y contraseña son obligatorios.'),
        ),
      );
      return;
    }

    setState(() => _creating = true);
    try {
      final user = await AuthService().registerUser(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        role: _selectedRole,
        name: _nameController.text.trim(),
        church: _churchController.text.trim().isEmpty
            ? null
            : _churchController.text.trim(),
      );
      if (user != null) {
        await CbbmRepository().updateUserRecord(user.id, {
          'field': _fieldController.text.trim(),
          'isActive': true,
        });
      }
      _nameController.clear();
      _emailController.clear();
      _passwordController.clear();
      _churchController.clear();
      _fieldController.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Usuario creado correctamente.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No fue posible crear el usuario: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _creating = false);
      }
    }
  }

  Future<void> _editUser(ManagedUserRecord user) async {
    final nameController = TextEditingController(text: user.name);
    final churchController = TextEditingController(text: user.church);
    final fieldController = TextEditingController(text: user.field);
    final bioController = TextEditingController(text: user.bio);
    final startDateController = TextEditingController(text: user.startDate);
    final supportedByController = TextEditingController(text: user.supportedBy);
    final phoneController = TextEditingController(text: user.phone);
    String role = user.role;
    bool isActive = user.isActive;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('Editar usuario'),
            content: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _dialogField(nameController, 'Nombre'),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: role,
                      decoration: const InputDecoration(
                        labelText: 'Rol',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'admin',
                          child: Text('Administrador'),
                        ),
                        DropdownMenuItem(value: 'pastor', child: Text('Pastor')),
                        DropdownMenuItem(
                          value: 'missionary',
                          child: Text('Misionero'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => role = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    _dialogField(churchController, 'Iglesia'),
                    const SizedBox(height: 12),
                    _dialogField(fieldController, 'Campo misionero'),
                    const SizedBox(height: 12),
                    _dialogField(phoneController, 'Teléfono'),
                    const SizedBox(height: 12),
                    _dialogField(startDateController, 'Sirviendo desde'),
                    const SizedBox(height: 12),
                    _dialogField(supportedByController, 'Apoyado por'),
                    const SizedBox(height: 12),
                    _dialogField(bioController, 'Biografía', maxLines: 4),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Cuenta activa'),
                      value: isActive,
                      onChanged: (value) {
                        setDialogState(() => isActive = value);
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () async {
                  await CbbmRepository().updateUserRecord(user.id, {
                    'name': nameController.text.trim(),
                    'role': role,
                    'church': churchController.text.trim(),
                    'field': fieldController.text.trim(),
                    'phone': phoneController.text.trim(),
                    'startDate': startDateController.text.trim(),
                    'supportedBy': supportedByController.text.trim(),
                    'bio': bioController.text.trim(),
                    'isActive': isActive,
                  });
                  if (!context.mounted) return;
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFBD9E65),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Guardar'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de usuarios'),
        backgroundColor: const Color(0xFFBD9E65),
      ),
      body: StreamBuilder<List<ManagedUserRecord>>(
        stream: CbbmRepository().watchUsers(),
        builder: (context, snapshot) {
          final users = (snapshot.data ?? const <ManagedUserRecord>[])
              .where((user) {
                final haystack = [user.name, user.email, user.role].join(' ');
                return matchesSearch(haystack, _query);
              })
              .toList();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _SectionCard(
                title: 'Crear cuenta',
                subtitle:
                    'Los misioneros creados aquí aparecerán automáticamente en el directorio público.',
                child: Column(
                  children: [
                    _dialogField(_nameController, 'Nombre completo'),
                    const SizedBox(height: 12),
                    _dialogField(_emailController, 'Correo electrónico'),
                    const SizedBox(height: 12),
                    _dialogField(_passwordController, 'Contraseña temporal'),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedRole,
                      decoration: const InputDecoration(
                        labelText: 'Rol',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'admin',
                          child: Text('Administrador'),
                        ),
                        DropdownMenuItem(value: 'pastor', child: Text('Pastor')),
                        DropdownMenuItem(
                          value: 'missionary',
                          child: Text('Misionero'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedRole = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    _dialogField(_churchController, 'Iglesia'),
                    const SizedBox(height: 12),
                    _dialogField(_fieldController, 'Campo misionero'),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _creating ? null : _createUser,
                        icon: const Icon(Icons.person_add),
                        label:
                            Text(_creating ? 'Creando...' : 'Crear usuario'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFBD9E65),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Buscar usuario',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: 20),
              _SectionCard(
                title: 'Usuarios registrados',
                child: users.isEmpty
                    ? const _EmptyState(
                        icon: Icons.people_outline,
                        title: 'No hay usuarios',
                        message: 'Las cuentas creadas aparecerán aquí.',
                      )
                    : Column(
                        children: users
                            .map(
                              (user) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: CircleAvatar(
                                  backgroundColor: user.isActive
                                      ? const Color(0xFFBD9E65)
                                      : Colors.grey,
                                  child: Text(
                                    (user.name.isNotEmpty
                                            ? user.name
                                            : user.email)
                                        .substring(0, 1)
                                        .toUpperCase(),
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                                title: Text(
                                  user.name.isEmpty ? user.email : user.name,
                                ),
                                subtitle: Text(
                                  '${user.role} · ${user.email}${user.church.isNotEmpty ? ' · ${user.church}' : ''}',
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () => _editUser(user),
                                ),
                              ),
                            )
                            .toList(),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ContentManagementWorkspace extends StatefulWidget {
  const ContentManagementWorkspace({super.key});

  @override
  State<ContentManagementWorkspace> createState() =>
      _ContentManagementWorkspaceState();
}

class _ContentManagementWorkspaceState extends State<ContentManagementWorkspace> {
  final _formKey = GlobalKey<FormState>();
  final _controllers = <String, TextEditingController>{};
  bool _loading = false;

  TextEditingController _controllerFor(String key, String value) {
    return _controllers.putIfAbsent(key, () => TextEditingController(text: value))
      ..text = value;
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _loading = true);
    try {
      final content = SiteContent(
        homeTitle: _controllers['homeTitle']!.text.trim(),
        homeSubtitle: _controllers['homeSubtitle']!.text.trim(),
        homeVerse: _controllers['homeVerse']!.text.trim(),
        homeVerseReference: _controllers['homeVerseReference']!.text.trim(),
        aboutIntro: _controllers['aboutIntro']!.text.trim(),
        aboutMissionVision: _controllers['aboutMissionVision']!.text.trim(),
        aboutHistory: _controllers['aboutHistory']!.text.trim(),
        aboutBeliefs: _controllers['aboutBeliefs']!.text.trim(),
        contactAddress: _controllers['contactAddress']!.text.trim(),
        contactPhone: _controllers['contactPhone']!.text.trim(),
        contactEmail: _controllers['contactEmail']!.text.trim(),
        officeHours: _controllers['officeHours']!.text
            .split('\n')
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty)
            .toList(),
        facebookUrl: _controllers['facebookUrl']!.text.trim(),
        youtubeUrl: _controllers['youtubeUrl']!.text.trim(),
        instagramUrl: _controllers['instagramUrl']!.text.trim(),
        tiktokUrl: _controllers['tiktokUrl']!.text.trim(),
      );
      await CbbmRepository().saveSiteContent(content);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contenido actualizado correctamente.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No fue posible guardar: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contenido institucional'),
        backgroundColor: const Color(0xFFBD9E65),
      ),
      body: StreamBuilder<SiteContent>(
        stream: CbbmRepository().watchSiteContent(),
        builder: (context, snapshot) {
          final content = snapshot.data ?? SiteContent.defaults();
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _SectionCard(
                  title: 'Portada',
                  child: Column(
                    children: [
                      _managedField('homeTitle', 'Título principal', content.homeTitle),
                      const SizedBox(height: 12),
                      _managedField(
                        'homeSubtitle',
                        'Subtítulo',
                        content.homeSubtitle,
                        maxLines: 4,
                      ),
                      const SizedBox(height: 12),
                      _managedField('homeVerse', 'Versículo', content.homeVerse),
                      const SizedBox(height: 12),
                      _managedField(
                        'homeVerseReference',
                        'Referencia',
                        content.homeVerseReference,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _SectionCard(
                  title: 'Quiénes somos',
                  child: Column(
                    children: [
                      _managedField(
                        'aboutIntro',
                        'Introducción',
                        content.aboutIntro,
                        maxLines: 5,
                      ),
                      const SizedBox(height: 12),
                      _managedField(
                        'aboutMissionVision',
                        'Misión y visión',
                        content.aboutMissionVision,
                        maxLines: 6,
                      ),
                      const SizedBox(height: 12),
                      _managedField(
                        'aboutHistory',
                        'Historia',
                        content.aboutHistory,
                        maxLines: 6,
                      ),
                      const SizedBox(height: 12),
                      _managedField(
                        'aboutBeliefs',
                        'Creencias',
                        content.aboutBeliefs,
                        maxLines: 6,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _SectionCard(
                  title: 'Contacto',
                  child: Column(
                    children: [
                      _managedField(
                        'contactAddress',
                        'Dirección',
                        content.contactAddress,
                      ),
                      const SizedBox(height: 12),
                      _managedField(
                        'contactPhone',
                        'Teléfono',
                        content.contactPhone,
                      ),
                      const SizedBox(height: 12),
                      _managedField(
                        'contactEmail',
                        'Correo',
                        content.contactEmail,
                      ),
                      const SizedBox(height: 12),
                      _managedField(
                        'officeHours',
                        'Horario de oficina (una línea por horario)',
                        content.officeHours.join('\n'),
                        maxLines: 5,
                      ),
                      const SizedBox(height: 12),
                      _managedField(
                        'facebookUrl',
                        'Facebook',
                        content.facebookUrl,
                      ),
                      const SizedBox(height: 12),
                      _managedField(
                        'youtubeUrl',
                        'YouTube',
                        content.youtubeUrl,
                      ),
                      const SizedBox(height: 12),
                      _managedField(
                        'instagramUrl',
                        'Instagram',
                        content.instagramUrl,
                      ),
                      const SizedBox(height: 12),
                      _managedField(
                        'tiktokUrl',
                        'TikTok',
                        content.tiktokUrl,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _loading ? null : _save,
                    icon: const Icon(Icons.save),
                    label: Text(_loading ? 'Guardando...' : 'Guardar cambios'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFBD9E65),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _managedField(
    String key,
    String label,
    String value, {
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: _controllerFor(key, value),
      minLines: maxLines > 1 ? maxLines : 1,
      maxLines: maxLines,
      validator: (text) {
        if (text == null || text.trim().isEmpty) {
          return 'Este campo es obligatorio.';
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}

class ChurchManagementWorkspace extends StatefulWidget {
  const ChurchManagementWorkspace({
    super.key,
    this.currentUser,
  });

  final AppUser? currentUser;

  @override
  State<ChurchManagementWorkspace> createState() =>
      _ChurchManagementWorkspaceState();
}

class _ChurchManagementWorkspaceState extends State<ChurchManagementWorkspace> {
  AppUser? _currentUser;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    _currentUser = widget.currentUser ?? await AuthService().getCurrentUser();
    if (mounted) {
      setState(() {});
    }
  }

  bool get _canManageAll => _currentUser?.role == 'admin';

  Stream<List<ChurchRecord>> _churchStream() {
    if (_canManageAll) {
      return CbbmRepository().watchChurches();
    }
    return CbbmRepository().watchChurches(ownerId: _currentUser?.id);
  }

  Future<void> _openEditor([ChurchRecord? church]) async {
    final currentUser = _currentUser;
    if (currentUser == null) {
      return;
    }
    final nameController = TextEditingController(text: church?.name ?? '');
    final pastorController = TextEditingController(
      text: church?.pastorName ?? currentUser.name ?? '',
    );
    final stateController = TextEditingController(text: church?.state ?? '');
    final cityController = TextEditingController(text: church?.city ?? '');
    final addressController = TextEditingController(text: church?.address ?? '');
    final photoController = TextEditingController(text: church?.photoUrl ?? '');
    final mapsController = TextEditingController(text: church?.mapsUrl ?? '');
    final infoController = TextEditingController(text: church?.moreInfo ?? '');
    final schedulesController = TextEditingController(
      text: church?.schedules.join('\n') ?? '',
    );
    String status = church?.status ?? (_canManageAll ? 'approved' : 'pending');

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(church == null ? 'Nueva iglesia' : 'Editar iglesia'),
          content: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _dialogField(nameController, 'Nombre de la iglesia'),
                  const SizedBox(height: 12),
                  _dialogField(pastorController, 'Pastor o responsable'),
                  const SizedBox(height: 12),
                  _dialogField(stateController, 'Estado'),
                  const SizedBox(height: 12),
                  _dialogField(cityController, 'Ciudad'),
                  const SizedBox(height: 12),
                  _dialogField(addressController, 'Dirección'),
                  const SizedBox(height: 12),
                  _dialogField(photoController, 'URL de foto'),
                  const SizedBox(height: 12),
                  _dialogField(mapsController, 'URL de Google Maps'),
                  const SizedBox(height: 12),
                  _dialogField(
                    schedulesController,
                    'Horarios (uno por línea)',
                    maxLines: 4,
                  ),
                  const SizedBox(height: 12),
                  _dialogField(infoController, 'Más información', maxLines: 4),
                  if (_canManageAll) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: status,
                      decoration: const InputDecoration(
                        labelText: 'Estado',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'approved',
                          child: Text('Aprobada'),
                        ),
                        DropdownMenuItem(
                          value: 'pending',
                          child: Text('Pendiente'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => status = value);
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                await CbbmRepository().saveChurch(
                  ChurchRecord(
                    id: church?.id ?? '',
                    name: nameController.text.trim(),
                    pastorName: pastorController.text.trim(),
                    state: stateController.text.trim(),
                    city: cityController.text.trim(),
                    address: addressController.text.trim(),
                    schedules: schedulesController.text
                        .split('\n')
                        .map((item) => item.trim())
                        .where((item) => item.isNotEmpty)
                        .toList(),
                    photoUrl: photoController.text.trim(),
                    moreInfo: infoController.text.trim(),
                    mapsUrl: mapsController.text.trim(),
                    ownerId: church?.ownerId ?? currentUser.id,
                    ownerRole: church?.ownerRole ?? currentUser.role,
                    status: status,
                    createdAt: church?.createdAt ?? DateTime.now(),
                    updatedAt: DateTime.now(),
                  ),
                );
                await CbbmRepository().updateUserRecord(currentUser.id, {
                  'church': nameController.text.trim(),
                });
                if (!context.mounted) return;
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFBD9E65),
                foregroundColor: Colors.white,
              ),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUser == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Gestión de iglesias'),
          backgroundColor: const Color(0xFFBD9E65),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_canManageAll ? 'Gestión de iglesias' : 'Mis iglesias'),
        backgroundColor: const Color(0xFFBD9E65),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openEditor,
        backgroundColor: const Color(0xFFBD9E65),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<List<ChurchRecord>>(
        stream: _churchStream(),
        builder: (context, snapshot) {
          final churches = (snapshot.data ?? const <ChurchRecord>[])
              .where((church) {
                final haystack = [
                  church.name,
                  church.city,
                  church.state,
                  church.pastorName,
                ].join(' ');
                return matchesSearch(haystack, _query);
              })
              .toList();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Buscar iglesia',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: 20),
              if (churches.isEmpty)
                const _EmptyState(
                  icon: Icons.church_outlined,
                  title: 'No hay iglesias registradas',
                  message:
                      'Aquí aparecerán las iglesias creadas por administradores, pastores o misioneros.',
                )
              else
                ...churches.map(
                  (church) => Card(
                    child: ListTile(
                      title: Text(church.name),
                      subtitle: Text(
                        '${church.city}, ${church.state} · ${church.status}',
                      ),
                      trailing: Wrap(
                        spacing: 8,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.visibility_outlined),
                            onPressed: () =>
                                showChurchDetailsDialog(context, church),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _openEditor(church),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () =>
                                CbbmRepository().deleteChurch(church.id),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

Widget _dialogField(
  TextEditingController controller,
  String label, {
  int maxLines = 1,
}) {
  return TextField(
    controller: controller,
    minLines: maxLines > 1 ? maxLines : 1,
    maxLines: maxLines,
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
  );
}

class MissionaryManagementWorkspace extends StatefulWidget {
  const MissionaryManagementWorkspace({super.key});

  @override
  State<MissionaryManagementWorkspace> createState() =>
      _MissionaryManagementWorkspaceState();
}

class _MissionaryManagementWorkspaceState
    extends State<MissionaryManagementWorkspace> {
  String _query = '';

  Future<void> _editMissionary(ManagedUserRecord record) async {
    final nameController = TextEditingController(text: record.name);
    final fieldController = TextEditingController(text: record.field);
    final bioController = TextEditingController(text: record.bio);
    final photoController = TextEditingController(text: record.photoUrl);
    final startDateController = TextEditingController(text: record.startDate);
    final supportedByController = TextEditingController(text: record.supportedBy);
    final churchController = TextEditingController(text: record.church);
    final phoneController = TextEditingController(text: record.phone);
    bool isActive = record.isActive;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Editar perfil misionero'),
          content: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _dialogField(nameController, 'Nombre'),
                  const SizedBox(height: 12),
                  _dialogField(fieldController, 'Campo misionero'),
                  const SizedBox(height: 12),
                  _dialogField(churchController, 'Iglesia'),
                  const SizedBox(height: 12),
                  _dialogField(phoneController, 'Teléfono'),
                  const SizedBox(height: 12),
                  _dialogField(startDateController, 'Sirviendo desde'),
                  const SizedBox(height: 12),
                  _dialogField(supportedByController, 'Apoyado por'),
                  const SizedBox(height: 12),
                  _dialogField(photoController, 'URL de fotografía'),
                  const SizedBox(height: 12),
                  _dialogField(bioController, 'Biografía', maxLines: 5),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Activo en directorio'),
                    value: isActive,
                    onChanged: (value) {
                      setDialogState(() => isActive = value);
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                await CbbmRepository().updateUserRecord(record.id, {
                  'name': nameController.text.trim(),
                  'field': fieldController.text.trim(),
                  'church': churchController.text.trim(),
                  'phone': phoneController.text.trim(),
                  'startDate': startDateController.text.trim(),
                  'supportedBy': supportedByController.text.trim(),
                  'photoUrl': photoController.text.trim(),
                  'bio': bioController.text.trim(),
                  'isActive': isActive,
                });
                if (!context.mounted) return;
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFBD9E65),
                foregroundColor: Colors.white,
              ),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _reviewUpdates(ManagedUserRecord record) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MonthlyUpdatesReviewWorkspace(missionary: record),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de misioneros'),
        backgroundColor: const Color(0xFFBD9E65),
      ),
      body: StreamBuilder<List<ManagedUserRecord>>(
        stream: CbbmRepository().watchUsers(role: 'missionary'),
        builder: (context, snapshot) {
          final missionaries = (snapshot.data ?? const <ManagedUserRecord>[])
              .where((user) {
                final haystack = [user.name, user.field, user.email].join(' ');
                return matchesSearch(haystack, _query);
              })
              .toList();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Buscar misionero',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: 20),
              if (missionaries.isEmpty)
                const _EmptyState(
                  icon: Icons.travel_explore,
                  title: 'No hay misioneros',
                  message:
                      'Las cuentas con rol de misionero aparecerán aquí automáticamente.',
                )
              else
                ...missionaries.map(
                  (missionary) => Card(
                    child: ListTile(
                      title: Text(
                        missionary.name.isEmpty
                            ? missionary.email
                            : missionary.name,
                      ),
                      subtitle: Text(
                        '${missionary.field.isEmpty ? "Campo pendiente" : missionary.field} · ${missionary.isActive ? "Activo" : "Oculto"}',
                      ),
                      trailing: Wrap(
                        spacing: 8,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.article_outlined),
                            onPressed: () => _reviewUpdates(missionary),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _editMissionary(missionary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class MonthlyUpdatesReviewWorkspace extends StatelessWidget {
  const MonthlyUpdatesReviewWorkspace({super.key, required this.missionary});

  final ManagedUserRecord missionary;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          missionary.name.isEmpty
              ? 'Actualizaciones'
              : 'Actualizaciones de ${missionary.name}',
        ),
        backgroundColor: const Color(0xFFBD9E65),
      ),
      body: StreamBuilder<List<MonthlyUpdateRecord>>(
        stream: CbbmRepository().watchMonthlyUpdates(missionaryId: missionary.id),
        builder: (context, snapshot) {
          final updates = snapshot.data ?? const <MonthlyUpdateRecord>[];
          if (updates.isEmpty) {
            return const Center(
              child: _EmptyState(
                icon: Icons.article_outlined,
                title: 'Sin informes mensuales',
                message:
                    'Cuando el misionero publique avances, se podrán aprobar o rechazar desde aquí.',
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: updates
                .map(
                  (update) => _SectionCard(
                    title:
                        '${update.date.day}/${update.date.month}/${update.date.year}',
                    subtitle: 'Estado: ${update.status}',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(update.content, style: const TextStyle(height: 1.5)),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          children: [
                            ElevatedButton(
                              onPressed: update.status == 'approved'
                                  ? null
                                  : () =>
                                      CbbmRepository().approveMonthlyUpdate(update),
                              child: const Text('Aprobar'),
                            ),
                            OutlinedButton(
                              onPressed: () =>
                                  CbbmRepository().rejectMonthlyUpdate(update.id),
                              child: const Text('Rechazar'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          );
        },
      ),
    );
  }
}

class PublicationManagementWorkspace extends StatefulWidget {
  const PublicationManagementWorkspace({super.key});

  @override
  State<PublicationManagementWorkspace> createState() =>
      _PublicationManagementWorkspaceState();
}

class _PublicationManagementWorkspaceState
    extends State<PublicationManagementWorkspace> {
  String _query = '';
  String _statusFilter = 'all';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de publicaciones'),
        backgroundColor: const Color(0xFFBD9E65),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showPublicationEditorDialog(context),
        backgroundColor: const Color(0xFFBD9E65),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<List<PublicationRecord>>(
        stream: CbbmRepository().watchPublications(),
        builder: (context, snapshot) {
          final publications = (snapshot.data ?? const <PublicationRecord>[])
              .where((publication) {
                final haystack = [
                  publication.userName,
                  publication.text,
                  publication.status,
                ].join(' ');
                final matches = matchesSearch(haystack, _query);
                final matchesStatus = _statusFilter == 'all' ||
                    publication.status == _statusFilter;
                return matches && matchesStatus;
              })
              .toList();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Buscar publicación',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) => setState(() => _query = value),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 170,
                    child: DropdownButtonFormField<String>(
                      initialValue: _statusFilter,
                      decoration: const InputDecoration(
                        labelText: 'Estado',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'all', child: Text('Todos')),
                        DropdownMenuItem(
                          value: 'published',
                          child: Text('Publicados'),
                        ),
                        DropdownMenuItem(
                          value: 'archived',
                          child: Text('Archivados'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _statusFilter = value);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (publications.isEmpty)
                const _EmptyState(
                  icon: Icons.article_outlined,
                  title: 'No hay publicaciones',
                  message:
                      'Las publicaciones creadas por administradores y misioneros aparecerán aquí.',
                )
              else
                ...publications.map(
                  (publication) => Card(
                    child: ListTile(
                      title: Text(
                        publication.text.isEmpty
                            ? 'Publicación multimedia'
                            : publication.text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${publication.userName} · ${publication.status}${publication.isPinned ? " · Fijada" : ""}',
                      ),
                      trailing: Wrap(
                        spacing: 8,
                        children: [
                          IconButton(
                            icon: Icon(
                              publication.isPinned
                                  ? Icons.push_pin
                                  : Icons.push_pin_outlined,
                            ),
                            onPressed: () => CbbmRepository().updatePublicationStatus(
                              publication.id,
                              status: publication.status,
                              isPinned: !publication.isPinned,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => showPublicationEditorDialog(
                              context,
                              publication: publication,
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              publication.status == 'archived'
                                  ? Icons.unarchive_outlined
                                  : Icons.archive_outlined,
                            ),
                            onPressed: () =>
                                CbbmRepository().updatePublicationStatus(
                              publication.id,
                              status: publication.status == 'archived'
                                  ? 'published'
                                  : 'archived',
                              isPinned: publication.isPinned,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () =>
                                CbbmRepository().deletePublication(publication.id),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class OfferingManagementWorkspace extends StatefulWidget {
  const OfferingManagementWorkspace({super.key});

  @override
  State<OfferingManagementWorkspace> createState() =>
      _OfferingManagementWorkspaceState();
}

class _OfferingManagementWorkspaceState
    extends State<OfferingManagementWorkspace> {
  String _statusFilter = 'all';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ofrendas'),
        backgroundColor: const Color(0xFFBD9E65),
      ),
      body: StreamBuilder<List<OfferingRecord>>(
        stream: CbbmRepository().watchOfferings(),
        builder: (context, snapshot) {
          final offerings = (snapshot.data ?? const <OfferingRecord>[])
              .where((offering) =>
                  _statusFilter == 'all' || offering.status == _statusFilter)
              .toList();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SizedBox(
                width: 180,
                child: DropdownButtonFormField<String>(
                  initialValue: _statusFilter,
                  decoration: const InputDecoration(
                    labelText: 'Filtrar estado',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('Todos')),
                    DropdownMenuItem(value: 'pending', child: Text('Pendientes')),
                    DropdownMenuItem(value: 'approved', child: Text('Aprobadas')),
                    DropdownMenuItem(value: 'rejected', child: Text('Rechazadas')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _statusFilter = value);
                    }
                  },
                ),
              ),
              const SizedBox(height: 20),
              if (offerings.isEmpty)
                const _EmptyState(
                  icon: Icons.volunteer_activism_outlined,
                  title: 'No hay ofrendas',
                  message:
                      'Las ofrendas registradas por los pastores aparecerán aquí.',
                )
              else
                ...offerings.map(
                  (offering) => _SectionCard(
                    title:
                        '\$${offering.amount.toStringAsFixed(2)} · ${offering.missionaryName}',
                    subtitle:
                        '${offering.pastorName} · ${offering.date.day}/${offering.date.month}/${offering.date.year}',
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        Chip(label: Text(offering.status)),
                        ElevatedButton(
                          onPressed: offering.status == 'approved'
                              ? null
                              : () => CbbmRepository().updateOfferingStatus(
                                    offering.id,
                                    'approved',
                                  ),
                          child: const Text('Aprobar'),
                        ),
                        OutlinedButton(
                          onPressed: () => CbbmRepository().updateOfferingStatus(
                            offering.id,
                            'rejected',
                          ),
                          child: const Text('Rechazar'),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class ReportsWorkspace extends StatefulWidget {
  const ReportsWorkspace({super.key});

  @override
  State<ReportsWorkspace> createState() => _ReportsWorkspaceState();
}

class _ReportsWorkspaceState extends State<ReportsWorkspace> {
  DateTimeRange? _range;

  bool _inRange(DateTime date) {
    if (_range == null) {
      return true;
    }
    final start = DateTime(
      _range!.start.year,
      _range!.start.month,
      _range!.start.day,
    );
    final end = DateTime(
      _range!.end.year,
      _range!.end.month,
      _range!.end.day,
      23,
      59,
      59,
    );
    return !date.isBefore(start) && !date.isAfter(end);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes'),
        backgroundColor: const Color(0xFFBD9E65),
      ),
      body: StreamBuilder<List<OfferingRecord>>(
        stream: CbbmRepository().watchOfferings(),
        builder: (context, offeringSnapshot) {
          final offerings = (offeringSnapshot.data ?? const <OfferingRecord>[])
              .where((offering) => _inRange(offering.date))
              .toList();
          return StreamBuilder<List<ChurchRecord>>(
            stream: CbbmRepository().watchChurches(),
            builder: (context, churchSnapshot) {
              final churches = (churchSnapshot.data ?? const <ChurchRecord>[])
                  .where((church) => _inRange(church.updatedAt))
                  .toList();
              return StreamBuilder<List<ManagedUserRecord>>(
                stream: CbbmRepository().watchUsers(),
                builder: (context, userSnapshot) {
                  final users =
                      userSnapshot.data ?? const <ManagedUserRecord>[];
                  final missionaries = users
                      .where((user) => user.role == 'missionary')
                      .toList();
                  final csv = buildOfferingsCsv(offerings);
                  return ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _range == null
                                  ? 'Rango: todo el histórico'
                                  : 'Rango: ${_range!.start.day}/${_range!.start.month}/${_range!.start.year} - ${_range!.end.day}/${_range!.end.month}/${_range!.end.year}',
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () async {
                              final range = await showDateRangePicker(
                                context: context,
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now(),
                                initialDateRange: _range,
                              );
                              if (range != null) {
                                setState(() => _range = range);
                              }
                            },
                            icon: const Icon(Icons.date_range),
                            label: const Text('Elegir rango'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          _MetricCard(
                            label: 'Ofrendas',
                            value: '${offerings.length}',
                            icon: Icons.volunteer_activism,
                          ),
                          _MetricCard(
                            label: 'Monto total',
                            value:
                                '\$${offerings.fold<double>(0, (sum, item) => sum + item.amount).toStringAsFixed(0)}',
                            icon: Icons.attach_money,
                          ),
                          _MetricCard(
                            label: 'Iglesias actualizadas',
                            value: '${churches.length}',
                            icon: Icons.church,
                          ),
                          _MetricCard(
                            label: 'Misioneros activos',
                            value:
                                '${missionaries.where((user) => user.isActive).length}',
                            icon: Icons.public,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _SectionCard(
                        title: 'Exportación CSV',
                        subtitle:
                            'Puedes copiar este contenido para abrirlo en Excel o Google Sheets.',
                        trailing: OutlinedButton.icon(
                          onPressed: () => showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('CSV de ofrendas'),
                              content: SizedBox(
                                width: 700,
                                child: SelectableText(csv),
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.download),
                          label: const Text('Ver CSV'),
                        ),
                        child: Text(
                          'Filas exportables: ${offerings.length}',
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class PastorDashboardWorkspace extends StatefulWidget {
  const PastorDashboardWorkspace({
    super.key,
    required this.currentUser,
    required this.onLogout,
  });

  final AppUser currentUser;
  final VoidCallback onLogout;

  @override
  State<PastorDashboardWorkspace> createState() =>
      _PastorDashboardWorkspaceState();
}

class _PastorDashboardWorkspaceState extends State<PastorDashboardWorkspace> {
  String? _selectedMissionaryId;
  String _selectedMissionaryName = '';
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submitOffering() async {
    final amount = double.tryParse(_amountController.text.trim());
    if (_selectedMissionaryId == null || amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona un misionero y escribe un monto válido.'),
        ),
      );
      return;
    }
    await CbbmRepository().submitOffering(
      pastorId: widget.currentUser.id,
      pastorName: widget.currentUser.name ?? widget.currentUser.email,
      missionaryId: _selectedMissionaryId!,
      missionaryName: _selectedMissionaryName,
      amount: amount,
    );
    _amountController.clear();
    setState(() => _selectedMissionaryId = null);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ofrenda registrada correctamente.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Pastor'),
        backgroundColor: const Color(0xFFBD9E65),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: widget.onLogout,
          ),
        ],
      ),
      body: StreamBuilder<List<ManagedUserRecord>>(
        stream: CbbmRepository().watchUsers(role: 'missionary'),
        builder: (context, snapshot) {
          final missionaries = (snapshot.data ?? const <ManagedUserRecord>[])
              .where((user) => user.isActive)
              .toList();
          return StreamBuilder<List<OfferingRecord>>(
            stream:
                CbbmRepository().watchOfferings(pastorId: widget.currentUser.id),
            builder: (context, offeringSnapshot) {
              final offerings = offeringSnapshot.data ?? const <OfferingRecord>[];
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const _DashboardHero(
                    title: 'Seguimiento pastoral',
                    subtitle:
                        'Registra ofrendas, administra tus iglesias y da seguimiento a los misioneros.',
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    children: [
                      _MetricCard(
                        label: 'Ofrendas enviadas',
                        value: '${offerings.length}',
                        icon: Icons.volunteer_activism,
                      ),
                      _MetricCard(
                        label: 'Pendientes',
                        value:
                            '${offerings.where((item) => item.status == 'pending').length}',
                        icon: Icons.pending_actions,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _SectionCard(
                    title: 'Registrar ofrenda',
                    trailing: OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChurchManagementWorkspace(
                            currentUser: widget.currentUser,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.church),
                      label: const Text('Mis iglesias'),
                    ),
                    child: Column(
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: _selectedMissionaryId,
                          decoration: const InputDecoration(
                            labelText: 'Misionero',
                            border: OutlineInputBorder(),
                          ),
                          items: missionaries
                              .map(
                                (missionary) => DropdownMenuItem<String>(
                                  value: missionary.id,
                                  child: Text(
                                    missionary.name.isEmpty
                                        ? missionary.email
                                        : missionary.name,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            final missionary = missionaries.firstWhere(
                              (item) => item.id == value,
                            );
                            setState(() {
                              _selectedMissionaryId = value;
                              _selectedMissionaryName = missionary.name.isEmpty
                                  ? missionary.email
                                  : missionary.name;
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _amountController,
                          decoration: const InputDecoration(
                            labelText: 'Monto',
                            border: OutlineInputBorder(),
                            prefixText: '\$ ',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _submitOffering,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFBD9E65),
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Enviar ofrenda'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _SectionCard(
                    title: 'Historial de ofrendas',
                    child: offerings.isEmpty
                        ? const _EmptyState(
                            icon: Icons.receipt_long_outlined,
                            title: 'Sin ofrendas registradas',
                            message:
                                'Las ofrendas que registres aparecerán aquí con su estatus.',
                          )
                        : Column(
                            children: offerings
                                .map(
                                  (offering) => ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(offering.missionaryName),
                                    subtitle: Text(
                                      '${offering.date.day}/${offering.date.month}/${offering.date.year}',
                                    ),
                                    trailing: Text(
                                      '\$${offering.amount.toStringAsFixed(2)} · ${offering.status}',
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class MissionaryDashboardWorkspace extends StatefulWidget {
  const MissionaryDashboardWorkspace({
    super.key,
    required this.currentUser,
    required this.onLogout,
  });

  final AppUser currentUser;
  final VoidCallback onLogout;

  @override
  State<MissionaryDashboardWorkspace> createState() =>
      _MissionaryDashboardWorkspaceState();
}

class _MissionaryDashboardWorkspaceState
    extends State<MissionaryDashboardWorkspace> {
  final _fieldController = TextEditingController();
  final _bioController = TextEditingController();
  final _photoController = TextEditingController();
  final _startDateController = TextEditingController();
  final _supportedByController = TextEditingController();
  final _churchController = TextEditingController();
  final _phoneController = TextEditingController();
  final _updateController = TextEditingController();
  bool _profileLoaded = false;
  bool _savingProfile = false;

  @override
  void dispose() {
    _fieldController.dispose();
    _bioController.dispose();
    _photoController.dispose();
    _startDateController.dispose();
    _supportedByController.dispose();
    _churchController.dispose();
    _phoneController.dispose();
    _updateController.dispose();
    super.dispose();
  }

  void _syncProfile(ManagedUserRecord user) {
    if (_profileLoaded) {
      return;
    }
    _fieldController.text = user.field;
    _bioController.text = user.bio;
    _photoController.text = user.photoUrl;
    _startDateController.text = user.startDate;
    _supportedByController.text = user.supportedBy;
    _churchController.text = user.church;
    _phoneController.text = user.phone;
    _profileLoaded = true;
  }

  Future<void> _saveProfile() async {
    setState(() => _savingProfile = true);
    try {
      await CbbmRepository().updateUserRecord(widget.currentUser.id, {
        'field': _fieldController.text.trim(),
        'bio': _bioController.text.trim(),
        'photoUrl': _photoController.text.trim(),
        'startDate': _startDateController.text.trim(),
        'supportedBy': _supportedByController.text.trim(),
        'church': _churchController.text.trim(),
        'phone': _phoneController.text.trim(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil actualizado.')),
      );
    } finally {
      if (mounted) {
        setState(() => _savingProfile = false);
      }
    }
  }

  Future<void> _submitMonthlyUpdate() async {
    if (_updateController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe una actualización antes de enviar.')),
      );
      return;
    }
    await CbbmRepository().saveMonthlyUpdate(
      missionaryId: widget.currentUser.id,
      missionaryName: widget.currentUser.name ?? widget.currentUser.email,
      content: _updateController.text.trim(),
    );
    _updateController.clear();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Actualización enviada para revisión administrativa.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Misionero'),
        backgroundColor: const Color(0xFFBD9E65),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: widget.onLogout,
          ),
        ],
      ),
      body: StreamBuilder<List<ManagedUserRecord>>(
        stream: CbbmRepository().watchUsers(role: 'missionary'),
        builder: (context, userSnapshot) {
          final user = (userSnapshot.data ?? const <ManagedUserRecord>[])
              .firstWhere(
            (item) => item.id == widget.currentUser.id,
            orElse: () => ManagedUserRecord(
              id: widget.currentUser.id,
              email: widget.currentUser.email,
              role: widget.currentUser.role,
              name: widget.currentUser.name ?? '',
              church: widget.currentUser.church ?? '',
              field: '',
              bio: '',
              photoUrl: '',
              startDate: '',
              supportedBy: '',
              phone: '',
              isActive: true,
              monthlyUpdate: '',
            ),
          );
          _syncProfile(user);
          return StreamBuilder<List<MonthlyUpdateRecord>>(
            stream: CbbmRepository().watchMonthlyUpdates(
              missionaryId: widget.currentUser.id,
            ),
            builder: (context, updateSnapshot) {
              final updates = updateSnapshot.data ?? const <MonthlyUpdateRecord>[];
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const _DashboardHero(
                    title: 'Tu ministerio en un solo lugar',
                    subtitle:
                        'Actualiza tu perfil, registra iglesias e informa los avances mensuales de tu obra.',
                  ),
                  const SizedBox(height: 20),
                  _SectionCard(
                    title: 'Perfil misionero',
                    trailing: OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChurchManagementWorkspace(
                            currentUser: widget.currentUser,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.church),
                      label: const Text('Mis iglesias'),
                    ),
                    child: Column(
                      children: [
                        _dialogField(_fieldController, 'Campo misionero'),
                        const SizedBox(height: 12),
                        _dialogField(_churchController, 'Iglesia'),
                        const SizedBox(height: 12),
                        _dialogField(_phoneController, 'Teléfono'),
                        const SizedBox(height: 12),
                        _dialogField(_startDateController, 'Sirviendo desde'),
                        const SizedBox(height: 12),
                        _dialogField(_supportedByController, 'Apoyado por'),
                        const SizedBox(height: 12),
                        _dialogField(_photoController, 'URL de fotografía'),
                        const SizedBox(height: 12),
                        _dialogField(_bioController, 'Biografía', maxLines: 5),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _savingProfile ? null : _saveProfile,
                            icon: const Icon(Icons.save),
                            label: Text(
                              _savingProfile ? 'Guardando...' : 'Guardar perfil',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFBD9E65),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _SectionCard(
                    title: 'Actualización mensual',
                    child: Column(
                      children: [
                        TextField(
                          controller: _updateController,
                          maxLines: 6,
                          decoration: const InputDecoration(
                            hintText:
                                'Describe actividades, testimonios, necesidades y próximos pasos.',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _submitMonthlyUpdate,
                            icon: const Icon(Icons.send),
                            label: const Text('Enviar actualización'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFBD9E65),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _SectionCard(
                    title: 'Historial de informes',
                    child: updates.isEmpty
                        ? const _EmptyState(
                            icon: Icons.article_outlined,
                            title: 'Sin informes enviados',
                            message:
                                'Tus informes mensuales quedarán registrados aquí con su estado.',
                          )
                        : Column(
                            children: updates
                                .map(
                                  (update) => ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(
                                      '${update.date.day}/${update.date.month}/${update.date.year}',
                                    ),
                                    subtitle: Text(
                                      update.content,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    trailing: Chip(label: Text(update.status)),
                                  ),
                                )
                                .toList(),
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
