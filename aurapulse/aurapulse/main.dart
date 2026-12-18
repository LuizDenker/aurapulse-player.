import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF070509),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const AuraPulseApp());
}

// Paleta Ruby & Dourado Champagne
class AuraColors {
  static const bg = Color(0xFF08060A);
  static const surface = Color(0xFF140D13);
  static const surfaceHigh = Color(0xFF1E121A);
  static const ruby = Color(0xFFFF1E42);
  static const rubyDeep = Color(0xFF5A0819);
  static const champagne = Color(0xFFF6C88F);
  static const champagneDim = Color(0xFFB88F5D);
  static const textMuted = Color(0xFFA89BA3);
}

class TrackItem {
  final String title;
  final String artist;
  final String album;
  final String duration;
  final List<Color> artColors;

  const TrackItem({
    required this.title,
    required this.artist,
    required this.album,
    required this.duration,
    required this.artColors,
  });
}

const kTracks = [
  TrackItem(
    title: 'Neon Horizon',
    artist: 'Kaelen Vance',
    album: 'Analog Mix',
    duration: '3:48',
    artColors: [Color(0xFFFF1E42), Color(0xFF4A0614)],
  ),
  TrackItem(
    title: 'Noites em Curitiba',
    artist: 'Mirella & Synth',
    album: 'Ruby Sessions',
    duration: '4:12',
    artColors: [Color(0xFFD93848), Color(0xFF2B0912)],
  ),
  TrackItem(
    title: 'Frequência Máxima',
    artist: 'Vortex Audio',
    album: 'Champagne Gold',
    duration: '3:26',
    artColors: [Color(0xFFF6C88F), Color(0xFF5E1B24)],
  ),
  TrackItem(
    title: 'Horizonte Rubi',
    artist: 'Soraia Beat',
    album: 'Velvet Drive',
    duration: '5:04',
    artColors: [Color(0xFFFF2A5F), Color(0xFF310715)],
  ),
  TrackItem(
    title: 'Ouro Líquido',
    artist: 'Dante Noir',
    album: 'Midnight Edition',
    duration: '4:31',
    artColors: [Color(0xFFE0A458), Color(0xFF3B0C18)],
  ),
];

class TabTheme {
  final String label;
  final Color top;
  final Color accent;
  final IconData icon;

  const TabTheme(this.label, this.top, this.accent, this.icon);
}

const kTabs = [
  TabTheme('Álbuns', Color(0xFF3B0714), AuraColors.ruby, Icons.album_rounded),
  TabTheme('Playlists', Color(0xFF381016), Color(0xFFFF6E4A), Icons.queue_music_rounded),
  TabTheme('Músicas', Color(0xFF300717), Color(0xFFFF2A5F), Icons.music_note_rounded),
  TabTheme('EQ', Color(0xFF2E1214), AuraColors.champagne, Icons.equalizer_rounded),
];

class AuraPulseApp extends StatelessWidget {
  const AuraPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AuraPulse',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AuraColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: AuraColors.ruby,
          secondary: AuraColors.champagne,
          surface: AuraColors.surface,
        ),
      ),
      home: const PlayerHome(),
    );
  }
}

class PlayerHome extends StatefulWidget {
  const PlayerHome({super.key});

  @override
  State<PlayerHome> createState() => _PlayerHomeState();
}

class _PlayerHomeState extends State<PlayerHome> with SingleTickerProviderStateMixin {
  int _tabIdx = 0;
  int _trackIdx = 0;
  bool _playing = true;
  double _progress = 0.34;
  double _bass = 58;
  final List<double> _bands = [3, 1.5, -0.5, 2.5, 4];
  late final AnimationController _spinCtrl;

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _spinCtrl.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() {
      _playing = !_playing;
      if (_playing) {
        _spinCtrl.repeat();
      } else {
        _spinCtrl.stop();
      }
    });
  }

  void _selectTrack(int index) {
    setState(() {
      _trackIdx = index;
      _progress = 0.0;
      _playing = true;
      _spinCtrl.repeat();
    });
  }

  void _openFullPlayer() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FullPlayerSheet(
        track: kTracks[_trackIdx],
        playing: _playing,
        progress: _progress,
        spinCtrl: _spinCtrl,
        onTogglePlay: _togglePlay,
        onPrev: () => _selectTrack((_trackIdx - 1 + kTracks.length) % kTracks.length),
        onNext: () => _selectTrack((_trackIdx + 1) % kTracks.length),
        onSeek: (v) => setState(() => _progress = v),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tab = kTabs[_tabIdx];
    final current = kTracks[_trackIdx];

    return Scaffold(
      body: Stack(
        children: [
          // Fundo com brilho atmosférico
          AnimatedContainer(
            duration: const Duration(milliseconds: 450),
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.85),
                radius: 1.35,
                colors: [
                  tab.top,
                  const Color(0xFF17070D),
                  AuraColors.bg,
                ],
              ),
            ),
          ),
          // Halo sutil dourado no canto superior direito
          Positioned(
            top: -90,
            right: -80,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AuraColors.champagne.withValues(alpha: 0.16),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(tab),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    child: _buildBody(tab),
                  ),
                ),
                _buildMiniPlayer(tab, current),
                _buildBottomNav(tab),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(TabTheme tab) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AuraColors.ruby, AuraColors.champagne],
              ),
              boxShadow: [
                BoxShadow(
                  color: AuraColors.ruby.withValues(alpha: 0.45),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.graphic_eq_rounded, color: Colors.black, size: 22),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'AURAPULSE',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.2,
                  color: Colors.white,
                ),
              ),
              Text(
                'RUBY & CHAMPAGNE EDITION',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                  color: AuraColors.champagne.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AuraColors.champagne.withValues(alpha: 0.18)),
            ),
            child: Icon(Icons.search_rounded, color: tab.accent, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(TabTheme tab) {
    if (_tabIdx == 3) return _buildEqualizer(tab);
    if (_tabIdx == 0) return _buildAlbumsView(tab);
    if (_tabIdx == 1) return _buildPlaylistsView(tab);
    return _buildSongsView(tab);
  }

  Widget _buildHeroCard(TabTheme tab) {
    final current = kTracks[_trackIdx];
    return GestureDetector(
      onTap: _openFullPlayer,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AuraColors.rubyDeep.withValues(alpha: 0.92),
              AuraColors.surfaceHigh,
            ],
          ),
          border: Border.all(
            color: AuraColors.champagne.withValues(alpha: 0.28),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AuraColors.ruby.withValues(alpha: 0.22),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            RotationTransition(
              turns: _spinCtrl,
              child: _AlbumDisc(colors: current.artColors, size: 78),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AuraColors.champagne.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'TOCANDO AGORA',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: AuraColors.champagne,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    current.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${current.artist} •${current.album}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AuraColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlbumsView(TabTheme tab) {
    return ListView(
      key: const ValueKey('albums'),
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
      children: [
        _buildHeroCard(tab),
        const _SectionTitle(title: 'Álbuns em Destaque'),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.86,
          ),
          itemCount: 4,
          itemBuilder: (_, i) {
            final t = kTracks[i];
            final active = i == _trackIdx;
            return GestureDetector(
              onTap: () => _selectTrack(i),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AuraColors.surface.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: active
                        ? AuraColors.champagne.withValues(alpha: 0.65)
                        : Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: t.artColors,
                          ),
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Icon(
                                Icons.album_rounded,
                                size: 46,
                                color: Colors.white.withValues(alpha: 0.88),
                              ),
                            ),
                            if (active)
                              Positioned(
                                right: 8,
                                bottom: 8,
                                child: CircleAvatar(
                                  radius: 13,
                                  backgroundColor: AuraColors.champagne,
                                  child: Icon(
                                    _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                    size: 16,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      t.album,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      t.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AuraColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPlaylistsView(TabTheme tab) {
    final playlists = [
      ('Drive Noturno',
