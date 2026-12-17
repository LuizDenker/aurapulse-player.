import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF08060A),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const AuraPulseApp());
}

class TabTheme {
  final String label;
  final Color top;
  final Color accent;
  final IconData icon;

  const TabTheme(this.label, this.top, this.accent, this.icon);
}

const kTabs = [
  TabTheme('Álbuns', Color(0xFF360814), Color(0xFFFF1E42), Icons.album_rounded),
  TabTheme('Playlists', Color(0xFF381116), Color(0xFFFF7B39), Icons.queue_music_rounded),
  TabTheme('Músicas', Color(0xFF2F0716), Color(0xFFFF2A5F), Icons.music_note_rounded),
  TabTheme('EQ', Color(0xFF320912), Color(0xFFF6C88F), Icons.equalizer_rounded),
];

class AuraPulseApp extends StatelessWidget {
  const AuraPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AuraPulse',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: const Color(0xFF08060A)),
      home: const PlayerHome(),
    );
  }
}

class PlayerHome extends StatefulWidget {
  const PlayerHome({super.key});

  @override
  State<PlayerHome> createState() => _PlayerHomeState();
}

class _PlayerHomeState extends State<PlayerHome> {
  int idx = 0;
  bool playing = true;
  double bass = 40;
  final List<double> bands = [2, 1, 0, 2, 3];

  @override
  Widget build(BuildContext context) {
    final tab = kTabs[idx];
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [tab.top, tab.top.withValues(alpha: 0.4), const Color(0xFF08060A)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(child: _body(tab)),
              _miniPlayer(tab),
              BottomNavigationBar(
                currentIndex: idx,
                onTap: (i) => setState(() => idx = i),
                type: BottomNavigationBarType.fixed,
                backgroundColor: const Color(0xFF08060A),
                selectedItemColor: tab.accent,
                unselectedItemColor: Colors.white54,
                items: kTabs.map((t) => BottomNavigationBarItem(icon: Icon(t.icon), label: t.label)).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(TabTheme tab) {
    if (idx == 3) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(5, (i) {
                return SizedBox(
                  height: 180,
                  child: RotatedBox(
                    quarterTurns: 3,
                    child: Slider(
                      value: bands[i],
                      min: -12,
                      max: 12,
                      activeColor: tab.accent,
                      onChanged: (v) => setState(() => bands[i] = v),
                    ),
                  ),
                );
              }),
            ),
            GestureDetector(
              onPanUpdate: (d) => setState(() => bass = (bass - d.delta.dy * 0.6).clamp(0, 100)),
              child: SizedBox(
                width: 150,
                height: 150,
                child: CustomPaint(
                  painter: KnobPainter(bass / 100),
                  child: Center(child: Text('BASS ${bass.toInt()}%')),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(tab.label, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        for (final item in ['Neon Horizon', 'Noites em Curitiba', 'Frequência Máxima', 'Horizonte Rubi'])
          Card(
            color: Colors.white.withValues(alpha: 0.06),
            child: ListTile(
              leading: Icon(tab.icon, color: tab.accent),
              title: Text(item),
              subtitle: const Text('Áudio offline'),
            ),
          ),
      ],
    );
  }

  Widget _miniPlayer(TabTheme tab) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF150C11),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Icon(Icons.graphic_eq, color: tab.accent),
          const SizedBox(width: 10),
          const Expanded(child: Text('Neon Horizon (Analog Mix)')),
          IconButton(
            onPressed: () => setState(() => playing = !playing),
            icon: Icon(playing ? Icons.pause : Icons.play_arrow, color: tab.accent),
          ),
        ],
      ),
    );
  }
}

class KnobPainter extends CustomPainter {
  final double pct;
  KnobPainter(this.pct);

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = (size.width - 16) / 2;
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(c, r, Paint()..color = Colors.white12..style = PaintingStyle.stroke..strokeWidth = 12);
    canvas.drawArc(
      rect,
      math.pi * 0.75,
      math.pi * 1.5 * pct,
      false,
      Paint()
        ..shader = const SweepGradient(colors: [Color(0xFFFF1E42), Color(0xFFF6C88F), Color(0xFFFF1E42)]).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 12,
    );
  }

  @override
  bool shouldRepaint(covariant KnobPainter oldDelegate) => oldDelegate.pct != pct;
}
