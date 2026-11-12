import 'package:flutter/material.dart';

import '../utils/l10n.dart';
import '../widgets/goal_ui.dart';

/// Food-safety and vegetable-storage posters from the storage folder.
/// English and Malay files are separate. The language page chooses which set.
class StorageTipsPage extends StatelessWidget {
  const StorageTipsPage({super.key});

  static const String _safety =
      'assets/mymindd/storage/3. Extra info/Food safety';
  static const String _veg =
      'assets/mymindd/storage/3. Extra info/Vegetables storage';

  static const List<String> _safetyEn = [
    '$_safety/1. Keep food out of danger zone.png',
    '$_safety/2. Cool food rapidly.png',
    '$_safety/3. wrap leftover food well.png',
    '$_safety/4. Safe leftover food storage guide.png',
    '$_safety/5. Thaw leftover food safely.png',
    '$_safety/6. Reheat leftover food safely.png',
  ];

  static const List<String> _safetyMs = [
    '$_safety/1. Simpan makanan di luar zon bahaya.png',
    '$_safety/2. Sejukkan makanan dengan pantas.png',
    '$_safety/3 Panduan membungkus lebihan makanan.png',
    '$_safety/4. Panduan penyimpanan lebihan makanan.png',
    '$_safety/5. Nyahbeku makanan.png',
    '$_safety/6. Panaskan semula.png',
  ];

  static const List<String> _vegEn = [
    '$_veg/1. Broccoli.jpg',
    '$_veg/2. Capsicum.jpg',
    '$_veg/3. Carrot.jpg',
    '$_veg/4. Cucumber.jpg',
    '$_veg/5. Salad.jpg',
    '$_veg/6. Herbs.jpg',
    '$_veg/7. Lettuce.jpg',
    '$_veg/8. Tomato.jpg',
  ];

  static const List<String> _vegMs = [
    '$_veg/1. Brokoli.jpg',
    '$_veg/2. Lada Benggala.jpg',
    '$_veg/3. Lobak merah.jpg',
    '$_veg/4. Timun.jpg',
    '$_veg/5. Sayur Salad.jpg',
    '$_veg/6. Herba.jpg',
    '$_veg/7. Daun salad.jpg',
    '$_veg/8. Tomato (BM).jpg',
  ];

  static String _titleOf(String path) {
    final file = path.split('/').last;
    final bare = file
        .replaceAll(RegExp(r'\.(jpg|png)$'), '')
        .replaceFirst(RegExp(r'^\d+\.?\s*'), '')
        .replaceAll(' (BM)', '');
    return bare
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  void _open(BuildContext context, String title, String path) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => _PosterPage(title: title, path: path),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final malay = Language.code == 'ms';
    final safety = malay ? _safetyMs : _safetyEn;
    final veg = malay ? _vegMs : _vegEn;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F8),
      appBar: AppBar(
        title: Text(
          L10n.of().t('Food Storage Tips', 'Tip Simpanan Makanan'),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
        ),
        backgroundColor: Colors.white,
        foregroundColor: GoalUi.ink,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _section(
            context,
            title: L10n.of().t('Food Safety', 'Keselamatan Makanan'),
            paths: safety,
            color: GoalUi.brand,
            icon: Icons.health_and_safety_outlined,
          ),
          const SizedBox(height: 18),
          _section(
            context,
            title: L10n.of().t('Vegetable Storage', 'Simpanan Sayur'),
            paths: veg,
            color: GoalUi.accent,
            icon: Icons.eco_outlined,
          ),
        ],
      ),
    );
  }

  Widget _section(
    BuildContext context, {
    required String title,
    required List<String> paths,
    required Color color,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: GoalUi.ink,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFD7E8F0)),
          ),
          child: Column(
            children: [
              for (var i = 0; i < paths.length; i++) ...[
                if (i > 0)
                  const Divider(height: 1, color: Color(0xFFE4EEF2)),
                _row(context, paths[i], i + 1, color),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, String path, int number, Color color) {
    final title = _titleOf(path);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _open(context, title, path),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$number',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      height: 1.25,
                      fontWeight: FontWeight.w800,
                      color: GoalUi.ink,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: color, size: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PosterPage extends StatelessWidget {
  final String title;
  final String path;

  const _PosterPage({required this.title, required this.path});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101820),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101820),
        foregroundColor: Colors.white,
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              child: Center(
                child: Image.asset(
                  path,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stack) => const Icon(
                    Icons.image_not_supported_outlined,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Text(
                L10n.of().t(
                  'Pinch To Make The Poster Bigger',
                  'Cubit Untuk Besarkan Poster',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
