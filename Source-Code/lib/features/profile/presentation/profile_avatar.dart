import 'package:material_ui/material_ui.dart';

import '../data/user_profile.dart';

/// Displays a user's profile picture (custom photo URL if provided, otherwise
/// a crisp blue-themed gradient avatar with initials and preset icon badge).
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.profile,
    this.radius = 32,
  });

  final UserProfile profile;
  final double radius;

  static List<Color> colorsForPreset(String presetId) {
    switch (presetId) {
      case 'royal_badge':
        return const [Color(0xFF1D4ED8), Color(0xFF3B82F6)];
      case 'sky_compass':
        return const [Color(0xFF0284C7), Color(0xFF38BDF8)];
      case 'teal_scale':
        return const [Color(0xFF0F766E), Color(0xFF14B8A6)];
      case 'indigo_cap':
        return const [Color(0xFF3730A3), Color(0xFF6366F1)];
      case 'slate_star':
        return const [Color(0xFF1E293B), Color(0xFF475569)];
      case 'navy_shield':
      default:
        return const [Color(0xFF0B3B8C), Color(0xFF155EEF)];
    }
  }

  static IconData iconForPreset(String presetId) {
    switch (presetId) {
      case 'royal_badge':
        return Icons.workspace_premium_rounded;
      case 'sky_compass':
        return Icons.explore_rounded;
      case 'teal_scale':
        return Icons.balance_rounded;
      case 'indigo_cap':
        return Icons.school_rounded;
      case 'slate_star':
        return Icons.auto_awesome_rounded;
      case 'navy_shield':
      default:
        return Icons.verified_user_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradientColors = colorsForPreset(profile.avatarPresetId);
    final url = profile.photoUrl?.trim();
    final hasValidUrl =
        url != null && (url.startsWith('http://') || url.startsWith('https://'));

    return SizedBox(
      width: radius * 2,
      height: radius * 2,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: radius * 2,
            height: radius * 2,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: Colors.white,
                width: radius >= 24 ? 2.5 : 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: gradientColors.first.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipOval(
              child: hasValidUrl
                  ? Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _InitialsFallback(
                        initials: profile.initials,
                        radius: radius,
                      ),
                    )
                  : _InitialsFallback(
                      initials: profile.initials,
                      radius: radius,
                    ),
            ),
          ),
          if (radius >= 24)
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: gradientColors.first.withValues(alpha: 0.25),
                  ),
                ),
                child: Icon(
                  iconForPreset(profile.avatarPresetId),
                  size: radius * 0.42,
                  color: gradientColors.first,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InitialsFallback extends StatelessWidget {
  const _InitialsFallback({required this.initials, required this.radius});

  final String initials;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: radius * 0.68,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
