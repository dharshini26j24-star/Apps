import '../router/app_routes.dart';

/// Parsed destination for a spoken or typed voice-navigation command.
class VoiceNavigationMatch {
  const VoiceNavigationMatch({
    required this.routePath,
    required this.labelEn,
    required this.labelTa,
  });

  final String routePath;
  final String labelEn;
  final String labelTa;
}

/// Natural voice-command parser supporting English & Tamil navigation phrases.
abstract final class VoiceCommandRouter {
  static const List<VoiceNavigationMatch> quickCommands = <VoiceNavigationMatch>[
    VoiceNavigationMatch(
      routePath: AppRoutes.dashboard,
      labelEn: 'Dashboard',
      labelTa: 'முகப்பு',
    ),
    VoiceNavigationMatch(
      routePath: AppRoutes.licenses,
      labelEn: 'Licenses & Concepts',
      labelTa: 'உரிமங்கள்',
    ),
    VoiceNavigationMatch(
      routePath: AppRoutes.ccCompare,
      labelEn: 'Compare 6 CC Licenses',
      labelTa: 'உரிம ஒப்பீடு',
    ),
    VoiceNavigationMatch(
      routePath: AppRoutes.applications,
      labelEn: 'Practical Examples',
      labelTa: 'உதாரணங்கள்',
    ),
    VoiceNavigationMatch(
      routePath: AppRoutes.compliance,
      labelEn: 'Learning Modules',
      labelTa: 'பாடங்கள்',
    ),
    VoiceNavigationMatch(
      routePath: AppRoutes.quizzes,
      labelEn: 'Quiz Center',
      labelTa: 'வினாடி வினா மையம்',
    ),
    VoiceNavigationMatch(
      routePath: AppRoutes.assessment,
      labelEn: 'Pre/Post Assessment',
      labelTa: 'முன்/பின் மதிப்பீடு',
    ),
    VoiceNavigationMatch(
      routePath: AppRoutes.recommendations,
      labelEn: 'Recommendations',
      labelTa: 'பரிந்துரைகள்',
    ),
    VoiceNavigationMatch(
      routePath: AppRoutes.knowledge,
      labelEn: 'Knowledge Centre',
      labelTa: 'அறிவு மையம்',
    ),
    VoiceNavigationMatch(
      routePath: AppRoutes.saved,
      labelEn: 'Saved Content & Notes',
      labelTa: 'சேமித்தவை & குறிப்புகள்',
    ),
    VoiceNavigationMatch(
      routePath: AppRoutes.notifications,
      labelEn: 'Notifications & Reminders',
      labelTa: 'அறிவிப்புகள் & நினைவூட்டல்கள்',
    ),
    VoiceNavigationMatch(
      routePath: AppRoutes.profile,
      labelEn: 'User Profile',
      labelTa: 'சுயவிவரம்',
    ),
    VoiceNavigationMatch(
      routePath: AppRoutes.settings,
      labelEn: 'Settings & Accessibility',
      labelTa: 'அமைப்புகள்',
    ),
    VoiceNavigationMatch(
      routePath: AppRoutes.admin,
      labelEn: 'Administrator Portal',
      labelTa: 'நிர்வாக தளம்',
    ),
    VoiceNavigationMatch(
      routePath: AppRoutes.reports,
      labelEn: 'Progress Reports',
      labelTa: 'முன்னேற்ற அறிக்கை',
    ),
  ];

  static VoiceNavigationMatch? resolveCommand(String rawCommand) {
    final text = rawCommand.trim().toLowerCase();
    if (text.isEmpty) return null;

    if (text.contains('compare') || text.contains('table') || text.contains('ஒப்பீ')) {
      return quickCommands[2];
    }
    if (text.contains('quiz') || text.contains('test') || text.contains('வினா')) {
      return quickCommands[5];
    }
    if (text.contains('assess') || text.contains('before') || text.contains('after') || text.contains('மதிப்பீ')) {
      return quickCommands[6];
    }
    if (text.contains('recommend') || text.contains('suggest') || text.contains('பரிந்துரை')) {
      return quickCommands[7];
    }
    if (text.contains('knowledge') || text.contains('search') || text.contains('help') || text.contains('அறிவு')) {
      return quickCommands[8];
    }
    if (text.contains('example') || text.contains('attribution') || text.contains('tasl') || text.contains('உதாரண')) {
      return quickCommands[3];
    }
    if (text.contains('lesson') || text.contains('module') || text.contains('compliance') || text.contains('பாட')) {
      return quickCommands[4];
    }
    if (text.contains('license') || text.contains('copyright') || text.contains('creative') || text.contains('உரிம')) {
      return quickCommands[1];
    }
    if (text.contains('note') || text.contains('saved') || text.contains('fav') || text.contains('bookmark') || text.contains('குறிப்பு')) {
      return quickCommands[9];
    }
    if (text.contains('notif') || text.contains('remind') || text.contains('alert') || text.contains('அறிவிப்பு') || text.contains('நினைவூட்ட')) {
      return quickCommands[10];
    }
    if (text.contains('profile') || text.contains('சுயவிவர')) {
      return quickCommands[11];
    }
    if (text.contains('report') || text.contains('analytic') || text.contains('chart') || text.contains('அறிக்கை')) {
      return quickCommands[14];
    }
    if (text.contains('admin') || text.contains('நிர்வாக')) {
      return quickCommands[13];
    }
    if (text.contains('setting') || text.contains('accessib') || text.contains('font') || text.contains('அமைப்பு')) {
      return quickCommands[12];
    }
    if (text.contains('home') || text.contains('dashboard') || text.contains('முகப்பு')) {
      return quickCommands[0];
    }
    return null;
  }
}
