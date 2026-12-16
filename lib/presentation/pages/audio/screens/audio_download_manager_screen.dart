import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:quran_library/quran_library.dart';

import '../../../../core/services/audio/audio_cache_manager.dart';
import '../../../../core/utils/constants/extensions/convert_number_extension.dart';
import '../../../../core/utils/constants/svg_constants.dart';
import '../../../../core/utils/helpers/app_text_styles.dart';
import '../../../../database/audio_cache_db/audio_cache_database.dart';
import '../../quran_page/quran.dart';

// ─────────────────────────────────────────────────────────────────────────────
// AudioDownloadManagerScreen
//
// Dedicated screen showing all locally cached surahs grouped by reciter,
// storage breakdown, and per-surah delete controls.
// ─────────────────────────────────────────────────────────────────────────────

class AudioDownloadManagerScreen extends StatefulWidget {
  const AudioDownloadManagerScreen({super.key});

  @override
  State<AudioDownloadManagerScreen> createState() =>
      _AudioDownloadManagerScreenState();
}

class _AudioDownloadManagerScreenState
    extends State<AudioDownloadManagerScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final container = Theme.of(context).colorScheme.primaryContainer;
    final surface = Theme.of(context).colorScheme.surface;

    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      body: SafeArea(
        child: Column(
          children: [
            // ── Custom AppBar ────────────────────────────────────────────
            _DownloadAppBar(primary: primary, container: container),

            // ── Storage summary banner ───────────────────────────────────
            _StorageSummaryBanner(primary: primary, surface: surface),

            // ── Tab bar ──────────────────────────────────────────────────
            Container(
              color: container,
              child: _DownloadTabBar(
                controller: _tabController,
                primary: primary,
                container: container,
              ),
            ),

            // ── Tab views ────────────────────────────────────────────────
            Expanded(
              child: Container(
                color: container,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Tab 0: Grouped by reciter
                    _GroupedByReciterTab(),
                    // Tab 1: By surah number (all reciters)
                    _AllDownloadsTab(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Custom App Bar
// ─────────────────────────────────────────────────────────────────────────────
class _DownloadAppBar extends StatelessWidget {
  final Color primary;
  final Color container;
  const _DownloadAppBar({required this.primary, required this.container});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      color: container,
      child: Row(
        children: [
          // Back button
          _NavBtn(
            onTap: () => Get.back(),
            svgPath: SvgPath.svgHomeArrowBack,
            color: primary,
          ),
          // Title
          Expanded(
            child: Text(
              'offlineQuran'.tr.isEmpty ? 'مكتبة التلاوات' : 'offlineQuran'.tr,
              textAlign: TextAlign.center,
              style: AppTextStyles.titleMedium().copyWith(
                color: primary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          // Clear all button
          _ClearAllButton(primary: primary),
        ],
      ),
    );
  }
}

class _NavBtn extends StatelessWidget {
  final VoidCallback onTap;
  final String svgPath;
  final Color color;
  const _NavBtn({
    required this.onTap,
    required this.svgPath,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 56,
        height: 56,
        child: Center(
          child: SvgPicture.asset(
            svgPath,
            height: 22,
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          ),
        ),
      ),
    );
  }
}

class _ClearAllButton extends StatelessWidget {
  final Color primary;
  const _ClearAllButton({required this.primary});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _confirmClearAll(context),
      child: Container(
        width: 56,
        height: 56,
        alignment: Alignment.center,
        child: Icon(Icons.delete_sweep_outlined, color: primary, size: 22),
      ),
    );
  }

  void _confirmClearAll(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final container = Theme.of(context).colorScheme.primaryContainer;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: container,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'clearAll'.tr.isEmpty ? 'حذف جميع التلاوات' : 'clearAll'.tr,
          style: AppTextStyles.titleMedium().copyWith(
            color: primary,
            fontSize: 16,
          ),
          textAlign: TextAlign.center,
        ),
        content: Text(
          'clearAllConfirm'.tr.isEmpty
              ? 'هل أنت متأكد من حذف جميع الملفات المحفوظة؟'
              : 'clearAllConfirm'.tr,
          style: AppTextStyles.titleSmall().copyWith(
            color: primary.withValues(alpha: .7),
            fontSize: 13,
          ),
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'cancel'.tr.isEmpty ? 'إلغاء' : 'cancel'.tr,
              style: TextStyle(color: primary.withValues(alpha: .5)),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await AudioCacheManager.instance.clearAllCache();
            },
            child: Text(
              'delete'.tr.isEmpty ? 'حذف' : 'delete'.tr,
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Storage Summary Banner
// ─────────────────────────────────────────────────────────────────────────────
class _StorageSummaryBanner extends StatelessWidget {
  final Color primary;
  final Color surface;
  const _StorageSummaryBanner({required this.primary, required this.surface});

  @override
  Widget build(BuildContext context) {
    final container = Theme.of(context).colorScheme.primaryContainer;
    return Container(
      color: container,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: StreamBuilder<List<AudioCacheEntry>>(
        stream: AudioCacheManager.instance.watchDownloaded(),
        builder: (context, snapshot) {
          final entries = snapshot.data ?? [];
          final count = entries.length;
          final totalBytes = entries.fold<int>(
            0,
            (sum, e) => sum + (e.fileSizeBytes > 0 ? e.fileSizeBytes : 0),
          );
          final sizeLabel = _formatBytes(totalBytes);
          final reciterCount = entries.map((e) => e.reciterId).toSet().length;

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: .07),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: primary.withValues(alpha: .15),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatChip(
                  icon: Icons.headphones_outlined,
                  label: '$count',
                  sublabel: 'surah'.tr.isEmpty ? 'سورة' : 'surah'.tr,
                  color: primary,
                ),
                _VertDivider(color: primary),
                _StatChip(
                  icon: Icons.person_outline_rounded,
                  label: '$reciterCount',
                  sublabel: 'reciters'.tr.isEmpty ? 'قارئ' : 'reciters'.tr,
                  color: primary,
                ),
                _VertDivider(color: primary),
                _StatChip(
                  icon: Icons.storage_outlined,
                  label: sizeLabel,
                  sublabel: 'storage'.tr.isEmpty ? 'مساحة' : 'storage'.tr,
                  color: primary,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sublabel;
  final Color color;
  const _StatChip({
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: color),
        const Gap(2),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            fontFamily: 'kufi',
          ),
        ),
        Text(
          sublabel,
          style: TextStyle(
            color: color.withValues(alpha: .6),
            fontSize: 11,
            fontFamily: 'kufi',
          ),
        ),
      ],
    );
  }
}

class _VertDivider extends StatelessWidget {
  final Color color;
  const _VertDivider({required this.color});
  @override
  Widget build(BuildContext context) => Container(
    width: 1,
    height: 36,
    decoration: BoxDecoration(
      color: color.withValues(alpha: .2),
      borderRadius: BorderRadius.circular(1),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab bar
// ─────────────────────────────────────────────────────────────────────────────
class _DownloadTabBar extends StatelessWidget {
  final TabController controller;
  final Color primary;
  final Color container;
  const _DownloadTabBar({
    required this.controller,
    required this.primary,
    required this.container,
  });

  @override
  Widget build(BuildContext context) {
    return TabBar(
      controller: controller,
      labelColor: primary,
      unselectedLabelColor: primary.withValues(alpha: .4),
      indicatorColor: primary,
      indicatorWeight: 2.5,
      labelStyle: const TextStyle(
        fontFamily: 'kufi',
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelStyle: const TextStyle(
        fontFamily: 'kufi',
        fontSize: 13,
        fontWeight: FontWeight.w400,
      ),
      tabs: [
        Tab(text: 'byReciter'.tr.isEmpty ? 'حسب القارئ' : 'byReciter'.tr),
        Tab(text: 'allSurahs'.tr.isEmpty ? 'كل السور' : 'allSurahs'.tr),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab 0 — Grouped by reciter
// ─────────────────────────────────────────────────────────────────────────────
class _GroupedByReciterTab extends StatelessWidget {
  const _GroupedByReciterTab();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AudioCacheEntry>>(
      stream: AudioCacheManager.instance.watchDownloaded(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final all = snapshot.data!;
        if (all.isEmpty) return _EmptyState();

        // Group by reciterId
        final Map<String, List<AudioCacheEntry>> grouped = {};
        for (final e in all) {
          grouped.putIfAbsent(e.reciterId, () => []).add(e);
        }
        final reciterIds = grouped.keys.toList();

        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 120),
          itemCount: reciterIds.length,
          itemBuilder: (_, i) {
            final id = reciterIds[i];
            final entries = grouped[id]!
              ..sort((a, b) => a.surahId.compareTo(b.surahId));
            return _ReciterGroup(reciterId: id, entries: entries);
          },
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reciter group (expandable)
// ─────────────────────────────────────────────────────────────────────────────
class _ReciterGroup extends StatefulWidget {
  final String reciterId;
  final List<AudioCacheEntry> entries;
  const _ReciterGroup({required this.reciterId, required this.entries});

  @override
  State<_ReciterGroup> createState() => _ReciterGroupState();
}

class _ReciterGroupState extends State<_ReciterGroup> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final container = Theme.of(context).colorScheme.primaryContainer;
    final totalBytes = widget.entries.fold<int>(
      0,
      (s, e) => s + (e.fileSizeBytes > 0 ? e.fileSizeBytes : 0),
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: container,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: primary.withValues(alpha: .12),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: .06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Header ──────────────────────────────────────────────────────
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              child: Row(
                children: [
                  // Reciter avatar / icon
                  _ReciterAvatar(reciterId: widget.reciterId, primary: primary),
                  const Gap(10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _reciterDisplayName(widget.reciterId),
                          style: AppTextStyles.titleSmall().copyWith(
                            color: primary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Gap(2),
                        Text(
                          '${widget.entries.length} ${'surahs'.tr.isEmpty ? 'سور' : 'surahs'.tr} • ${_formatBytes(totalBytes)}',
                          style: AppTextStyles.titleSmall().copyWith(
                            color: primary.withValues(alpha: .55),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Delete all for reciter
                  GestureDetector(
                    onTap: () => _confirmDeleteReciter(context),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: .08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: Colors.redAccent,
                      ),
                    ),
                  ),
                  const Gap(8),
                  AnimatedRotation(
                    turns: _expanded ? 0 : -0.25,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.expand_more_rounded,
                      color: primary.withValues(alpha: .5),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Surah list ───────────────────────────────────────────────────
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Column(
              children: [
                Divider(height: 1, color: primary.withValues(alpha: .08)),
                ...widget.entries.map(
                  (e) => _SurahDownloadRow(
                    entry: e,
                    primary: primary,
                    isLast:
                        widget.entries.last.surahId == e.surahId,
                  ),
                ),
              ],
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteReciter(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final container = Theme.of(context).colorScheme.primaryContainer;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: container,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'deleteReciterDownloads'.tr.isEmpty
              ? 'حذف جميع تلاوات القارئ'
              : 'deleteReciterDownloads'.tr,
          style: AppTextStyles.titleSmall().copyWith(
            color: primary,
            fontSize: 15,
          ),
          textAlign: TextAlign.center,
        ),
        content: Text(
          _reciterDisplayName(widget.reciterId),
          style: AppTextStyles.titleSmall().copyWith(
            color: primary.withValues(alpha: .7),
            fontSize: 13,
          ),
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'cancel'.tr.isEmpty ? 'إلغاء' : 'cancel'.tr,
              style: TextStyle(color: primary.withValues(alpha: .5)),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              for (final e in widget.entries) {
                await AudioCacheManager.instance.deleteCachedSurah(
                  e.surahId,
                  e.reciterId,
                );
              }
            },
            child: Text(
              'delete'.tr.isEmpty ? 'حذف' : 'delete'.tr,
              style: const TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _reciterDisplayName(String id) {
    // Map known reciter IDs to Arabic display names
    const names = <String, String>{
      'ar.alafasy': 'مشاري راشد العفاسي',
      'ar.abdurrahmaansudais': 'عبدالرحمن السديس',
      'ar.shaatree': 'أبو بكر الشاطري',
      'ar.husary': 'محمود خليل الحصري',
      'ar.minshawi': 'محمد صديق المنشاوي',
      'ar.muhammadayyoub': 'محمد أيوب',
      'ar.mahermuaiqly': 'ماهر المعيقلي',
    };
    return names[id] ?? id;
  }

  static String _formatBytes(int bytes) {
    if (bytes <= 0) return '—';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reciter avatar
// ─────────────────────────────────────────────────────────────────────────────
class _ReciterAvatar extends StatelessWidget {
  final String reciterId;
  final Color primary;
  const _ReciterAvatar({required this.reciterId, required this.primary});

  static const _photos = <String, String>{
    'basit': 'assets/reciter/basit.webp',
    'husary': 'assets/reciter/husr.jpg',
    'afs': 'assets/reciter/afs.jpg',
  };

  @override
  Widget build(BuildContext context) {
    // Try to match a known photo
    final String? photo = _photos.entries
        .where((e) => reciterId.toLowerCase().contains(e.key))
        .map((e) => e.value)
        .firstOrNull;

    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: primary.withValues(alpha: .10),
        border: Border.all(color: primary.withValues(alpha: .2), width: 1.5),
        image: photo != null
            ? DecorationImage(
                image: AssetImage(photo),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: photo == null
          ? Icon(Icons.headphones_outlined, size: 20, color: primary)
          : null,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Single surah row inside a reciter group
// ─────────────────────────────────────────────────────────────────────────────
class _SurahDownloadRow extends StatelessWidget {
  final AudioCacheEntry entry;
  final Color primary;
  final bool isLast;
  const _SurahDownloadRow({
    required this.entry,
    required this.primary,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final surahList = QuranController.instance.state.surahs;
    final surah = entry.surahId > 0 && entry.surahId <= surahList.length
        ? surahList[entry.surahId - 1]
        : null;
    final sizeLabel = entry.fileSizeBytes > 0
        ? '${(entry.fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB'
        : '—';
    final fileOk = entry.localFilePath.isNotEmpty &&
        File(entry.localFilePath).existsSync();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              // ── Number badge ────────────────────────────────────────────
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  entry.surahId
                      .toString()
                      .convertNumbersToCurrentLang(),
                  style: TextStyle(
                    color: primary,
                    fontFamily: 'kufi',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Gap(10),
              // ── Surah name ───────────────────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (entry.surahId >= 1 && entry.surahId <= 114)
                      SizedBox(
                        height: 20,
                        child: SvgPicture.asset(
                          'assets/svg/surah_name/00${entry.surahId}.svg',
                          colorFilter: ColorFilter.mode(primary, BlendMode.srcIn),
                          height: 18,
                        ),
                      )
                    else
                      Text(
                        surah?.arabicName ?? 'سورة ${entry.surahId}',
                        style: TextStyle(
                          color: primary,
                          fontFamily: 'naskh',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    const Gap(2),
                    Row(
                      children: [
                        // File status indicator
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: fileOk ? Colors.green : Colors.orange,
                          ),
                        ),
                        const Gap(4),
                        Text(
                          sizeLabel,
                          style: TextStyle(
                            color: primary.withValues(alpha: .5),
                            fontSize: 11,
                            fontFamily: 'kufi',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // ── Delete button ────────────────────────────────────────────
              GestureDetector(
                onTap: () => _confirmDelete(context),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: .07),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    size: 16,
                    color: Colors.redAccent,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            indent: 58,
            endIndent: 14,
            color: primary.withValues(alpha: .07),
          ),
      ],
    );
  }

  void _confirmDelete(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final container = Theme.of(context).colorScheme.primaryContainer;
    final surahList = QuranController.instance.state.surahs;
    final name = entry.surahId > 0 && entry.surahId <= surahList.length
        ? surahList[entry.surahId - 1].arabicName
        : 'سورة ${entry.surahId}';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: container,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'deleteSurah'.tr.isEmpty ? 'حذف السورة' : 'deleteSurah'.tr,
          style: AppTextStyles.titleSmall().copyWith(
            color: primary,
            fontSize: 15,
          ),
          textAlign: TextAlign.center,
        ),
        content: Text(
          name,
          style: AppTextStyles.titleSmall().copyWith(
            color: primary.withValues(alpha: .7),
            fontSize: 13,
          ),
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'cancel'.tr.isEmpty ? 'إلغاء' : 'cancel'.tr,
              style: TextStyle(color: primary.withValues(alpha: .5)),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await AudioCacheManager.instance.deleteCachedSurah(
                entry.surahId,
                entry.reciterId,
              );
            },
            child: Text(
              'delete'.tr.isEmpty ? 'حذف' : 'delete'.tr,
              style: const TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab 1 — All downloads flat list
// ─────────────────────────────────────────────────────────────────────────────
class _AllDownloadsTab extends StatelessWidget {
  const _AllDownloadsTab();

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final container = Theme.of(context).colorScheme.primaryContainer;

    return StreamBuilder<List<AudioCacheEntry>>(
      stream: AudioCacheManager.instance.watchDownloaded(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Center(
            child: CircularProgressIndicator(color: primary),
          );
        }
        final all = List<AudioCacheEntry>.from(snapshot.data!)
          ..sort((a, b) => a.surahId.compareTo(b.surahId));
        if (all.isEmpty) return _EmptyState();

        return ListView.separated(
          padding: const EdgeInsets.only(
            top: 8,
            bottom: 120,
            left: 12,
            right: 12,
          ),
          itemCount: all.length,
          separatorBuilder: (_, __) => const Gap(4),
          itemBuilder: (_, i) {
            final e = all[i];
            return _FlatSurahCard(entry: e, primary: primary, container: container);
          },
        );
      },
    );
  }
}

class _FlatSurahCard extends StatelessWidget {
  final AudioCacheEntry entry;
  final Color primary;
  final Color container;
  const _FlatSurahCard({
    required this.entry,
    required this.primary,
    required this.container,
  });

  @override
  Widget build(BuildContext context) {
    final surahList = QuranController.instance.state.surahs;
    final surah = entry.surahId > 0 && entry.surahId <= surahList.length
        ? surahList[entry.surahId - 1]
        : null;
    final sizeLabel = entry.fileSizeBytes > 0
        ? '${(entry.fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB'
        : '—';
    final reciterName = _shortReciterName(entry.reciterId);
    final fileOk = entry.localFilePath.isNotEmpty &&
        File(entry.localFilePath).existsSync();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: container,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primary.withValues(alpha: .10), width: 1),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: .04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Number
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              entry.surahId.toString().convertNumbersToCurrentLang(),
              style: TextStyle(
                color: primary,
                fontFamily: 'kufi',
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Gap(10),
          // Names
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  surah?.arabicName ?? 'سورة ${entry.surahId}',
                  style: TextStyle(
                    color: primary,
                    fontFamily: 'naskh',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Gap(2),
                Text(
                  reciterName,
                  style: TextStyle(
                    color: primary.withValues(alpha: .55),
                    fontFamily: 'kufi',
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          // Size + status
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: fileOk ? Colors.green : Colors.orange,
                    ),
                  ),
                  const Gap(4),
                  Text(
                    sizeLabel,
                    style: TextStyle(
                      color: primary.withValues(alpha: .55),
                      fontSize: 11,
                      fontFamily: 'kufi',
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Gap(8),
          // Delete
          GestureDetector(
            onTap: () => _confirmDelete(context),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: .07),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                size: 16,
                color: Colors.redAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _shortReciterName(String id) {
    const map = <String, String>{
      'ar.alafasy': 'العفاسي',
      'ar.abdurrahmaansudais': 'السديس',
      'ar.shaatree': 'الشاطري',
      'ar.husary': 'الحصري',
      'ar.minshawi': 'المنشاوي',
      'ar.muhammadayyoub': 'م. أيوب',
      'ar.mahermuaiqly': 'المعيقلي',
    };
    return map[id] ?? id;
  }

  void _confirmDelete(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final container = Theme.of(context).colorScheme.primaryContainer;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: container,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'deleteSurah'.tr.isEmpty ? 'حذف السورة' : 'deleteSurah'.tr,
          style: AppTextStyles.titleSmall().copyWith(
            color: primary,
            fontSize: 15,
          ),
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'cancel'.tr.isEmpty ? 'إلغاء' : 'cancel'.tr,
              style: TextStyle(color: primary.withValues(alpha: .5)),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await AudioCacheManager.instance.deleteCachedSurah(
                entry.surahId,
                entry.reciterId,
              );
            },
            child: Text(
              'delete'.tr.isEmpty ? 'حذف' : 'delete'.tr,
              style: const TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty state
// ─────────────────────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.download_for_offline_outlined,
            size: 64,
            color: primary.withValues(alpha: .25),
          ),
          const Gap(16),
          Text(
            'noDownloads'.tr.isEmpty
                ? 'لا توجد تلاوات محفوظة'
                : 'noDownloads'.tr,
            style: AppTextStyles.titleMedium().copyWith(
              color: primary.withValues(alpha: .4),
              fontSize: 16,
            ),
          ),
          const Gap(8),
          Text(
            'downloadHint'.tr.isEmpty
                ? 'اضغط على زر التحميل بجانب أي سورة لحفظها للاستماع دون إنترنت'
                : 'downloadHint'.tr,
            style: AppTextStyles.titleSmall().copyWith(
              color: primary.withValues(alpha: .3),
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
