import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../domain/signal_source.dart';
import 'controllers/scan_controller.dart';
import 'widgets/radar_view.dart';

class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweepController;
  late final AudioPlayer _pingPlayer;
  Timer? _pingTimer;
  bool _soundEnabled = true;
  SignalKind? _filterKind;

  @override
  void initState() {
    super.initState();
    _sweepController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _pingPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
    Future.microtask(() => ref.read(scanControllerProvider.notifier).initialize());
  }

  @override
  void dispose() {
    _pingTimer?.cancel();
    _pingPlayer.dispose();
    _sweepController.dispose();
    super.dispose();
  }

  void _syncSonar(bool isScanning) {
    if (isScanning && _soundEnabled) {
      _startSonar();
    } else {
      _stopSonar();
    }
  }

  void _startSonar() {
    if (_pingTimer != null) return;
    _playPing();
    _pingTimer = Timer.periodic(const Duration(seconds: 4), (_) => _playPing());
  }

  void _stopSonar() {
    _pingTimer?.cancel();
    _pingTimer = null;
  }

  Future<void> _playPing() async {
    if (!_soundEnabled) return;
    try {
      await _pingPlayer.stop();
      await _pingPlayer.play(AssetSource('audio/sonar_ping.wav'), volume: 0.55);
    } catch (_) {
      // Ignore audio errors (e.g. device muted/unavailable).
    }
  }

  void _toggleSound(bool isScanning) {
    setState(() => _soundEnabled = !_soundEnabled);
    _syncSonar(isScanning);
  }

  void _toggleFilter(SignalKind kind) {
    setState(() {
      _filterKind = _filterKind == kind ? null : kind;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(scanControllerProvider);
    final controller = ref.read(scanControllerProvider.notifier);
    final estimator = ref.read(distanceEstimatorProvider);
    _syncSonar(state.isScanning);

    final filteredSources = _filterKind == null
        ? state.sources
        : state.sources.where((s) => s.kind == _filterKind).toList();
    final selected = state.selected;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A0F16), AppColors.bg, Color(0xFF040608)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, state),
              if (state.errorMessage != null)
                _buildBanner(state.errorMessage!, controller),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    _buildRadarCard(state, controller),
                    const SizedBox(height: 14),
                    _buildStatsRow(state),
                    const SizedBox(height: 14),
                    if (selected != null) ...[
                      _buildSelectedCard(selected, estimator),
                      const SizedBox(height: 14),
                    ],
                    _buildSectionTitle('EMISSORES DETECTADOS', filteredSources.length, _filterKind),
                    const SizedBox(height: 8),
                    if (filteredSources.isEmpty)
                      _buildEmptyState(state, filterKind: _filterKind)
                    else
                      ...filteredSources.map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _SignalTile(
                            source: s,
                            selected: s.id == state.selectedSourceId,
                            distanceLabel: estimator.formatMeters(s.distanceMeters),
                            onTap: () => controller.selectSource(s.id),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              _buildBottomBar(state, controller),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ScanState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.neonCyan.withValues(alpha: 0.6)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.neonCyan.withValues(alpha: 0.2),
                  blurRadius: 12,
                ),
              ],
              color: AppColors.panel,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.asset(
                'assets/images/app_icon.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'FINDMYBT',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.0,
                  ),
                ),
                Text(
                  'RADAR DE SINAIS // BT + WIFI',
                  style: TextStyle(
                    color: AppColors.neonCyan.withValues(alpha: 0.7),
                    fontSize: 10,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _toggleSound(state.isScanning),
            tooltip: _soundEnabled ? 'Desativar som do sonar' : 'Ativar som do sonar',
            icon: Icon(
              _soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              color: _soundEnabled ? AppColors.neonCyan : AppColors.muted,
              size: 20,
            ),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.panel.withValues(alpha: 0.6),
              side: BorderSide(
                color: (_soundEnabled ? AppColors.neonCyan : AppColors.muted)
                    .withValues(alpha: 0.35),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _StatusPill(isScanning: state.isScanning),
        ],
      ),
    );
  }

  Widget _buildBanner(String message, ScanController controller) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.warning, fontSize: 12),
            ),
          ),
          TextButton(
            onPressed: controller.openSettings,
            child: const Text('AJUSTES', style: TextStyle(fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _buildRadarCard(ScanState state, ScanController controller) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.panel.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.neonCyan.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: AppColors.neonCyan.withValues(alpha: 0.06),
            blurRadius: 24,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'RADAR DE PROXIMIDADE',
                style: TextStyle(
                  color: AppColors.neonCyan.withValues(alpha: 0.9),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
              const Spacer(),
              Text(
                'ESCALA 20m',
                style: TextStyle(
                  color: AppColors.muted.withValues(alpha: 0.9),
                  fontSize: 10,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          RadarView(
            sources: state.sources,
            selectedId: state.selectedSourceId,
            sweep: _sweepController,
            maxMeters: 20,
            onSelect: controller.selectSource,
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legendDot(AppColors.neonCyan, 'Bluetooth'),
              const SizedBox(width: 16),
              _legendDot(AppColors.neonMagenta, 'Wi-Fi'),
              const SizedBox(width: 16),
              _legendDot(AppColors.neonLime, 'Você'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 6)],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(color: AppColors.muted, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildStatsRow(ScanState state) {
    final btCount = state.sources.where((s) => s.kind == SignalKind.bluetooth).length;
    final wifiCount = state.sources.where((s) => s.kind == SignalKind.wifi).length;
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'BLUETOOTH',
            value: '$btCount',
            color: AppColors.neonCyan,
            active: _filterKind == SignalKind.bluetooth,
            onTap: () => _toggleFilter(SignalKind.bluetooth),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            label: 'WI-FI',
            value: '$wifiCount',
            color: AppColors.neonMagenta,
            active: _filterKind == SignalKind.wifi,
            onTap: () => _toggleFilter(SignalKind.wifi),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            label: 'TOTAL',
            value: '${state.sources.length}',
            color: AppColors.neonLime,
            active: _filterKind == null,
            onTap: () => setState(() => _filterKind = null),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedCard(SignalSource s, dynamic estimator) {
    final color = s.kind == SignalKind.bluetooth ? AppColors.neonCyan : AppColors.neonMagenta;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.panelAlt.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.45)),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.08), blurRadius: 18)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                s.kind == SignalKind.bluetooth ? Icons.bluetooth : Icons.wifi,
                color: color,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.name,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: color.withValues(alpha: 0.5)),
                  color: color.withValues(alpha: 0.08),
                ),
                child: Text(
                  s.kind.shortLabel,
                  style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _detailItem('DISTÂNCIA', estimator.formatMeters(s.distanceMeters), AppColors.neonLime),
              _detailItem('RSSI', '${s.rssi} dBm', color),
              _detailItem('STATUS', estimator.proximityLabel(s.distanceMeters), AppColors.text),
              if (s.details != null) _detailItem('ID', s.details!, AppColors.muted),
              if (s.frequencyMhz != null)
                _detailItem('FREQ', '${s.frequencyMhz!.toStringAsFixed(0)} MHz', AppColors.muted),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailItem(String label, String value, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 9, letterSpacing: 1.1)),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(color: valueColor, fontSize: 13, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildSectionTitle(String title, int count, SignalKind? filter) {
    final suffix = switch (filter) {
      SignalKind.bluetooth => ' (BLUETOOTH)',
      SignalKind.wifi => ' (WI-FI)',
      null => '',
    };
    return Row(
      children: [
        Expanded(
          child: Text(
            '$title$suffix',
            style: TextStyle(
              color: AppColors.neonCyan.withValues(alpha: 0.85),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.neonCyan.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.neonCyan.withValues(alpha: 0.25)),
          ),
          child: Text(
            '$count',
            style: const TextStyle(color: AppColors.neonCyan, fontSize: 10, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(ScanState state, {SignalKind? filterKind}) {
    final filterLabel = switch (filterKind) {
      SignalKind.bluetooth => 'Bluetooth',
      SignalKind.wifi => 'Wi-Fi',
      null => null,
    };
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.panel.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.grid),
      ),
      child: Column(
        children: [
          Icon(
            state.isScanning ? Icons.radar : Icons.sensors_off,
            color: AppColors.muted.withValues(alpha: 0.7),
            size: 36,
          ),
          const SizedBox(height: 10),
          Text(
            state.isScanning
                ? 'Escaneando sinais próximos...'
                : (filterLabel != null ? 'Nenhum sinal $filterLabel detectado' : 'Nenhum sinal detectado'),
            style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            state.isScanning
                ? 'Aproxime-se do dispositivo que deseja localizar.'
                : (filterLabel != null
                    ? 'Toque no card "$filterLabel" para remover o filtro.'
                    : 'Toque em "INICIAR SCAN" para buscar dispositivos Bluetooth e Wi-Fi.'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(ScanState state, ScanController controller) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.bg2.withValues(alpha: 0.95),
        border: Border(top: BorderSide(color: AppColors.neonCyan.withValues(alpha: 0.15))),
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: state.isInitializing ? null : controller.toggleScan,
              icon: state.isInitializing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.neonCyan),
                    )
                  : Icon(state.isScanning ? Icons.stop_circle_outlined : Icons.radar),
              label: Text(state.isScanning ? 'PARAR SCAN' : 'INICIAR SCAN'),
              style: ElevatedButton.styleFrom(
                backgroundColor: state.isScanning
                    ? AppColors.neonMagenta.withValues(alpha: 0.12)
                    : AppColors.neonCyan.withValues(alpha: 0.14),
                foregroundColor: state.isScanning ? AppColors.neonMagenta : AppColors.neonCyan,
                side: BorderSide(
                  color: (state.isScanning ? AppColors.neonMagenta : AppColors.neonCyan)
                      .withValues(alpha: 0.7),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final bool isScanning;
  const _StatusPill({required this.isScanning});

  @override
  Widget build(BuildContext context) {
    final color = isScanning ? AppColors.neonLime : AppColors.muted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
        color: color.withValues(alpha: 0.08),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.8), blurRadius: 6)],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            isScanning ? 'ATIVO' : 'STANDBY',
            style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool active;
  final VoidCallback? onTap;
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    this.active = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: active ? color.withValues(alpha: 0.12) : AppColors.panel.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: active ? 0.7 : 0.25), width: active ? 1.3 : 1),
            boxShadow: active
                ? [BoxShadow(color: color.withValues(alpha: 0.12), blurRadius: 10)]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(label,
                        style: TextStyle(
                          color: color.withValues(alpha: 0.85),
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                        )),
                  ),
                  if (active)
                    Icon(Icons.filter_alt, size: 12, color: color.withValues(alpha: 0.9)),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignalTile extends StatelessWidget {
  final SignalSource source;
  final bool selected;
  final String distanceLabel;
  final VoidCallback onTap;

  const _SignalTile({
    required this.source,
    required this.selected,
    required this.distanceLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = source.kind == SignalKind.bluetooth ? AppColors.neonCyan : AppColors.neonMagenta;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.08) : AppColors.panel.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? color.withValues(alpha: 0.7) : AppColors.grid.withValues(alpha: 0.8),
              width: selected ? 1.2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: color.withValues(alpha: 0.3)),
                ),
                child: Icon(
                  source.kind == SignalKind.bluetooth ? Icons.bluetooth : Icons.wifi,
                  color: color,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      source.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${source.kind.shortLabel} • RSSI ${source.rssi} dBm',
                      style: const TextStyle(color: AppColors.muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    distanceLabel,
                    style: TextStyle(
                      color: AppColors.neonLime,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'est.',
                    style: TextStyle(color: AppColors.muted.withValues(alpha: 0.8), fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
