import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/mentor_model.dart';
import '../../../data/repositories/mentor_repository.dart';
import '../../../data/services/api_service.dart';

/// Page listant les mentors
class MentorsListPage extends StatefulWidget {
  const MentorsListPage({super.key});

  @override
  State<MentorsListPage> createState() => _MentorsListPageState();
}

class _MentorsListPageState extends State<MentorsListPage> {
  late final MentorRepository _mentorRepository;
  final _searchController = TextEditingController();

  List<MentorListItem> _mentors = [];
  bool _isLoading = true;
  String? _selectedSpecialization;
  int _currentPage = 1;
  bool _hasMore = false;

  @override
  void initState() {
    super.initState();
    _mentorRepository = MentorRepository(ApiService());
    _loadMentors();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMentors({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _mentors = [];
    }

    setState(() => _isLoading = true);

    final result = await _mentorRepository.getMentors(
      page: _currentPage,
      specialization: _selectedSpecialization,
      search: _searchController.text.isNotEmpty ? _searchController.text : null,
    );

    setState(() {
      _isLoading = false;
      if (result.success) {
        _mentors.addAll(result.mentors ?? []);
        _hasMore = result.hasMore;
      }
    });
  }

  void _loadMore() {
    if (!_isLoading && _hasMore) {
      _currentPage++;
      _loadMentors();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mentors'),
      ),
      body: Column(
        children: [
          // Barre de recherche et filtres
          _buildSearchAndFilters(),

          // Liste des mentors
          Expanded(
            child: _isLoading && _mentors.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : _mentors.isEmpty
                    ? _buildEmptyState()
                    : _buildMentorsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          // Barre de recherche
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Rechercher un mentor...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _loadMentors(refresh: true);
                      },
                    )
                  : null,
            ),
            onSubmitted: (_) => _loadMentors(refresh: true),
          ),
          const SizedBox(height: 12),

          // Filtres par spécialisation
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _FilterChip(
                  label: 'Tous',
                  isSelected: _selectedSpecialization == null,
                  onTap: () {
                    setState(() => _selectedSpecialization = null);
                    _loadMentors(refresh: true);
                  },
                ),
                ...AppConstants.specializations.entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: _FilterChip(
                      label: entry.value,
                      isSelected: _selectedSpecialization == entry.key,
                      onTap: () {
                        setState(() => _selectedSpecialization = entry.key);
                        _loadMentors(refresh: true);
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMentorsList() {
    return RefreshIndicator(
      onRefresh: () => _loadMentors(refresh: true),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _mentors.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _mentors.length) {
            _loadMore();
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            );
          }

          return _MentorCard(
            mentor: _mentors[index],
            onTap: () => _openMentorDetail(_mentors[index].id),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 64,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'Aucun mentor trouvé',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Essayez de modifier vos filtres',
            style: TextStyle(
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  void _openMentorDetail(int mentorId) {
    Navigator.of(context).pushNamed('/mentor-detail', arguments: mentorId);
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor1 : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey.shade700,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _MentorCard extends StatelessWidget {
  final MentorListItem mentor;
  final VoidCallback onTap;

  const _MentorCard({
    required this.mentor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 32,
                backgroundColor: AppTheme.mentorColor.withOpacity(0.1),
                backgroundImage: mentor.user.profilePhotoUrl != null
                    ? NetworkImage(mentor.user.profilePhotoUrl!)
                    : null,
                child: mentor.user.profilePhotoUrl == null
                    ? Text(
                        mentor.user.name[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.mentorColor,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 16),

              // Infos
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mentor.user.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (mentor.currentPosition != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        mentor.currentPosition!,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                    if (mentor.currentCompany != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        mentor.currentCompany!,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (mentor.specializationLabel != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.mentorColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              mentor.specializationLabel!,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.mentorColor,
                              ),
                            ),
                          ),
                        const Spacer(),
                        Icon(
                          Icons.timeline,
                          size: 14,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${mentor.roadmapStepsCount} étapes',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.chevron_right,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
