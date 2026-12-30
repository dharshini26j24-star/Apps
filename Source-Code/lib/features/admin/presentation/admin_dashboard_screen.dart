import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/state/app_state.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_metric_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/data/auth_user.dart';
import '../../reports/data/progress_report_engine.dart';
import '../../reports/presentation/progress_charts.dart';
import '../data/admin_models.dart';

/// Separate, role-protected Administrator Dashboard (`/admin`).
/// Unauthorized learners/guests are blocked behind an RBAC sign-in gate.
/// Authorized administrators can manage:
/// 1. Users (roles & active/suspended status)
/// 2. Lessons
/// 3. Licence Information
/// 4. Learning Materials
/// 5. Quiz Questions
/// plus view a live immutable Audit Log.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _gateFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passcodeController = TextEditingController();
  String? _gateError;
  String _selectedTab = 'users';

  @override
  void dispose() {
    _emailController.dispose();
    _passcodeController.dispose();
    super.dispose();
  }

  void _attemptUnlock() {
    if (!_gateFormKey.currentState!.validate()) return;
    final appState = AppStateScope.of(context);
    final ok = appState.authorizeAdminSession(
      email: _emailController.text,
      passcode: _passcodeController.text,
    );
    setState(() {
      _gateError = ok
          ? null
          : 'Access Denied: Authorized administrator credentials are required.';
    });
    if (ok) {
      _passcodeController.clear();
    }
  }

  Future<void> _openSimpleDialog({
    required String title,
    required String field1Label,
    required String field2Label,
    required String field3Label,
    String initial1 = '',
    String initial2 = '',
    String initial3 = '',
    required Future<void> Function(String v1, String v2, String v3) onSave,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _AdminItemDialog(
        title: title,
        field1Label: field1Label,
        field2Label: field2Label,
        field3Label: field3Label,
        initial1: initial1,
        initial2: initial2,
        initial3: initial3,
        onSave: onSave,
      ),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('$title saved and logged to Audit Trail.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (!appState.isAdminAuthorized) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: 'Back to LICENSIA',
            onPressed: () => context.go(AppRoutes.dashboard),
          ),
          title: const Text('Administrator Portal (RBAC)'),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: ResponsiveLayout.pagePadding(context),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: SectionCard(
                  child: Form(
                    key: _gateFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: colors.primaryContainer,
                              child: Icon(
                                Icons.admin_panel_settings_rounded,
                                color: colors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Restricted Administrator Portal',
                                    style: textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'Role-Based Access Control • Current role: ${appState.currentRoleLabel}',
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const StatusChip(
                          label: 'Administrator Role Required',
                          tone: StatusTone.warning,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Sign in with an authorized administrator account to manage users, lessons, licence information, learning materials, and quiz questions.',
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          key: const ValueKey('admin_email_field'),
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Administrator Email',
                            hintText: 'admin@licensia.org',
                            prefixIcon: Icon(Icons.verified_user_outlined),
                          ),
                          validator: (v) =>
                              (v == null || !v.contains('@'))
                                  ? 'Enter a valid administrator email'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const ValueKey('admin_passcode_field'),
                          controller: _passcodeController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Administrator Access Passcode',
                            prefixIcon: Icon(Icons.lock_outline_rounded),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Enter your administrator passcode'
                              : null,
                        ),
                        if (_gateError != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            _gateError!,
                            key: const ValueKey('admin_gate_error'),
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.error,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: LicensiaButton(
                            key: const ValueKey('admin_unlock_btn'),
                            label: 'Verify Role & Open Admin Dashboard',
                            icon: Icons.shield_outlined,
                            onPressed: _attemptUnlock,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Authorized demo admin: admin@licensia.org • Passcode: Admin@Licensia2026',
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final ws = appState.adminWorkspace;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back to Learner App',
          onPressed: () => context.go(AppRoutes.dashboard),
        ),
        title: const Text('LICENSIA Administrator Console'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              key: const ValueKey('admin_lock_btn'),
              onPressed: () => appState.lockAdminSession(),
              icon: const Icon(Icons.lock_rounded, size: 18),
              label: const Text('Lock Portal'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1260),
            child: ListView(
              padding: ResponsiveLayout.pagePadding(context),
              children: [
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 260),
                  child: PageHeader(
                    title: 'Secure Administrator Dashboard',
                    subtitle:
                        'Authorized as ${appState.adminActorEmail} • Manage users, lessons, licences, learning materials & quiz bank.',
                    trailing: const StatusChip(
                      label: 'RBAC Admin Verified',
                      tone: StatusTone.success,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 5-domain KPI overview
                ResponsiveGrid(
                  mobileColumns: 2,
                  tabletColumns: 3,
                  desktopColumns: 5,
                  children: [
                    StatMetricCard(
                      label: 'Users',
                      value: '${ws.users.length}',
                      subtitle:
                          '${ws.users.where((u) => u.isActive).length} active',
                      icon: Icons.people_outline_rounded,
                      badgeLabel: 'RBAC',
                      badgeTone: StatusTone.info,
                    ),
                    StatMetricCard(
                      label: 'Lessons',
                      value: '${ws.lessons.length}',
                      subtitle: '3 difficulty tiers',
                      icon: Icons.menu_book_rounded,
                      badgeLabel: 'Curriculum',
                      badgeTone: StatusTone.success,
                    ),
                    StatMetricCard(
                      label: 'Licences',
                      value: '${ws.licences.length}',
                      subtitle: 'CC 4.0 & legal guides',
                      icon: Icons.policy_outlined,
                      badgeLabel: 'Verified',
                      badgeTone: StatusTone.info,
                    ),
                    StatMetricCard(
                      label: 'Materials',
                      value: '${ws.materials.length}',
                      subtitle: 'PDFs & infographics',
                      icon: Icons.folder_copy_outlined,
                      badgeLabel: 'Storage',
                      badgeTone: StatusTone.info,
                    ),
                    StatMetricCard(
                      label: 'Quiz Bank',
                      value: '${ws.quizQuestions.length}',
                      subtitle: 'MCQ, T/F & Scenarios',
                      icon: Icons.quiz_outlined,
                      badgeLabel: 'Active',
                      badgeTone: StatusTone.success,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Domain Tabs
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final tab in const <(String, String)>[
                      ('users', 'Users'),
                      ('lessons', 'Lessons'),
                      ('licences', 'Licences'),
                      ('materials', 'Learning Materials'),
                      ('quizzes', 'Quiz Questions'),
                      ('analytics', 'Admin Analytics'),
                      ('audit', 'Audit Log'),
                    ])
                      ChoiceChip(
                        key: ValueKey('admin_tab_${tab.$1}'),
                        label: Text(tab.$2),
                        selected: _selectedTab == tab.$1,
                        onSelected: (_) =>
                            setState(() => _selectedTab = tab.$1),
                      ),
                  ],
                ),
                const SizedBox(height: 16),

                if (_selectedTab == 'users') _buildUsersSection(appState, ws),
                if (_selectedTab == 'lessons')
                  _buildLessonsSection(appState, ws),
                if (_selectedTab == 'licences')
                  _buildLicencesSection(appState, ws),
                if (_selectedTab == 'materials')
                  _buildMaterialsSection(appState, ws),
                if (_selectedTab == 'quizzes')
                  _buildQuizzesSection(appState, ws),
                if (_selectedTab == 'analytics')
                  _buildAnalyticsSection(appState, ws),
                if (_selectedTab == 'audit') _buildAuditSection(ws),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUsersSection(AppState appState, AdminWorkspaceState ws) {
    final textTheme = Theme.of(context).textTheme;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'User & Role Management',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              LicensiaButton(
                key: const ValueKey('admin_add_user_btn'),
                label: 'Add User',
                icon: Icons.person_add_alt_1_rounded,
                onPressed: () => _openSimpleDialog(
                  title: 'Add User',
                  field1Label: 'Full Name',
                  field2Label: 'Email Address',
                  field3Label: 'Role (learner / moderator / admin)',
                  initial3: 'learner',
                  onSave: (name, email, roleRaw) => appState.upsertAdminUser(
                    AdminUserRecord(
                      uid: 'usr_${DateTime.now().millisecondsSinceEpoch}',
                      name: name,
                      email: email.toLowerCase(),
                      role: UserRoleX.fromName(roleRaw),
                      isActive: true,
                      completedLessons: 0,
                      lastActiveAt: '2026-12-30',
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < ws.users.length; i++) ...[
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            ws.users[i].name,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          StatusChip(
                            label: ws.users[i].role.label,
                            tone: ws.users[i].role == UserRole.admin
                                ? StatusTone.success
                                : StatusTone.info,
                          ),
                          StatusChip(
                            label:
                                ws.users[i].isActive ? 'Active' : 'Suspended',
                            tone: ws.users[i].isActive
                                ? StatusTone.success
                                : StatusTone.danger,
                          ),
                        ],
                      ),
                      Text(
                        '${ws.users[i].email} • ${ws.users[i].completedLessons}/9 lessons • Active ${ws.users[i].lastActiveAt}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  key: ValueKey('admin_toggle_user_${ws.users[i].uid}'),
                  tooltip: ws.users[i].isActive ? 'Suspend user' : 'Activate',
                  icon: Icon(
                    ws.users[i].isActive
                        ? Icons.pause_circle_outline_rounded
                        : Icons.play_circle_outline_rounded,
                  ),
                  onPressed: () => appState.upsertAdminUser(
                    ws.users[i].copyWith(isActive: !ws.users[i].isActive),
                  ),
                ),
                IconButton(
                  key: ValueKey('admin_promote_user_${ws.users[i].uid}'),
                  tooltip: 'Cycle role',
                  icon: const Icon(Icons.admin_panel_settings_outlined),
                  onPressed: () {
                    final nextRole = ws.users[i].role == UserRole.learner
                        ? UserRole.moderator
                        : ws.users[i].role == UserRole.moderator
                            ? UserRole.admin
                            : UserRole.learner;
                    appState.upsertAdminUser(
                      ws.users[i].copyWith(role: nextRole),
                    );
                  },
                ),
                IconButton(
                  key: ValueKey('admin_delete_user_${ws.users[i].uid}'),
                  tooltip: 'Delete user',
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => appState.deleteAdminUser(ws.users[i].uid),
                ),
              ],
            ),
            if (i < ws.users.length - 1) const Divider(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _buildLessonsSection(AppState appState, AdminWorkspaceState ws) {
    final textTheme = Theme.of(context).textTheme;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Lessons Curriculum Management',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              LicensiaButton(
                key: const ValueKey('admin_add_lesson_btn'),
                label: 'Add Lesson',
                icon: Icons.add_rounded,
                onPressed: () => _openSimpleDialog(
                  title: 'Add Lesson',
                  field1Label: 'Lesson Title',
                  field2Label: 'Level (Beginner / Intermediate / Advanced)',
                  field3Label: 'Lesson Summary',
                  initial2: 'Intermediate',
                  onSave: (title, level, summary) =>
                      appState.upsertManagedLesson(
                    ManagedLessonRecord(
                      id: 'les_adm_${DateTime.now().millisecondsSinceEpoch}',
                      title: title,
                      level: level,
                      durationMinutes: 6,
                      summary: summary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < ws.lessons.length; i++) ...[
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            ws.lessons[i].title,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          StatusChip(
                            label: ws.lessons[i].level,
                            tone: StatusTone.info,
                          ),
                          StatusChip(
                            label: ws.lessons[i].published
                                ? 'Published'
                                : 'Draft',
                            tone: ws.lessons[i].published
                                ? StatusTone.success
                                : StatusTone.warning,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(ws.lessons[i].summary, style: textTheme.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Toggle publish',
                  icon: Icon(
                    ws.lessons[i].published
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () => appState.upsertManagedLesson(
                    ws.lessons[i]
                        .copyWith(published: !ws.lessons[i].published),
                  ),
                ),
                IconButton(
                  tooltip: 'Delete lesson',
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () =>
                      appState.deleteManagedLesson(ws.lessons[i].id),
                ),
              ],
            ),
            if (i < ws.lessons.length - 1) const Divider(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _buildLicencesSection(AppState appState, AdminWorkspaceState ws) {
    final textTheme = Theme.of(context).textTheme;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Licence Information Catalog',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              LicensiaButton(
                key: const ValueKey('admin_add_licence_btn'),
                label: 'Add Licence',
                icon: Icons.add_rounded,
                onPressed: () => _openSimpleDialog(
                  title: 'Add Licence Guide',
                  field1Label: 'Licence Code (e.g. CC0 1.0)',
                  field2Label: 'Full Licence Name',
                  field3Label: 'Short Legal Summary',
                  onSave: (code, fullName, summary) =>
                      appState.upsertManagedLicence(
                    ManagedLicenceRecord(
                      slug: code
                          .toLowerCase()
                          .replaceAll(RegExp(r'[^a-z0-9]+'), '-'),
                      code: code,
                      fullName: fullName,
                      allowsCommercial: true,
                      allowsAdaptations: true,
                      shortSummary: summary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < ws.licences.length; i++) ...[
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            '${ws.licences[i].code} — ${ws.licences[i].fullName}',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          StatusChip(
                            label: ws.licences[i].allowsCommercial
                                ? 'Commercial OK'
                                : 'NonCommercial',
                            tone: ws.licences[i].allowsCommercial
                                ? StatusTone.success
                                : StatusTone.warning,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        ws.licences[i].shortSummary,
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Delete licence',
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () =>
                      appState.deleteManagedLicence(ws.licences[i].slug),
                ),
              ],
            ),
            if (i < ws.licences.length - 1) const Divider(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _buildMaterialsSection(AppState appState, AdminWorkspaceState ws) {
    final textTheme = Theme.of(context).textTheme;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Learning Materials & Storage Assets',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              LicensiaButton(
                key: const ValueKey('admin_add_material_btn'),
                label: 'Add Material',
                icon: Icons.upload_file_rounded,
                onPressed: () => _openSimpleDialog(
                  title: 'Add Learning Material',
                  field1Label: 'Material Title',
                  field2Label: 'Format (PDF Guide / Infographic / Case Study)',
                  field3Label: 'Topic & Storage Path',
                  initial2: 'PDF Guide',
                  onSave: (title, format, topic) =>
                      appState.upsertLearningMaterial(
                    LearningMaterialRecord(
                      id: 'mat_${DateTime.now().millisecondsSinceEpoch}',
                      title: title,
                      format: format,
                      topic: topic,
                      language: 'English & Tamil',
                      storagePath:
                          'lesson_assets/custom/${DateTime.now().millisecondsSinceEpoch}.pdf',
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < ws.materials.length; i++) ...[
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            ws.materials[i].title,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          StatusChip(
                            label: ws.materials[i].format,
                            tone: StatusTone.info,
                          ),
                          StatusChip(
                            label: ws.materials[i].language,
                            tone: StatusTone.success,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${ws.materials[i].topic} • ${ws.materials[i].storagePath}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Delete material',
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () =>
                      appState.deleteLearningMaterial(ws.materials[i].id),
                ),
              ],
            ),
            if (i < ws.materials.length - 1) const Divider(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _buildQuizzesSection(AppState appState, AdminWorkspaceState ws) {
    final textTheme = Theme.of(context).textTheme;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Quiz Questions Bank Management',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              LicensiaButton(
                key: const ValueKey('admin_add_quiz_btn'),
                label: 'Add Question',
                icon: Icons.add_rounded,
                onPressed: () => _openSimpleDialog(
                  title: 'Add Quiz Question',
                  field1Label: 'Question Prompt',
                  field2Label: 'Correct Answer',
                  field3Label: 'Explanation',
                  onSave: (prompt, answer, explanation) =>
                      appState.upsertManagedQuizQuestion(
                    ManagedQuizQuestionRecord(
                      id: 'qq_${DateTime.now().millisecondsSinceEpoch}',
                      packTitle: 'Admin Curated Bank',
                      questionType: 'Multiple Choice',
                      prompt: prompt,
                      correctAnswer: answer,
                      explanation: explanation,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < ws.quizQuestions.length; i++) ...[
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          StatusChip(
                            label: ws.quizQuestions[i].questionType,
                            tone: StatusTone.info,
                          ),
                          StatusChip(
                            label: ws.quizQuestions[i].packTitle,
                            tone: StatusTone.success,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ws.quizQuestions[i].prompt,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Answer: ${ws.quizQuestions[i].correctAnswer}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Delete question',
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => appState
                      .deleteManagedQuizQuestion(ws.quizQuestions[i].id),
                ),
              ],
            ),
            if (i < ws.quizQuestions.length - 1) const Divider(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _buildAnalyticsSection(AppState appState, AdminWorkspaceState ws) {
    final analytics = ProgressReportEngine.buildAdminAnalytics(
      workspace: ws,
      currentLearner: appState.userProfile,
    );
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ResponsiveGrid(
          mobileColumns: 1,
          tabletColumns: 2,
          desktopColumns: 4,
          children: [
            StatMetricCard(
              label: 'Active Users Rate',
              value: '${analytics.activeRatePercent}%',
              subtitle:
                  '${analytics.activeUsers}/${analytics.totalUsers} accounts active',
              icon: Icons.verified_user_outlined,
              badgeLabel: 'Healthy',
              badgeTone: StatusTone.success,
            ),
            StatMetricCard(
              label: 'Avg Lessons / Learner',
              value: '${analytics.avgLessonsCompleted}',
              subtitle: '${analytics.publishedLessons} published lessons',
              icon: Icons.menu_book_outlined,
              badgeLabel: 'Engagement',
              badgeTone: StatusTone.info,
            ),
            StatMetricCard(
              label: 'Platform Quiz Avg',
              value: '${analytics.platformAvgQuizPercent}%',
              subtitle: '${analytics.totalQuizQuestions} active questions',
              icon: Icons.assessment_outlined,
              badgeLabel: 'Cohort',
              badgeTone: StatusTone.success,
            ),
            StatMetricCard(
              label: 'Avg Improvement',
              value: '+${analytics.avgImprovementPercent}%',
              subtitle: 'Pre vs Post assessment gain',
              icon: Icons.trending_up_rounded,
              badgeLabel: 'Impact',
              badgeTone: StatusTone.success,
            ),
          ],
        ),
        const SizedBox(height: 16),
        ResponsiveGrid(
          mobileColumns: 1,
          tabletColumns: 1,
          desktopColumns: 2,
          children: [
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.show_chart_rounded, color: colors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Cohort Mastery & Engagement Trend',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ImprovementLineChart(points: analytics.engagementTrend),
                  const Divider(height: 22),
                  Text('Role Distribution', style: textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final entry in analytics.roleBreakdown.entries)
                        StatusChip(
                          label: '${entry.key}: ${entry.value}',
                          tone: StatusTone.info,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.bar_chart_rounded, color: colors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Platform Topic-Wise Performance',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TopicPerformanceBarChart(
                    metrics: analytics.cohortTopicMetrics,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAuditSection(AdminWorkspaceState ws) {
    final textTheme = Theme.of(context).textTheme;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Administrator Audit Trail',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < ws.auditLog.length; i++) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.history_rounded),
              title: Text(
                '${ws.auditLog[i].action} — ${ws.auditLog[i].target}',
              ),
              subtitle: Text(
                '${ws.auditLog[i].actorEmail} • ${ws.auditLog[i].timestamp}',
              ),
            ),
            if (i < ws.auditLog.length - 1) const Divider(height: 8),
          ],
        ],
      ),
    );
  }
}

class _AdminItemDialog extends StatefulWidget {
  const _AdminItemDialog({
    required this.title,
    required this.field1Label,
    required this.field2Label,
    required this.field3Label,
    required this.initial1,
    required this.initial2,
    required this.initial3,
    required this.onSave,
  });

  final String title;
  final String field1Label;
  final String field2Label;
  final String field3Label;
  final String initial1;
  final String initial2;
  final String initial3;
  final Future<void> Function(String v1, String v2, String v3) onSave;

  @override
  State<_AdminItemDialog> createState() => _AdminItemDialogState();
}

class _AdminItemDialogState extends State<_AdminItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _c1;
  late final TextEditingController _c2;
  late final TextEditingController _c3;

  @override
  void initState() {
    super.initState();
    _c1 = TextEditingController(text: widget.initial1);
    _c2 = TextEditingController(text: widget.initial2);
    _c3 = TextEditingController(text: widget.initial3);
  }

  @override
  void dispose() {
    _c1.dispose();
    _c2.dispose();
    _c3.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const ValueKey('admin_dialog_field_1'),
                  controller: _c1,
                  decoration: InputDecoration(labelText: widget.field1Label),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  key: const ValueKey('admin_dialog_field_2'),
                  controller: _c2,
                  decoration: InputDecoration(labelText: widget.field2Label),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  key: const ValueKey('admin_dialog_field_3'),
                  controller: _c3,
                  maxLines: 3,
                  decoration: InputDecoration(labelText: widget.field3Label),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        LicensiaButton(
          key: const ValueKey('admin_dialog_save_btn'),
          label: 'Save',
          icon: Icons.save_rounded,
          onPressed: () async {
            if (!_formKey.currentState!.validate()) return;
            await widget.onSave(
              _c1.text.trim(),
              _c2.text.trim(),
              _c3.text.trim(),
            );
            if (context.mounted) Navigator.of(context).pop(true);
          },
        ),
      ],
    );
  }
}
