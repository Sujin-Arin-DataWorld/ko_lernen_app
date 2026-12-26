import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/services/smalltalk_context_catalog.dart';
import 'package:ko_lernen_app/models/scenario_character.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'complete triads cover every action and level with a genuine transfer',
    () async {
      final cases = await SmalltalkContextCatalog.load();
      // 10 action cases + 13 register cases (2026-12-23: same message by politeness level)
      // + 7 discourse-marker cases (2026-12-24: 아니, 아니 근데, 근데, 아 맞다, 그니까, 약간/좀, 헐/대박).
      expect(cases.length, 30);
      expect(cases.map((c) => c.id).toSet().length, 30);
      for (final topic in [
        'invite',
        'request',
        'refuse',
        'apologize',
        'repair',
        'report',
        'suggest',
        'reassure',
      ]) {
        expect(
          cases.where((c) => c.topic == topic).length,
          greaterThanOrEqualTo(2),
        );
      }
      for (final level in ['a1', 'a2', 'b1', 'b2', 'c1', 'c2']) {
        expect(
          cases.where((c) => c.level == level).length,
          greaterThanOrEqualTo(3),
        );
      }
      for (final c in cases) {
        expect(c.base.context.ko, isNot(c.transfer.context.ko));
        expect(
          ScenarioCharacterCatalog.profileFor(c.base.characterId),
          isNotNull,
        );
        expect(
          ScenarioCharacterCatalog.profileFor(c.transfer.characterId),
          isNotNull,
        );
        expect(c.intents.length, greaterThanOrEqualTo(2));
        expect(
          c.intents.map((i) => i.id),
          contains(c.transfer.requiredIntentId),
        );
        for (final i in c.intents) {
          expect(i.expressions.length, greaterThanOrEqualTo(2));
          for (final e in i.expressions) {
            expect(e.followUpTokens.join(' '), e.followUp.ko);
            for (final text in [
              c.title,
              c.base.context,
              c.transfer.context,
              c.base.prompt,
              c.transfer.prompt,
              i.label,
              e.text,
              e.effect,
              e.followUp,
              e.partnerReply,
            ]) {
              expect(text.ko.trim(), isNotEmpty);
              expect(text.de.trim(), isNotEmpty);
              expect(text.en.trim(), isNotEmpty);
              expect(
                '${text.ko}${text.de}${text.en}',
                isNot(contains('\uFFFD')),
              );
            }
            expect(e.grammarValid, isTrue);
          }
        }
      }
    },
  );
}
