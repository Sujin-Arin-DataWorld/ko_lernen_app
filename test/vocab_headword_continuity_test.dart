import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/data/vocab_headword_aliases.dart';
import 'package:ko_lernen_app/models/book_page.dart';
import 'package:ko_lernen_app/models/vocab_pack.dart';
import 'package:ko_lernen_app/services/custom_pack_corpus_resolver.dart';
import 'package:ko_lernen_app/services/custom_pack_service.dart';
import 'package:ko_lernen_app/services/data_loader.dart';
import 'package:ko_lernen_app/services/pack_progress_service.dart';
import 'package:ko_lernen_app/services/review_deck_service.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const old = '회의 기록문';
  const revised = '회의록 초안';
  const similar = '회의록';

  setUp(() async {
    Storage.resetForTesting();
    DataLoader.reset();
    SharedPreferences.setMockInitialValues({});
    await Storage.init();
  });

  test(
    'every recorded rename resolves to its exact word and saved key',
    () async {
      final vocab = await DataLoader.loadVocab();
      final byId = {for (final word in vocab) word.id: word.korean};
      final source = await File(
        'docs/data/naturalness_v2/W1_headword_continuity.csv',
      ).readAsString();
      final rows = const CsvToListConverter(
        eol: '\n',
        shouldParseNumbers: false,
      ).convert(source.replaceAll('\r\n', '\n'));
      final id = rows.first.indexOf('id');
      final oldKey = rows.first.indexOf('old_storage_key');
      final current = rows.first.indexOf('new_headword');
      for (final row in rows.skip(1)) {
        final oldWord = row[oldKey] as String;
        final currentWord = row[current] as String;
        expect(byId[row[id]], currentWord, reason: row[id] as String);
        expect(VocabHeadwordAliases.currentSurface(oldWord), currentWord);
        expect(VocabHeadwordAliases.storageKey(currentWord), oldWord);
      }
    },
  );

  test(
    'an old backup keeps scheduling, history and mistakes on the same key',
    () async {
      await Storage.setSrsRawJson(
        jsonEncode({
          old: {'e': 1.5, 'i': 1, 'n': '2020-01-01', 'r': 7},
          similar: {'e': 2.5, 'i': 1, 'n': '2020-01-01', 'r': 2},
        }),
      );
      await Storage.restoreVocabularyProgress(
        seenIds: [old],
        wrongCountJson: jsonEncode({old: 4}),
      );

      expect(Storage.srsCard(revised)?.reviewCount, 7);
      expect(Storage.vocabMastery(revised), MasteryState.learning);
      expect(Storage.dueIds([revised]), {revised});
      expect(Storage.todayNewIds([revised]), isEmpty);
      expect(Storage.todayReviewIds([revised]), [revised]);
      expect(Storage.hardIds([revised]), [revised]);
      expect(Storage.frequentlyMissedIds([revised]), [revised]);

      expect(await Storage.srsReview(revised, gotIt: false), isTrue);
      await Storage.incrementWrongCount(revised);
      await Storage.addVokSeen(revised);

      expect(Storage.srsCard(old)?.reviewCount, 8);
      expect(Storage.srsCard(similar)?.reviewCount, 2);
      expect(Storage.wrongCountOf(revised), 5);
      expect(Storage.vokSeenIds, [old]);
      expect(Storage.studyLogIdsFor(Storage.todayIso()), [old]);
      expect((jsonDecode(Storage.srsRawJson) as Map).keys, {old, similar});
      expect(jsonDecode(Storage.wrongCountRawJson), {old: 5});
    },
  );

  test(
    'saved words, pack exposure and calendar review keep their links',
    () async {
      final vocab = await DataLoader.loadVocab();
      final word = vocab.singleWhere((item) => item.id == 'vocab_b2_0566');
      final other = vocab.singleWhere((item) => item.id == 'vocab_b1_0073');
      expect(word.korean, revised);
      expect(other.korean, similar);
      expect(VocabHeadwordAliases.currentSurface(old), revised);
      expect(VocabHeadwordAliases.storageKey(similar), similar);

      await Storage.addVokSeen(old);
      final added = await CustomPackService.quickAdd(
        defaultPackName: 'Saved',
        word: ExtractedWord.manual(korean: old, translationDe: 'Meine Notiz'),
      );
      expect(added, WordbookAddResult.added);
      expect(CustomPackService.containsKorean(revised), isTrue);
      final duplicate = await CustomPackService.quickAdd(
        defaultPackName: 'Saved',
        word: ExtractedWord.manual(korean: revised, translationDe: word.german),
      );
      expect(duplicate, WordbookAddResult.alreadyExists);
      final saved = CustomPackService.getById(CustomPackService.quickPackId)!;
      expect(saved.words.single.translationDe, 'Meine Notiz');
      expect(CustomPackService.learnedWordCount(saved), 1);
      expect(
        CustomPackCorpusResolver.resolve(
          koreanHeadwords: [old],
          cloze: const [],
          satz: const [],
          vocab: vocab,
        ).vocab,
        [word],
      );
      expect(
        PackProgressService.wordsLearnedIn(
          VocabPack(id: word.packId, level: word.level, words: [word]),
        ),
        1,
      );
      expect(ReviewDeckService.deckForIds(vocab, [old, similar]), [
        word,
        other,
      ]);
      expect(
        (await ReviewDeckService.allReviewable())
            .where((item) => item.korean == old || item.korean == revised)
            .map((item) => item.korean),
        [revised],
      );
    },
  );
}
