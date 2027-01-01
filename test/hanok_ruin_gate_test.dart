import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/features/hanok_ruin/hanok_ruin_gate.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/widgets/sori/tiger_video.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    Storage.resetForTesting();
    SharedPreferences.setMockInitialValues({'kl_haptics_enabled': false});
    await Storage.init();
    await Storage.setSndMaster(false);
  });

  testWidgets('without a decoder the gate lets the learner in once', (
    tester,
  ) async {
    expect(TigerStageVideo.videoReady, isFalse);
    var opened = 0;
    var opening = false;
    late StateSetter set;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return HanokRuinGateScene(
              opening: opening,
              onOpened: () => opened += 1,
              semanticLabel: 'gate',
            );
          },
        ),
      ),
    );
    final scene = find.byKey(const ValueKey('hanok-ruin-gate-skip'));
    await tester.tap(scene);
    await tester.pump(HanokRuinGateScene.patience);
    expect(opened, 0, reason: 'a closed gate stays closed');

    set(() => opening = true);
    await tester.pump();
    await tester.pump(HanokRuinGateScene.patience);
    expect(opened, 1);
    await tester.tap(scene);
    await tester.pump(HanokRuinGateScene.patience);
    expect(opened, 1, reason: 'the yard takes over only once');
    expect(tester.takeException(), isNull);
  });
}
