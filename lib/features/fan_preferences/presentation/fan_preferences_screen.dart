import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../authentication/data/auth_repository.dart';
import '../data/fan_preferences_models.dart';
import '../data/fan_preferences_repository.dart';

class FanPreferencesScreen extends StatefulWidget {
  const FanPreferencesScreen({super.key});

  @override
  State<FanPreferencesScreen> createState() => _FanPreferencesScreenState();
}

class _FanPreferencesScreenState extends State<FanPreferencesScreen> {
  final _repo = FanPreferencesRepository();

  FanPreferences? _current;
  List<FanTeam> _allTeams = [];
  bool _loading = true;
  bool _saving = false;
  String? _error;

  final Set<String> _selectedTeamIds = {};
  final Set<String> _selectedInterests = {};
  String _language = 'sw';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _repo.get(),
        _repo.listTeams(),
      ]);
      final prefs = results[0] as FanPreferences;
      final teams = results[1] as List<FanTeam>;
      setState(() {
        _current = prefs;
        _allTeams = teams;
        _language = prefs.language;
        _selectedTeamIds
          ..clear()
          ..addAll(prefs.favouriteTeams.map((t) => t.id));
        _selectedInterests
          ..clear()
          ..addAll(prefs.interests);
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('ApiException: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await _repo.update(
        language: _language,
        teamIds: _selectedTeamIds.toList(),
        interests: _selectedInterests.toList(),
      );
      setState(() => _current = saved);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Preferences saved'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      setState(() =>
          _error = e.toString().replaceFirst('ApiException: ', ''));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pale,
      appBar: AppBar(
        title: const Text('Fan Preferences'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const LoadingState();
    if (_error != null) {
      return ErrorState(message: _error!, onRetry: _load);
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Personalise your experience',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Choose your favourite teams, interests and language.',
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 24),

        // Language
        _section(
          title: 'Preferred Language',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _langChip('sw', 'Kiswahili'),
              _langChip('en', 'English'),
              _langChip('fr', 'Français'),
              _langChip('ar', 'العربية'),
            ],
          ),
        ),

        // Teams
        _section(
          title: 'Favourite National Teams',
          subtitle: _allTeams.isEmpty
              ? 'Teams list will appear once available.'
              : null,
          child: _allTeams.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'No teams available right now.',
                    style: TextStyle(
                        fontSize: 12, color: AppColors.textTertiary),
                  ),
                )
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _allTeams
                      .map((t) => _teamChip(t))
                      .toList(),
                ),
        ),

        // Interests
        _section(
          title: 'Interests',
          subtitle: 'What do you want to see first?',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: FanPreferences.availableInterests
                .map((i) => _interestChip(i))
                .toList(),
          ),
        ),

        if (_error != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _error!,
              style: const TextStyle(
                  color: AppColors.error, fontSize: 12),
            ),
          ),
        ],

        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 57,
          child: ElevatedButton(
            onPressed: _saving ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.green,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
            child: _saving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: Colors.white),
                  )
                : const Text(
                    'Save Preferences',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w900),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => context.pop(),
          child: const Text(
            'Back to Dashboard',
            style: TextStyle(
                color: AppColors.textTertiary,
                fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _section({
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textTertiary,
              ),
            ),
          ],
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _langChip(String code, String label) {
    final active = _language == code;
    return _chip(
      label: label,
      active: active,
      onTap: () => setState(() => _language = code),
    );
  }

  Widget _teamChip(FanTeam team) {
    final active = _selectedTeamIds.contains(team.id);
    return _chip(
      label: team.code != null
          ? '${team.name} (${team.code})'
          : team.name,
      active: active,
      onTap: () {
        setState(() {
          if (active) {
            _selectedTeamIds.remove(team.id);
          } else {
            _selectedTeamIds.add(team.id);
          }
        });
      },
    );
  }

  Widget _interestChip(String interest) {
    final active = _selectedInterests.contains(interest);
    return _chip(
      label: interest,
      active: active,
      onTap: () {
        setState(() {
          if (active) {
            _selectedInterests.remove(interest);
          } else {
            _selectedInterests.add(interest);
          }
        });
      },
    );
  }

  Widget _chip({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.green : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? AppColors.green : AppColors.border,
            width: 1.4,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (active) ...[
              const Icon(Icons.check, size: 14, color: Colors.white),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: active ? Colors.white : AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}