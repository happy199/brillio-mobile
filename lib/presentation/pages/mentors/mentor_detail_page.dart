import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/mentor_model.dart';
import '../../../data/repositories/mentor_repository.dart';
import '../../../data/services/api_service.dart';

/// Page de détail d'un mentor
class MentorDetailPage extends StatefulWidget {
  final int mentorId;

  const MentorDetailPage({
    super.key,
    required this.mentorId,
  });

  @override
  State<MentorDetailPage> createState() => _MentorDetailPageState();
}

class _MentorDetailPageState extends State<MentorDetailPage> {
  late final MentorRepository _repository;
  MentorModel? _mentor;
  bool _isLoading = true; 
  String? _error;

  @override
  void initState() {
    super.initState();
    _repository = MentorRepository(ApiService());
    _loadMentor();
  }

  Future<void> _loadMentor() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final result = await _repository.getMentorDetail(widget.mentorId);

    setState(() {
      _isLoading = false;
      if (result.success && result.mentor != null) {
        _mentor = result.mentor;
      } else {
        _error = result.message ?? 'Erreur lors du chargement';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(_error!, style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadMentor,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (_mentor == null) {
      return const Center(child: Text('Mentor non trouvé'));
    }

    return CustomScrollView(
      slivers: [
        // App bar avec photo
        SliverAppBar(
          expandedHeight: 200,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.mentorColor,
                    AppTheme.mentorColor.withOpacity(0.7),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white,
                      backgroundImage: _mentor!.user.profilePhotoUrl != null
                          ? NetworkImage(_mentor!.user.profilePhotoUrl!)
                          : null,
                      child: _mentor!.user.profilePhotoUrl == null
                          ? Text(
                              _mentor!.user.name[0].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.mentorColor,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _mentor!.user.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Contenu
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Infos principales
                _buildInfoSection(),
                const SizedBox(height: 24),

                // Bio
                if (_mentor!.bio != null && _mentor!.bio!.isNotEmpty) ...[
                  _buildSectionTitle('À propos'),
                  const SizedBox(height: 12),
                  Text(
                    _mentor!.bio!,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade700,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Parcours
                _buildSectionTitle('Parcours'),
                const SizedBox(height: 16),
                _buildRoadmap(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          // Poste actuel
          if (_mentor!.currentPosition != null)
            _buildInfoRow(
              Icons.work_outline,
              'Poste actuel',
              _mentor!.currentPosition!,
            ),

          // Entreprise
          if (_mentor!.currentCompany != null) ...[
            const Divider(height: 24),
            _buildInfoRow(
              Icons.business,
              'Entreprise',
              _mentor!.currentCompany!,
            ),
          ],

          // Expérience
          if (_mentor!.yearsOfExperience != null) ...[
            const Divider(height: 24),
            _buildInfoRow(
              Icons.timeline,
              'Expérience',
              '${_mentor!.yearsOfExperience} ans',
            ),
          ],

          // Spécialisation
          if (_mentor!.specializationLabel != null) ...[
            const Divider(height: 24),
            _buildInfoRow(
              Icons.category,
              'Spécialisation',
              _mentor!.specializationLabel!,
            ),
          ],

          // Localisation
          if (_mentor!.user.country != null || _mentor!.user.city != null) ...[
            const Divider(height: 24),
            _buildInfoRow(
              Icons.location_on_outlined,
              'Localisation',
              [_mentor!.user.city, _mentor!.user.country]
                  .where((e) => e != null)
                  .join(', '),
            ),
          ],

          // LinkedIn
          if (_mentor!.user.linkedinUrl != null) ...[
            const Divider(height: 24),
            InkWell(
              onTap: () => _openLinkedIn(_mentor!.user.linkedinUrl!),
              child: _buildInfoRow(
                Icons.link,
                'LinkedIn',
                'Voir le profil',
                isLink: true,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, {bool isLink = false}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.mentorColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: isLink ? AppTheme.primaryColor1 : Colors.black87,
                  decoration: isLink ? TextDecoration.underline : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildRoadmap() {
    if (_mentor!.roadmap.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            'Parcours non renseigné',
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _mentor!.roadmap.length,
      itemBuilder: (context, index) {
        final step = _mentor!.roadmap[index];
        final isLast = index == _mentor!.roadmap.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Timeline
              SizedBox(
                width: 30,
                child: Column(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _getStepColor(step.stepType),
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: Colors.grey.shade300,
                        ),
                      ),
                  ],
                ),
              ),

              // Contenu
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Type badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _getStepColor(step.stepType).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _getStepTypeLabel(step.stepType),
                          style: TextStyle(
                            fontSize: 11,
                            color: _getStepColor(step.stepType),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Titre
                      Text(
                        step.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      // Institution/Entreprise
                      if (step.institutionCompany != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          step.institutionCompany!,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],

                      // Dates
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatDateRange(step.startDate, step.endDate),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),

                      // Description
                      if (step.description != null &&
                          step.description!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          step.description!,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getStepColor(String type) {
    switch (type) {
      case 'education':
        return Colors.blue;
      case 'work':
        return Colors.green;
      case 'certification':
        return Colors.orange;
      case 'achievement':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  String _getStepTypeLabel(String type) {
    switch (type) {
      case 'education':
        return 'Formation';
      case 'work':
        return 'Expérience';
      case 'certification':
        return 'Certification';
      case 'achievement':
        return 'Accomplissement';
      default:
        return type;
    }
  }


  String _formatDateRange(String ? startDate, String? endDate) {
    if (startDate == null) return '';

    final start = DateTime.parse(startDate);

    final end = endDate != null ? DateTime.parse(endDate) : null;

    final startStr = '${_monthName(start.month)} ${start.year}';
    if (end == null) {
      return '$startStr - Présent';
    }
    final endStr = '${_monthName(end.month)} ${end.year}';
    return '$startStr - $endStr';
  }

  
  String _monthName(int month) {
    const months = [
      'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin',
      'Juil', 'Août', 'Sep', 'Oct', 'Nov', 'Déc'
    ];
    return months[month - 1];
  }

  Future<void> _openLinkedIn(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
