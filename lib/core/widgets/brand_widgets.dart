import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

// ===== BRAND MARK (Logo ya CAF) =====
class BrandMark extends StatelessWidget {
  final double size;
  const BrandMark({super.key, this.size = 82});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.gold, width: 2.5),
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 14),
        ],
      ),
      child: ClipOval(
        child: Padding(
          padding: EdgeInsets.all(size * 0.1),
          child: Image.asset(
            'assets/images/caf_logo.png',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Icon(Icons.emoji_events_rounded,
                color: AppColors.gold, size: size * 0.57);
            },
          ),
        ),
      ),
    );
  }
}

// ===== BRAND NAME (AFCON PAMOJA 2027) =====
class BrandName extends StatelessWidget {
  final double size;
  const BrandName({super.key, this.size = 30});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('AFCON', style: TextStyle(
          color: Colors.white, fontSize: size, height: 0.96,
          fontWeight: FontWeight.w900, letterSpacing: -1,
        )),
        Text('PAMOJA', style: TextStyle(
          color: AppColors.gold, fontSize: size, height: 0.96,
          fontWeight: FontWeight.w900, letterSpacing: -1,
        )),
        Text('2027', style: TextStyle(
          color: Colors.white, fontSize: size, height: 0.96,
          fontWeight: FontWeight.w900,
        )),
      ],
    );
  }
}

// ===== BOTTOM WAVES =====
class BottomWaves extends StatelessWidget {
  const BottomWaves({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 18, width: double.infinity,
    child: CustomPaint(painter: _BottomWavePainter()));
}

class _BottomWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final colors = [AppColors.green, AppColors.gold, const Color(0xFF0878D1), const Color(0xFF00B8D9)];
    for (int i = 0; i < colors.length; i++) {
      final p = Path()..moveTo(0, size.height * (0.1 + i * 0.2));
      p.quadraticBezierTo(size.width * 0.25, size.height * (1.2 - i * 0.1),
        size.width * 0.55, size.height * (0.5 + i * 0.1));
      p.quadraticBezierTo(size.width * 0.8, size.height * (0.05 + i * 0.15),
        size.width, size.height * (0.5 + i * 0.1));
      p.lineTo(size.width, size.height); p.lineTo(0, size.height); p.close();
      canvas.drawPath(p, Paint()..color = colors[i]);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ===== GREEN WAVE (kwa signup header) =====
class GreenWave extends StatelessWidget {
  const GreenWave({super.key});
  @override
  Widget build(BuildContext context) {
    return SizedBox(height: 40, width: double.infinity,
      child: CustomPaint(painter: _GreenWavePainter()));
  }
}

class _GreenWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final specs = [
      (AppColors.green, 14.0),
      (AppColors.gold, 21.0),
      (const Color(0xFF0878D1), 28.0),
    ];
    for (final spec in specs) {
      final path = Path()..moveTo(0, spec.$2);
      path.quadraticBezierTo(size.width * 0.28, -8 + spec.$2,
        size.width * 0.55, 16 + spec.$2 * 0.15);
      path.quadraticBezierTo(size.width * 0.82, 35 + spec.$2 * 0.1,
        size.width, 7 + spec.$2 * 0.35);
      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
      path.close();
      canvas.drawPath(path, Paint()..color = spec.$1);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ===== LANGUAGE MENU =====
class LanguageMenu extends StatefulWidget {
  const LanguageMenu({super.key});
  @override
  State<LanguageMenu> createState() => _LanguageMenuState();
}

class _LanguageMenuState extends State<LanguageMenu> {
  String language = 'EN';
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      initialValue: language,
      onSelected: (v) => setState(() => language = v),
      color: Colors.white,
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'EN', child: Text('English')),
        PopupMenuItem(value: 'SW', child: Text('Kiswahili')),
        PopupMenuItem(value: 'FR', child: Text('Français')),
        PopupMenuItem(value: 'AR', child: Text('العربية')),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.language, color: Colors.white, size: 19),
          const SizedBox(width: 7),
          Text(language, style: const TextStyle(
            color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
          const Icon(Icons.keyboard_arrow_down, color: Colors.white),
        ]),
      ),
    );
  }
}

// ===== SOCIAL DIVIDER =====
class SocialDivider extends StatelessWidget {
  final String label;
  final bool dark;
  const SocialDivider({super.key, required this.label, required this.dark});
  @override
  Widget build(BuildContext context) {
    final c = dark ? Colors.white38 : const Color(0xFFD8DEEA);
    return Row(children: [
      Expanded(child: Divider(color: c)),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 13),
        child: Text(label, style: TextStyle(
          color: dark ? Colors.white : AppColors.ink, fontSize: 12))),
      Expanded(child: Divider(color: c)),
    ]);
  }
}

// ===== SOCIAL ROW =====
class SocialRow extends StatelessWidget {
  final bool dark;
  const SocialRow({super.key, required this.dark});
  @override
  Widget build(BuildContext context) {
    final entries = [
      ('G', const Color(0xFF4285F4)),
      ('●', dark ? Colors.white : AppColors.ink),
      ('f', const Color(0xFF1877F2)),
      ('𝕏', dark ? Colors.white : AppColors.ink),
    ];
    return Row(mainAxisAlignment: MainAxisAlignment.center,
      children: entries.map((e) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(30),
          child: Container(width: 48, height: 48,
            decoration: BoxDecoration(
              color: dark ? Colors.white.withValues(alpha: 0.08) : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: dark
                ? Colors.white.withValues(alpha: 0.55) : const Color(0xFFD8DEEA)),
              boxShadow: dark ? [] : [BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.08), blurRadius: 8,
                offset: const Offset(0, 3))],
            ),
            alignment: Alignment.center,
            child: Text(e.$1, style: TextStyle(
              color: e.$2, fontSize: e.$1 == 'G' ? 24 : 21,
              fontWeight: FontWeight.w900)),
          ),
        ),
      )).toList());
  }
}

// ===== ROUND BACK =====
class RoundBack extends StatelessWidget {
  final VoidCallback onTap;
  final bool light;
  const RoundBack({super.key, required this.onTap, this.light = false});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: light ? AppColors.navy.withValues(alpha: 0.08) : AppColors.navy.withValues(alpha: 0.35),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 43, height: 43,
          child: Icon(Icons.arrow_back_rounded,
            color: light ? AppColors.ink : Colors.white, size: 25),
        ),
      ),
    );
  }
}