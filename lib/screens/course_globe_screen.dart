import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../widgets/sori/pressable.dart';
import '../widgets/sori/sheet.dart';
import '../widgets/sori/tokens.dart';

import '../widgets/sori/intro_tokens.dart';

import 'package:flutter/services.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/course_study_catalog.dart';
import '../models/learner_level.dart';
import '../services/account/cloud_write_session.dart';
import '../services/course_study_progress.dart';
import '../services/local_data_lifetime.dart';
import '../services/yeopjeon_wallet_notifier.dart';
import '../widgets/course_globe_sphere.dart';
import '../widgets/course_globe_trackball.dart';
import '../widgets/sori/yeopjeon_wallet_card.dart';

part 'course_globe_layout.dart';

class CourseGlobeScreen extends StatefulWidget {
  const CourseGlobeScreen({super.key, this.initialLevel});
  final String? initialLevel;

  @override
  State<CourseGlobeScreen> createState() => _CourseGlobeScreenState();
}

class _CourseGlobeScreenState extends State<CourseGlobeScreen>
    with WidgetsBindingObserver {
  final _wallet = YeopjeonWalletNotifier();
  final _instrumentFocus = FocusNode(debugLabel: 'Course globe');
  AssetBundle? _bundle;
  _GlobeAtlas? _atlas;
  CourseStudyCatalog? _catalog;
  CourseStudyLevel? _level;
  CourseStudyProgress? _progress;
  CourseStudyProgressStore? _store;
  CourseGlobeTrackball? _ball;
  bool _indexOpen = false;
  bool _failed = false;
  int _loadId = 0;
  String get _lang => Localizations.localeOf(context).languageCode;
  CourseStudyUnit get _unit => _level!.units[_ball!.index];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    LocalDataLifetime.changes.addListener(_ownerChanged);
    cloudWriteSessionController.changes.addListener(_ownerChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    if (_bundle != bundle) {
      _bundle = bundle;
      _catalog = null;
      _atlas = null;
      unawaited(_load());
    }
    if (!(ModalRoute.isCurrentOf(context) ?? true)) _ball?.cancel();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _ball?.cancel();
  }

  void _ownerChanged() {
    if (!mounted) return;
    _wallet.invalidate();
    setState(() {
      _progress = null;
      _ball = null;
      _level = null;
      _indexOpen = false;
    });
    unawaited(_load());
  }

  Future<void> _load() async {
    final bundle = _bundle;
    if (bundle == null) return;
    final generation = ++_loadId;
    final store = CourseStudyProgressStore();
    _store = store;
    unawaited(_wallet.refresh());
    try {
      final catalog = _catalog ?? await CourseStudyCatalog.load(bundle);
      final atlas = _atlas ?? await _GlobeAtlas.load(bundle);
      final progress = await store.load(catalog);
      if (!mounted || generation != _loadId || !store.isCurrent) return;
      final level =
          _level ?? _initialGlobeLevel(catalog, widget.initialLevel, progress);
      setState(() {
        _catalog = catalog;
        _atlas = atlas;
        _progress = progress;
        _failed = false;
        if (_level != level || _ball == null) _selectLevel(level);
      });
    } catch (_) {
      if (mounted && generation == _loadId) setState(() => _failed = true);
    }
  }

  void _selectLevel(CourseStudyLevel level) {
    _level = level;
    final current = level.units.indexWhere(
      (u) => u.id == _progress?.currentUnitId,
    );
    _ball = CourseGlobeTrackball(
      _atlas!.groups,
      level.units.length,
      initialIndex: current < 0 ? 0 : current,
    );
    _indexOpen = false;
  }

  void _selectUnit(int index) => setState(() {
    _indexOpen = false;
    _ball!.select(index);
  });

  void _toggleIndex() => setState(() {
    _ball!.cancel();
    _indexOpen = !_indexOpen;
  });

  void _moveGlobe(int pointer, Offset point, Size size) {
    if (_ball!.move(pointer, point, size)) setState(() {});
  }

  Future<void> _openUnit() async {
    if (_store?.isCurrent != true) return;
    final id = _unit.id;
    await Navigator.pushNamed(
      context,
      id == _progress!.currentUnitId
          ? '/course/study'
          : '/course/free-practice',
      arguments: id,
    );
    if (mounted) await _load();
  }

  Future<void> _chooseStage() async {
    final t = AppL10n.of(context);
    final catalog = _catalog!;
    final lang = _lang;
    final selectedStage = _level!;
    final store = _store;
    final currentGate = _progress?.currentGateId;
    final selected = await showSoriSheet<String>(
      context: context,
      scrollable: false,
      builder: (context) => FractionallySizedBox(
        heightFactor: .75,
        child: Material(
          type: MaterialType.transparency,
          child: ListView(
            children: [
              ListTile(
                title: Text(t.courseStudyBrowse),
                onTap: () => Navigator.pop(context, '/course/phases'),
              ),
              if (currentGate == selectedStage.id)
                ListTile(
                  title: Text(t.courseStudyGate),
                  onTap: () => Navigator.pop(context, '/course/study'),
                ),
              for (final stage in catalog.levels)
                ListTile(
                  selected: stage == selectedStage,
                  title: Text(_stageName(stage, lang)),
                  onTap: () => Navigator.pop(context, stage.id),
                ),
            ],
          ),
        ),
      ),
    );
    if (!mounted ||
        selected == null ||
        store != _store ||
        store?.isCurrent != true) {
      return;
    }
    if (selected == '/course/phases' || selected == '/course/study') {
      await Navigator.pushNamed(
        context,
        selected,
        arguments: selected.endsWith('phases')
            ? _bandName(selectedStage.id)
            : null,
      );
      if (mounted) await _load();
    } else if (catalog.level(selected) case final stage?) {
      setState(() => _selectLevel(stage));
    }
  }

  Future<void> _openWallet() async {
    await showSoriSheet<void>(
      context: context,
      scrollable: false,
      builder: (_) => const SafeArea(
        child: SingleChildScrollView(child: YeopjeonWalletCard()),
      ),
    );
    if (mounted) await _wallet.refresh();
  }

  @override
  void dispose() {
    ++_loadId;
    WidgetsBinding.instance.removeObserver(this);
    LocalDataLifetime.changes.removeListener(_ownerChanged);
    cloudWriteSessionController.changes.removeListener(_ownerChanged);
    _instrumentFocus.dispose();
    _wallet.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    return PopScope<Object?>(
      canPop: !_indexOpen,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && _indexOpen) _toggleIndex();
      },
      child: Scaffold(
        backgroundColor: const Color(0xff073c30),
        body: SafeArea(
          child: _failed
              ? Center(
                  child: FilledButton(
                    onPressed: _load,
                    child: Text(t.btnRetry),
                  ),
                )
              : _ball == null
              ? const Center(child: CircularProgressIndicator())
              : ValueListenableBuilder(
                  valueListenable: _wallet,
                  builder: (context, state, _) =>
                      _GlobeLayout(owner: this, coins: state.wallet?.balance),
                ),
        ),
      ),
    );
  }
}

String _bandName(String id) {
  final stage = int.parse(id.substring(1));
  return stage == 0 ? 'A1' : LearnerLevel.values[(stage - 1) ~/ 2].display;
}

String _stageName(CourseStudyLevel level, String language) {
  if (level.id == 'L00') return level.title.pick(language);
  final number = int.parse(level.id.substring(1));
  return '${_bandName(level.id)}.${number.isOdd ? 1 : 2}';
}

CourseStudyLevel _initialGlobeLevel(
  CourseStudyCatalog catalog,
  String? request,
  CourseStudyProgress progress,
) {
  final owner =
      progress.currentUnitId?.split('.').first ?? progress.currentGateId;
  final active = owner == null ? null : catalog.level(owner);
  final requested = request?.trim().toUpperCase();
  final exact = catalog.levels
      .where(
        (l) =>
            l.id == requested || _stageName(l, 'de').toUpperCase() == requested,
      )
      .firstOrNull;
  if (exact != null) return exact;
  final band = LearnerLevel.fromCode(requested);
  if (band != null) {
    final levels = catalog.levels.where(
      (l) => l.id != 'L00' && _bandName(l.id) == band.display,
    );
    return levels.where((l) => l == active).firstOrNull ?? levels.first;
  }
  return active ?? catalog.levels.first;
}

class _GlobeAtlas {
  _GlobeAtlas(this.optics, this.indexPlacements, this.groups, this.topicIds);
  final Map<String, List<double>> optics;
  final Map<String, List<double>> indexPlacements;
  final List<GlobeAsterism> groups;
  final List<String> topicIds;

  static Future<_GlobeAtlas> load(AssetBundle bundle) async {
    final data = jsonDecode(
      await bundle.loadString('$courseGlobeAssets/atlas.json'),
    ) as Map<String, dynamic>;
    Map<String, List<double>> coordinates(String key) =>
        (data[key] as Map<String, dynamic>).map(
          (name, v) => MapEntry(
            name,
            (v as List)
                .map((n) => (n as num).toDouble())
                .toList(growable: false),
          ),
        );
    final groups = (data['groups'] as List)
        .map((v) {
          final row = v as Map<String, dynamic>;
          final xyz = (row['center'] as List).cast<num>();
          return (
            band: row['unit'] as int,
            direction: GlobeVector(
              xyz[0].toDouble(),
              xyz[1].toDouble(),
              xyz[2].toDouble(),
            ),
          );
        })
        .toList(growable: false);
    return _GlobeAtlas(
      coordinates('optics'),
      coordinates('indexPlacements'),
      groups,
      (data['topicUnitIds'] as List).cast<String>(),
    );
  }

  String? artNumber(String unitId) {
    final i = topicIds.indexOf(unitId);
    return i < 0 ? null : (i + 1).toString().padLeft(2, '0');
  }
}
