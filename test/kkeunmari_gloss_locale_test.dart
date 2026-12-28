import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/services/kkeunmari_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled address terms follow the noun and speaker rules in play', () async {
    final pool = await KkeunmariEngine.load();
    for (final pronoun in ['당신', '자네', '니들']) {
      expect(KkeunmariEngine.findExact(pronoun), isNull, reason: pronoun);
    }
    for (final title in ['각하', '동무', '마누라', '마님', '마마', '아씨', '전하', '폐하']) {
      final word = KkeunmariEngine.findExact(title)!;
      final (_, reason, accepted) = KkeunmariEngine.validateUserWord(title, word.first, {});
      expect(reason, 'ok');
      expect(accepted, same(word));
      expect(word.meaning('en'), isNotEmpty);
      expect(word.meaning('de'), isNotEmpty);
      // Isolating this onset makes even the full-pool fallback deterministic.
      final others = {for (final other in pool) if (other != word) other.word};
      expect(KkeunmariEngine.pickTigerNext(word.first, others), isNull, reason: title);
      expect(KkeunmariEngine.hasChain([word]), isFalse);
      expect(() => KkeunmariEngine.pickStart(source: [word]), throwsStateError);
    }
  });

  test(
    'reviewed word uses the selected UI language, including locale variants',
    () {
      final word = KkeunmariWord.fromJson({
        'word': '사실',
        'german': 'Tatsache / Wahrheit',
        'english': 'fact; truth',
      });
      expect(word.meaning('en'), 'fact; truth');
      expect(word.meaning('en-US'), 'fact; truth');
      expect(word.meaning('de-DE'), 'Tatsache / Wahrheit');
    },
  );

  test('a learner-initiated term remains a valid reply without becoming a character prompt', () {
    final neutral = KkeunmariWord.fromJson({
      'word': '자전거',
      'first': '자',
      'last': '거',
    });
    final marked = KkeunmariWord.fromJson({
      'word': '거자',
      'first': '거',
      'last': '자',
      'learnerInitiated': true,
    });
    final source = [neutral, marked];
    expect(KkeunmariEngine.hasChain(source), isTrue);
    expect(KkeunmariEngine.pickStart(source: source), same(neutral));
    expect(KkeunmariEngine.findExact('거자', source: source), same(marked));
    expect(KkeunmariEngine.nextCountFor('거', {}, source: source), 0);
    expect(KkeunmariEngine.pickTigerNext('거', {}, source: source), isNull);
    expect(KkeunmariEngine.hasChain([marked]), isFalse);
  });

  test('unreviewed English gloss does not show a German fallback', () {
    final word = KkeunmariWord.fromJson({'word': '사과', 'german': 'Apfel'});
    expect(word.meaning('en'), isEmpty);
    expect(word.meaning('de'), 'Apfel');
    expect(KkeunmariWord.dictionary('사과').meaning('en'), isEmpty);
  });
}
