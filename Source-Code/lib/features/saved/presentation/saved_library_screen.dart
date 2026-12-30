import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/localized_content.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_metric_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../creative_commons/data/cc_license_guides.dart';
import '../../learning/data/learning_modules_data.dart';
import '../../profile/data/user_profile.dart';

/// Unified Saved Content & Personal Notes Hub synced across Android APK
/// and Web Portal via Firebase Cloud Firestore & offline local storage.
class SavedLibraryScreen extends StatefulWidget {
  const SavedLibraryScreen({super.key});

  @override
  State<SavedLibraryScreen> createState() => _SavedLibraryScreenState();
}

class _SavedLibraryScreenState extends State<SavedLibraryScreen> {
  String _sectionFilter = 'all';

  Future<void> _openNoteEditor({PersonalNote? existing}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => _NoteEditorDialog(existing: existing),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content:
                Text('Personal note saved and synced for cross-device access.'),
            duration: Duration(seconds: 2),
          ),
        );
    }
  }

  Future<void> _syncAcrossDevices() async {
    final appState = AppStateScope.of(context);
    final ok = await appState.syncNow();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? 'Bookmarks, favourite lessons, and notes synced across devices.'
                : 'Offline — saved items will sync automatically once online.',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final lang = appState.language;
    final profile = appState.userProfile;
    final sync = appState.syncStatus;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    final favoriteLessons = LearningModulesData.allLessons
        .where((l) => profile.favoriteLessonIds.contains(l.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.dashboard);
            }
          },
        ),
        title: const Text('Saved Content & Notes'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1220),
            child: ListView(
              padding: ResponsiveLayout.pagePadding(context),
              children: [
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 280),
                  child: PageHeader(
                    title: 'Saved Content & Personal Notes',
                    subtitle:
                        'Bookmark licenses, save favourite lessons, write personal notes, and access everything across Android APK & Web Portal.',
                    trailing: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        LicensiaButton(
                          key: const ValueKey('add_note_btn'),
                          label: 'New Note',
                          icon: Icons.note_add_rounded,
                          onPressed: () => _openNoteEditor(),
                        ),
                        LicensiaButton(
                          key: const ValueKey('saved_sync_btn'),
                          label: 'Sync Across Devices',
                          icon: Icons.cloud_sync_rounded,
                          variant: LicensiaButtonVariant.secondary,
                          isLoading: sync.isSyncing,
                          onPressed: _syncAcrossDevices,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Summary KPIs
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 340),
                  child: ResponsiveGrid(
                    mobileColumns: 1,
                    tabletColumns: 3,
                    desktopColumns: 3,
                    children: [
                      StatMetricCard(
                        label: 'Bookmarked Licenses',
                        value: '${profile.bookmarks.length}',
                        subtitle: 'Quick license & guide access',
                        icon: Icons.bookmark_rounded,
                        badgeLabel: 'Saved',
                        badgeTone: StatusTone.info,
                      ),
                      StatMetricCard(
                        label: 'Favourite Lessons',
                        value: '${favoriteLessons.length}',
                        subtitle: 'Pinned from learning modules',
                        icon: Icons.favorite_rounded,
                        badgeLabel: 'Favourites',
                        badgeTone: StatusTone.danger,
                      ),
                      StatMetricCard(
                        label: 'Personal Notes',
                        value: '${profile.personalNotes.length}',
                        subtitle: sync.lastSyncedAt != null
                            ? 'Synced ${sync.lastSyncedAt}'
                            : sync.backendLabel,
                        icon: Icons.edit_note_rounded,
                        badgeLabel:
                            sync.isOnline ? 'Cross-Device' : 'Offline Queue',
                        badgeTone: sync.isOnline
                            ? StatusTone.success
                            : StatusTone.warning,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Filter Chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('All Saved'),
                      selected: _sectionFilter == 'all',
                      onSelected: (_) => setState(() => _sectionFilter = 'all'),
                    ),
                    ChoiceChip(
                      key: const ValueKey('saved_tab_bookmarks'),
                      label: Text('Bookmarks (${profile.bookmarks.length})'),
                      selected: _sectionFilter == 'bookmarks',
                      onSelected: (_) =>
                          setState(() => _sectionFilter = 'bookmarks'),
                    ),
                    ChoiceChip(
                      key: const ValueKey('saved_tab_favorites'),
                      label: Text('Favourites (${favoriteLessons.length})'),
                      selected: _sectionFilter == 'favorites',
                      onSelected: (_) =>
                          setState(() => _sectionFilter = 'favorites'),
                    ),
                    ChoiceChip(
                      key: const ValueKey('saved_tab_notes'),
                      label: Text('Notes (${profile.personalNotes.length})'),
                      selected: _sectionFilter == 'notes',
                      onSelected: (_) =>
                          setState(() => _sectionFilter = 'notes'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // 1. Personal Notes Section
                if (_sectionFilter == 'all' || _sectionFilter == 'notes') ...[
                  AnimatedFadeSlide(
                    duration: const Duration(milliseconds: 400),
                    child: SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.edit_note_rounded,
                                  color: colors.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Personal Study Notes',
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => _openNoteEditor(),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('Add Note'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (profile.personalNotes.isEmpty)
                            Text(
                              'No personal notes yet. Tap "New Note" to capture your licensing reminders.',
                              style: textTheme.bodyMedium,
                            )
                          else
                            for (var i = 0;
                                i < profile.personalNotes.length;
                                i++) ...[
                              _NoteRow(
                                note: profile.personalNotes[i],
                                onEdit: () => _openNoteEditor(
                                  existing: profile.personalNotes[i],
                                ),
                                onDelete: () => appState.deletePersonalNote(
                                  profile.personalNotes[i].id,
                                ),
                              ),
                              if (i < profile.personalNotes.length - 1)
                                const Divider(height: 18),
                            ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],

                // 2. Favourite Lessons Section
                if (_sectionFilter == 'all' || _sectionFilter == 'favorites') ...[
                  AnimatedFadeSlide(
                    duration: const Duration(milliseconds: 450),
                    child: SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.favorite_rounded,
                                color: LicensiaTheme.danger,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Favourite Lessons',
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    context.go(AppRoutes.compliance),
                                child: const Text('Browse Lessons'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (favoriteLessons.isEmpty)
                            Text(
                              'No favourite lessons saved yet. Tap the heart icon on any lesson in Learning Modules.',
                              style: textTheme.bodyMedium,
                            )
                          else
                            for (var i = 0;
                                i < favoriteLessons.length;
                                i++) ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          LocalizedContent.lessonTitle(
                                            favoriteLessons[i],
                                            lang,
                                          ),
                                          style: textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          LocalizedContent.lessonSummary(
                                            favoriteLessons[i],
                                            lang,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    key: ValueKey(
                                      'unfav_${favoriteLessons[i].id}',
                                    ),
                                    tooltip: 'Remove favourite',
                                    icon: const Icon(
                                      Icons.favorite_rounded,
                                      color: LicensiaTheme.danger,
                                    ),
                                    onPressed: () =>
                                        appState.toggleFavoriteLesson(
                                      favoriteLessons[i].id,
                                    ),
                                  ),
                                ],
                              ),
                              if (i < favoriteLessons.length - 1)
                                const Divider(height: 16),
                            ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],

                // 3. Bookmarked Licenses & Quick Bookmark Strip
                if (_sectionFilter == 'all' || _sectionFilter == 'bookmarks')
                  AnimatedFadeSlide(
                    duration: const Duration(milliseconds: 500),
                    child: SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.bookmarks_rounded,
                                  color: colors.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Bookmarked Licenses & Guides',
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Quick-bookmark any Creative Commons license:',
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final cc in CcLicenseGuides.all)
                                FilterChip(
                                  key: ValueKey('quick_bm_${cc.slug}'),
                                  avatar: const Icon(
                                    Icons.bookmark_add_outlined,
                                    size: 15,
                                  ),
                                  label: Text(cc.code),
                                  selected:
                                      appState.isBookmarked('cc_${cc.slug}'),
                                  onSelected: (_) {
                                    appState.toggleBookmark(
                                      BookmarkItem(
                                        id: 'cc_${cc.slug}',
                                        title: '${cc.code} — ${cc.fullName}',
                                        category: 'Creative Commons',
                                        routePath: '/cc/${cc.slug}',
                                        savedAt: '2026-12-30',
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                          const Divider(height: 22),
                          if (profile.bookmarks.isEmpty)
                            Text(
                              'No bookmarked licenses yet.',
                              style: textTheme.bodyMedium,
                            )
                          else
                            for (var i = 0;
                                i < profile.bookmarks.length;
                                i++) ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => context
                                          .push(profile.bookmarks[i].routePath),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            profile.bookmarks[i].title,
                                            style: textTheme.titleSmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            '${profile.bookmarks[i].category} • Saved ${profile.bookmarks[i].savedAt}',
                                            style: textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Remove bookmark',
                                    icon: const Icon(
                                      Icons.bookmark_remove_outlined,
                                    ),
                                    onPressed: () => appState.removeBookmark(
                                      profile.bookmarks[i].id,
                                    ),
                                  ),
                                ],
                              ),
                              if (i < profile.bookmarks.length - 1)
                                const Divider(height: 16),
                            ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NoteRow extends StatelessWidget {
  const _NoteRow({
    required this.note,
    required this.onEdit,
    required this.onDelete,
  });

  final PersonalNote note;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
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
                    note.title,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  StatusChip(label: note.linkedTopic, tone: StatusTone.info),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                note.body,
                style: textTheme.bodySmall?.copyWith(color: colors.onSurface),
              ),
              const SizedBox(height: 2),
              Text(
                'Updated ${note.updatedAt}',
                style: textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          key: ValueKey('edit_note_${note.id}'),
          tooltip: 'Edit note',
          icon: const Icon(Icons.edit_outlined, size: 19),
          onPressed: onEdit,
        ),
        IconButton(
          key: ValueKey('delete_note_${note.id}'),
          tooltip: 'Delete note',
          icon: const Icon(Icons.delete_outline_rounded, size: 19),
          onPressed: onDelete,
        ),
      ],
    );
  }
}

class _NoteEditorDialog extends StatefulWidget {
  const _NoteEditorDialog({this.existing});

  final PersonalNote? existing;

  @override
  State<_NoteEditorDialog> createState() => _NoteEditorDialogState();
}

class _NoteEditorDialogState extends State<_NoteEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _topicController;
  late final TextEditingController _bodyController;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.existing?.title ?? '');
    _topicController = TextEditingController(
      text: widget.existing?.linkedTopic ?? 'CC BY 4.0',
    );
    _bodyController = TextEditingController(text: widget.existing?.body ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _topicController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.existing == null ? 'New Personal Note' : 'Edit Personal Note',
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const ValueKey('note_title_field'),
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Note Title',
                    hintText: 'e.g. CC BY-SA Translation Rule',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter a note title'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('note_topic_field'),
                  controller: _topicController,
                  decoration: const InputDecoration(
                    labelText: 'Linked License / Topic',
                    hintText: 'e.g. CC BY 4.0, Fair Use, MIT',
                    prefixIcon: Icon(Icons.label_outline_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('note_body_field'),
                  controller: _bodyController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Your Notes',
                    hintText:
                        'Write key takeaways, attribution reminders, or compliance questions...',
                    alignLabelWithHint: true,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Write your note content'
                      : null,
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
          key: const ValueKey('save_note_btn'),
          label: 'Save Note',
          icon: Icons.save_rounded,
          onPressed: () async {
            if (!_formKey.currentState!.validate()) return;
            final appState = AppStateScope.of(context);
            await appState.savePersonalNote(
              id: widget.existing?.id,
              title: _titleController.text,
              body: _bodyController.text,
              linkedTopic: _topicController.text,
            );
            if (context.mounted) Navigator.of(context).pop(true);
          },
        ),
      ],
    );
  }
}
