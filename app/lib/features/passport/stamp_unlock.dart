import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/stamp_view.dart';
import '../share/share_sheet.dart';

/// SCR-06 — mở modal Khoảnh khắc Đóng dấu.
Future<void> showStampUnlock(BuildContext context, {required String slug, required String name, required String microcopy}) async {
  final reduce = MediaQuery.disableAnimationsOf(context);
  final action = await showGeneralDialog<_UnlockAction>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Đóng',
    barrierColor: context.sc.scrim,
    transitionDuration: Duration(milliseconds: reduce ? 150 : 220),
    transitionBuilder: (_, anim, _, child) => FadeTransition(opacity: anim, child: child),
    pageBuilder: (_, _, _) => _StampUnlockView(slug: slug, name: name, microcopy: microcopy),
  );
  if (!context.mounted) return;
  switch (action) {
    case _UnlockAction.share:
      await showShareSheet(context, stampSlug: slug);
    case _UnlockAction.passport:
      context.go('/passport');
    case null:
      break;
  }
}

enum _UnlockAction { share, passport }

class _StampUnlockView extends ConsumerStatefulWidget {
  const _StampUnlockView({required this.slug, required this.name, required this.microcopy});
  final String slug, name, microcopy;

  @override
  ConsumerState<_StampUnlockView> createState() => _StampUnlockViewState();
}

class _StampUnlockViewState extends ConsumerState<_StampUnlockView> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late bool _soundOn;
  bool _reduce = false, _started = false, _landed = false;

  @override
  void initState() {
    super.initState();
    _soundOn = ref.read(settingsProvider).sound;
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400))..addListener(_onTick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reduce = MediaQuery.disableAnimationsOf(context) || ref.read(settingsProvider).reduceMotion;
    if (_reduce) {
      _ctrl.duration = const Duration(milliseconds: 150);
      _landed = true;
    }
    _ctrl.forward();
  }

  void _onTick() {
    // Khoảnh khắc con dấu chạm giấy (~55%) → rung nhẹ + "cộp" (âm thanh: giả lập).
    if (!_landed && _ctrl.value >= .55) {
      _landed = true;
      if (ref.read(settingsProvider).haptic) HapticFeedback.mediumImpact();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mine = (ref.watch(myStampsProvider).value ?? const <MyStamp>[]).where((s) => s.slug == widget.slug).firstOrNull;
    final dest = (ref.watch(destinationsProvider('VN')).value ?? const <Destination>[]).where((d) => d.slug == widget.slug).firstOrNull;
    final frame = mine?.frame ?? dest?.recommendedFrame ?? 'C';
    final date = mine?.stampedAt ?? DateTime.now();
    const ink = StampaColors.light; // trang giấy luôn là Giấy Hộ chiếu ở cả 2 mode

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Space.screen),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Material(
              color: StampaColors.paper,
              borderRadius: BorderRadius.circular(Radii.card),
              clipBehavior: Clip.antiAlias,
              child: Stack(children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.xxl, Space.xxxl, Space.xxl, Space.xxl),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text('HỘ CHIẾU STAMPA · VIỆT NAM',
                        style: context.tt.labelSmall?.copyWith(color: ink.textSecondary, letterSpacing: 1.6, fontWeight: FontWeight.w600)),
                    const SizedBox(height: Space.lg),
                    SizedBox(
                      height: 220,
                      child: Semantics(
                        image: true,
                        label: 'Con dấu ${widget.name}, ngày ${stampDate(date)}',
                        child: AnimatedBuilder(
                          animation: _ctrl,
                          builder: (context, child) => _reduce ? Opacity(opacity: _ctrl.value, child: child) : _drop(child!),
                          child: StampView(onPaper: true, country: 'VN', slug: widget.slug, frame: frame, date: date, size: 200),
                        ),
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    Text(widget.microcopy,
                        textAlign: TextAlign.center, style: context.tt.headlineMedium?.copyWith(color: ink.textPrimary, height: 1.35)),
                    const SizedBox(height: Space.sm),
                    Text('${stampDate(date)} · ${dest?.landmarkVi ?? widget.name}',
                        textAlign: TextAlign.center,
                        style: context.tt.labelMedium?.copyWith(color: ink.textSecondary, fontFeatures: const [FontFeature.tabularFigures()])),
                    const SizedBox(height: Space.xxl),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: CelebrateButton(label: 'Chia sẻ khoảnh khắc', onPressed: () => Navigator.of(context).pop(_UnlockAction.share)),
                    ),
                    const SizedBox(height: Space.sm),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.transparent, // trang giấy luôn sáng, kể cả khi app ở nền tối
                          foregroundColor: StampaColors.forestStamp,
                          side: BorderSide(color: StampaColors.forestStamp.withValues(alpha: .4)),
                          shape: const StadiumBorder(),
                        ),
                        onPressed: () => Navigator.of(context).pop(_UnlockAction.passport),
                        child: const Text('Xem hộ chiếu'),
                      ),
                    ),
                  ]),
                ),
                Positioned(
                  right: 4,
                  top: 4,
                  child: IconButton(
                    tooltip: _soundOn ? 'Tắt âm "cộp"' : 'Bật âm "cộp"',
                    onPressed: () => setState(() => _soundOn = !_soundOn),
                    icon: Icon(_soundOn ? Icons.volume_up_outlined : Icons.volume_off_outlined, size: 20, color: ink.textSecondary),
                  ),
                ),
                Positioned(
                  left: 4,
                  top: 4,
                  child: IconButton(
                    tooltip: 'Đóng',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close, size: 20, color: ink.textSecondary),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  /// 0→.55: rơi từ trên xuống (phóng to → kích thước thật, xoay nhẹ); .55→1: nảy nhẹ + vết mực loang.
  Widget _drop(Widget stamp) {
    final t = _ctrl.value;
    final fall = Curves.easeInCubic.transform((t / .55).clamp(0.0, 1.0));
    final bounce = t <= .55 ? 0.0 : math.sin(((t - .55) / .45) * math.pi); // 0 → 1 → 0
    final dy = -180 * (1 - fall) - 10 * bounce;
    final scale = 1.35 - .35 * fall + .04 * bounce;
    final angle = (-.22 + .16 * fall) + .02 * bounce;
    final ink = t <= .55 ? 0.0 : Curves.easeOut.transform((t - .55) / .45);
    return Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
      // Vết mực loang nhẹ dưới con dấu.
      Opacity(
        opacity: .16 * (1 - ink * .4) * (ink > 0 ? 1 : 0),
        child: Transform.scale(
          scale: .7 + .45 * ink,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [StampaColors.inkRed, StampaColors.inkRed.withValues(alpha: 0)], stops: const [.45, 1]),
            ),
          ),
        ),
      ),
      Opacity(
        opacity: (t / .2).clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(angle: angle, child: Transform.scale(scale: scale, child: stamp)),
        ),
      ),
    ]);
  }
}
