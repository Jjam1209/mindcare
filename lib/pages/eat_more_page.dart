import 'package:flutter/material.dart';

/// Foods to emphasize for MY-MINDD-style brain-healthy eating.
class EatMorePage extends StatelessWidget {
  static const String routeName = '/eat-more';

  const EatMorePage({super.key});

  static const Color _accent = Color(0xFF2E7D32);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDEB),
      appBar: AppBar(
        title: const Text('Eat more'),
        backgroundColor: const Color(0xFF3085B0),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF3085B0).withOpacity(0.08),
              const Color(0xFFFDFDEB),
            ],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Text(
              'Brain-healthy foods to eat more often',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1B3A52),
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Whole grains, leafy greens, berries, fish, nuts, and legumes support cognitive wellness.',
              style: TextStyle(
                fontSize: 15,
                height: 1.45,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 20),
            _BulletCard(
              icon: Icons.grass,
              title: 'Whole grains & vegetables',
              color: _accent,
            ),
            _BulletCard(
              icon: Icons.set_meal,
              title: 'Fish & lean proteins',
              color: const Color(0xFF3085B0),
            ),
            _BulletCard(
              icon: Icons.eco,
              title: 'Berries, nuts & olive oil',
              color: const Color(0xFF3AA48F),
            ),
          ],
        ),
      ),
    );
  }
}

class _BulletCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const _BulletCard({
    required this.icon,
    required this.title,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.15),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1B3A52),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
