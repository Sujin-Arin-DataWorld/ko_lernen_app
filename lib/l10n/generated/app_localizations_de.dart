// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppL10nDe extends AppL10n {
  AppL10nDe([String locale = 'de']) : super(locale);

  @override
  String get spielprofilAllowLookup => 'Über meine Handynummer gefunden werden';

  @override
  String get spielprofilLookupDescription =>
      'Wer deine Nummer gespeichert hat, kann dich beim Kontaktabgleich finden.';

  @override
  String get spielprofilNoContactMatches =>
      'Keine passenden Kontakte gefunden.';

  @override
  String get spielprofilContactsUnavailable =>
      'Der Kontaktabgleich ist gerade nicht verfügbar.';

  @override
  String get spielprofilRetryContacts => 'Erneut versuchen';

  @override
  String get spielprofilFacebookUnavailable =>
      'Die Facebook-Anmeldung ist derzeit nicht verfügbar. Wähle eine andere Anmeldeart oder lerne als Gast weiter.';

  @override
  String get spielprofilTitleSelect => 'Wer möchtest du sein?';

  @override
  String get spielprofilBodySelect =>
      'Such dir einen Charakter aus, der zu dir passt.';

  @override
  String get spielprofilMore => 'Mehr entdecken';

  @override
  String get spielprofilFirstChoice => 'Zur ersten Auswahl';

  @override
  String get spielprofilChoose => 'Das bin ich';

  @override
  String get spielprofilAlready => 'Schon ein Konto?';

  @override
  String get spielprofilLogin => 'Anmelden';

  @override
  String get spielprofilTitleProfile => 'Wie dürfen wir dich nennen?';

  @override
  String get spielprofilName => 'Dein Spielname';

  @override
  String get spielprofilAge => 'Dein Alter';

  @override
  String get spielprofilYears => 'Jahre';

  @override
  String get spielprofilLegalIntro =>
      'Mit deiner Registrierung bei Hangul Sori stimmst du den';

  @override
  String get spielprofilTerms => 'Nutzungsbedingungen';

  @override
  String get spielprofilLegalAnd => 'und der';

  @override
  String get spielprofilPrivacy => 'Datenschutzerklärung';

  @override
  String get spielprofilLegalEnd => 'zu.';

  @override
  String get spielprofilNext => 'Weiter';

  @override
  String get spielprofilTitleAccount => 'Wie möchtest du starten?';

  @override
  String get spielprofilBodyAccount =>
      'Mit einem Konto kannst du auf mehreren Geräten weiterlernen.';

  @override
  String get spielprofilGoogle => 'Mit Google registrieren';

  @override
  String get spielprofilFacebook => 'Mit Facebook registrieren';

  @override
  String get spielprofilApple => 'Mit Apple registrieren';

  @override
  String get spielprofilGuest => 'Als Gast weiterlernen';

  @override
  String get spielprofilTitleContacts => 'Lernt gemeinsam Koreanisch';

  @override
  String get spielprofilBodyContacts =>
      'Finde Freunde aus deinen Kontakten, die schon bei Hangul Sori lernen.';

  @override
  String get spielprofilContacts => 'Kontakte synchronisieren';

  @override
  String get spielprofilSkipContacts => 'Ohne Synchronisierung weiter';

  @override
  String get spielprofilTitlePhone => 'Wie lautet deine Handynummer?';

  @override
  String get spielprofilBodyPhone =>
      'Du bekommst einen sechsstelligen Code per SMS.';

  @override
  String get spielprofilPhone => 'Handynummer';

  @override
  String get spielprofilCountry => 'Ländervorwahl';

  @override
  String get spielprofilSend => 'SMS-Code anfordern';

  @override
  String get spielprofilTitleCode => 'Wie lautet dein Code?';

  @override
  String get spielprofilBodyCode => 'Gib die sechs Ziffern aus der SMS ein.';

  @override
  String get spielprofilCode => 'SMS-Code';

  @override
  String get spielprofilVerify => 'Code bestätigen';

  @override
  String get spielprofilResend => 'Code erneut senden';

  @override
  String get spielprofilChangeNumber => 'Nummer ändern';

  @override
  String get spielprofilBadName => 'Gib deinen Spielnamen ein.';

  @override
  String get spielprofilBadAge =>
      'Gib dein Alter zwischen 1 und 120 Jahren ein.';

  @override
  String get spielprofilBadCountry =>
      'Gib eine gültige Ländervorwahl ein, etwa +49.';

  @override
  String get spielprofilBadPhone =>
      'Prüfe deine Handynummer und die Ländervorwahl.';

  @override
  String get spielprofilBadCode => 'Gib alle sechs Ziffern aus der SMS ein.';

  @override
  String get spielprofilServiceError =>
      'Das hat nicht geklappt. Bitte versuche es erneut.';

  @override
  String get spielprofilSmsFailed =>
      'Der Code konnte nicht gesendet werden. Prüfe deine Nummer und versuche es erneut.';

  @override
  String get spielprofilCodeFailed =>
      'Der Code konnte nicht bestätigt werden. Prüfe die Ziffern oder fordere einen neuen Code an.';

  @override
  String get spielprofilSmsSent => 'Ein neuer Code wurde angefordert.';

  @override
  String get spielprofilSaveError =>
      'Dein Profil konnte nicht gespeichert werden. Versuche es erneut.';

  @override
  String get spielprofilLoginGoogle => 'Mit Google anmelden';

  @override
  String get spielprofilLoginApple => 'Mit Apple anmelden';

  @override
  String get spielprofilLoginFacebook => 'Mit Facebook anmelden';

  @override
  String get spielprofilCharacter => 'Figur';

  @override
  String get hanokTeaserTitle => 'Ein Hof wartet auf dich.';

  @override
  String get hanokTeaserBody =>
      'Dein Hanok öffnet später. Bis dahin kannst du weiter Koreanisch lernen.';

  @override
  String get hanokTeaserContinue => 'Weiterlernen';

  @override
  String get settingsHaptics => 'Vibrationsfeedback';

  @override
  String get settingsHapticsDesc =>
      'Sanfte Impulse bei Auswahl, richtigen Antworten und neuen Versuchen. Unabhängig vom Ton.';

  @override
  String get settingsReducedMotion => 'Bewegungen reduzieren';

  @override
  String get settingsReducedMotionDesc =>
      'Feedback bleibt sichtbar, mit weniger Bewegung. Die Geräteeinstellung wird ebenfalls beachtet.';

  @override
  String get yeopjeonTitle => 'Meine Yeopjeon';

  @override
  String yeopjeonBalance(int count) {
    return '$count Yeopjeon';
  }

  @override
  String yeopjeonEarned(int count) {
    return '+$count Yeopjeon verdient!';
  }

  @override
  String get yeopjeonIntro =>
      'Lerne Koreanisch, sammle Yeopjeon und baue dein Hanok.';

  @override
  String yeopjeonBuild(int cost) {
    return 'Nächste Bauphase · $cost Yeopjeon';
  }

  @override
  String yeopjeonProgress(int owned, int eligible) {
    return '$owned / $eligible freigeschaltete Bauphasen gebaut';
  }

  @override
  String get yeopjeonNeedLearning =>
      'Schließe eine Einheit im Lernpfad ab, um die nächste Bauphase freizuschalten.';

  @override
  String yeopjeonNeedCoins(int count) {
    return 'Noch $count Yeopjeon bis zum Bauen. Lerne weiter!';
  }

  @override
  String get yeopjeonBuilt => 'Ein neuer Teil deines Hanok ist fertig!';

  @override
  String get yeopjeonSaveFailed =>
      'Die Transaktion konnte nicht bestätigt werden. Prüfe deinen gespeicherten Kontostand mit einem neuen Versuch.';

  @override
  String get yeopjeonRules =>
      'Erste abgeschlossene Lektion des Tages: 20 Yeopjeon. Eine zweite andere Lektion: 10. Neue Bauphasen bringen zusätzlich Baumittel. Wiederholungen bereits abgeschlossener Lektionen werden nicht erneut vergütet.';

  @override
  String get yeopjeonSarangchae => 'Sarangchae';

  @override
  String get yeopjeonB2 => 'Innerer Hof';

  @override
  String yeopjeonConstructionGoal(int cost) {
    return 'Nächste Bauphase: $cost Yeopjeon';
  }

  @override
  String get packCompletionRetired =>
      'Dieses Ergebnis ist nicht mehr aktiv. Kehre zu deinen Wortpaketen zurück.';

  @override
  String get packCompletionPending =>
      'Dein Pack-Ergebnis wird noch gespeichert. Du kannst das Speichern erneut versuchen.';

  @override
  String get packCompletionSaved => 'Dein Pack-Ergebnis ist gespeichert.';

  @override
  String get packCompletionView => 'Ergebnis ansehen';

  @override
  String get srsRecoveryPending =>
      'Deine letzte Wiederholung wird noch gespeichert. Dein Wiederholungsfortschritt bleibt bis zur Wiederherstellung pausiert.';

  @override
  String get srsRecoveryBlocked =>
      'Deine letzte Wiederholung konnte noch nicht wiederhergestellt werden. Schließe eine ausstehende Kontowiederherstellung ab und versuche es erneut.';

  @override
  String get srsRecoveryRetry => 'Wiederholung erneut speichern';

  @override
  String get learningPhasesTitle => '30 Lernphasen';

  @override
  String get learningPhasePracticeTitle => 'Verwandte Gespräche frei üben';

  @override
  String get learningPhasePracticeScope =>
      'Hier übst du verwandte Themen. Diese Gespräche werden weiterhin über die bisherigen Missionsprüfungen erfasst. Bewertungen aus verfügbaren Phasenaufgaben werden separat gespeichert.';

  @override
  String get learningPhaseImagePreparing => 'Bild in Vorbereitung';

  @override
  String get accountAdditionalProviderTitle =>
      'Weitere Anmeldemethode verbinden';

  @override
  String get accountAdditionalProviderConsent =>
      'Du bestätigst zuerst dein aktuelles Konto. Danach wird Google oder Apple mit demselben Konto verbunden. Wenn Apple deine E-Mail-Adresse verbirgt, stimmst du damit auch der Verknüpfung deiner Apple-Identität mit den Daten dieses Kontos zu. Dein Lernfortschritt bleibt erhalten.';

  @override
  String get accountProviderCollisionTitle =>
      'Bereits mit einem anderen Konto verbunden';

  @override
  String get accountProviderCollisionBody =>
      'Diese Anmeldemethode gehört bereits zu einem anderen Konto. Dein aktuelles Konto und dein Lernfortschritt wurden nicht ersetzt. Verwende eine andere Anmeldemethode.';

  @override
  String get accountAppleConfigurationBody =>
      'Apple-Anmeldung ist in dieser App-Version noch nicht eingerichtet. Verwende vorerst deine bisherige Anmeldemethode oder kontaktiere den Support.';

  @override
  String streakDisplay(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get streakDialogTitle => 'Deinen Streak halten';

  @override
  String get streakDialogSubtitle => 'Lern jeden Tag. So wächst dein Streak.';

  @override
  String get streakDialogEarned => 'Dranbleiben lohnt sich';

  @override
  String streakDialogCurrent(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '1 Tag',
    );
    return 'Aktueller Streak: $_temp0';
  }

  @override
  String streakDialogLastActivity(Object time) {
    return 'Zuletzt aktiv: $time';
  }

  @override
  String get streakDialogLearnNow => 'Jetzt lernen';

  @override
  String get characterSelectionTitle => 'Wer ist dein Lernfreund?';

  @override
  String get companionNoneName => 'Keine Lernbegleitung';

  @override
  String get companionNoneDescription =>
      'Du kannst später jederzeit 태고 oder Joy wählen.';

  @override
  String get companionNeutralThinking => 'Die nächste Runde wird vorbereitet …';

  @override
  String get homeMagpieBubbleStart =>
      'Wir fangen ganz in Ruhe an, Zeichen für Zeichen.';

  @override
  String get homeMagpieBubbleResume =>
      'Schön, dich zu sehen. Sollen wir kurz wiederholen?';

  @override
  String get homeLearnNowCtaMagpie => 'In Ruhe weiter';

  @override
  String get homeFirstWeekTitle => 'Deine erste Woche';

  @override
  String get characterNameTiger => '태고';

  @override
  String get characterRomanTiger => 'Taego';

  @override
  String get characterTraitTiger => 'Verlässlich & mutig';

  @override
  String get characterDescTiger =>
      'In der koreanischen Volkskunst ist der Tiger der Herr der Berge. Taego steht für ruhige, uralte Kraft. Er begleitet dich Schritt für Schritt und macht dir Mut, wenn es schwer wird.';

  @override
  String get characterNameMagpie => '조이';

  @override
  String get characterRomanMagpie => 'Joy';

  @override
  String get characterTraitMagpie => 'Fröhlich & lebhaft';

  @override
  String get characterDescMagpie =>
      'In Korea gilt die Elster als Glücksbotin, die gute Nachrichten bringt. Joy feiert jeden Erfolg mit dir und bringt gute Laune in jede Lektion.';

  @override
  String get characterSelectedTiger => 'Du hast Taego ausgewählt.';

  @override
  String get characterSelectedMagpie => 'Du hast Joy ausgewählt.';

  @override
  String get characterSelectionHint => 'Tipp deinen Lernfreund an';

  @override
  String get reviewTitle => 'Heute wiederholen';

  @override
  String get reviewEmptyTitle => 'Alles erledigt!';

  @override
  String get reviewEmptyBody =>
      'Für heute sind keine Karten fällig. Spiel eine Runde oder lern ein neues Paket. Die Wörter kommen später zur Wiederholung wieder.';

  @override
  String get reviewDoneTitle => 'Stark!';

  @override
  String get reviewDoneBody => 'Du hast deine fälligen Karten wiederholt.';

  @override
  String get reviewBonusLabel => 'Satz des Tages';

  @override
  String get reviewHubTitle => 'Wiederholen';

  @override
  String get reviewArchiveTab => 'Nach Themen';

  @override
  String reviewSelectedCount(int count) {
    return '$count ausgewählt';
  }

  @override
  String reviewSelectedTopic(String topic) {
    return 'Auswahl: $topic';
  }

  @override
  String get reviewByDay => 'Nach Lerntag suchen';

  @override
  String get reviewArchiveTitle => 'Dein Lernarchiv';

  @override
  String get reviewArchiveSubtitle => 'Gelernte Wörter nach Niveau und Thema';

  @override
  String get reviewSelectAll => 'Alle auswählen';

  @override
  String get reviewClearSelection => 'Auswahl aufheben';

  @override
  String get reviewSelectHint => 'Wähle Wörter für deine Wiederholung.';

  @override
  String get reviewSearchHint => 'Wörter oder Themen suchen';

  @override
  String get reviewOwnWords => 'Eigene Wörter & Bücher';

  @override
  String get reviewArchiveEmpty => 'Hier gibt es noch keine gelernten Wörter.';

  @override
  String get reviewLoadError => 'Die Wörter konnten nicht geladen werden.';

  @override
  String get reviewRetry => 'Erneut versuchen';

  @override
  String get reviewNoTopic => 'Weitere Wörter';

  @override
  String get reviewPlayAudio => 'Aussprache anhören';

  @override
  String get reviewHubTodayHeadline => 'Heute gelernt';

  @override
  String get reviewHubEmptyToday =>
      'Heute noch nichts gelernt? Starte eine Lektion.';

  @override
  String get reviewHubCalendarTooltip => 'Kalender';

  @override
  String reviewHubDeckLabel(int words) {
    String _temp0 = intl.Intl.pluralLogic(
      words,
      locale: localeName,
      other: '$words Wörter',
      one: '1 Wort',
    );
    return '$_temp0';
  }

  @override
  String get homeReviewTitle => 'Heute wiederholen';

  @override
  String homeReviewDue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Wörter fällig',
      one: '1 Wort fällig',
    );
    return '$_temp0';
  }

  @override
  String get homeReviewDone => 'Heute alles wiederholt';

  @override
  String get settingsNotifSection => 'Erinnerung';

  @override
  String get settingsNotifTitle => 'Tägliche Erinnerung';

  @override
  String get settingsNotifSubtitle => 'Taego erinnert dich ans Lernen';

  @override
  String get settingsNotifTime => 'Uhrzeit';

  @override
  String get settingsNotifDenied =>
      'Benachrichtigungen sind deaktiviert. Erlaube sie in den Systemeinstellungen.';

  @override
  String get notificationTitle => 'Hangul Sori';

  @override
  String get notificationBody => 'Taego wartet schon. Zeit für Koreanisch! 🐯';

  @override
  String get homeCourseDesc => 'Auf deine Schwächen & Interessen zugeschnitten';

  @override
  String get settingsInterestsTitle => 'Interessen';

  @override
  String get settingsInterestsSubtitle => 'Themen für deinen Lernpfad';

  @override
  String get interestsSheetTitle => 'Was interessiert dich?';

  @override
  String get interestEveryday => 'Alltag';

  @override
  String get interestFoodShopping => 'Essen & Einkaufen';

  @override
  String get interestWorkStudy => 'Beruf & Bildung';

  @override
  String get interestTravel => 'Reisen & Verkehr';

  @override
  String get interestFeelingsPeople => 'Gefühle & Menschen';

  @override
  String get interestHealthBody => 'Gesundheit & Körper';

  @override
  String get smalltalkTitle => 'Small Talk';

  @override
  String get smalltalkEmpty => 'Keine Sätze für diese Auswahl.';

  @override
  String get smalltalkReply => 'Beispielantwort';

  @override
  String get smalltalkPickCategory => 'Thema wählen';

  @override
  String get homeSmalltalkCardTitle => 'Small Talk';

  @override
  String get homeSmalltalkCardDesc => 'Gesprächseinstiege nach Thema';

  @override
  String get appTitle => 'Koreanisch lernen';

  @override
  String get welcomeMsg => 'Hallo! Du schaffst das heute 💪';

  @override
  String get footerCheer => 'Bleib dran, läuft super! 🌟';

  @override
  String get sectionModules => 'Lernmodule';

  @override
  String get sectionGames => 'Spiele';

  @override
  String get sectionStats => 'Statistik';

  @override
  String get moduleHangulTitle => 'Hangul';

  @override
  String get moduleHangulDesc => '14 Konsonanten + 10 Vokale';

  @override
  String get moduleVocabTitle => 'Vokabeln';

  @override
  String get moduleVocabDesc => '1.188 Karten · A1 → C2 · TTS';

  @override
  String get moduleGrammarTitle => 'Grammatik';

  @override
  String get moduleGrammarDesc => '176 Muster · A1 → C2';

  @override
  String get moduleListenTitle => 'Hören';

  @override
  String get moduleListenDesc => 'Sätze hören und verstehen';

  @override
  String get gameChosungTitle => 'Anlaut-Quiz';

  @override
  String get gameChosungDesc => 'Errate das Wort anhand der Anfangsbuchstaben';

  @override
  String get gameWordleTitle => 'Silben-Rätsel';

  @override
  String get gameWordleDesc => '2-3 Silben · 6 Versuche';

  @override
  String get navVocab => 'Vokabeln';

  @override
  String get navGrammar => 'Grammatik';

  @override
  String get navListen => 'Hören';

  @override
  String get navHangul => 'Hangul';

  @override
  String get navChosung => 'Anlaut-Quiz';

  @override
  String get navWordle => 'Silben-Rätsel';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get navStats => 'Statistik';

  @override
  String get btnHoeren => 'Hören';

  @override
  String get btnSkip => 'Überspringen';

  @override
  String get btnSubmit => 'Prüfen';

  @override
  String get btnNext => 'Weiter';

  @override
  String get btnPrev => 'Zurück';

  @override
  String get legacyVocabPrevious => 'Vorherige Karte';

  @override
  String get btnRandom => 'Zufällig';

  @override
  String get btnGewusst => 'Gewusst!';

  @override
  String get btnNichtGewusst => 'Nicht gewusst';

  @override
  String get btnNewGame => 'Neues Spiel';

  @override
  String get btnConfirm => 'OK';

  @override
  String get btnCancel => 'Abbrechen';

  @override
  String get btnRetry => 'Erneut versuchen';

  @override
  String get choiceSaveConfirmationFailed =>
      'Wir konnten das Speichern deiner Auswahl nicht bestätigen. Bitte versuche es erneut.';

  @override
  String get btnClose => 'Schließen';

  @override
  String get btnApply => 'Übernehmen';

  @override
  String get btnPlay => 'Üben';

  @override
  String get btnDelete => 'Löschen';

  @override
  String get gameLoading => 'Spiel wird vorbereitet …';

  @override
  String gameRoundProgress(int current, int total) {
    return 'Runde $current von $total';
  }

  @override
  String get bookshelfTitle => 'Mein Bücherregal';

  @override
  String get bookshelfAddPage => 'Seite hinzufügen';

  @override
  String get bookshelfEmptyTitle => 'Noch keine Seite';

  @override
  String get bookshelfEmptyBody =>
      'Fotografiere deine erste Lehrbuchseite. Erkannte Wörter erscheinen dann hier.';

  @override
  String get bookshelfEmptyCta => 'Seite einlesen';

  @override
  String get bookshelfEmptyPreview => 'Leere Seite';

  @override
  String get bookshelfSectionPages => 'Seiten';

  @override
  String get bookshelfSectionCustomPacks => 'Eigene Pakete';

  @override
  String bookshelfTileMeta(int words, int grammar, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      words,
      locale: localeName,
      other: '$words Wörter',
      one: '1 Wort',
    );
    return '$_temp0 · $grammar Grammatik · $date';
  }

  @override
  String bookshelfPackMeta(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Wörter',
      one: '1 Wort',
    );
    return '$_temp0';
  }

  @override
  String bookshelfPackLearnedMeta(int learned, int total) {
    return '$learned von $total gelernt';
  }

  @override
  String get bookshelfPageTitle => 'Seite';

  @override
  String get bookshelfPageNotFoundTitle => 'Seite nicht gefunden';

  @override
  String get bookshelfPageNotFoundBody => 'Möglicherweise wurde sie gelöscht.';

  @override
  String get bookshelfCreatePackCta => 'Eigenes Paket aus dieser Seite';

  @override
  String get bookshelfCreatePackTitle => 'Neues eigenes Paket';

  @override
  String get bookshelfCreatePackName => 'Name';

  @override
  String bookshelfDefaultPackName(Object date) {
    return 'Paket $date';
  }

  @override
  String get bookshelfCreatePackSaved => 'Paket gespeichert.';

  @override
  String get bookshelfDeletePageTitle => 'Seite löschen?';

  @override
  String get bookshelfDeletePageBody => 'Die Seite wird endgültig entfernt.';

  @override
  String get bookshelfDeletePackTitle => 'Paket löschen?';

  @override
  String bookshelfDeletePackBody(Object name) {
    return 'Soll \"$name\" gelöscht werden?';
  }

  @override
  String get customPackPlayTitle => 'Eigenes Paket üben';

  @override
  String get customPackNotFoundTitle => 'Paket nicht gefunden';

  @override
  String get customPackNotFoundBody => 'Möglicherweise wurde es gelöscht.';

  @override
  String get customPackEmptyTitle => 'Paket ist leer';

  @override
  String get customPackEmptyBody => 'Dieser Paket enthält noch keine Wörter.';

  @override
  String get customPackResultTitle => 'Geschafft!';

  @override
  String get customPackResultDone => 'Alle Karten durchgegangen!';

  @override
  String customPackResultStats(int learned, int total) {
    return '$learned von $total als gewusst markiert';
  }

  @override
  String get customPackResultAgain => 'Nochmal durchgehen';

  @override
  String get customPackResultBack => 'Zurück zum Bücherregal';

  @override
  String get homeBookCardTitle => 'Buchseite';

  @override
  String get homeBookCardDesc => 'Foto machen → Wörter & Grammatik';

  @override
  String get homeBookshelfCardTitle => 'Mein Bücherregal';

  @override
  String get homeBookshelfCardDesc => 'Gespeicherte Seiten & Eigene Pakete';

  @override
  String get homeQuestsCardTitle => 'Quests';

  @override
  String get homeQuestsCardDesc => 'Schalte mehr Hanok-Dekoration frei';

  @override
  String get settingsBookEndpointSection => 'Cloud-Analyse-Endpoint';

  @override
  String get settingsBookEndpointHint =>
      'URL der Cloud Function (DeepL + OKT). Leer = nur Offline-Grammatik.';

  @override
  String get settingsBookEndpointSave => 'Speichern';

  @override
  String get settingsBookEndpointSaved => 'Endpoint gespeichert.';

  @override
  String get filterTitle => 'Filter';

  @override
  String get filterLevel => 'Level';

  @override
  String get filterTheme => 'Thema';

  @override
  String get filterType => 'Typ';

  @override
  String get filterDifficulty => 'Schwierigkeit';

  @override
  String get filterDirection => 'Vorderseite zeigt';

  @override
  String get filterAll => 'Alle';

  @override
  String get filterDirKoDe => '🇰🇷 Koreanisch → 🇩🇪 Deutsch';

  @override
  String get filterDirDeKo => '🇩🇪 Deutsch → 🇰🇷 Koreanisch';

  @override
  String get emptyVocab =>
      'Keine Vokabeln für diesen Filter.\nPasse die Auswahl an.';

  @override
  String get emptyGrammar => 'Keine Muster für diesen Filter.';

  @override
  String get loadingVocab => 'Vokabeln laden …';

  @override
  String get loadingGrammar => 'Grammatik laden …';

  @override
  String get hintTapToFlip => 'Tippen zum Umdrehen';

  @override
  String get hintTapForExplanation => 'Tippen für Erklärung';

  @override
  String get chosungQuestion => 'Welches Wort?';

  @override
  String get chosungInputHint => 'Koreanisch eingeben …';

  @override
  String get chosungShowHint => 'Hören (Tipp)';

  @override
  String get chosungCorrect => '✓ Richtig!';

  @override
  String get chosungAnswer => 'Antwort';

  @override
  String get chosungEmptyBody =>
      'Für diese Lernstufe sind noch keine passenden Wörter vorbereitet.';

  @override
  String get chosungBackspace => 'Letztes Zeichen löschen';

  @override
  String chosungCorrectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count richtige Antworten',
      one: '1 richtige Antwort',
    );
    return '$_temp0';
  }

  @override
  String chosungWrongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count falsche Antworten',
      one: '1 falsche Antwort',
    );
    return '$_temp0';
  }

  @override
  String get chosungPadHiddenNote =>
      'Ab B1 gibt es keine Tastenhilfe mehr. Tippe das Wort mit deiner koreanischen Tastatur.';

  @override
  String get wordleHowTitle => 'Spielanleitung';

  @override
  String get wordleHowIntro =>
      'Errate das koreanische Wort in 6 Versuchen. Die Farben geben Hinweise.';

  @override
  String get wordleHowExact => 'Richtig';

  @override
  String get wordleHowExactDesc => 'Buchstabe an der richtigen Position';

  @override
  String get wordleHowWrong => 'Falsche Position';

  @override
  String get wordleHowWrongDesc =>
      'Buchstabe ist im Wort, aber anders platziert';

  @override
  String get wordleHowAbsent => 'Nicht vorhanden';

  @override
  String get wordleHowAbsentDesc => 'Buchstabe kommt im Wort nicht vor';

  @override
  String get wordleHowOutro =>
      'Jeden Tag ein neues Wort.\nShuffle für ein zufälliges Wort.';

  @override
  String wordleErrorLength(int n) {
    return 'Bitte $n Silben eingeben';
  }

  @override
  String get wordleErrorHangul => 'Bitte nur Hangul eingeben';

  @override
  String get wordleResultWin => 'Geschafft!';

  @override
  String get wordleResultLose => '😢 Leider daneben';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsLanguageSystem => 'Systemsprache';

  @override
  String get settingsLanguageDe => 'Deutsch';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsTtsRate => 'Sprechtempo';

  @override
  String get ttsSpeedLabel => 'Tempo';

  @override
  String ttsSpeedChip(String speed) {
    return '$speed×';
  }

  @override
  String get ttsSpeedSheetTitle => 'Sprechtempo';

  @override
  String get settingsSoundSection => 'Ton';

  @override
  String get settingsSoundMaster => 'Ton';

  @override
  String get settingsSoundMasterDesc =>
      'Schaltet alle Töne der App ein oder aus';

  @override
  String get settingsSoundMasterVolume => 'Gesamtlautstärke';

  @override
  String get settingsSoundGame => 'Spiel-Feedback';

  @override
  String get settingsSoundGameDesc => 'Richtig, falsch, Combo, Level-up';

  @override
  String get settingsSoundCompanion => 'Lernfreunde';

  @override
  String get settingsSoundCompanionDesc =>
      'Tiger und Elster: Begrüßung und Jubel';

  @override
  String get settingsSoundAmbience => 'Hintergrundklänge';

  @override
  String get settingsSoundAmbienceDesc =>
      'Leise Hanok-Atmosphäre auf manchen Bildschirmen';

  @override
  String get settingsSoundCinematic => 'Intro beim Start';

  @override
  String get settingsSoundCinematicDesc =>
      'Der Klang des Hoftors beim Öffnen der App';

  @override
  String get settingsSoundSpeech => 'Koreanische Aussprache';

  @override
  String get settingsSoundSpeechDesc => 'Vorlesen der koreanischen Wörter';

  @override
  String get settingsSoundSpeechWarn =>
      'Ohne diesen Ton hörst du keine Aussprache';

  @override
  String get settingsSoundDuck => 'Bei Aussprache leiser';

  @override
  String get settingsSoundDuckDesc =>
      'Hintergrundklänge werden leiser, während Koreanisch vorgelesen wird';

  @override
  String get settingsSoundRespectSilent => 'Stumm-Schalter beachten';

  @override
  String get settingsSoundRespectSilentDesc =>
      'Kein Ton, wenn das Gerät stumm geschaltet ist';

  @override
  String get settingsReset => 'Alle Daten zurücksetzen';

  @override
  String get settingsResetConfirm =>
      'Wirklich alle Lernfortschritte löschen? Das lässt sich nicht rückgängig machen.';

  @override
  String get settingsAbout => 'Über die App';

  @override
  String get settingsOriginStoryTitle => 'Warum Hangul Sori entstand';

  @override
  String get settingsOriginStorySubtitle => 'Die Idee hinter der App';

  @override
  String get settingsOriginStoryBody =>
      'Gründerin Sujin Park hat Hangul Sori aus einem praktischen Gedanken heraus entwickelt: Koreanischlernen soll Klang, Schrift, Alltagssituationen und die Bücher verbinden, mit denen du bereits lernst. Die App führt diese Teile in einem Lernweg zusammen, von den Hangul-Grundlagen über stufengerechte Szenarien bis zu Aussprache und Wiederholung.';

  @override
  String get settingsOriginStoryFounder =>
      'Sujin Park · Gründerin von Hangul Sori';

  @override
  String settingsVersion(Object v) {
    return 'Version $v';
  }

  @override
  String get settingsVersionCopied => 'Versionsinfo kopiert';

  @override
  String get settingsPrivacyTitle => 'Datenschutzerklärung';

  @override
  String get settingsUpdateTitle => 'Nach Updates suchen';

  @override
  String get settingsUpdateSubtitle => 'Neueste Version aus Google Play holen';

  @override
  String get settingsUpdateChecking => 'Wird geprüft';

  @override
  String get settingsUpdateUpToDate => 'Du hast schon die neueste Version.';

  @override
  String settingsUpdateAvailable(Object v) {
    return 'Neue Version $v ist da.';
  }

  @override
  String get settingsUpdateDialogTitle => 'Update verfügbar';

  @override
  String settingsUpdateDialogBody(Object v) {
    return 'Version $v wird jetzt über Google Play geladen und installiert.';
  }

  @override
  String get settingsUpdateStart => 'Jetzt aktualisieren';

  @override
  String get settingsUpdateLater => 'Später';

  @override
  String get settingsUpdateDeclined => 'Update abgebrochen.';

  @override
  String get settingsUpdateFailed =>
      'Update hat nicht geklappt. Weiter im Play Store.';

  @override
  String get settingsUpdateUnavailable =>
      'Hier nicht prüfbar. Im Play Store nachsehen.';

  @override
  String get settingsPrivacySubtitle => 'Datenschutzerklärung öffnen';

  @override
  String settingsPrivacyCopied(Object url) {
    return 'Link kopiert: $url';
  }

  @override
  String get settingsPrivacySection => 'Datenschutz';

  @override
  String get settingsAnalyticsTitle => 'Nutzungsstatistiken';

  @override
  String get settingsAnalyticsDesc =>
      'Anonyme App-Nutzung teilen (Firebase Analytics)';

  @override
  String get settingsCrashTitle => 'Absturzberichte';

  @override
  String get settingsCrashDesc =>
      'Hilft uns, Fehler schneller zu beheben (Crashlytics)';

  @override
  String get settingsTermsTitle => 'Nutzungsbedingungen';

  @override
  String get settingsImpressumTitle => 'Impressum';

  @override
  String get settingsLicensesTitle => 'Open-Source-Lizenzen';

  @override
  String get settingsLicensesSubtitle => 'Verwendete Bibliotheken';

  @override
  String get aiVoiceNoticeTitle => 'KI-Stimme';

  @override
  String get aiVoiceNoticeBody =>
      'Die koreanischen Stimmen in Hangul Sori werden mit Google Cloud Text-to-Speech (Chirp 3 HD) erzeugt. Es sind keine Aufnahmen echter Sprecher. Aussprache und Betonung können von natürlicher Sprache abweichen.';

  @override
  String get aiVoiceNoticeFirstPlay => 'Diese Stimme ist KI-erzeugt.';

  @override
  String get settingsDataSourcesTitle => 'Datenquellen';

  @override
  String get settingsDataSourcesSubtitle =>
      'Wörterbücher, Frequenzlisten, Übersetzungen';

  @override
  String get settingsDataSourcesIntro =>
      'Die Inhalte dieser App bauen auf öffentlich zugänglichen Sprachdaten auf. Jede Quelle ist hier mit Lizenz und Attribution genannt.';

  @override
  String get settingsDataLicenseNote => 'CC BY-SA 2.0 KR Hinweis';

  @override
  String get settingsDataLicenseBody =>
      'Korea-Wörterbuchdaten (Definitionen, Übersetzungen) stammen aus 우리말샘 (National Institute of Korean Language) und stehen unter CC BY-SA 2.0 KR. Abgeleitete Inhalte (z. B. die in dieser App enthaltenen JSON-Dateien) werden unter derselben Lizenz weitergegeben.';

  @override
  String get settingsKoglNote => 'Hinweis zu KOGL Typ 1';

  @override
  String get settingsKoglBody =>
      'Die Einstufung der Lerninhalte von A1 bis C2 stützt sich auf die Wortschatz- und Grammatiklisten des National Institute of Korean Language (2017 und 2023) sowie auf Lehrwerke und Wortlisten der King Sejong Institute Foundation. Diese Werke stehen unter der Korea Open Government License Typ 1 (Quellenangabe). Die Lernsätze in dieser App sind eigene Texte; wo Originaltext übernommen wird, ist die Quelle beim jeweiligen Inhalt vermerkt.';

  @override
  String get settingsDataSourcesSectionOpen => 'Offene Daten & Lizenzen';

  @override
  String get settingsDataSourcesSectionKogl => 'Öffentliche Daten (KOGL Typ 1)';

  @override
  String get settingsDataSourceRoleUrimalsaem =>
      'Koreanische Definitionen, englische Übersetzungen, Wortschatz';

  @override
  String get settingsDataSourceRoleOpenKoreanText =>
      'Geprüftes koreanisches Nomen-Wörterbuch (ca. 140.000 Einträge)';

  @override
  String get settingsDataSourceRoleFrequencyWords =>
      'Häufigkeitsranking koreanischer Wörter (OpenSubtitles)';

  @override
  String get settingsDataSourceRoleDeepL => 'Übersetzung Koreanisch → Deutsch';

  @override
  String get settingsDataSourceLicenseDeepL =>
      'Übersetzungsausgabe: Sachdaten, Quellenangabe freiwillig';

  @override
  String get settingsDataSourceRoleNikl2017 =>
      'Wortschatz- (10.635) und Grammatikliste (336) nach Stufen: Hauptreferenz für die Einstufung A1 bis C2';

  @override
  String get settingsDataSourceRoleNikl2023 =>
      'Grundwortschatzliste mit Stufen (40.000 Einträge): Ersatzreferenz für die Einstufung';

  @override
  String get settingsDataSourceRoleSejongConversation =>
      'Themen-, Grammatik- und Wortschatzrahmen der A1-Einheiten (nur als Vorlage; jeder Satz in dieser App ist eigener Text)';

  @override
  String get settingsDataSourceRoleSejongCulture =>
      'Kulturwortlisten zur Einstufung von Kulturwörtern';

  @override
  String get statsHeader => 'Dein Fortschritt';

  @override
  String get statsCardsLearned => 'Karten gelernt';

  @override
  String get statsAccuracy => 'Genauigkeit';

  @override
  String get statsStreak => 'Streak';

  @override
  String get statsBestStreak => 'Bester Streak';

  @override
  String get statsStreakShield => 'Streak-Schutz';

  @override
  String get statsStreakShieldHint => 'Schützt einen verpassten Tag.';

  @override
  String get statsWordleWins => 'Silben-Rätsel-Siege';

  @override
  String get statsWordleStreak => 'Silben-Rätsel-Streak';

  @override
  String get screenVocabTitle => 'Karteikarten';

  @override
  String get screenGrammarTitle => 'Grammatik';

  @override
  String get screenWordleTitle => 'Silben-Rätsel';

  @override
  String get silbenPlaceInstruction => 'Feld wählen · Silbe antippen';

  @override
  String get silbenPoolTitle => 'Deine Silben';

  @override
  String get silbenEmptyBody =>
      'Für deine Lernstufe sind noch keine Silben-Rätsel vorbereitet.';

  @override
  String silbenCellPosition(int row, int column) {
    return 'Zeile $row, Spalte $column';
  }

  @override
  String silbenCellMembership(String memberships) {
    return 'Wörter: $memberships';
  }

  @override
  String silbenCellActiveWord(String word) {
    return 'Aktives Wort: $word';
  }

  @override
  String get silbenCellOpen => 'Offen';

  @override
  String get silbenCellCorrect => 'Richtig';

  @override
  String get silbenCellWrong => 'Falsch';

  @override
  String get silbenDirectionHorizontal => 'Waagerecht';

  @override
  String get silbenDirectionVertical => 'Senkrecht';

  @override
  String get screenHangulTitle => 'Hangul';

  @override
  String get filterOpenBtn => 'Filter öffnen';

  @override
  String get hangulTabOverview => 'Übersicht';

  @override
  String get hangulTabCards => 'Karten';

  @override
  String get hangulTabWrite => 'Schreiben';

  @override
  String get hangulSyllableTableHint =>
      'Tippe auf eine Silbe, um sie zu hören. Wische seitlich für weitere Vokale.';

  @override
  String get hangulPronounceBtn => 'Aussprechen';

  @override
  String get hangulRulesBody =>
      '① Oben → Unten   ② Horizontal → Vertikal   ③ Links → Rechts';

  @override
  String get hangulStrokeOrderTitle =>
      '📽 Strichreihenfolge (zum Wiederholen tippen)';

  @override
  String get hangulTraceTitle => 'Mit dem Finger nachzeichnen';

  @override
  String get hangulClearBtn => 'Löschen';

  @override
  String get hangulChipConsonants => 'Konsonanten';

  @override
  String get hangulChipVowels => 'Vokale';

  @override
  String get hangulChipSyllables => 'Silben';

  @override
  String get hangulCheckModeLabel => 'Strichprüfung';

  @override
  String get hangulCheckModePractice => 'Frei üben';

  @override
  String get hangulCheckModeExam => 'Streng';

  @override
  String get hangulCheckModePracticeHint =>
      'Du bekommst Hinweise, aber nichts wird gelöscht.';

  @override
  String get hangulCheckModeExamHint =>
      'Reihenfolge und Richtung müssen stimmen.';

  @override
  String hangulStrokeProgress(int current, int total) {
    return 'Strich $current / $total';
  }

  @override
  String hangulStrokeNextHint(int index) {
    return 'Jetzt Strich $index zeichnen.';
  }

  @override
  String hangulStrokeWrongOrder(int drawn, int expected) {
    return 'Das ist Strich $drawn. Zeichne zuerst Strich $expected.';
  }

  @override
  String hangulStrokeWrongDirection(int index) {
    return 'Richtige Linie, falsche Richtung. Strich $index läuft andersherum.';
  }

  @override
  String hangulStrokeWrongShape(int index) {
    return 'Das passt zu keinem Strich. Sieh dir Strich $index links an.';
  }

  @override
  String get hangulStrokeTooShort => 'Zu kurz. Zieh den Strich in einem Zug.';

  @override
  String hangulStrokeLetterDone(Object letter) {
    return '$letter sitzt! Weiter zum nächsten.';
  }

  @override
  String get chosungModeWithVowels => 'Anlaut + Vokal';

  @override
  String get chosungModeInitialsOnly => 'Nur Anlaute';

  @override
  String get chosungSlotVowel => 'Vokal';

  @override
  String get chosungSlotBatchim => 'Batchim';

  @override
  String get errorUnknown => 'Unbekannter Fehler';

  @override
  String questTypeUnsupported(Object type) {
    return 'Quest-Typ \"$type\" ist noch nicht verfügbar.';
  }

  @override
  String get customPackCsvHint => '안녕하세요, Hallo\\n사과, Apfel';

  @override
  String get packStateCleared => 'geschafft';

  @override
  String get packStateAvailable => 'verfügbar';

  @override
  String packSemantics(Object title, Object state, int learned, int total) {
    return 'Paket $title, $state, $learned von $total gelernt';
  }

  @override
  String smalltalkUseWith(Object context) {
    return 'Passend für: $context';
  }

  @override
  String get smalltalkSaferAlternativeAndNext =>
      'Sichere Alternative und nächster Schritt';

  @override
  String get smalltalkSaferAlternative => 'Sichere Alternative';

  @override
  String get smalltalkNextTurn => 'Nächster Gesprächsschritt';

  @override
  String get smalltalkNextPhrase => 'Nächster Ausdruck';

  @override
  String get smalltalkPreviousPhrase => 'Vorheriger Ausdruck';

  @override
  String wordleSyllableCount(int n) {
    return '$n-Silben-Wort · 6 Versuche';
  }

  @override
  String wordleMeaning(Object german) {
    return 'Bedeutung: $german';
  }

  @override
  String wordleAnswerLabel(Object target) {
    return 'Antwort: $target';
  }

  @override
  String wordleInputHint(int n) {
    return '$n Silben eingeben …';
  }

  @override
  String get wordleLegendCorrect => 'Richtige Stelle';

  @override
  String get wordleLegendPresent => 'Falsche Stelle';

  @override
  String get wordleLegendAbsent => 'Nicht enthalten';

  @override
  String get wordleSubmitBtn => 'Prüfen';

  @override
  String get wordleNewWordBtn => 'Neues Wort';

  @override
  String get wordleHelpTooltip => 'Spielanleitung';

  @override
  String get wordleShuffleTooltip => 'Neues Wort';

  @override
  String get settingsAdsSection => 'Anzeigen';

  @override
  String get settingsShowAds => 'Werbung anzeigen';

  @override
  String get settingsShowAdsDesc => 'Hilft beim Erhalten der App';

  @override
  String get placeholderComingSoon => 'Bald verfügbar 🚧';

  @override
  String get chosungSubmitBtn => 'Bestätigen';

  @override
  String get chosungHintBtn => 'Hinweis';

  @override
  String chosungAnswerLabel(Object word) {
    return 'Antwort: $word';
  }

  @override
  String get chosungRoundDoneTitle => 'Runde abgeschlossen!';

  @override
  String chosungRoundAccuracy(int percent) {
    return '$percent% richtig';
  }

  @override
  String chosungRoundAvgTime(Object seconds) {
    return 'Ø ${seconds}s pro Frage';
  }

  @override
  String get chosungRoundContinue => 'Weitermachen';

  @override
  String chosungRoundLevelUp(Object level) {
    return 'Stark! Probier Stufe $level aus.';
  }

  @override
  String chosungRoundKeepLevel(Object level) {
    return 'Gut gemacht. Bleib noch bei Stufe $level.';
  }

  @override
  String chosungRoundReview(Object level) {
    return 'Kein Problem. Üb Stufe $level noch einmal.';
  }

  @override
  String get statsSubtitle => 'Dein Lernfortschritt';

  @override
  String get statsDays => 'Tage';

  @override
  String get statsThisWeek => 'Diese Woche';

  @override
  String get statsCards => 'Karten';

  @override
  String get statsPercent => 'Genauigkeit';

  @override
  String get statsWins => 'Siege';

  @override
  String get statsEmpty =>
      'Noch keine Daten. Starte mit deiner ersten Übung. 🚀';

  @override
  String get statsVokSection => 'Vokabeln';

  @override
  String get statsGamesSection => 'Spiele';

  @override
  String get statsStreakSection => 'Streak';

  @override
  String statsBestLabel(int n) {
    return 'Bester: $n';
  }

  @override
  String get vocabModeAll => 'Alle';

  @override
  String get vocabModeDue => 'Heute fällig';

  @override
  String vocabDueBadge(int n) {
    return '$n fällig';
  }

  @override
  String vocabTodayBadge(int newCount, int reviewCount) {
    return 'Heute ($newCount neu · $reviewCount Wdh.)';
  }

  @override
  String get vocabDueEmpty => 'Heute alles erledigt!\nKomm morgen wieder.';

  @override
  String get vocabDueEmptyAction => 'Trotzdem üben';

  @override
  String get vocabPacksTitle => 'Vokabel-Pakete';

  @override
  String get vocabPacksLevelMenu => 'Level wechseln';

  @override
  String get vocabPacksScopedHint => 'Nur Pakete für deine aktuelle Mission.';

  @override
  String get vocabPacksBrowseAllCta => 'Alle Vokabel-Pakete ansehen';

  @override
  String vocabPacksProgressLabel(int cleared, int total) {
    return '$cleared/$total Pakete geschafft';
  }

  @override
  String get vocabPacksEmptyTitle => 'Noch keine Pakete';

  @override
  String get vocabPacksEmptyBody =>
      'Für dieses Level sind noch keine Vokabeln vorbereitet.';

  @override
  String get bookCaptureTitle => 'Buchseite einlesen';

  @override
  String get bookCaptureHero => 'Fotografiere eine Lehrbuchseite';

  @override
  String get bookCaptureSubtitle =>
      'Seite gerade, scharf und eng zugeschnitten aufnehmen. Das Bild bleibt auf deinem Gerät; nur erkannter Text wird analysiert.';

  @override
  String get bookCaptureCamera => 'Kamera';

  @override
  String get bookCaptureGallery => 'Aus Galerie';

  @override
  String get bookCaptureLoading => 'Texterkennung läuft …';

  @override
  String get bookCaptureErrorNoKorean =>
      'Kein verlässliches Koreanisch erkannt. Fotografiere die Seite gerade, scharf und näher.';

  @override
  String get bookCaptureErrorPermission =>
      'Berechtigung verweigert. Du kannst es in den Einstellungen erlauben.';

  @override
  String get bookCaptureErrorQuota =>
      'Tägliches Limit erreicht (20 Seiten). Komm morgen wieder.';

  @override
  String get bookCaptureErrorOcr => 'Texterkennung fehlgeschlagen.';

  @override
  String get bookCaptureErrorUnknown => 'Unerwarteter Fehler.';

  @override
  String get bookCropTitle => 'Bereich zuschneiden';

  @override
  String get bookPreviewTitle => 'Text prüfen';

  @override
  String bookPreviewHint(int count) {
    return '$count Textzeilen erkannt. Vergleiche und korrigiere sie bei Bedarf.';
  }

  @override
  String get bookPreviewTextFieldHint => 'Koreanischer Text …';

  @override
  String get bookPreviewEditorLabel => 'Erkannter Text';

  @override
  String get bookPreviewQualityWarning =>
      'Unsichere oder nicht unterstützte Schrift wurde entfernt. Prüfe den koreanischen Text vor der Analyse sorgfältig.';

  @override
  String get bookPreviewSevereQualityWarning =>
      'Die Aufnahme oder Texterkennung ist zu unsicher. Nimm das Foto am besten neu auf. Wenn du trotzdem fortfahren möchtest, korrigiere zuerst selbst den OCR-Text.';

  @override
  String get bookPreviewAnalyze => 'Analysieren';

  @override
  String get bookPreviewRetake => 'Neu aufnehmen';

  @override
  String get bookResultTitle => 'Ergebnis';

  @override
  String get loadErrorTryAgain =>
      'Etwas ist schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get bookResultAnalyzing => 'Wörter & Grammatik werden analysiert …';

  @override
  String bookResultFoundN(int n) {
    return '$n neue Wörter gefunden';
  }

  @override
  String get dojangTitle => 'Stempelbuch';

  @override
  String get dojangEmptyTitle => 'Noch keine Stempel';

  @override
  String get dojangEmptyBody =>
      'Schließ Vokabelpakete ab und sammle Dancheong-Stempel.';

  @override
  String get dojangEmptyCta => 'Vokabelpakete öffnen';

  @override
  String dojangProgress(int earned, int total) {
    return '$earned von $total Stempeln gesammelt';
  }

  @override
  String get dojangSeriesDancheongTitle => 'Dancheong-Muster';

  @override
  String get dojangSeriesDancheongBody =>
      'Traditionelle Farb- und Ornamentmotive aus der bisherigen Sammlung.';

  @override
  String get dojangSeriesLivingCultureTitle => 'Koreanische Alltagskultur';

  @override
  String get dojangSeriesLivingCultureBody =>
      'Gegenstände, Zeichen und Glücksmotive aus Lernen, Wohnen, Essen und Alltag.';

  @override
  String dojangReconciled(int count) {
    return 'In deinen Abschlüssen wurden $count neue Stempel gefunden.';
  }

  @override
  String get gyeEntryTitle => 'Lern-Gye';

  @override
  String get gyeEntryDesc => 'Gemeinsam ein Hanok bauen';

  @override
  String get gyeChooserTitle => 'Gye (Lerngruppe)';

  @override
  String get gyeChooserCreate => 'Gye erstellen';

  @override
  String get gyeChooserJoin => 'Mit Code beitreten';

  @override
  String get gyeCreateTitle => 'Gye erstellen';

  @override
  String get gyeJoinTitle => 'Gye beitreten';

  @override
  String get gyeNameLabel => 'Gye-Name';

  @override
  String get gyeNameHint => 'z. B. Morgentiger';

  @override
  String get gyeNicknameLabel => 'Dein Spitzname';

  @override
  String get gyeNicknameHint => 'Für alle im Gye sichtbar';

  @override
  String get gyeCodeLabel => 'Beitrittscode';

  @override
  String get gyeCodeInputLabel => '6-stelliger Code';

  @override
  String get gyeCreateCta => 'Erstellen';

  @override
  String get gyeJoinCta => 'Beitreten';

  @override
  String get gyeCreatingLoading => 'Gye wird erstellt…';

  @override
  String get gyeJoiningLoading => 'Gye-Beitritt läuft…';

  @override
  String get gyeCreatedTitle => 'Gye erstellt!';

  @override
  String gyeCreatedAnnouncement(Object name, Object code) {
    return 'Gye $name wurde erstellt. Beitrittscode: $code.';
  }

  @override
  String get gyeShareCode => 'Code teilen';

  @override
  String get gyeInviteTitle => 'Lade Freunde ein';

  @override
  String get gyeInviteBody =>
      'Teile den Code mit Freunden, damit sie deinem Gye beitreten können.';

  @override
  String get gyeCopyCode => 'Code kopieren';

  @override
  String get gyeCodeCopied => 'Code kopiert';

  @override
  String gyeShareMessage(Object code) {
    return 'Tritt meinem Hangul-Sori-Gye bei! Code: $code';
  }

  @override
  String gyeJoinedSnack(Object name) {
    return '$name ist beigetreten!';
  }

  @override
  String get gyeErrNetwork => 'Netzwerkfehler. Bitte erneut versuchen.';

  @override
  String get gyeErrNotFound => 'Kein Gye für diesen Code gefunden.';

  @override
  String get gyeErrFull => 'Dieses Gye ist voll (max. 10).';

  @override
  String get gyeErrTooMany => 'Du kannst höchstens 3 Gye beitreten.';

  @override
  String get gyeErrName => 'Bitte gib einen gültigen Gye-Namen ein.';

  @override
  String get gyeErrNickname => 'Bitte gib einen gültigen Spitznamen ein.';

  @override
  String get gyeErrProfanity => 'Bitte wähle ein anderes Wort.';

  @override
  String get gyeErrAgeRestricted =>
      'Gye ist ab 16 Jahren nutzbar. Da nur dein lokal selbst angegebenes Geburtsjahr gespeichert wird, prüft die App konservativ und schaltet erst bei mindestens 17 Jahren Jahresdifferenz frei.';

  @override
  String get gyeAgeYearTitle => 'Geburtsjahr';

  @override
  String get gyeAgeYearBody =>
      'Gye ist ab 16 Jahren nutzbar. Dein Geburtsjahr ist eine Selbstauskunft, wird nur auf diesem Gerät gespeichert und ist keine Identitätsprüfung. Ohne Monat und Tag wird konservativ erst bei mindestens 17 Jahren Jahresdifferenz freigeschaltet.';

  @override
  String get privacyAgeYearBody =>
      'Für freiwillige Nutzungsstatistiken und Absturzberichte braucht die App zuerst deine Altersangabe. Dein selbst angegebenes Geburtsjahr bleibt auf diesem Gerät. Ohne Monat und Tag schalten wir diese Optionen konservativ erst bei mindestens 17 Jahren Jahresdifferenz frei.';

  @override
  String get privacyAgeRestricted =>
      'Nutzungsstatistiken und Absturzberichte können mit dieser Altersangabe nicht aktiviert werden. Die App prüft wegen der jahresgenauen Angabe konservativ erst ab mindestens 17 Jahren Jahresdifferenz.';

  @override
  String get gyeAgeYearHint => 'z. B. 2005';

  @override
  String get gyeOpenCta => 'Gye öffnen';

  @override
  String get gyeTitle => 'Gye';

  @override
  String get gyeNotFoundTitle => 'Gye nicht gefunden';

  @override
  String get gyeNotFoundBody => 'Dieses Gye wurde möglicherweise entfernt.';

  @override
  String gyeMembersN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Mitglieder',
      one: '1 Mitglied',
    );
    return '$_temp0';
  }

  @override
  String get gyeWeeklyGoal => 'Wochenziel';

  @override
  String get gyeNoGoal => 'Noch kein Wochenziel';

  @override
  String get gyeDureTitle => 'Diese Woche zusammen';

  @override
  String get gyeDureMe => 'Ich';

  @override
  String get gyeDureEmpty =>
      'Noch leer. Schließ ein Paket ab und mach den Anfang.';

  @override
  String get gyeChallengeTitle => 'Alle dabei?';

  @override
  String get gyeChallengeDone => 'Alle dabei!';

  @override
  String get dureTitleDuru => 'Stütze';

  @override
  String get dureTitleNewcomer => 'Neu dabei';

  @override
  String get dureTitleSprout => 'Spross';

  @override
  String get dureTitleHelper => 'Mit dabei';

  @override
  String get gyeFeedTitle => 'Aktivität';

  @override
  String get gyeFeedEmpty =>
      'Noch keine Aktivität. Schließt gemeinsam ein Paket ab.';

  @override
  String gyeFeedPackCleared(Object name) {
    return '$name hat ein Paket abgeschlossen';
  }

  @override
  String gyeFeedQuest(Object name) {
    return '$name hat eine Quest abgeschlossen';
  }

  @override
  String gyeFeedLevelUp(Object name) {
    return '$name ist aufgestiegen';
  }

  @override
  String gyeFeedSticker(Object name) {
    return '$name hat einen Sticker gesendet';
  }

  @override
  String get gyeCheer1 => 'Zusammen!';

  @override
  String get gyeCheer2 => 'Du schaffst das!';

  @override
  String get gyeCheer3 => 'Du fehlst uns!';

  @override
  String get gyeCheer4 => 'Fast geschafft!';

  @override
  String get gyeCheer5 => 'Auf geht\'s!';

  @override
  String get gyeCheerTitle => 'Anfeuern';

  @override
  String get gyeFeedGoalAchieved => 'Wochenziel erreicht! Euer Hanok wächst.';

  @override
  String get gyeFeedAllIn => 'Alle haben diese Woche beigetragen!';

  @override
  String gyeFeedGoalAchievedMvp(int packs, Object mvp) {
    String _temp0 = intl.Intl.pluralLogic(
      packs,
      locale: localeName,
      other: '$packs Pakete',
      one: '1 Paket',
    );
    return 'Wochenziel erreicht! $_temp0 · MVP $mvp';
  }

  @override
  String get gyeStickerSend => 'Sticker senden';

  @override
  String get gyeStickerRateLimited =>
      'Zu viele Sticker auf einmal. Versuch es gleich noch einmal.';

  @override
  String get gyeStickerCatTiger => 'Tiger';

  @override
  String get gyeStickerCatMagpie => 'Elster';

  @override
  String get gyeStickerCatDancheong => 'Dancheong';

  @override
  String get gyeStickerCatHangul => 'Hangul';

  @override
  String get gyeStickerCatFood => 'Essen';

  @override
  String get gyeStickerCatStamp => 'Stempel';

  @override
  String get gyeLeave => 'Gye verlassen';

  @override
  String get gyeLeaveConfirm => 'Dieses Gye verlassen?';

  @override
  String get gyeOwnerLeaveUnavailable =>
      'Als Leitung kannst du das Gye erst nach einer Übertragung oder Löschung verlassen.';

  @override
  String get gyeMembersTitle => 'Mitglieder';

  @override
  String get gyeMemberSelf => 'Du';

  @override
  String get gyeRoleOwner => 'Leiter';

  @override
  String get gyeReportTitle => 'Mitglied melden';

  @override
  String get gyeReportReasonSpam => 'Spam';

  @override
  String get gyeReportReasonInappropriate => 'Unangemessener Inhalt';

  @override
  String get gyeReportReasonHarassment => 'Belästigung';

  @override
  String get gyeReportReasonOther => 'Sonstiges';

  @override
  String get gyeReportNoteHint => 'Notiz (optional)';

  @override
  String get gyeReportSubmit => 'Melden';

  @override
  String get gyeReportSent => 'Meldung gesendet. Danke.';

  @override
  String get gyeBlockTitle => 'Mitglied blockieren?';

  @override
  String get gyeBlockBody =>
      'Du siehst keine Sticker, Anfeuerungen oder Beiträge dieser Person mehr. Du kannst die Blockierung jederzeit in der Mitgliederliste aufheben.';

  @override
  String get gyeBlockConfirm => 'Blockieren';

  @override
  String get gyeUnblock => 'Blockierung aufheben';

  @override
  String get gyeBlockedLabel => 'Blockiert';

  @override
  String get gyeBlockedSnack =>
      'Mitglied blockiert. Beiträge werden ausgeblendet.';

  @override
  String gyeMvpCard(Object name, int packs) {
    String _temp0 = intl.Intl.pluralLogic(
      packs,
      locale: localeName,
      other: '$packs Pakete',
      one: '1 Paket',
    );
    return 'Applaus für $name: $_temp0 letzte Woche! 👏';
  }

  @override
  String gyeProfileLevel(Object level) {
    return 'Level $level';
  }

  @override
  String gyeProfileStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage Streak',
      one: '1 Tag Streak',
    );
    return '$_temp0';
  }

  @override
  String gyeProfileWeekly(int packs) {
    String _temp0 = intl.Intl.pluralLogic(
      packs,
      locale: localeName,
      other: '$packs Pakete diese Woche',
      one: '1 Paket diese Woche',
    );
    return '$_temp0';
  }

  @override
  String get gyeAllInCelebrate => 'Alle haben diese Woche beigetragen!';

  @override
  String get gyeReactTooltip => 'Reagieren';

  @override
  String get bookResultOfflineNotice =>
      'Server nicht erreichbar. Es wurden nur Grammatikmuster offline erkannt.';

  @override
  String get bookResultCredentialsNotice =>
      'Die geschützte Analyse ist auf diesem Gerät nicht verfügbar. Melde dich an, prüfe die Verbindung und versuche es erneut.';

  @override
  String get bookResultRateLimited =>
      'Cloud-Analyse-Limit erreicht. Bitte versuche es in einer Minute erneut.';

  @override
  String get bookResultQualityNotice =>
      'Unsichere oder nicht-koreanische Inhalte wurden nicht in Wörter, Grammatik oder Audio übernommen.';

  @override
  String get bookResultAmbiguousWord =>
      'Dieses Wort kann mehrere Bedeutungen haben. Prüfe, welche zum Satz passt.';

  @override
  String bookResultAlternativeWord(String word) {
    return 'Auch $word ist möglich. Prüfe, welche Bedeutung zum Satz passt.';
  }

  @override
  String get bookResultTranslationUnavailable =>
      'Der Übersetzungsdienst hat nicht alle Bedeutungen geliefert. Prüfe das Ergebnis vor dem Speichern oder versuche es erneut.';

  @override
  String get bookResultNoKoreanNotice =>
      'Es blieb kein verlässlicher koreanischer Text übrig. Bitte prüfe den Text oder nimm die Seite neu auf.';

  @override
  String get bookResultSectionWords => 'Wörter';

  @override
  String get bookResultSectionExpressions => 'Ausdrücke';

  @override
  String get bookResultSectionGrammar => 'Grammatik';

  @override
  String get bookResultOpenGrammar => 'Grammatikkarte öffnen';

  @override
  String get bookResultSectionSentences => 'Sätze';

  @override
  String bookStudyAskTitle(String name) {
    return 'Frag $name zu diesem Eintrag';
  }

  @override
  String get bookStudyAskGenericTitle => 'Fragen zu diesem Eintrag';

  @override
  String get bookStudyAskButton => 'Begleiter fragen';

  @override
  String get bookStudyAskWhyForm => 'Warum sieht diese Form so aus?';

  @override
  String get bookStudyAskExample => 'Zeig ein Beispiel von dieser Seite';

  @override
  String get bookStudyAskCompare => 'Mit ähnlicher Grammatik vergleichen';

  @override
  String get bookStudyAskQuiz => 'Stell mir eine kurze Aufgabe';

  @override
  String get bookStudyAskMeaning => 'Was bedeutet das?';

  @override
  String get bookStudyAskGrammarInSentence =>
      'Welche Grammatik wird hier verwendet?';

  @override
  String get bookStudyNoEvidence =>
      'Dafür habe ich in der Analyse dieser Seite keinen Beleg gefunden.';

  @override
  String get bookStudyAdditionalExample => 'Weiteres belegtes Beispiel';

  @override
  String get bookStudyQuizPrompt =>
      'Antworte nur mit den Belegen auf dieser Seite.';

  @override
  String get bookStudyShowAnswer => 'Antwort zeigen';

  @override
  String get bookStudyTaegoAnswerLead => 'Prüfen wir es Schritt für Schritt.';

  @override
  String get bookStudyJoyAnswerLead => 'Hier ist die Kurzfassung!';

  @override
  String get bookStudyTaegoIntro => 'Ich zeige dir genau die belegte Stelle.';

  @override
  String get bookStudyJoyIntro =>
      'Schauen wir uns die belegte Stelle gemeinsam an!';

  @override
  String get bookStudyGenericIntro =>
      'Die Antwort stammt nur aus dem geprüften Analyseergebnis.';

  @override
  String get bookStudyEvidenceLabel => 'Beleg aus dieser Seite';

  @override
  String get bookResultSave => 'In meinem Bücherregal speichern';

  @override
  String get bookResultSaving => 'Seite wird gespeichert…';

  @override
  String get bookResultSaveUnresolved =>
      'Speicherstatus konnte nicht bestätigt werden';

  @override
  String get bookResultSaveUnresolvedBody =>
      'Prüfe dein Bücherregal, bevor du erneut versuchst, diese Seite zu speichern.';

  @override
  String get bookResultSaved => 'Seite gespeichert.';

  @override
  String get bookResultBackToCapture => 'Weitere Seite einlesen';

  @override
  String get questsTitle => 'Spezial-Quests';

  @override
  String get questsEmptyTitle => 'Noch keine Quests';

  @override
  String get questsEmptyBody =>
      'Beginne ein Paket. Dein Quest-Fortschritt erscheint dann hier.';

  @override
  String get questsSectionInProgress => 'Läuft';

  @override
  String questsInProgressCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Quests laufen',
      one: '1 Quest läuft',
    );
    return '$_temp0';
  }

  @override
  String questsRewardSemantics(String reward) {
    return 'Belohnung: $reward';
  }

  @override
  String get questsSectionAvailable => 'Verfügbar';

  @override
  String get questsSectionCompleted => 'Abgeschlossen';

  @override
  String get questsSectionSeasonalLocked => 'Saisonal (gesperrt)';

  @override
  String get questsSeasonalBadge => 'Saison';

  @override
  String get questsCompletionCelebration =>
      'Neue Dekoration für deine Stube freigeschaltet!';

  @override
  String get questsOpenGiftCta => 'Bündel öffnen';

  @override
  String get homeBojagiTitle => 'Ein Geschenk wartet';

  @override
  String homeBojagiBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bündel warten. Öffne sie und richte deine Stube ein.',
      one: 'Ein Bündel wartet. Öffne es und richte deine Stube ein.',
    );
    return '$_temp0';
  }

  @override
  String get dojangDecorHintBody =>
      'Deine gesammelten Dancheong-Stempel sind jetzt auch Gestaltungselemente. Platziere sie frei in deiner Sarangbang; im Stempelbuch bleiben sie weiterhin sichtbar.';

  @override
  String get dojangDecorHintCta => 'Sarangbang gestalten';

  @override
  String dojangStampEarned(String stamp) {
    return '$stamp, gesammelt';
  }

  @override
  String dojangStampLocked(String stamp) {
    return '$stamp, noch nicht gesammelt';
  }

  @override
  String get hanokStageEmpty => 'Bauplatz vorbereiten';

  @override
  String get hanokStageFoundation => 'Sockel legen';

  @override
  String get hanokStagePillars => 'Säulen aufstellen';

  @override
  String get hanokStageBeams => 'Dachstuhl bauen';

  @override
  String get hanokStageThatch => 'Strohdach gedeckt';

  @override
  String get hanokStageTilePartial => 'Ziegel auflegen';

  @override
  String get hanokStageTileComplete => 'Ziegeldach fertig';

  @override
  String get hanokStageDancheong => 'Dancheong gemalt';

  @override
  String get hanokStageGate => 'Tor errichtet';

  @override
  String get hanokStageWindows => 'Gitterfenster eingebaut';

  @override
  String get hanokStageSideBuilding => 'Nebengebäude angebaut';

  @override
  String get hanokStageJongga => 'Jongga vollendet';

  @override
  String get vocabPackPlayTitle => 'Paket-Übung';

  @override
  String get vocabPackFinishSaveError =>
      'Dein Fortschritt konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get vocabPackDontKnow => 'Weiß ich nicht';

  @override
  String get vocabPackGotIt => 'Gewusst';

  @override
  String get deckActionSave => 'Merken';

  @override
  String get contentActionFlip => 'Umdrehen';

  @override
  String get contentActionLike => 'Gefällt mir';

  @override
  String get contentActionShare => 'Teilen';

  @override
  String get contentActionBookmark => 'Merken';

  @override
  String get contentActionBookmarkSaved => 'Gemerkt';

  @override
  String get contentActionBookmarkUnsaved => 'Nicht gemerkt';

  @override
  String get contentActionLikeLiked => 'Gelikt';

  @override
  String get contentActionLikeNotLiked => 'Nicht gelikt';

  @override
  String get speechIndicatorLabel => 'Vorlesen';

  @override
  String get speechIndicatorSpeaking => 'Wird vorgelesen';

  @override
  String get speechIndicatorIdle => 'Nicht aktiv';

  @override
  String get speechIndicatorResolving => 'Wird geladen';

  @override
  String contentShareBody(String korean, String gloss) {
    return '$korean\n$gloss\nhangul-sori.com';
  }

  @override
  String get contentShareFailedTitle => 'Das Bild konnte nicht geteilt werden';

  @override
  String get contentShareFailedBody =>
      'Versuche es erneut oder kopiere stattdessen den Text.';

  @override
  String get contentShareRetry => 'Erneut versuchen';

  @override
  String get contentShareCopyText => 'Text kopieren';

  @override
  String get contentShareCopied => 'Text kopiert';

  @override
  String get contentShareCopyFailed => 'Der Text konnte nicht kopiert werden.';

  @override
  String get deckFlipFirstHint => 'Erst antippen und umdrehen';

  @override
  String get coachSoriDeckTitle => 'Karte weiterwischen';

  @override
  String get coachSoriDeckBody =>
      'Wische nach oben oder unten zur nächsten Karte. ? dreht um, Herz merkt für später, Lesezeichen legt ins Wörterbuch.';

  @override
  String get coachSoriDeckBodyNoSave =>
      'Wische nach oben oder unten zur nächsten Karte. ? dreht um, Herz merkt für später.';

  @override
  String get vocabPackStageLearn => 'Lernen';

  @override
  String get vocabPackStageQuiz => 'Quiz';

  @override
  String get vocabPackStageBoss => 'Boss';

  @override
  String get vocabPackQuizHint => 'Wähle die richtige Übersetzung';

  @override
  String get vocabPackBossHint => 'Hör zu und wähle';

  @override
  String get vocabPackBossReplayAudio => 'Erneut anhören';

  @override
  String get vocabPackTapToFlip => 'Tippen zum Umdrehen';

  @override
  String get usageNoteTitle => 'Verwendung';

  @override
  String get usageNoteNuance => 'Bedeutungsnuance';

  @override
  String get usageNoteSituation => 'Typische Situation';

  @override
  String get usageNotePatterns => 'Satzmuster';

  @override
  String get usageNoteCollocations => 'Wortkombinationen';

  @override
  String get usageNoteContrast => 'Unterschied zu';

  @override
  String get usageNoteExamples => 'Beispiele';

  @override
  String get vocabPackResultTitle => 'Ergebnis';

  @override
  String get vocabPackResultCleared => 'Paket abgeschlossen!';

  @override
  String get vocabPackResultClearedAgain =>
      'Schon abgeschlossen. Gut wiederholt!';

  @override
  String get vocabPackResultRetry => 'Fast geschafft. Versuch es noch einmal!';

  @override
  String get vocabPackResultBossLabel => 'Boss-Genauigkeit';

  @override
  String get vocabPackResultQuizLabel => 'Quiz';

  @override
  String get vocabPackResultXpLabel => 'Belohnung';

  @override
  String vocabPackResultNextPack(Object next) {
    return 'Weiter zu \"$next\"';
  }

  @override
  String get vocabPackResultRetryCta => 'Nochmal versuchen';

  @override
  String get vocabPackResultRecallCta => 'Auf Koreanisch abrufen';

  @override
  String get vocabPackResultHardWordsCta => 'Schwierige Wörter üben';

  @override
  String get vocabPackResultBackToGrid => 'Zurück zu den Paketen';

  @override
  String get vocabPackResultGeschafft =>
      'Geschafft! Wiederhole diese Wörter später noch einmal.';

  @override
  String get vocabPackRecallTitle => 'Aus dem Gedächtnis';

  @override
  String get vocabPackRecallIntro =>
      'Optional: Sieh die Bedeutung und tippe das koreanische Wort.';

  @override
  String get vocabPackRecallPrompt => 'Wie heißt das auf Koreanisch?';

  @override
  String get vocabPackRecallInputHint => 'Auf Koreanisch eingeben …';

  @override
  String get vocabPackRecallHintCta => 'Erste Silbe zeigen';

  @override
  String vocabPackRecallHintLabel(Object hint) {
    return 'Beginnt mit „$hint“';
  }

  @override
  String get vocabPackRecallShowAnswerCta => 'Antwort zeigen';

  @override
  String get vocabPackRecallCorrect => 'Richtig. Direkt erinnert.';

  @override
  String get vocabPackRecallCorrectWithHint => 'Richtig, mit Hinweis.';

  @override
  String get vocabPackRecallIncorrect => 'Nicht ganz.';

  @override
  String get vocabPackRecallRevealed => 'Antwort gezeigt.';

  @override
  String vocabPackRecallAnswer(Object answer) {
    return 'Richtig: $answer';
  }

  @override
  String get vocabPackRecallDoneTitle => 'Abrufübung beendet';

  @override
  String vocabPackRecallDoneScore(int correct, int total) {
    return '$correct von $total direkt erinnert';
  }

  @override
  String get vocabPackRecallReviewLater =>
      'Wiederhole diese Wörter später noch einmal.';

  @override
  String get vocabPackRecallBackToResult => 'Zurück zum Ergebnis';

  @override
  String get vocabPackRecallNoBossWords =>
      'Dieses Paket hat keine Boss-Wörter für die Tippübung.';

  @override
  String get moduleStatsTitle => 'Statistik';

  @override
  String get moduleStatsDesc => 'Streak, Karten, Genauigkeit';

  @override
  String get settingsCloudSection => 'Cloud-Backup';

  @override
  String settingsCloudSignedIn(Object name) {
    return 'Angemeldet: $name';
  }

  @override
  String get settingsCloudSignInPrompt => 'Mit Google sichern';

  @override
  String get settingsCloudSignedInDesc => 'Daten werden in der Cloud gesichert';

  @override
  String get settingsCloudSignInDesc =>
      'Damit überlebt dein Fortschritt einen Handywechsel';

  @override
  String get settingsCloudBackupNow => 'Jetzt sichern';

  @override
  String get settingsCloudRestore => 'Von Cloud wiederherstellen';

  @override
  String get settingsCloudBackupSuccess => 'Backup erfolgreich ✓';

  @override
  String get settingsCloudRestoreSuccess => 'Wiederhergestellt ✓';

  @override
  String get settingsCloudRestoreEmpty => 'Keine Cloud-Daten';

  @override
  String settingsCloudAuthFailed(Object error) {
    return 'Anmeldung fehlgeschlagen: $error';
  }

  @override
  String get settingsCloudDeleteData => 'Cloud-Daten löschen';

  @override
  String get settingsCloudDeleteDataDesc =>
      'Löscht dein Firestore-Backup. Lokale Fortschritte auf diesem Gerät bleiben erhalten.';

  @override
  String get settingsCloudDeleteDataConfirmTitle => 'Cloud-Daten löschen?';

  @override
  String get settingsCloudDeleteDataConfirmBody =>
      'Dadurch wird das Cloud-Backup deines Firebase-Kontos gelöscht. Deine lokalen Fortschritte auf diesem Gerät bleiben erhalten.';

  @override
  String get settingsCloudDeleteDataSuccess => 'Cloud-Daten gelöscht';

  @override
  String get settingsCloudDeleteDataFailed =>
      'Cloud-Daten konnten nicht gelöscht werden.';

  @override
  String get settingsAccountDelete => 'Konto und alle Daten löschen';

  @override
  String get settingsAccountDeleteDesc =>
      'Löscht dein Firebase-Konto, Cloud-Backup und lokale Fortschritte.';

  @override
  String get settingsAccountDeleteConfirmTitle => 'Konto dauerhaft löschen?';

  @override
  String get settingsAccountDeleteConfirmBody =>
      'Dein Firebase-Konto, dein Cloud-Backup und die lokalen Lerndaten auf diesem Gerät werden dauerhaft gelöscht. Google oder Apple bitten dich möglicherweise zur Bestätigung, dich erneut anzumelden.';

  @override
  String get settingsAccountDeleteSuccess =>
      'Löschung angenommen. Lokale Daten entfernt; die Bereinigung auf dem Server läuft im Hintergrund weiter.';

  @override
  String get settingsAccountDeleteAppleGuidance =>
      'Prüfe nach der Kontolöschung hier deinen Apple Account unter Anmeldung und Sicherheit > Mit Apple anmelden. Falls Hangul Sori dort noch aufgeführt ist, wähle die App und beende die Nutzung von „Mit Apple anmelden“. Du kannst dein Konto hier löschen, ohne diese Anleitung zu öffnen.';

  @override
  String get settingsAccountDeleteAppleHelp => 'Apple-Anleitung öffnen';

  @override
  String settingsAccountDeleteFailed(Object error) {
    return 'Löschung fehlgeschlagen: $error';
  }

  @override
  String get settingsAccountDeletionTitle => 'Konto- und Datenlöschung';

  @override
  String get settingsAccountDeletionSubtitle =>
      'Seite zur Kontolöschung öffnen';

  @override
  String get statsGotIt => 'Gewusst';

  @override
  String get statsNotGotIt => 'Nicht gewusst';

  @override
  String get statsSkipped => 'Übersprungen';

  @override
  String get statsCorrect => 'Richtig';

  @override
  String get statsWrong => 'Falsch';

  @override
  String get statsLosses => 'Verloren';

  @override
  String get statsBestShort => 'Beste';

  @override
  String get statsWinRate => 'Quote';

  @override
  String get onboardingPage1Title => 'Triff deinen Lernfreund';

  @override
  String get onboardingPage1Subtitle => 'Taego begleitet dich beim Lernen';

  @override
  String get onboardingPage2Title => '5 Minuten pro Tag';

  @override
  String get onboardingPage2Subtitle => 'Kurz genug für zwischendurch';

  @override
  String get onboardingPage3Title => 'Dranbleiben zählt';

  @override
  String get onboardingPage3Subtitle =>
      'Wenn du regelmäßig lernst, gibt\'s Belohnungen.';

  @override
  String get onboardingPage4Title => 'Wie viel Zeit hast du?';

  @override
  String get onboardingGoal5min => '5 Minuten';

  @override
  String get onboardingGoal10min => '10 Minuten';

  @override
  String get onboardingGoal15min => '15 Minuten';

  @override
  String get onboardingFirstSceneTravelCanDo =>
      'Ich kann bei der Einreise höflich antworten.';

  @override
  String get onboardingFirstScenePeopleCanDo =>
      'Ich kann mich freundlich vorstellen.';

  @override
  String get onboardingFirstSceneWorkCanDo =>
      'Ich kann mich im Kurs oder auf der Arbeit kurz vorstellen.';

  @override
  String get onboardingCompanionChoose => 'Lernfreund wählen';

  @override
  String get onboardingCompanionSkip => 'Jetzt nicht';

  @override
  String get onboardingCompanionEyebrow => 'Dein Lernfreund';

  @override
  String get onboardingCompanionPrompt =>
      'Wähle Taego oder Joy. Beide helfen dir, und du kannst dich auch später entscheiden.';

  @override
  String get onboardingCompanionSelectedTiger => 'Taego kommt mit.';

  @override
  String get onboardingCompanionSelectedMagpie => 'Joy kommt mit.';

  @override
  String get onboardingCompanionSelectionBody =>
      'Im Profil kannst du das später ändern.';

  @override
  String get onboardingCompanionContinue => 'Mit Begleitung weiter zu Heute';

  @override
  String get onboardingCompanionChange => 'Anders wählen';

  @override
  String get firstVoiceStamp => 'ERSTE\nSTIMME';

  @override
  String get firstVoiceTitle => 'Du hast dein erstes Koreanisch verstanden.';

  @override
  String get firstVoiceBody =>
      'Du hast einen koreanischen Ausdruck verstanden und kannst ihn in der Szene brauchen.';

  @override
  String get firstVoicePhraseBody =>
      'ein Satz, den du jetzt hören und erwidern kannst.';

  @override
  String firstVoiceSceneSummary(int completed, int total) {
    return '$completed von $total Aufgaben abgeschlossen';
  }

  @override
  String get firstVoiceCanDo => 'Ich kann jemanden freundlich begrüßen.';

  @override
  String get firstVoiceCanDoBody => 'Dein A1-Weg beginnt mit dieser Szene.';

  @override
  String get firstVoiceCompanionTitle => 'Möchtest du eine Lernbegleitung?';

  @override
  String get firstVoiceCompanionBody =>
      'Taego oder Joy feiert mit und erklärt Hinweise. Die Wahl kannst du auch später treffen.';

  @override
  String get firstVoiceSkip => 'Direkt zu Heute';

  @override
  String get missionContextLabel => 'Aktuelle Mission';

  @override
  String get courseMissionPath => 'Dein Missionsweg';

  @override
  String get courseMissionDetails => 'Missionsdetails';

  @override
  String get courseMissionCheck => 'Verständnis prüfen';

  @override
  String missionContextStep(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String get onboardingLevelA1 => 'Anfänger';

  @override
  String get onboardingLevelA2 => 'Grundkenntnisse';

  @override
  String get onboardingLevelB1 => 'Mittelstufe';

  @override
  String get onboardingLevelB2 => 'Fortgeschritten';

  @override
  String get onboardingLevelC1 => 'Kompetent';

  @override
  String get onboardingLevelC2 => 'Expertenniveau';

  @override
  String get onboardingExampleA1Trans => 'Hallo / Guten Tag.';

  @override
  String get onboardingExampleA2Trans => 'Einen Americano, bitte.';

  @override
  String get onboardingExampleB1Trans =>
      'Gestern habe ich mit einem Freund einen Film gesehen.';

  @override
  String get onboardingExampleB2Trans =>
      'Das Meeting zieht sich, ich komme wohl etwas später.';

  @override
  String get onboardingExampleC1Trans =>
      'Ich erkläre bestätigte Fakten und unsere jetzige Deutung getrennt.';

  @override
  String get onboardingExampleC2Trans =>
      'Wer Schweigen als Zustimmung wertet, kann schon durch den Rahmen einer Frage Beteiligung einschränken.';

  @override
  String get onboardingLevelA1Can => 'Du kennst vielleicht ein paar Wörter.';

  @override
  String get onboardingLevelA1Learn =>
      'Hangeul lesen und schreiben, dich vorstellen, Zahlen.';

  @override
  String get onboardingLevelA2Can =>
      'Du liest Hangeul und kennst einfache Begrüßungen.';

  @override
  String get onboardingLevelA2Learn =>
      'Bestellen, einkaufen, nach dem Weg fragen, die Höflichkeitsform -요.';

  @override
  String get onboardingLevelB1Can =>
      'Du führst einfache Gespräche über den Alltag.';

  @override
  String get onboardingLevelB1Learn =>
      'Erzählen, Meinung äußern, Sätze verbinden, Vergangenheit.';

  @override
  String get onboardingLevelB2Can => 'Du sprichst flüssig über Alltagsthemen.';

  @override
  String get onboardingLevelB2Learn =>
      'Beruf und Nachrichten, Nuancen, Redewendungen, Höflichkeitsformen.';

  @override
  String get onboardingLevelC1Can =>
      'Du kannst schwierige Themen besprechen und sagen, wie sicher du dir bist.';

  @override
  String get onboardingLevelC1Learn =>
      'Belege, Unsicherheit, inklusive Systeme, öffentliche Erklärungen.';

  @override
  String get onboardingLevelC2Can =>
      'Du kannst Annahmen, Frage-Rahmen und Behördensprache auseinandernehmen.';

  @override
  String get onboardingLevelC2Learn =>
      'Diskurs, Deutung, Technikethik, verantwortliche Entscheidungen.';

  @override
  String get homeHeroGreetingMorning => 'Guten Morgen!';

  @override
  String get homeHeroGreetingAfternoon => 'Hallo!';

  @override
  String get homeHeroGreetingEvening => 'Guten Abend!';

  @override
  String get homeTigerBubbleStart => 'Lust auf 5 Minuten Koreanisch?';

  @override
  String get homeTigerBubbleStreak => 'Dein Streak hält! Weiter so';

  @override
  String get homeTigerBubbleResume => 'Willkommen zurück!';

  @override
  String get homeHeroActionContinue => 'Weiterlernen';

  @override
  String get homeHeroActionStart => 'Neues Paket';

  @override
  String get homeShieldLabel => 'Schild';

  @override
  String get homePathSection => 'Dein Pfad';

  @override
  String get homePathLocked => 'Verschlossen';

  @override
  String get homePathCurrent => 'Jetzt';

  @override
  String get homeLearnNowCta => 'Jetzt lernen';

  @override
  String get homeTigerBubbleResumeSub => '5 Minuten reichen schon!';

  @override
  String get homePathDone => 'Erledigt';

  @override
  String get scenariosListTitle => 'Szenarien';

  @override
  String scenariosCardMeta(int xp) {
    return '5 bis 7 Minuten · +$xp XP';
  }

  @override
  String scenariosLevelBadge(Object level) {
    return 'Stufe $level';
  }

  @override
  String get scenariosEmpty => 'Bald verfügbar 🚧';

  @override
  String get scenariosEmptyTitle => 'Bald verfügbar';

  @override
  String get scenariosEmptyBody => 'Neue Szenarien folgen bald.';

  @override
  String get scenariosLoadFailedTitle => 'Hm, da ist etwas schiefgelaufen';

  @override
  String get statsFirstEntryTitle => 'Dein Fortschritt beginnt hier';

  @override
  String get statsFirstEntryBody =>
      'Schließ ein Szenario ab. Danach siehst du deinen Fortschritt hier.';

  @override
  String get statsFirstEntryCta => 'Erstes Szenario starten';

  @override
  String get settingsOfflineTitle => 'Keine Verbindung';

  @override
  String get settingsOfflineBody =>
      'Cloud-Sync braucht eine aktive Internetverbindung. Du kannst es später erneut versuchen.';

  @override
  String get vocabDueEmptyTitle => 'Heute alles erledigt!';

  @override
  String get vocabDueEmptyBody =>
      'Du hast deine fälligen Karten geschafft. Komm morgen wieder oder lerne neue Wörter.';

  @override
  String get moduleScenariosTitle => 'Szenarien';

  @override
  String get moduleScenariosDesc =>
      'Übe Alltagssituationen: Café, Flughafen, Vorstellung …';

  @override
  String get scenarioIntroTitle => 'Einleitung';

  @override
  String get scenarioVocabTitle => 'Wortschatz';

  @override
  String get scenarioGrammarTitle => 'Grammatik';

  @override
  String get scenarioQuestsTitle => 'Mini-Spiele';

  @override
  String scenarioQuestProgress(int current, int total) {
    return '$current von $total';
  }

  @override
  String get scenarioCulturalNote => 'Kulturnotiz';

  @override
  String get scenarioCultureInSceneTitle => 'Kultur in dieser Szene';

  @override
  String get scenarioCultureInSceneBody =>
      'Entdecke die Kulturbegriffe, die dir in diesem Gespräch begegnet sind.';

  @override
  String get scenarioCultureTigerReaction =>
      'Taego bewahrt diesen Kulturhinweis ruhig für dich auf.';

  @override
  String get scenarioCultureMagpieReaction =>
      'Joy hat ein kulturelles Detail entdeckt und bringt dir die Neuigkeit.';

  @override
  String get scenarioCultureTransferTitle =>
      'Gleiche Absicht, andere Beziehung';

  @override
  String get scenarioCultureTransferBody =>
      'Übe mit dem Hahoe-Gelehrten, wie sich dieselbe Bitte bei einem Freund, einem Elternteil oder im Kollegenkreis verändert.';

  @override
  String get scenarioCultureTransferAction => 'Tonfall üben';

  @override
  String get cultureStoriesTitle => 'Kulturgeschichten';

  @override
  String get cultureStoriesBody =>
      'Kulturelles aus deinen abgeschlossenen Alltagsszenen wird hier gesammelt.';

  @override
  String get cultureStoriesEmptyTitle => 'Noch keine Kulturgeschichte';

  @override
  String get cultureStoriesEmptyBody =>
      'Wenn du eine Szene mit einem Kulturbegriff abschließt, erscheint er hier.';

  @override
  String get cultureStoriesHanokBody =>
      'Sammle Kulturbegriffe aus deinen abgeschlossenen Szenen.';

  @override
  String get scenarioStartBtn => 'Los geht\'s!';

  @override
  String get scenarioNextBtn => 'Weiter';

  @override
  String get scenarioCompleteBtn => 'Abschließen';

  @override
  String get scenarioResultReturnBtn => 'Zurück zu meinem Weg';

  @override
  String get scenarioSavedEyebrow => 'DEINE SZENE IST GESPEICHERT';

  @override
  String get scenarioSavedTitle => 'Du kannst jetzt zum Hanok zurück.';

  @override
  String get scenarioSavedPhrase => 'Ein Satz für deine nächste Szene';

  @override
  String get scenarioSavedStructure => 'Struktur für diese Szene';

  @override
  String get scenarioSavedEmpty =>
      'Deine Übung ist gespeichert und steht für die Wiederholung bereit.';

  @override
  String get scenarioSavedReturnHanok => 'Zurück zum Hanok';

  @override
  String get scenarioSavedRepeat => 'Diese Szene noch einmal üben';

  @override
  String get scenarioResultSaving =>
      'Diese abgeschlossene Szene wird gespeichert…';

  @override
  String get scenarioResultSavingTitle => 'Deine Szene wird gespeichert';

  @override
  String get scenarioResultSavingAction => 'Speichern …';

  @override
  String get scenarioResultSaveErrorTitle =>
      'Deine Szene ist noch nicht gespeichert';

  @override
  String get scenarioResultSaveRetry => 'Speichern erneut versuchen';

  @override
  String get scenarioStructureChangedTitle => 'Dein Hanok hat sich verändert.';

  @override
  String scenarioStructureChangedBody(String stage) {
    return 'Neue Struktur: $stage';
  }

  @override
  String get scenarioStructureUnchangedTitle =>
      'Dein Hanok behält seine aktuelle Struktur.';

  @override
  String get scenarioStructureUnchangedBody =>
      'Dieser Checkpoint hat noch keine neue Struktur freigeschaltet.';

  @override
  String get scenarioStructureUnavailableTitle => 'Die Struktur deines Hanoks';

  @override
  String get scenarioStructureUnavailableBody =>
      'Öffne dein Hanok, um den aktuell bestätigten Bau zu sehen.';

  @override
  String get scenarioCanDoVerifiedTitle => 'Das kannst du jetzt.';

  @override
  String get scenarioCanDoVerifiedBody =>
      'Der Checkpoint dieser Szene wurde selbstständig gespeichert.';

  @override
  String get scenarioCanDoReviewTitle => 'Noch nicht sicher.';

  @override
  String get scenarioCanDoReviewBody =>
      'Dieser Checkpoint wurde gespeichert, liegt aber unter der bestätigten Schwelle dieser Mission. Übe die Szene noch einmal.';

  @override
  String get scenarioCanDoPracticeTitle => 'Übung gespeichert.';

  @override
  String get scenarioCanDoPracticeBody =>
      'Diese Szene ist als Übung gespeichert und verändert deinen Lernpfad-Schritt nicht.';

  @override
  String scenarioXpEarned(int xp) {
    return '+$xp XP';
  }

  @override
  String scenarioStarsLabel(int stars) {
    return '$stars von 3 Sternen';
  }

  @override
  String get scenarioRecapTitle => 'Das hast du gelernt';

  @override
  String scenarioRecapWordsLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter geübt',
      one: '1 Wort geübt',
    );
    return '$_temp0';
  }

  @override
  String scenarioRecapAccuracyLine(int passed, int total) {
    return '$passed von $total Quests im ersten Versuch';
  }

  @override
  String scenarioRecapGrammarLine(String pattern) {
    return 'Grammatik-Fokus: $pattern';
  }

  @override
  String get scenarioNextRecommendedTitle => 'Als Nächstes empfohlen';

  @override
  String get scenarioNextRecommendedCta => 'Öffnen';

  @override
  String scenarioNextRecommendedAllDone(String level) {
    return 'Alle $level-Szenarien abgeschlossen.';
  }

  @override
  String get questCorrect => 'Richtig!';

  @override
  String get questWrong => 'Nicht ganz';

  @override
  String get questNext => 'Weiter';

  @override
  String get questRetry => 'Nochmal';

  @override
  String get questAnswerSelected => 'Ausgewählt';

  @override
  String get questAnswerRevealed => 'Die richtige Antwort wird angezeigt.';

  @override
  String get questTryAgainHint => 'Fast. Versuch es noch einmal.';

  @override
  String get questViewResult => 'Ergebnis ansehen';

  @override
  String get questDontKnowYet => 'Weiß ich noch nicht';

  @override
  String get questListeningQuestion => 'Was bedeutet dieser Satz?';

  @override
  String get questTypeListening => 'Hören';

  @override
  String get questTypeTranslation => 'Übersetzen';

  @override
  String get questTypeCloze => 'Lücke füllen';

  @override
  String get questTypeParticle => 'Partikel wählen';

  @override
  String get questTypeBatchim => 'Batchim ergänzen';

  @override
  String get questTypeSentence => 'Satz bauen';

  @override
  String get questTypeDictation => 'Diktat';

  @override
  String get questTypeWriting => 'Schreiben';

  @override
  String get diktatUseWordBlocks =>
      'Keine koreanische Tastatur? Wortblöcke verwenden';

  @override
  String get diktatUseKeyboard => 'Mit der Tastatur schreiben';

  @override
  String get particlePopHint => 'Wähle die richtige Partikel für den Satz.';

  @override
  String get particlePopExplanation =>
      'Nach Konsonant: 은/이/을 · Nach Vokal: 는/가/를';

  @override
  String get settingsUserLevel => 'Mein Level';

  @override
  String get settingsUserLevelChange => 'Level ändern';

  @override
  String get statsXpTitle => 'Lernpunkte (XP)';

  @override
  String get statsXp => 'XP';

  @override
  String statsLevelLabel(int n) {
    return 'Level $n';
  }

  @override
  String statsToNextLevel(int n, int next) {
    return '$n XP bis Level $next';
  }

  @override
  String get statsScenariosCompleted => 'Szenarien geschafft';

  @override
  String get statsBadgesTitle => 'Auszeichnungen';

  @override
  String get statsNoBadges =>
      'Noch keine. Schließ ein Szenario ab und hol dir die erste! 🚀';

  @override
  String statsWeekDaySemantics(String weekday, String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'todayCompleted': 'heute, geschafft',
      'today': 'heute',
      'completed': 'geschafft',
      'pending': 'noch offen',
      'other': 'noch offen',
    });
    return '$weekday: $_temp0';
  }

  @override
  String get homeRecommended => 'Heute empfohlen';

  @override
  String get homeAllDone => 'Alle Szenarien geschafft!';

  @override
  String get homeNoScenario => 'Bald gibt es Szenarien für dein Level';

  @override
  String get homeGreetingLearn => 'Übe Koreanisch für echte Alltagssituationen';

  @override
  String get homeTodaySection => 'Heute';

  @override
  String get missionHeroCtaStart => 'Los geht\'s';

  @override
  String get missionHeroCtaContinue => 'Weitermachen';

  @override
  String missionHeroCourseMeta(int n, int total) {
    return 'Mission $n von $total';
  }

  @override
  String missionHeroPackMeta(Object level) {
    return 'Wortschatz-Paket · Level $level';
  }

  @override
  String missionHeroReviewTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Wörter wiederholen',
      one: '1 Wort wiederholen',
    );
    return '$_temp0';
  }

  @override
  String get missionHeroReviewMeta => 'Heutige Wiederholung';

  @override
  String missionHeroScenarioMeta(Object level) {
    return 'Szenario · Level $level';
  }

  @override
  String get missionHeroAllDoneTitle => 'Für heute geschafft';

  @override
  String get missionHeroAllDoneBody =>
      'Für heute bist du fertig. Morgen gibt es neue Missionen.';

  @override
  String get missionHeroAnotherRound => 'Noch eine Runde';

  @override
  String missionHeroSemantics(Object title, Object level) {
    return 'Nächste Mission: $title, Level $level';
  }

  @override
  String get settingsThemeTitle => 'Erscheinungsbild';

  @override
  String get settingsThemeSystem => 'Systemvorgabe';

  @override
  String get settingsThemeLight => 'Hell';

  @override
  String get settingsThemeDark => 'Dunkel';

  @override
  String get dailyCharTitle => 'Buchstabe des Tages';

  @override
  String get dailyCharSubtitle => 'Strichfolge ansehen';

  @override
  String get dailyCharFallbackSubtitle => 'Buchstaben des Tages ansehen';

  @override
  String get dailyCharGuideHint =>
      'Fertig wird nach der vollständigen Strichfolge freigeschaltet.';

  @override
  String get dailyCharDoneToday => 'Heute geschafft ✓';

  @override
  String get dailyCharFinish => 'Fertig';

  @override
  String dailyCharStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage gesamt',
      one: '1 Tag gesamt',
    );
    return '$_temp0';
  }

  @override
  String get dailyCharGreatJob => 'Super!';

  @override
  String get vocabModeFavorites => 'Gemerkt';

  @override
  String vocabFavoritesBadge(int n) {
    return '$n';
  }

  @override
  String get vocabHearExample => 'Beispiel hören';

  @override
  String get vocabSlowHint => 'Lang drücken: langsam';

  @override
  String get vocabEmptyFavorites =>
      'Noch nichts gemerkt\nTippe auf das Lesezeichen, um Wörter zu speichern.';

  @override
  String get listeningTitle => 'Hören';

  @override
  String get listeningHubEyebrow => 'HÖREN';

  @override
  String get listeningSubtitle => 'Hör ein Szenario in natürlichem Tempo';

  @override
  String get listeningSelectScenario => 'Szenario wählen';

  @override
  String get listeningSpeedLabel => 'Tempo';

  @override
  String get listeningSubtitleLabel => 'Untertitel';

  @override
  String get listeningSubtitleKo => 'Koreanisch';

  @override
  String get listeningSubtitleNative => 'Übersetzung';

  @override
  String get listeningSubtitleBoth => 'Beides';

  @override
  String get listeningSubtitleOff => 'Aus';

  @override
  String get listeningReplay => 'Wiederholen';

  @override
  String get listeningDialogueStart => 'Dialog anhören';

  @override
  String get listeningSceneIntro => 'Szene';

  @override
  String get listeningParticipants => 'Sprechende';

  @override
  String listeningLineCount(int n) {
    return '$n Zeilen';
  }

  @override
  String get listeningPause => 'Pause';

  @override
  String get listeningResume => 'Weiterhören';

  @override
  String get listeningShowTranslation => 'Übersetzung zeigen';

  @override
  String get listeningHideTranslation => 'Übersetzung ausblenden';

  @override
  String get listeningNarrator => 'Erzählstimme';

  @override
  String get listeningSpeakerYou => 'Du';

  @override
  String get scenarioAssignedRole => 'Deine Rolle in dieser Szene';

  @override
  String get listeningReviewTitle => 'Zeile für Zeile wiederholen';

  @override
  String get listeningReviewBody =>
      'Hör einzelne Zeilen erneut und öffne die Übersetzung nur bei Bedarf.';

  @override
  String get listeningReviewCta => 'Zeile für Zeile wiederholen';

  @override
  String get listeningBackToScroll => 'Zurück zum Dialog';

  @override
  String get listeningNextStory => 'Nächste Geschichte';

  @override
  String get listeningTtsFailedTitle =>
      'Diese Zeile konnte nicht abgespielt werden.';

  @override
  String get listeningTtsFailedBody =>
      'Versuch es erneut oder lerne mit dem koreanischen Text weiter.';

  @override
  String get listeningRetry => 'Erneut versuchen';

  @override
  String get listeningGotIt => 'Verstanden';

  @override
  String get listeningPrev => 'Zurück';

  @override
  String get listeningNext => 'Weiter';

  @override
  String listeningProgress(int i, int n) {
    return '$i/$n';
  }

  @override
  String get listeningCompleteTitle => 'Geschafft!';

  @override
  String listeningCompleteBody(int n, int xp) {
    return '$n Zeilen gehört · +$xp XP';
  }

  @override
  String listeningCompleteReplayBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Zeilen gehört · Belohnung bereits erhalten',
      one: '1 Zeile gehört · Belohnung bereits erhalten',
    );
    return '$_temp0';
  }

  @override
  String get listeningPickFirst => 'Tippe ein Fach an, um zu starten.';

  @override
  String get listeningEmptyTitle => 'Noch keine Szenarien';

  @override
  String get listeningEmptyBody =>
      'Sobald Szenarien verfügbar sind, kannst du sie hier anhören.';

  @override
  String listeningLevelDrawer(String level, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Level $level, $count Szenarien',
      one: 'Level $level, 1 Szenario',
      zero: 'Level $level, noch nicht bestückt',
    );
    return '$_temp0';
  }

  @override
  String get listeningShelfEmpty => 'noch nicht bestückt';

  @override
  String listeningShelfScenarioCount(int n) {
    return '$n Szenarien';
  }

  @override
  String listeningShelfCardSemantics(String label, int done, int total) {
    return '$label, $done von $total gehört';
  }

  @override
  String get listeningShelfA1Transit => 'Einsteigen & aussteigen';

  @override
  String get listeningShelfA1Arrival => 'Taxi, Flughafen & Unterkunft';

  @override
  String get listeningShelfA1Counter => 'Läden & Schalter';

  @override
  String get listeningShelfA1Cafe => 'Café & Imbiss';

  @override
  String get listeningShelfA1Home => 'Zuhause & Haustür';

  @override
  String get listeningShelfA1Greeting => 'Begrüßung & Anrede';

  @override
  String get listeningShelfA1Repair => 'Ich hab\'s nicht verstanden';

  @override
  String get listeningShelfA1Health => 'Apotheke, Wetter & Sicherheit';

  @override
  String get listeningShelfA1Family => 'Erster Besuch bei der Partnerfamilie';

  @override
  String get listeningShelfA1Numbers => 'Zahlen & Uhrzeit hören';

  @override
  String get listeningShelfA1Phone => 'Anrufe & Nachrichten';

  @override
  String get listeningShelfA1Wayfinding => 'Wege & Schilder';

  @override
  String get listeningShelfA2Travel => 'Unterwegs, Unterkunft & Fundsachen';

  @override
  String get listeningShelfA2Bank => 'Bank, Mobilfunk & Gebühren';

  @override
  String get listeningShelfA2Shopping => 'Kaufen & abrechnen';

  @override
  String get listeningShelfA2Cafe => 'Café & Restaurant';

  @override
  String get listeningShelfA2Body => 'Körper, Arzt & Sport';

  @override
  String get listeningShelfA2Neighbourhood => 'Wohnanlage & Nachbarn';

  @override
  String get listeningShelfA2Work => 'Erste Schritte im Job';

  @override
  String get listeningShelfA2Plans => 'Verabredungen & Kontakt';

  @override
  String get listeningShelfA2Family => 'Partnerfamilie & Feiertage';

  @override
  String get listeningShelfA2Delivery => 'Lieferung & Annahme';

  @override
  String get listeningShelfA2Enrolment => 'Anmeldung & Unterricht';

  @override
  String get listeningShelfA2Booking => 'Buchen & Umbuchen';

  @override
  String get listeningShelfB1Repairs => 'Reparaturen & Mängel';

  @override
  String get listeningShelfB1Refund => 'Rückerstattung & Garantie';

  @override
  String get listeningShelfB1Receipts => 'Belege & Abrechnung';

  @override
  String get listeningShelfB1Delay => 'Terminänderung & Verspätung';

  @override
  String get listeningShelfB1Paperwork => 'Unterlagen & Vollmacht';

  @override
  String get listeningShelfB1Team => 'Team & Übergabe';

  @override
  String get listeningShelfB1Neighbours => 'Nachbarn & Gemeinschaftsräume';

  @override
  String get listeningShelfB1Feelings => 'Gefühle & Beziehung';

  @override
  String get listeningShelfB1Family => 'Nähe & Distanz in der Partnerfamilie';

  @override
  String get listeningShelfB1Insurance => 'Behandlung & Versicherung';

  @override
  String get listeningShelfB1Incident => 'Unfälle & Anzeigen';

  @override
  String get listeningShelfB1Cancellation => 'Kündigen & Umziehen';

  @override
  String get listeningShelfB2Meetings => 'Besprechungen leiten';

  @override
  String get listeningShelfB2Evidence => 'Belege & Zahlen';

  @override
  String get listeningShelfB2Negotiation => 'Verhandeln & Bedingungen';

  @override
  String get listeningShelfB2Contracts => 'Verträge & Unterschrift';

  @override
  String get listeningShelfB2Notices => 'Formelle Schreiben & Widerspruch';

  @override
  String get listeningShelfB2Escalation => 'Eskalation unterwegs';

  @override
  String get listeningShelfB2Medical => 'Medizin & Abrechnung';

  @override
  String get listeningShelfB2Public => 'Öffentlich sprechen & schreiben';

  @override
  String get listeningShelfB2Family => 'Grenzen in der Partnerfamilie';

  @override
  String get listeningShelfB2Hiring => 'Einstellung & Beurteilung';

  @override
  String get listeningShelfB2Authorities => 'Behörden & Genehmigungen';

  @override
  String get listeningShelfB2Privacy => 'Daten & Einwilligung';

  @override
  String get listeningShelfC1Briefing => 'Briefing & Rederecht';

  @override
  String get listeningShelfC1Uncertainty => 'Unsicherheit & Stichproben';

  @override
  String get listeningShelfC1Access => 'Zugriffsrechte & Fristen';

  @override
  String get listeningShelfC1InvisibleLabor =>
      'Unsichtbare Arbeit in der Familie';

  @override
  String get listeningShelfC1Conflict => 'Interessenkonflikt & Befangenheit';

  @override
  String get listeningShelfC1Policy => 'Auslegung & Ermessen';

  @override
  String get listeningShelfC1Consent => 'Aufklärung & Einwilligung';

  @override
  String get listeningShelfC1Critique => 'Kultur- & Kunstkritik';

  @override
  String get listeningShelfC1Mediation => 'Interkulturelle Vermittlung';

  @override
  String get listeningShelfC1Methodology => 'Methodik & Reproduzierbarkeit';

  @override
  String get listeningShelfC1Facework => 'Widerspruch ohne Gesichtsverlust';

  @override
  String get listeningShelfC1Attribution => 'Zitieren & Quellenverantwortung';

  @override
  String get listeningShelfC2Automation => 'Automatisierte Entscheidungen';

  @override
  String get listeningShelfC2Records => 'Lücken in der Aktenlage';

  @override
  String get listeningShelfC2Discourse => 'Vorannahmen im Diskurs';

  @override
  String get listeningShelfC2Authority => 'Grenzen & Widerruf von Vollmacht';

  @override
  String get listeningShelfC2Impact => 'Ungleiche Auswirkungen';

  @override
  String get listeningShelfC2Memory => 'Orte & Namen erinnern';

  @override
  String get listeningShelfC2Ethics => 'Forschungsethik & Einwilligung';

  @override
  String get listeningShelfC2History => 'Geschichtsschreibung & Versöhnung';

  @override
  String get listeningShelfC2Translation => 'Ästhetik & Unübersetzbarkeit';

  @override
  String get listeningShelfC2Limitation => 'Fristen & Verjährung';

  @override
  String get listeningShelfC2Jurisdiction => 'Zuständigkeit & Grenzen';

  @override
  String get listeningShelfC2Representation => 'Wer spricht für wen';

  @override
  String get listeningShelfSocialFriends => 'Freunde & Zocken';

  @override
  String get listeningShelfSocialDating => 'Dating & Beziehung';

  @override
  String get listeningShelfSocialFandom => 'Fandom & Videos';

  @override
  String get listeningShelfShortA1Transit => 'Bus & Bahn';

  @override
  String get listeningShelfShortA1Arrival => 'Ankunft';

  @override
  String get listeningShelfShortA1Counter => 'Läden & Schalter';

  @override
  String get listeningShelfShortA1Cafe => 'Café & Imbiss';

  @override
  String get listeningShelfShortA1Home => 'Zuhause';

  @override
  String get listeningShelfShortA1Greeting => 'Begrüßung';

  @override
  String get listeningShelfShortA1Repair => 'Nachfragen';

  @override
  String get listeningShelfShortA1Health => 'Apotheke';

  @override
  String get listeningShelfShortA1Family => 'Erster Besuch';

  @override
  String get listeningShelfShortA1Numbers => 'Zahlen & Uhrzeit';

  @override
  String get listeningShelfShortA1Phone => 'Anrufe';

  @override
  String get listeningShelfShortA1Wayfinding => 'Wege & Schilder';

  @override
  String get listeningShelfShortA2Travel => 'Unterwegs';

  @override
  String get listeningShelfShortA2Bank => 'Bank & Handy';

  @override
  String get listeningShelfShortA2Shopping => 'Einkauf';

  @override
  String get listeningShelfShortA2Cafe => 'Restaurant';

  @override
  String get listeningShelfShortA2Body => 'Arzt & Sport';

  @override
  String get listeningShelfShortA2Neighbourhood => 'Nachbarschaft';

  @override
  String get listeningShelfShortA2Work => 'Im Job';

  @override
  String get listeningShelfShortA2Plans => 'Verabredungen';

  @override
  String get listeningShelfShortA2Family => 'Feiertage';

  @override
  String get listeningShelfShortA2Delivery => 'Lieferung';

  @override
  String get listeningShelfShortA2Enrolment => 'Anmeldung';

  @override
  String get listeningShelfShortA2Booking => 'Buchungen';

  @override
  String get listeningShelfShortB1Repairs => 'Reparaturen';

  @override
  String get listeningShelfShortB1Refund => 'Garantie';

  @override
  String get listeningShelfShortB1Receipts => 'Belege';

  @override
  String get listeningShelfShortB1Delay => 'Verspätung';

  @override
  String get listeningShelfShortB1Paperwork => 'Unterlagen';

  @override
  String get listeningShelfShortB1Team => 'Übergabe';

  @override
  String get listeningShelfShortB1Neighbours => 'Nachbarn';

  @override
  String get listeningShelfShortB1Feelings => 'Gefühle';

  @override
  String get listeningShelfShortB1Family => 'Nähe & Distanz';

  @override
  String get listeningShelfShortB1Insurance => 'Versicherung';

  @override
  String get listeningShelfShortB1Incident => 'Unfälle';

  @override
  String get listeningShelfShortB1Cancellation => 'Kündigung';

  @override
  String get listeningShelfShortB2Meetings => 'Besprechungen';

  @override
  String get listeningShelfShortB2Evidence => 'Zahlen & Belege';

  @override
  String get listeningShelfShortB2Negotiation => 'Verhandlungen';

  @override
  String get listeningShelfShortB2Contracts => 'Verträge';

  @override
  String get listeningShelfShortB2Notices => 'Widerspruch';

  @override
  String get listeningShelfShortB2Escalation => 'Eskalation';

  @override
  String get listeningShelfShortB2Medical => 'Medizin';

  @override
  String get listeningShelfShortB2Public => 'Öffentlichkeit';

  @override
  String get listeningShelfShortB2Family => 'Grenzen';

  @override
  String get listeningShelfShortB2Hiring => 'Einstellung';

  @override
  String get listeningShelfShortB2Authorities => 'Behörden';

  @override
  String get listeningShelfShortB2Privacy => 'Datenschutz';

  @override
  String get listeningShelfShortC1Briefing => 'Rederecht';

  @override
  String get listeningShelfShortC1Uncertainty => 'Unsicherheit';

  @override
  String get listeningShelfShortC1Access => 'Zugriffsrechte';

  @override
  String get listeningShelfShortC1InvisibleLabor => 'Unsichtbare Arbeit';

  @override
  String get listeningShelfShortC1Conflict => 'Befangenheit';

  @override
  String get listeningShelfShortC1Policy => 'Auslegung';

  @override
  String get listeningShelfShortC1Consent => 'Einwilligung';

  @override
  String get listeningShelfShortC1Critique => 'Kunstkritik';

  @override
  String get listeningShelfShortC1Mediation => 'Vermittlung';

  @override
  String get listeningShelfShortC1Methodology => 'Methodik';

  @override
  String get listeningShelfShortC1Facework => 'Gesicht wahren';

  @override
  String get listeningShelfShortC1Attribution => 'Zitate & Quellen';

  @override
  String get listeningShelfShortC2Automation => 'Automatisierung';

  @override
  String get listeningShelfShortC2Records => 'Aktenlücken';

  @override
  String get listeningShelfShortC2Discourse => 'Vorannahmen';

  @override
  String get listeningShelfShortC2Authority => 'Vollmacht';

  @override
  String get listeningShelfShortC2Impact => 'Auswirkungen';

  @override
  String get listeningShelfShortC2Memory => 'Erinnerung';

  @override
  String get listeningShelfShortC2Ethics => 'Forschungsethik';

  @override
  String get listeningShelfShortC2History => 'Versöhnung';

  @override
  String get listeningShelfShortC2Translation => 'Ästhetik';

  @override
  String get listeningShelfShortC2Limitation => 'Verjährung';

  @override
  String get listeningShelfShortC2Jurisdiction => 'Zuständigkeit';

  @override
  String get listeningShelfShortC2Representation => 'Repräsentation';

  @override
  String get listeningShelfShortSocialFriends => 'Freunde';

  @override
  String get listeningShelfShortSocialDating => 'Dating';

  @override
  String get listeningShelfShortSocialFandom => 'Fandom';

  @override
  String get kkeunmariTitle => 'Wortkette';

  @override
  String get kkeunmariEmptyBody =>
      'Für dieses Spiel sind gerade keine Wörter vorbereitet.';

  @override
  String get kkeunmariSubtitle => 'Letzte Silbe → nächstes Wort';

  @override
  String get kkeunmariYourTurn => 'Du bist dran';

  @override
  String get kkeunmariTigerTurn => 'Tiger denkt …';

  @override
  String kkeunmariStartHint(Object syl) {
    return 'Beginne mit »$syl«';
  }

  @override
  String get kkeunmariInputHint => 'Wort auf Koreanisch …';

  @override
  String get kkeunmariSubmit => 'Senden';

  @override
  String get kkeunmariDictionaryChecking => 'Wörterbuch wird geprüft…';

  @override
  String get kkeunmariNotDictionaryWord =>
      'Dieses Wort ist kein gültiges Wörterbuch-Stichwort für das Spiel.';

  @override
  String get kkeunmariDictionaryUnavailable =>
      'Das Online-Wörterbuch ist gerade nicht erreichbar. Deine Zeit bleibt stehen. Versuche ein anderes Wort oder sende dieses noch einmal.';

  @override
  String get kkeunmariNotInPool =>
      'Das kenne ich noch nicht. Versuch ein anderes Wort. 🐯';

  @override
  String get kkeunmariNotKorean => 'Nur Hangul-Wörter, bitte';

  @override
  String kkeunmariWrongStart(Object syl) {
    return 'Muss mit »$syl« anfangen';
  }

  @override
  String get kkeunmariAlreadyUsed => 'Bereits genutzt';

  @override
  String get kkeunmariTimeUp => 'Zeit abgelaufen!';

  @override
  String get kkeunmariDeadEnd => '한방단어 (Sackgasse): Die Kette endet hier.';

  @override
  String kkeunmariChainLength(int n) {
    return 'Kette: $n';
  }

  @override
  String kkeunmariFinalScore(int xp) {
    return '+$xp XP';
  }

  @override
  String get kkeunmariPlayAgain => 'Nochmal';

  @override
  String get kkeunmariBackHome => 'Startseite';

  @override
  String kkeunmariTimerSeconds(int n) {
    return '${n}s';
  }

  @override
  String get kkeunmariResultTitle => 'Spiel vorbei';

  @override
  String kkeunmariResultBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Wörter',
      one: '1 Wort',
    );
    return 'Du hast $_temp0 verkettet.';
  }

  @override
  String get gameKkeunmariTitle => 'Wortkette';

  @override
  String get gameKkeunmariDesc => 'Letzte Silbe → nächstes Wort';

  @override
  String get vocabMasteryFresh => 'Neu';

  @override
  String get vocabMasteryLearning => 'Im Aufbau';

  @override
  String get vocabMasteryReviewDue => 'Fällig';

  @override
  String get vocabMasteryStrong => 'Gefestigt';

  @override
  String get scenariosPathTitle => 'Dein Pfad';

  @override
  String scenariosPathProgress(int done, int total) {
    return '$done/$total verfügbar';
  }

  @override
  String get scenariosPathNextLabel => 'Als Nächstes';

  @override
  String get scenariosPathStartCta => 'Starten';

  @override
  String get scenariosPathAllDone => 'Alle Szenarien abgeschlossen';

  @override
  String scenariosPathLevelProgress(Object level, int done, int total) {
    return '$level: $done/$total ★';
  }

  @override
  String get shareTooltip => 'Teilen';

  @override
  String get shareTitle => 'Paket teilen';

  @override
  String get shareGenerating => 'Code wird erstellt …';

  @override
  String get shareCodeLabel => 'Freundes-Code';

  @override
  String get shareCopyCode => 'Code kopieren';

  @override
  String get shareCodeCopied => 'Code kopiert';

  @override
  String get shareViaApp => 'Über App teilen';

  @override
  String get shareExpiryNote => 'Code gilt 30 Tage.';

  @override
  String get shareError => 'Teilen fehlgeschlagen. Bist du online?';

  @override
  String get shareEmpty => 'Dieser Paket hat keine Wörter.';

  @override
  String sharePackBody(Object name, int count, Object code) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter',
      one: '1 Wort',
    );
    return 'Ich teile mit dir das Vokabel-Paket „$name“ ($_temp0) aus Hangul Sori! Gib in der App den Code $code ein, um es zu importieren. hangul-sori.com';
  }

  @override
  String get redeemTooltip => 'Mit Code importieren';

  @override
  String get redeemTitle => 'Paket importieren';

  @override
  String get redeemHint => '6-stelligen Code eingeben';

  @override
  String get redeemAction => 'Importieren';

  @override
  String get redeemLoading => 'Paket wird importiert …';

  @override
  String redeemSuccess(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter',
      one: '1 Wort',
    );
    return '„$name“ importiert ($_temp0)';
  }

  @override
  String get redeemNotFound => 'Code nicht gefunden.';

  @override
  String get redeemExpired => 'Dieser Code ist abgelaufen.';

  @override
  String get redeemError => 'Import fehlgeschlagen. Bist du online?';

  @override
  String get createWordbookCta => 'Eigene Wortliste';

  @override
  String get createWordbookTitle => 'Neue Wortliste';

  @override
  String get createWordbookHint => 'Gib deiner Wortliste einen Namen.';

  @override
  String get wbEditTooltip => 'Bearbeiten';

  @override
  String get wbEditTitle => 'Wortliste bearbeiten';

  @override
  String get wbAddWord => 'Wort hinzufügen';

  @override
  String get wbEditWordTitle => 'Wort bearbeiten';

  @override
  String get wbEmptyTitle => 'Noch keine Wörter';

  @override
  String get wbEmptyBody =>
      'Füge dein erstes Wort hinzu oder lass die Übersetzung automatisch ausfüllen.';

  @override
  String get wbFieldKorean => 'Koreanisch';

  @override
  String get wbFieldMeaning => 'Bedeutung';

  @override
  String get wbFieldExample => 'Beispielsatz (optional)';

  @override
  String get wbAutoFill => 'Automatisch ausfüllen';

  @override
  String get wbAutoFillRunning => 'Suche Übersetzung …';

  @override
  String get wbAutoFillOffline =>
      'Automatisches Ausfüllen ist gerade nicht möglich. Bitte trag die Übersetzung selbst ein.';

  @override
  String get wbSaveWord => 'Speichern';

  @override
  String get wbNeedKorean => 'Bitte ein koreanisches Wort eingeben.';

  @override
  String get wbDeleteWordTitle => 'Wort löschen?';

  @override
  String get wbDeleteWordBody => 'Dieses Wort wird aus der Liste entfernt.';

  @override
  String get wbRenameTitle => 'Umbenennen';

  @override
  String get wbRenameLabel => 'Name';

  @override
  String get wbStudyCards => 'Karten lernen';

  @override
  String get wbQuiz => 'Quiz';

  @override
  String get quizNeedMore => 'Mindestens 4 Wörter mit Bedeutung nötig.';

  @override
  String get quizQuestion => 'Was bedeutet dieses Wort?';

  @override
  String quizScore(int correct, int total) {
    return '$correct / $total richtig';
  }

  @override
  String get quizResultTitle => 'Quiz beendet';

  @override
  String get quizResultBody =>
      'Gut gemacht! Wiederhole die Liste, um dich zu verbessern.';

  @override
  String get quizAgain => 'Nochmal';

  @override
  String get gameNewBest => 'Neuer Rekord!';

  @override
  String gameBestAccuracy(int percent) {
    return 'Beste Genauigkeit: $percent%';
  }

  @override
  String gameBestTries(int count) {
    return 'Rekord: $count Versuche';
  }

  @override
  String get clozeTitle => 'Lückentext';

  @override
  String get clozeDesc => 'Das fehlende Wort im Satz';

  @override
  String get clozeInstruction =>
      'Ergänze den Satz, den du hörst. Du kannst das fehlende Wort auch mithilfe der Übersetzung wählen.';

  @override
  String get courseClozeMeaningInstruction =>
      'Wähle das fehlende Wort, das zur Übersetzung passt.';

  @override
  String get courseUnitWordGameScope =>
      'Diese Spiele verwenden die Wörter dieser Einheit. In der Spielhalle können Wortketten und Kreuzworträtsel auch Wörter aus früheren Einheiten enthalten.';

  @override
  String get clozeEmptyBody =>
      'Für dieses Level gibt es noch keine Sätze. Wähle ein anderes Level.';

  @override
  String get clozeLevelLabel => 'Lernstufe';

  @override
  String get clozeLevelAll => 'Alle';

  @override
  String get clozeGroupAll => 'Alle Themen';

  @override
  String get clozeGroupEverydayHome => 'Alltag & Zuhause';

  @override
  String get clozeGroupEverydayHomeDescription =>
      'Alltag, Einkaufen, Essen, Wohnen, Geld und Termine';

  @override
  String get clozeGroupPeopleRelationships => 'Menschen & Beziehungen';

  @override
  String get clozeGroupPeopleRelationshipsDescription =>
      'Familie, Beziehungen, Gefühle und höfliche Kommunikation';

  @override
  String get clozeGroupTravelServices => 'Reisen & Service';

  @override
  String get clozeGroupTravelServicesDescription =>
      'Reisen, Verkehr und praktische Service-Situationen';

  @override
  String get clozeGroupWorkEducation => 'Arbeit & Bildung';

  @override
  String get clozeGroupWorkEducationDescription =>
      'Beruf, Schule, Studium und Zusammenarbeit';

  @override
  String get clozeGroupLanguageMedia => 'Sprache & Medien';

  @override
  String get clozeGroupLanguageMediaDescription =>
      'Sprachgebrauch, Perspektiven, Lesen und Medien';

  @override
  String get clozeGroupSocietyInstitutions => 'Gesellschaft & Institutionen';

  @override
  String get clozeGroupSocietyInstitutionsDescription =>
      'Gesellschaftliche Fragen, Regeln, Teilhabe und öffentliche Institutionen';

  @override
  String get clozeGroupTechnologyScience => 'Technik & Wissenschaft';

  @override
  String get clozeGroupTechnologyScienceDescription =>
      'Technik, Forschung, Belege und verantwortungsvolle Entscheidungen';

  @override
  String get clozeGroupHealthNatureLeisure => 'Gesundheit, Natur & Freizeit';

  @override
  String get clozeGroupHealthNatureLeisureDescription =>
      'Körper, Gesundheit, Natur, Sicherheit und Freizeit';

  @override
  String get clozeGroupFilterLabel => 'Themenbereich';

  @override
  String get clozeGroupEmptyBody =>
      'Für diese Kombination gibt es keine Sätze. Wähle alle Themen oder einen anderen Bereich.';

  @override
  String get clozeGroupChooseAnother => 'Anderen Bereich wählen';

  @override
  String get speedMatchTitle => 'Blitz-Paare';

  @override
  String get speedMatchDesc => 'Auf Zeit zuordnen';

  @override
  String get speedMatchInstruction =>
      'Tippe ein koreanisches Wort, dann die passende Bedeutung.';

  @override
  String get speedMatchEmptyBody =>
      'Für diese Lernstufe gibt es noch nicht genug Wortpaare.';

  @override
  String get speedMatchAllLevels => 'Alle Lernstufen verwenden';

  @override
  String speedMatchScore(int count) {
    return '$count Paare';
  }

  @override
  String speedMatchBest(int count) {
    return 'Rekord: $count Paare';
  }

  @override
  String get dailyTitle => 'Tages-Challenge';

  @override
  String get dailyDesc => 'Tägliches Rätsel · Streak';

  @override
  String get dailyAlreadyDone => 'Heute schon erledigt. Jetzt im Übungsmodus.';

  @override
  String dailyStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage in Folge',
      one: '1 Tag in Folge',
    );
    return '$_temp0';
  }

  @override
  String get satzArcadeTitle => 'Satz bauen';

  @override
  String get satzArcadeDesc => 'Wörter zum Satz ordnen';

  @override
  String get homeWordbookCardTitle => 'Eigene Wortliste';

  @override
  String get homeWordbookCardDesc => 'Selbst erstellen & üben';

  @override
  String get csvImportTitle => 'CSV importieren';

  @override
  String get csvImportHint =>
      'Eine Zeile pro Wort: Koreanisch, Bedeutung, Beispiel (optional). Mit Komma getrennt.';

  @override
  String get csvImportButton => 'Importieren';

  @override
  String get csvImportEmpty => 'Keine gültigen Zeilen gefunden.';

  @override
  String csvImportResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter importiert',
      one: '1 Wort importiert',
    );
    return '$_temp0';
  }

  @override
  String get wbPhotoCamera => 'Kamera';

  @override
  String get wbPhotoGallery => 'Galerie';

  @override
  String get wbPhotoRemove => 'Foto entfernen';

  @override
  String get hardWordsTitle => 'Knifflige Wörter';

  @override
  String hardWordsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter, die einfach nicht sitzen wollen',
      one: '1 Wort, das einfach nicht sitzen will',
    );
    return '$_temp0';
  }

  @override
  String get hardWordsEmptyTitle => 'Keine Sorgenkinder';

  @override
  String get hardWordsEmptyBody =>
      'Im Moment gibt es keine besonders schwierigen Wörter. Wenn dir eins immer wieder schwerfällt, erscheint es hier.';

  @override
  String get hardWordsStudyCta => 'Gezielt wiederholen';

  @override
  String get hardWordsHardQuizCta => 'Schweres Quiz: Schreibweise';

  @override
  String get hardWordsSectionAuto => 'Bleibt einfach nicht hängen';

  @override
  String get hardWordsSectionLiked => 'Gelikt';

  @override
  String get hardQuizTitle => 'Schweres Quiz';

  @override
  String get hardQuizHint => 'Wähle die richtige Schreibweise.';

  @override
  String hardQuizCorrectFeedback(String word) {
    return 'Richtig: $word';
  }

  @override
  String hardQuizWrongFeedback(String word) {
    return 'Richtig geschrieben: $word';
  }

  @override
  String get hardQuizFinish => 'Ergebnis ansehen';

  @override
  String get hardQuizDoneTitle => 'Runde geschafft!';

  @override
  String hardQuizScore(int correct, int total) {
    return '$correct/$total richtig';
  }

  @override
  String get wordWebTitle => 'Nuancen & Gegenteile';

  @override
  String get wordWebHubDesc =>
      'Synonyme, Gegenteile und Wendungen zu deinen Wörtern';

  @override
  String wordWebSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter mit Nachbarn',
      one: '1 Wort mit Nachbarn',
    );
    return '$_temp0';
  }

  @override
  String get wordWebEmptyTitle => 'Noch kein Netz';

  @override
  String get wordWebEmptyBody =>
      'Lerne Wörter in einem Paket, im Lernpfad oder in einem Spiel. Dann erscheinen hier Nachbarn, Gegenteile und Wendungen zu genau diesen Wörtern.';

  @override
  String get wordWebLoadErrorTitle => 'Netz nicht geladen';

  @override
  String get wordWebLoadErrorBody =>
      'Die Nuancen-Datei konnte nicht gelesen werden. Das ist kein leerer Lernstand. Versuch es noch einmal.';

  @override
  String get wordWebBrowseLevelCta => 'Alle Niveaus ansehen';

  @override
  String get wordWebOpenVocabCta => 'Wortpakete öffnen';

  @override
  String get wordWebQuizCta => 'Diese Wörter üben';

  @override
  String get wordWebLearnedFilter => 'Gelernt';

  @override
  String get wordWebLevelFilter => 'Alle Niveaus';

  @override
  String get wordWebSynonymSection => 'Ähnliche Wörter';

  @override
  String get wordWebAntonymSection => 'Gegenteile';

  @override
  String get wordWebRelatedSection => 'Verwandte Wörter';

  @override
  String get wordWebExpressionSection => 'Wendungen';

  @override
  String get wordWebQuizTitle => 'Nuancen-Übung';

  @override
  String get wordWebQuizHintSynonym => 'Welches Wort liegt nah dabei?';

  @override
  String get wordWebQuizHintAntonym => 'Was ist das Gegenteil?';

  @override
  String get wordWebQuizHintRelated => 'Was gehört dazu?';

  @override
  String get wordWebQuizHintExpression => 'Welche Wendung passt zur Bedeutung?';

  @override
  String wordWebQuizCorrectFeedback(String word) {
    return 'Richtig: $word';
  }

  @override
  String wordWebQuizWrongFeedback(String word) {
    return 'Dazu passt: $word';
  }

  @override
  String get wordWebQuizFinish => 'Ergebnis ansehen';

  @override
  String get wordWebQuizDoneTitle => 'Runde geschafft!';

  @override
  String get wordWebQuizEmptyTitle => 'Noch keine Runde';

  @override
  String get wordWebQuizEmptyBody =>
      'Für diese Wörter reichen die Vergleichswörter noch nicht. Schau dir zuerst die Karten an oder lerne ein paar Wörter dazu.';

  @override
  String wordWebQuizScore(int correct, int total) {
    return '$correct/$total richtig';
  }

  @override
  String wordWebClusterCount(
    int synonyms,
    int antonyms,
    int related,
    int expressions,
  ) {
    return '$synonyms ähnlich · $antonyms Gegenteil · $related verwandt · $expressions Wendung';
  }

  @override
  String get wordWebExampleLabel => 'Im Satz';

  @override
  String get wordWebCoachTitle => 'Deine Nuancen & Gegenteile';

  @override
  String get wordWebCoachBody =>
      'Tippe ein Wort aus deinem Lernstand. Das Netz zeigt Nachbarn, Gegenteile und eine Wendung, unabhängig von Hanja und Nuance im Vokabelheft.';

  @override
  String get wbMatching => 'Paare finden';

  @override
  String get wbMatchingHint =>
      'Tippe auf ein koreanisches Wort, dann auf seine Bedeutung.';

  @override
  String get wbMatchingNeedMore => 'Mindestens 2 Wörter mit Bedeutung nötig.';

  @override
  String get wbMatchingDone => 'Alle Paare gefunden!';

  @override
  String get wbMatchingDoneBody => 'Noch eine Runde?';

  @override
  String get wbTyping => 'Schreiben';

  @override
  String get wbTypingNeedMore => 'Mindestens 1 Wort mit Bedeutung nötig.';

  @override
  String get wbTypingPrompt => 'Schreib das koreanische Wort:';

  @override
  String get wbTypingHint => 'Auf Koreanisch …';

  @override
  String wbTypingAnswer(Object answer) {
    return 'Richtig: $answer';
  }

  @override
  String get wbQuickPackName => '⭐ Schnellspeicher';

  @override
  String get wbAddTooltip => 'Zur Wortliste hinzufügen';

  @override
  String get wbCoachTitle => 'Wörter hier speichern';

  @override
  String get wbCoachBody =>
      'Tippe auf das Lesezeichen, um ein Wort zu speichern und täglich zu wiederholen. Aus deiner Wortliste kannst du auch eigene Lernkarten erstellen.';

  @override
  String wbAdded(Object word) {
    return '$word zur Wortliste hinzugefügt';
  }

  @override
  String wbAlreadyAdded(Object word) {
    return '$word ist schon in deiner Wortliste';
  }

  @override
  String get wbAddFailed => 'Konnte nicht hinzugefügt werden';

  @override
  String get wbViewAction => 'Ansehen';

  @override
  String get wbSearchTitle => 'Meine Wörter';

  @override
  String get myWordsTitle => 'Meine Wörter';

  @override
  String get myWordsTabSearch => 'Suchen';

  @override
  String get myWordsTabShelf => 'Regal';

  @override
  String get myWordsTabDifficult => 'Schwierig';

  @override
  String get myWordsPhotoAction => '+ Foto';

  @override
  String get myWordsPhotoSheetTitle => 'Wörter aus einem Foto';

  @override
  String get myWordsPhotoBookOptionSubtitle =>
      'Lies eine Seite aus einem Lehrbuch ein und erhalte eine Wortliste';

  @override
  String get myWordsPhotoNotebookOptionSubtitle =>
      'Dein eigenes Vokabelheft wird zu deiner eigenen Wortliste';

  @override
  String get wbSearchHint => 'Wort oder Bedeutung suchen …';

  @override
  String get wbSearchClear => 'Suche löschen';

  @override
  String get wbSearchEmpty => 'Keine Treffer';

  @override
  String get wbSearchNoWords =>
      'Noch keine gespeicherten Wörter. Tippe beim Lernen auf das Lesezeichen-Symbol.';

  @override
  String wbSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter',
      one: '1 Wort',
    );
    return '$_temp0';
  }

  @override
  String get wbPosAll => 'Alle';

  @override
  String get wbSearchCta => 'Meine Wörter durchsuchen';

  @override
  String comboPop(int count) {
    return '$count in Folge';
  }

  @override
  String get pathTitle => 'Lernpfad';

  @override
  String pathHanokStage(int n) {
    return 'Hanok · Stufe $n/12';
  }

  @override
  String get pathHanokSub => 'Dein Hof wächst mit jedem gemeisterten Paket.';

  @override
  String pathLevelPacks(int done, int total) {
    return '$done/$total Pakete';
  }

  @override
  String get pathNodeNow => 'Jetzt';

  @override
  String get pathSeeAll => 'Ganzer Pfad';

  @override
  String get pathJumpToNow => 'Zum aktuellen Schritt';

  @override
  String pathStoryEyebrow(Object level) {
    return '$level · Alltag in Korea';
  }

  @override
  String get pathStoryTitle => 'Du baust vom Begrüßen zum Leben.';

  @override
  String get pathStoryBody =>
      'Jeder Abschnitt endet mit einer Situation, die du selbst lösen kannst.';

  @override
  String get pathOpenCurrentMission => 'Aktuelle Mission öffnen';

  @override
  String get pathCourseMissionsTitle => 'Lernpfad-Missionen';

  @override
  String get pathCourseMissionsBody =>
      'Ein klarer nächster Schritt verbindet Wortschatz, Grammatik, Spiele und Szenarien.';

  @override
  String get pathStatusCurrent => 'weiter';

  @override
  String get pathStatusCompleted => 'fertig';

  @override
  String get pathStatusBypassed => 'Startstufe übersprungen';

  @override
  String get pathStatusNext => 'später';

  @override
  String pathCompletedCanDo(Object canDo) {
    return 'Kann ich: $canDo';
  }

  @override
  String pathCurrentCanDo(Object canDo) {
    return 'Jetzt: $canDo';
  }

  @override
  String get pathNextAfterEvidence => 'Als Nächstes nach deinem Beweis';

  @override
  String get pathShowMorePractice => 'Weitere Übungen anzeigen';

  @override
  String get pathHideMorePractice => 'Weitere Übungen ausblenden';

  @override
  String get gyeEmptyHeadline =>
      'Allein lernen ist vollständig. Zusammen kann es wärmer sein.';

  @override
  String get gyeFindOrCreate => 'Gruppe beitreten oder gründen';

  @override
  String get gyeContinueSolo => 'Ohne Gruppe weiterlernen';

  @override
  String get homePathCardTitle => 'Lernpfad';

  @override
  String get homePathCardSub => 'Sieh, wo du stehst';

  @override
  String get homeBrowseTitle => 'Alles entdecken';

  @override
  String get homeBrowseSub => 'Module & Spiele';

  @override
  String get notifStreakSaverTitle => '🔥 Streak nicht verlieren!';

  @override
  String get notifStreakSaverBody =>
      'Eine kurze Runde reicht, um dranzubleiben.';

  @override
  String notifDailyStreakBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage am Stück',
      one: '1 Tag am Stück',
    );
    return '🔥 $_temp0. Machst du heute weiter?';
  }

  @override
  String get ttsListen => 'Aussprache';

  @override
  String ttsListenTarget(Object target) {
    return 'Aussprache: $target';
  }

  @override
  String get navProfile => 'Profil';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileMenuGoal => 'Lernziel';

  @override
  String get profileMenuLevel => 'Startniveau ändern';

  @override
  String get profileMenuStats => 'Lernstatistik';

  @override
  String get profileMenuAccount => 'Konto & Gruppe';

  @override
  String get profileNavRewards => 'Belohnungen';

  @override
  String get profileGuestName => 'Gast';

  @override
  String get profileGuestBadge => 'Behalte Streak, XP & Hanok';

  @override
  String profileJourneyTitle(Object name) {
    return 'Dein Weg, $name';
  }

  @override
  String profileJourneySummary(Object level, Object goal) {
    return '$level · $goal';
  }

  @override
  String get profileGuestDesc =>
      'Dein Fortschritt ist bisher nur auf diesem Gerät. Mit Google-Backup bleibt er auch auf einem neuen Handy erhalten.';

  @override
  String get profileConnectedBadge => 'Konto verbunden';

  @override
  String profileConnectedProviderBadge(Object provider) {
    return 'Mit $provider verbunden';
  }

  @override
  String get profileConnectedDesc =>
      'Dein Fortschritt kann jetzt in der Cloud gesichert werden.';

  @override
  String get profileStatStreak => 'Tage-Streak';

  @override
  String get profileStatLevel => 'Level';

  @override
  String get profileStatWords => 'Vokabeln';

  @override
  String get profileViewStats => 'Alle Statistiken ansehen';

  @override
  String get profileLearningSection => 'Mein Lernen';

  @override
  String get profileEditAction => 'bearbeiten';

  @override
  String get profileLearningGoal => 'Mein Ziel';

  @override
  String get profileLearningGoalNotSet =>
      'Wähle, was dich zum Koreanischen bringt';

  @override
  String get profileLearningStartPoint => 'Mein Startpunkt';

  @override
  String get profileLearningStartPointConfirmTitle => 'Startpunkt ändern?';

  @override
  String get profileLearningStartPointConfirmBody =>
      'Deine nächste Lektion richtet sich nach der gewählten Stufe. Deine abgeschlossenen Lektionen, Übungsergebnisse und gespeicherten Vokabeln bleiben erhalten.';

  @override
  String get profileLearningStartPointConfirmCancel => 'Abbrechen';

  @override
  String get profileLearningStartPointConfirmAction =>
      'Ändern und Lernpfad-Fortschritt zurücksetzen';

  @override
  String get profileLearningStartPointChangeFailed =>
      'Der Startpunkt konnte nicht geändert werden. Versuche es erneut.';

  @override
  String get profileLearningCompanion => 'Lernbegleitung';

  @override
  String get profileSpaceSection => 'Mein Raum';

  @override
  String get profileGye => 'Gruppe (계)';

  @override
  String get profileGyeDescription => 'Freiwillige Lerngemeinschaft öffnen';

  @override
  String get profileGyeLoading => 'Gruppe wird geladen …';

  @override
  String get profileGyeNone => 'Keine Gruppe gewählt';

  @override
  String get profilePrivacyAccount => 'Datenschutz & Konto';

  @override
  String get profilePrivacyAccountDescription =>
      'Daten, Sicherung und Kontosteuerung';

  @override
  String get profileLearningData => 'Meine Lerndaten';

  @override
  String get profileLearningDataDescription =>
      'Lokalen Lernfortschritt als JSON exportieren';

  @override
  String get profileLearningDataPreparing => 'Export wird vorbereitet …';

  @override
  String get profileLearningDataExportReady =>
      'Deine Lerndaten sind zum Teilen bereit.';

  @override
  String get profileLearningDataExportFailed =>
      'Der Export konnte nicht vorbereitet werden.';

  @override
  String get profileAccountDelete => 'Konto löschen';

  @override
  String get profileAccountDeleteDescription =>
      'Den geschützten Löschablauf öffnen';

  @override
  String profileSafeSituations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sichere Situationen',
      one: '1 sichere Situation',
      zero: 'noch keine sichere Situation',
    );
    return '$_temp0';
  }

  @override
  String get profileProgressSection => 'Mein Fortschritt';

  @override
  String get profileSignOut => 'Abmelden';

  @override
  String get accountNudgeTitle => 'Speichere deinen Fortschritt';

  @override
  String get accountNudgeBody =>
      'Verbinde dich mit Google, damit dein Streak und deine Vokabeln bei einem Handywechsel erhalten bleiben.';

  @override
  String get accountNudgeConnect => 'Mit Google verbinden';

  @override
  String get accountNudgeLater => 'Später';

  @override
  String get accountSafeConnectTitle => 'Konto sicher verbinden?';

  @override
  String get errorOffline =>
      'Kein Internet. Dein Fortschritt ist auf diesem Gerät sicher.';

  @override
  String get accountSafeConnectExplain =>
      'Deine lokalen und Cloud-Daten werden geprüft, bevor etwas ersetzt wird. Ein bestehendes Konto wird nie automatisch überschrieben.';

  @override
  String get accountSafeConnectConfirm => 'Sicher verbinden';

  @override
  String get accountOperationInProgress =>
      'Konto und Lernfortschritt werden sicher geprüft …';

  @override
  String get accountSwitchTitle => 'Mit bestehendem Konto fortfahren?';

  @override
  String get accountSwitchBody =>
      'Dieses Google- oder Apple-Konto ist bereits mit einem anderen Hangul-Sori-Profil verbunden. Du wirst dort angemeldet, und dein Lernfortschritt von diesem Gerät wird mit dem Konto zusammengeführt.';

  @override
  String get accountSwitchConfirm => 'Konto wechseln';

  @override
  String get accountSwitchDeferredTitle => 'Angemeldet, Zusammenführung folgt';

  @override
  String get accountSwitchDeferredBody =>
      'Du bist jetzt mit deinem bestehenden Konto angemeldet. Dein Lernfortschritt von diesem Gerät wird beim nächsten Start zusammengeführt, sobald eine Verbindung besteht.';

  @override
  String get accountOperationBlockedTitle => 'Dein Konto ist geschützt';

  @override
  String get accountOperationBlockedBody =>
      'Der Wechsel wurde angehalten. Deine bisherigen Daten bleiben unverändert. Du kannst es später erneut versuchen.';

  @override
  String get accountOperationRetryTitle => 'Verbindung nicht abgeschlossen';

  @override
  String get accountOperationRetryBody =>
      'Die sichere Prüfung konnte nicht abgeschlossen werden. Du kannst denselben Vorgang erneut versuchen.';

  @override
  String get accountOperationSupportBody =>
      'Wenn der Vorgang weiter blockiert bleibt, wende dich an den Support. Teile keine Anmeldecodes oder Wiederherstellungsschlüssel.';

  @override
  String get accountDeletionPendingTitle => 'Löschung wird fortgesetzt';

  @override
  String get accountDeletionPendingBody =>
      'Der sichere Löschvorgang ist noch nicht abgeschlossen. Versuche denselben Vorgang erneut; deine Anfrage wird nicht doppelt angelegt.';

  @override
  String get accountLockedCloudDeletionTitle =>
      'Cloud-Löschung wird fortgesetzt';

  @override
  String get accountLockedCloudDeletionBody =>
      'Eine gespeicherte Cloud-Datenlöschung ist noch nicht abgeschlossen. Bis dahin sind Kontoaktionen gesperrt. Du kannst die Löschung jetzt fortsetzen; sie wird nicht doppelt angelegt.';

  @override
  String get accountLockedResumeNow => 'Jetzt fortsetzen';

  @override
  String get accountLockedRefresh => 'Status aktualisieren';

  @override
  String get accountFailureReasonAppCheck =>
      'Die App-Integritätsprüfung ist fehlgeschlagen. Aktualisiere die App oder versuche es später erneut.';

  @override
  String get accountFailureReasonOffline =>
      'Keine Internetverbindung. Prüfe dein Netzwerk und versuche es erneut.';

  @override
  String get accountFailureReasonAuth =>
      'Die Anmeldung muss bestätigt werden. Melde dich erneut an und versuche es noch einmal.';

  @override
  String get accountFailureReasonServer =>
      'Der Server ist vorübergehend nicht erreichbar. Versuche es in ein paar Minuten erneut.';

  @override
  String get settingsCloudResumeDeleteTitle => 'Cloud-Löschung fortsetzen';

  @override
  String get settingsCloudResumeDeleteBody =>
      'Die gespeicherte Löschanfrage wird fortgesetzt. Sie wird nicht doppelt angelegt.';

  @override
  String settingsCloudLastBackup(String time) {
    return 'Zuletzt gesichert: $time';
  }

  @override
  String get settingsCloudLastBackupNever => 'Noch keine Sicherung';

  @override
  String get settingsResetDoneJournalKept =>
      'Zurückgesetzt. Eine offene Konto-Aufgabe wurde beibehalten und wird automatisch fortgesetzt.';

  @override
  String get gyeAccountTransitionPaused =>
      'Kontoänderung läuft. Gruppenaktionen sind geschützt pausiert und werden nach Abschluss wieder verfügbar.';

  @override
  String get authAppleSignIn => 'Mit Apple anmelden';

  @override
  String get authProviderGoogle => 'Google';

  @override
  String get authProviderApple => 'Apple';

  @override
  String get authProviderGoogleAndApple => 'Google und Apple';

  @override
  String get consentTitle => 'Willkommen bei Hangul Sori';

  @override
  String get consentBody =>
      'Dein Lernfortschritt bleibt zunächst auf deinem Gerät. Optionale Funktionen wie Cloud-Backup, Lerngruppen, Foto-Worterkennung und Aussprache-Audio verarbeiten einzelne Daten auf EU-Servern. Details findest du in der Datenschutzerklärung.';

  @override
  String get consentEyebrow => 'Bevor du beginnst';

  @override
  String get consentCardTitle => 'Datenschutz & Lernkonto';

  @override
  String get consentCardBody =>
      'Klar erklärt · jederzeit in deinem Profil anpassbar. Gruppen bleiben immer freiwillig.';

  @override
  String get consentDataOptIn =>
      'Optional: Teile anonyme Nutzungsstatistiken und Absturzberichte, damit wir Hangul Sori verbessern können. Standardmäßig aus. Du kannst das hier oder jederzeit in den Einstellungen ändern.';

  @override
  String get consentContinueCta => 'Weiter';

  @override
  String get consentDemoCta => 'App ansehen';

  @override
  String get consentPrivacyCta => 'Datenschutzerklärung';

  @override
  String get consentTermsCta => 'Nutzungsbedingungen';

  @override
  String get consentAgreeCta => 'Zustimmen & loslegen';

  @override
  String get consentFootnote =>
      'Mit dem Fortfahren stimmst du unseren Nutzungsbedingungen und unserer Datenschutzerklärung zu.';

  @override
  String get consentAnalyticsOptIn =>
      'Anonyme Nutzungsstatistiken teilen (optional)';

  @override
  String get consentCrashOptIn => 'Anonyme Absturzberichte teilen (optional)';

  @override
  String get consentOptionalHint =>
      'Beides ist freiwillig und jederzeit in den Einstellungen änderbar.';

  @override
  String get reviewDemoAppBarTitle => 'Demo';

  @override
  String get reviewDemoEyebrow => 'TOUR OHNE SPEICHERN';

  @override
  String get reviewDemoTitle => 'Entdecke Hangul Sori';

  @override
  String get reviewDemoBody =>
      'Öffne ausgewählte App-Ansichten mit einem Beispiel-Lernstand. Du kannst die Bedienung ausprobieren; Einwilligung, Konto und Lernfortschritt bleiben unverändert.';

  @override
  String get reviewDemoSectionStart => 'ERSTE SCHRITTE';

  @override
  String get reviewDemoSectionLearn => 'LERNEN & SPRECHEN';

  @override
  String get reviewDemoSectionHanok => 'DEIN HANOK';

  @override
  String get reviewDemoSectionExplore => 'ÜBEN & ENTDECKEN';

  @override
  String get reviewDemoSectionCommunity => 'GEMEINSCHAFT & KONTO';

  @override
  String get reviewDemoSectionJourney => 'GESAMTER LERNWEG';

  @override
  String get reviewDemoPanelCompanion => 'Lernbegleitung wählen';

  @override
  String get reviewDemoPanelToday => 'Heutige Lernbühne';

  @override
  String get reviewDemoPanelMission => 'Missionsbriefing';

  @override
  String get reviewDemoPanelListening => 'Hör-Aufgabe';

  @override
  String get reviewDemoPanelRoleplay => 'Gespräch im Rollenspiel';

  @override
  String get reviewDemoPanelHanok => 'Persönliche Hanok-Karte';

  @override
  String get reviewDemoPanelSarangbang => 'Lernraum Sarangbang';

  @override
  String get reviewDemoPanelPractice => 'Übungsbereich';

  @override
  String get reviewDemoPanelDiscover => 'Koreanische Kultur entdecken';

  @override
  String get reviewDemoPanelPath => 'Lernpfad';

  @override
  String get reviewDemoPanelGye => 'Wöchentliches Gruppenversprechen';

  @override
  String get reviewDemoPanelProfile => 'Profil und freiwilliges Konto';

  @override
  String get reviewDemoPanelOffline => 'Lernen ohne Verbindung';

  @override
  String get reviewDemoPanelJourney => 'Gesamte Lernreise';

  @override
  String reviewDemoReadOnlyBoundary(String routeName) {
    return '$routeName ist in der Tour ohne Speichern nicht verfügbar. Kehre zur Übersicht zurück und öffne eine andere Beispielansicht.';
  }

  @override
  String get consentInviteTitle => 'Zeig mir, wo\'s hakt';

  @override
  String get consentInviteBody =>
      'Ich sehe nie, was du lernst. Anonyme Zahlen zeigen mir nur, wo viele Lernende an derselben Stelle hängen bleiben, und genau dort bessere ich nach. Dein Name, deine E-Mail und deine Lerninhalte bleiben auf deinem Handy.';

  @override
  String get consentInviteYes => 'Alles erlauben';

  @override
  String get consentInviteNo => 'Nur das Nötigste';

  @override
  String get consentInviteCustomize => 'Einzeln festlegen';

  @override
  String get consentInviteSave => 'Speichern';

  @override
  String get grammarEasy => 'Verstanden';

  @override
  String get grammarHard => 'Schwierig';

  @override
  String get grammarPreviousCard => 'Vorherige Karte';

  @override
  String get grammarChoiceCta => 'Mit Beispielen üben';

  @override
  String get grammarPlanLevelLabel => 'Niveau';

  @override
  String get grammarPlanEditTooltip => 'Niveau oder Tempo ändern';

  @override
  String get grammarPlanOnboardingTitle => 'Wie viele Muster pro Tag?';

  @override
  String grammarPlanItemsPerDayOption(int n) {
    return '$n pro Tag';
  }

  @override
  String get grammarPlanStartCta => 'Starten';

  @override
  String grammarPlanDayHeader(int day, int total) {
    return 'Tag $day von $total';
  }

  @override
  String grammarPlanCardCounter(int n, int m) {
    return 'Karte $n von $m';
  }

  @override
  String get grammarPlanCompletionTitle => 'Tag geschafft!';

  @override
  String get grammarPlanCompletionBody => 'Mit Beispielen üben?';

  @override
  String get grammarPlanCompletionCta => 'Üben';

  @override
  String get grammarPlanCompletionSkip => 'Später';

  @override
  String get grammarPlanFinishedTitle => 'Alle Muster dieser Stufe geschafft!';

  @override
  String get grammarPlanFinishedRestartCta => 'Neu starten';

  @override
  String get grammarBrowseAllCta => 'Alle Grammatikmuster ansehen';

  @override
  String get grammarChoiceTitle => 'Grammatik üben';

  @override
  String get grammarChoiceEyebrow => 'Satz erkennen';

  @override
  String get grammarChoiceInstruction =>
      'Welche koreanische Grammatik passt zum hervorgehobenen Teil?';

  @override
  String grammarChoicePromptSemantics(String sentence, String focus) {
    return 'Satz: $sentence. Hervorgehobener Teil: $focus.';
  }

  @override
  String get grammarChoiceCorrect => 'Richtig.';

  @override
  String grammarChoiceIncorrect(String pattern) {
    return 'Passend ist: $pattern';
  }

  @override
  String get grammarChoiceKoreanExampleLabel => 'Beispiel auf Koreanisch';

  @override
  String get grammarChoiceExplanationLabel => 'Warum das passt';

  @override
  String get grammarChoiceNoteLabel => 'Anwendung';

  @override
  String get grammarChoiceFinish => 'Ergebnis ansehen';

  @override
  String get grammarChoiceDoneTitle => 'Runde beendet';

  @override
  String grammarChoiceScore(int correct, int total) {
    return '$correct von $total richtig';
  }

  @override
  String get grammarChoicePracticeOnly =>
      'Diese Übung verändert deinen Lernpfad-Fortschritt nicht.';

  @override
  String get grammarChoiceAgain => 'Neue Runde';

  @override
  String get grammarChoiceBack => 'Zur Grammatik';

  @override
  String get grammarChoiceUnavailableTitle => 'Noch keine Übung verfügbar';

  @override
  String get grammarChoiceUnavailableBody =>
      'Für diese Stufe gibt es noch nicht genügend geprüfte Beispiele.';

  @override
  String get grammarChoiceSaveError =>
      'Diese Schwierigkeitsmarkierung konnte nicht gespeichert werden. Du kannst trotzdem weitermachen.';

  @override
  String get navHome => 'Start';

  @override
  String get navDiscover => 'Entdecken';

  @override
  String get discoverEyebrow => 'Werkzeuge & Kultur';

  @override
  String get discoverTitle => 'Finde genau, was du brauchst.';

  @override
  String get discoverSubtitle =>
      'Scannen, nachschlagen, hören oder eine kleine Pause machen.';

  @override
  String get discoverSearchHint => 'Suchen: z. B. Aussprache, Buch, OCR …';

  @override
  String get discoverStartHere => 'Direkt zu deinem Ziel';

  @override
  String get discoverAllTools => 'Alle Funktionen';

  @override
  String get discoverNoResults => 'Keine passende Funktion gefunden.';

  @override
  String get discoverNoResultsHint =>
      'Versuche ein Bedürfnis wie Aussprache, Buch, Wiederholen oder Gespräch.';

  @override
  String get discoverCategoryAll => 'Alle';

  @override
  String get discoverCategoryLearn => 'Lernen';

  @override
  String get discoverCategoryPractice => 'Üben';

  @override
  String get discoverCategoryWords => 'Wörter';

  @override
  String get discoverCategoryProgress => 'Dein Weg';

  @override
  String get discoverCategoryForMe => 'Für mich';

  @override
  String get discoverCategoryLanguage => 'Sprache';

  @override
  String get discoverCategoryLeisure => 'Freizeit';

  @override
  String get discoverPriorityBookTitle => 'Buch scannen';

  @override
  String get discoverPriorityBookBody => 'Text aus deinem Lehrbuch verstehen';

  @override
  String get discoverPriorityPronunciationTitle => 'Aussprache hören';

  @override
  String get discoverPriorityPronunciationBody => 'Laute langsam vergleichen';

  @override
  String get discoverPriorityWordsTitle => 'Wörterbuch & Meine Wörter';

  @override
  String get discoverPriorityWordsBody => 'Gespeicherte Wörter wiederfinden';

  @override
  String get navLearn => 'Lernen';

  @override
  String get navPractice => 'Üben';

  @override
  String get navWordbook => 'Wörter';

  @override
  String get navGye => 'Gruppe';

  @override
  String get gyeTabSubtitle => 'Zusammen lernen · 계';

  @override
  String get gyeExplainWhat =>
      'Eine 계 (Gye) ist eine kleine Lerngruppe, ganz freiwillig. Allein zu lernen ist genauso gut.';

  @override
  String get gyeExplainWhy =>
      'Ein gemeinsames Hanok zeigt, wie ihr euch gegenseitig anspornt. Einen Wettbewerb gibt es hier nicht, und für deinen Fortschritt brauchst du die Gruppe nicht.';

  @override
  String get gyeExplainHow =>
      'Gründe eine Gruppe oder tritt mit einem 6-stelligen Code bei, wenn du bereit bist.';

  @override
  String get gyePrivacyTitle => 'Was andere sehen';

  @override
  String get gyePrivacyBody =>
      'Es wird nur angezeigt, dass du beigetragen hast. Antworten, Wörter und Prüfungsergebnisse bleiben privat.';

  @override
  String get gyeExplainMore => 'Mehr erfahren';

  @override
  String get gyeWeeklyEyebrow => 'Diese Woche zusammen';

  @override
  String get gyeWeeklyTitle => 'Haltet gemeinsam die Lichter im Hof an.';

  @override
  String get gyeWeeklyBody =>
      'Diese Zahl zeigt abgeschlossene Pakete in eurem aktuellen Gye. Sie ist kein Punktestand, keine Rangliste und kein Antwortprotokoll.';

  @override
  String get gyePromisePickerLabel => 'Gemeinsame Alltagsszene dieser Woche';

  @override
  String get gyePromiseCafeOrder => 'Drei Personen üben, höflich zu bestellen';

  @override
  String get gyePromiseDirections =>
      'Drei Personen üben, nach dem Weg zu fragen';

  @override
  String get gyePromiseSelfIntroduction =>
      'Drei Personen üben, sich vorzustellen';

  @override
  String get gyePromiseEyebrow => 'Diese Woche gemeinsam';

  @override
  String get gyePromiseCafeOrderTitle =>
      'Lasst drei Personen höflich bestellen üben.';

  @override
  String get gyePromiseDirectionsTitle =>
      'Lasst drei Personen nach dem Weg fragen üben.';

  @override
  String get gyePromiseSelfIntroductionTitle =>
      'Lasst drei Personen sich vorstellen üben.';

  @override
  String get gyePromiseBody =>
      'Jede Person hilft mit einer abgeschlossenen, passenden Lernhandlung.';

  @override
  String get gyePromiseEligibility =>
      'Diese Woche zählt pro Person nur die passende A1-Lernpfad-Szene ab 70 %. Drei verschiedene Personen können je ein Licht beitragen. Freie Szenen und andere Heute-Aufgaben zählen nicht.';

  @override
  String get gyePromiseSelfIntroductionRoute =>
      'A1 · Einheit 2: Sich vorstellen → Szene „Stell dich vor“';

  @override
  String get gyePromiseCafeOrderRoute =>
      'A1 · Einheit 4: Höflich bestellen → passende Szene';

  @override
  String get gyePromiseDirectionsRoute =>
      'A1 · Einheit 6: Nach dem Weg fragen → passende Szene';

  @override
  String get gyePromisePathCta => 'Weiterlernen';

  @override
  String get gyePromiseFallbackNotCount =>
      'Nur die oben genannte Szene als Lernpfad-Mission zählt für diese Wochenaufgabe.';

  @override
  String gyePromiseProgress(int done, int target) {
    return '$done von $target Laternen leuchten';
  }

  @override
  String gyePromiseRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lernpfad-Szenenbeiträge',
      one: 'Lernpfad-Szenenbeitrag',
    );
    return 'Noch $count $_temp0 diese Woche';
  }

  @override
  String get gyePromiseContributionCompleteTitle => 'Anonymer Beitrag';

  @override
  String get gyePromiseContributionCompleteBody =>
      'Eine passende Szene wurde abgeschlossen. Identität und Ergebnis bleiben privat.';

  @override
  String get gyePromiseContributionPendingTitle => 'Noch ein Licht wartet';

  @override
  String get gyePromiseContributionPendingBody =>
      'Dein nächster Beitrag kann aus Heute kommen.';

  @override
  String get gyePromisePrivacyRule =>
      'Keine Rangliste. Kein Druck. Niemand kann den Lernweg anderer blockieren.';

  @override
  String get gyePromiseSceneCta => 'Meine heutige Szene öffnen';

  @override
  String get gyeTodayFallbackCta => 'Zu Heute';

  @override
  String get gyeTodayUnavailable =>
      'Heute ist gerade nicht verfügbar. Versuch es gleich noch einmal.';

  @override
  String get gyePromiseIntentionAction => 'Wochenabsicht ansehen';

  @override
  String get gyeRulesAndMembers => 'Regeln & Mitglieder';

  @override
  String get gyeRulesTitle => 'Regeln für einen sicheren Hof';

  @override
  String get gyeRulesBody =>
      'Ermutige ohne Vergleiche. Antworten, Ergebnisse und einzelne Beiträge bleiben privat. Melden und Blockieren sind jederzeit möglich.';

  @override
  String get gyeOpenToday => 'Heutiges Lernen öffnen';

  @override
  String get gyeCourtyardEyebrow => 'Euer Hof';

  @override
  String gyeCourtyardLightsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Heute leuchten $count Laternen.',
      one: 'Heute leuchtet eine Laterne.',
      zero: 'Heute wartet die erste Laterne.',
    );
    return '$_temp0';
  }

  @override
  String get gyeCourtyardLightsThree => 'Heute leuchten drei Laternen.';

  @override
  String get gyeCourtyardTitle =>
      'Ein gemeinsamer Ort für kleine, sichere Ermutigung.';

  @override
  String get gyeCourtyardBody =>
      'Euer Hof wächst mit jedem, der diese Woche seine Mission schafft.';

  @override
  String get gyeSafeMessage => 'Eine sichere Nachricht senden';

  @override
  String get coachGyeTabTitle => 'Gemeinsam lernen';

  @override
  String get coachGyeTabBody =>
      'Eine Lerngruppe (Gye) ist eine kleine, nicht-kompetitive Gruppe. Euer Lernfortschritt lässt ein gemeinsames Hanok wachsen.';

  @override
  String get motivationSheetTitle => 'Warum lernst du Koreanisch?';

  @override
  String get motivationSheetSubtitle =>
      'Wähle deinen Grund. Dann können wir dich passend motivieren.';

  @override
  String get motivationKpop => 'K-Pop';

  @override
  String get motivationKdrama => 'K-Dramas & Filme';

  @override
  String get motivationTravel => 'Reise nach Korea';

  @override
  String get motivationCulture => 'Kultur & Sprache';

  @override
  String get motivationLoved => 'Freunde & Familie';

  @override
  String get motivationCareer => 'Beruf & Studium';

  @override
  String get motivationCurious => 'Einfach neugierig';

  @override
  String get motivationLineKpop => 'Bald verstehst du deine Lieblingssongs!';

  @override
  String get motivationLineKdrama => 'Bald schaust du ohne Untertitel!';

  @override
  String get motivationLineTravel =>
      'Bald bestellst du in Seoul wie ein Local!';

  @override
  String get motivationLineCulture => 'Jedes Wort öffnet eine neue Welt.';

  @override
  String get motivationLineLoved => 'Sprich bald von Herzen mit ihnen!';

  @override
  String get motivationLineCareer => 'Koreanisch öffnet neue Türen.';

  @override
  String get motivationLineCurious => 'Neugier ist der beste Lehrer!';

  @override
  String get motivationChangeLabel => 'Warum ich lerne';

  @override
  String get homeDailyGoalLabel => 'Tagesziel';

  @override
  String get homeDailyGoalDone => 'Tagesziel erreicht!';

  @override
  String get cultureNoteTitle => 'K-Kultur';

  @override
  String milestoneStreakTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage in Folge!',
      one: '1 Tag in Folge!',
    );
    return '$_temp0';
  }

  @override
  String milestoneLevelTitle(int count) {
    return 'Level $count erreicht!';
  }

  @override
  String milestoneVocabTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter gelernt!',
      one: '1 Wort gelernt!',
    );
    return '$_temp0';
  }

  @override
  String get milestoneStreakBody =>
      'Regelmäßiges Lernen zahlt sich aus. Weiter so!';

  @override
  String get milestoneLevelBody => 'Dein Koreanisch wächst mit jedem Tag.';

  @override
  String get milestoneVocabBody => 'Wort für Wort kommst du ans Ziel!';

  @override
  String get feedbackCompletionContinue => 'Weiter';

  @override
  String get practiceEyebrow => 'Ohne Tagesmission';

  @override
  String get practiceTitle => 'Was willst du gerade festigen?';

  @override
  String get practiceSubtitle => 'Wähle eine Absicht, nicht erst ein Spiel.';

  @override
  String get practiceDueTitle => 'Fällige Wörter wiederholen';

  @override
  String get practiceDueEmpty => 'Öffne eine Wiederholung, wann du möchtest';

  @override
  String practiceDueContext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter warten auf Kontext',
      one: '1 Wort wartet auf Kontext',
      zero: 'Keine Wörter warten auf Kontext',
    );
    return '$_temp0';
  }

  @override
  String get practiceWordsPurposeTitle => 'Meine Wörter öffnen';

  @override
  String get practiceSecLearn => 'Etwas gezielt üben';

  @override
  String get practiceSecGames => 'Spielen';

  @override
  String get practiceSecWords => 'Deine Wörter';

  @override
  String get practiceSecSpace => 'Dein Lernraum';

  @override
  String get practiceFocusedDescription =>
      'Aussprache, Grammatik oder Schreiben';

  @override
  String get practiceFreeDescription => 'Wortkette, Buchstaben, kurze Spiele';

  @override
  String get practiceWordsDescription => 'Gespeicherte Wörter und Bücher';

  @override
  String get practiceAllActivities => 'Alle Aktivitäten anzeigen';

  @override
  String get practiceHideAllActivities => 'Alle Aktivitäten ausblenden';

  @override
  String get pathEvidenceTitle => 'Woran du Fortschritt erkennst';

  @override
  String get pathEvidenceBody =>
      'Freies Ansehen zählt als Verlauf. Sicher wird ein Abschnitt erst durch die passende aktive Prüfung und mindestens 70 % in jeder verknüpften Szenenprüfung.';

  @override
  String get coachBookTitle => 'Buchseite einlesen';

  @override
  String get coachBookStep1 =>
      '📸 Mach ein Foto von deinem Lehrbuch oder einer Speisekarte';

  @override
  String get coachBookStep2 =>
      '🔍 Der Text wird automatisch erkannt und analysiert';

  @override
  String get coachBookStep3 => 'Neue Wörter landen direkt in deiner Wortliste';

  @override
  String get coachBookLimitNote => 'Tageslimit: 20 Seiten';

  @override
  String get coachVocabPackTitle => 'In 3 Schritten lernen';

  @override
  String get coachVocabPackStep1 =>
      'Schritt 1 · Lernen: Karte antippen oder ? zum Umdrehen, dann nach oben wischen. Herz = später üben, Lesezeichen = Wörterbuch';

  @override
  String get coachVocabPackStep2 =>
      'Schritt 2 · Quiz: Wähle die richtige Übersetzung';

  @override
  String get coachVocabPackStep3 =>
      'Schritt 3 · Boss: Hör zu und wähle die Bedeutung';

  @override
  String get coachPackStageQuiz =>
      'Jetzt das Quiz! Wähle die richtige Übersetzung.';

  @override
  String get coachPackStageBoss => 'Jetzt kommt der Boss. Hör genau hin!';

  @override
  String get coachBtnGotIt => 'Alles klar!';

  @override
  String get previewSkip => 'Überspringen';

  @override
  String get previewNext => 'Weiter';

  @override
  String get previewStart => 'Loslegen';

  @override
  String get previewPage1Title => 'Ein Foto statt 30-mal tippen';

  @override
  String get previewPage1Body =>
      'Fotografiere eine Lehrbuchseite oder Speisekarte. Sori erkennt Wörter, Grammatik und Sätze und legt sie in dein Bücherregal. Das Bild bleibt auf deinem Gerät.';

  @override
  String get previewPage2Title => 'Dein Hanok wächst';

  @override
  String get previewPage2Body =>
      'Mit jedem gemeisterten Paket wächst dein Hanok: vom Sockel über die Säulen bis zum Ziegeldach und eigenen Jongga-Hof. Es gibt 12 Stufen.';

  @override
  String get previewPage3Title => '5 Minuten am Tag genügen';

  @override
  String get previewPage3Body =>
      'Taego meldet sich einmal täglich und hält deinen Streak am Laufen. Und wenn ein Tag mal untergeht, fängt ihn der Streak-Schutz ab.';

  @override
  String hubLearnLevel(int level) {
    return 'Level $level';
  }

  @override
  String hubLearnNextPack(String name) {
    return 'Weiter: $name';
  }

  @override
  String get hubLearnAllDone => 'Alle Pakete abgeschlossen!';

  @override
  String hubPracticeStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage in Folge',
      one: '1 Tag in Folge',
    );
    return '$_temp0';
  }

  @override
  String get hubPracticeStreakZero => 'Fang noch heute an!';

  @override
  String hubWordbookSaved(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Wörter gespeichert',
      one: '1 Wort gespeichert',
    );
    return '$_temp0';
  }

  @override
  String get hubWordbookEmpty => 'Noch keine Wörter gespeichert';

  @override
  String get settingsTutorialResetSection => 'Einführung';

  @override
  String get settingsTutorialResetTitle => 'Einführung zurücksetzen';

  @override
  String get settingsTutorialResetSubtitle =>
      'Karussell & Tipp-Hinweise beim nächsten Start neu anzeigen';

  @override
  String get settingsTutorialResetDone => 'Einführung zurückgesetzt';

  @override
  String get settingsResetCulturalHints => 'Kulturhinweise zurücksetzen';

  @override
  String get settingsResetCulturalHintsSubtitle =>
      'Objekt-Hinweise in Innenräumen beim nächsten Besuch neu anzeigen';

  @override
  String get settingsResetCulturalHintsDone => 'Kulturhinweise zurückgesetzt';

  @override
  String get navTourNext => 'Weiter';

  @override
  String get navTourSkip => 'Überspringen';

  @override
  String get navTourDone => 'Fertig';

  @override
  String get coachHomeMissionTitle => 'Hier beginnt deine erste Mission';

  @override
  String get coachHomeMissionBody =>
      'Tippe auf diese Karte. Hangul Sori sucht dir jeden Tag eine passende Aufgabe aus.';

  @override
  String get coachPracticeHubTitle => 'Üben';

  @override
  String get coachPracticeHubBody =>
      'Hier findest du Spiele, Wörter und Grammatik zum Wiederholen.';

  @override
  String get coachHomeTab0Title => 'Start';

  @override
  String get coachHomeTab0Body => 'Lernpfad & heutige Aufgaben an einem Ort';

  @override
  String get coachHomeTab1Title => 'Üben';

  @override
  String get coachHomeTab1Body => 'Spiele, Wörter & Grammatik zum Wiederholen';

  @override
  String get coachHomeTab2Title => 'Gye';

  @override
  String get coachHomeTab2Body => 'Erreicht gemeinsam eure Lernziele';

  @override
  String get coachHomeTab3Title => 'Profil';

  @override
  String get coachHomeTab3Body => 'Statistiken, Einstellungen & Konto';

  @override
  String get coachHomePathTitle => 'Lernpfad';

  @override
  String get coachHomePathBody =>
      'Schließ die Pakete der Reihe nach ab. Der Tiger wächst mit dir.';

  @override
  String get coachHomeBookTitle => 'Buchschnappschuss';

  @override
  String get coachHomeBookBody =>
      'Foto von deinem Lehrbuch direkt in die Wortliste';

  @override
  String get bookCaptureWebNotice =>
      '📱 „Buchseite einlesen“ funktioniert nur in der mobilen App (Kamera + Texterkennung auf dem Gerät).';

  @override
  String get bookshelfCreatePackNameHint => 'z. B. Schritt 1: Lektion 5';

  @override
  String get settingsMadeWith => 'Mit ❤ in Deutschland gemacht';

  @override
  String get coachChosungStep1Title => 'Rate mit Anlauten';

  @override
  String get coachChosungStep1Body =>
      'Füll die gepunkteten Felder aus und vervollständige das Wort';

  @override
  String get coachChosungStep2Title => 'Niveau & Schwierigkeit';

  @override
  String get coachChosungStep2Body =>
      'Wähle dein Level von A1 bis C2 und ob Vokale angezeigt werden';

  @override
  String get coachChosungStep3Title => 'Antwort eingeben';

  @override
  String get coachChosungStep3Body =>
      'Gib das vollständige koreanische Wort ein und bestätige';

  @override
  String get coachSilbenStep1Title => 'Silben-Kreuzworträtsel';

  @override
  String get coachSilbenStep1Body =>
      'Fülle das Gitter: Jede Reihe ist ein koreanisches Wort. Wörter kreuzen sich an gemeinsamen Silben. Die rot markierte Zelle ist ausgewählt.';

  @override
  String get coachSilbenStep2Title => 'Hinweise lesen';

  @override
  String get coachSilbenStep2Body =>
      'Der Pfeil zeigt die Richtung im Gitter. Bedeutung und Beispielsatz helfen. ○○ steht für das gesuchte Wort.';

  @override
  String get coachSilbenStep3Title => 'Silben antippen';

  @override
  String get coachSilbenStep3Body =>
      'Tippe unten eine Silbe, um die ausgewählte Zelle zu füllen. Richtige rasten grün ein, falsche schütteln kurz';

  @override
  String get coachWordleStep1Title => '6 Versuche';

  @override
  String get coachWordleStep1Body =>
      'Rate das gesuchte Wort. Du hast 6 Versuche.';

  @override
  String get coachWordleStep2Title => 'Hinweise nutzen';

  @override
  String get coachWordleStep2Body =>
      'Silbenzahl, Wortart und Bedeutung helfen dir beim Raten';

  @override
  String get coachWordleStep3Title => 'Eingabe & Farben';

  @override
  String get coachWordleStep3Body =>
      'Eingabe → Enter · 🟩 richtig · 🟨 falsche Position · ⬜ nicht enthalten';

  @override
  String get coachKkeunmariStep1Title => 'Letzter Buchstabe zählt';

  @override
  String get coachKkeunmariStep1Body =>
      'Fang dein Wort mit der hervorgehobenen Endsilbe an';

  @override
  String get coachKkeunmariStep2Title => 'Zug & Timer';

  @override
  String get coachKkeunmariStep2Body =>
      'Du hast 30 Sekunden pro Zug. Kannst du den Tiger schlagen?';

  @override
  String get coachKkeunmariStep3Title => 'Wort eingeben';

  @override
  String get coachKkeunmariStep3Body =>
      'Gib ein gültiges koreanisches Wort ein. Der Tiger antwortet automatisch.';

  @override
  String get coachListeningStep1Title => 'Situation wählen';

  @override
  String get coachListeningStep1Body =>
      'Tippe auf eine Karte, um die passende Situation auszuwählen';

  @override
  String get coachListeningStep2Title => 'Tempo';

  @override
  String get coachListeningStep2Body =>
      'Oben ein Tempo-Symbol. ? zeigt die Übersetzung auf der Zeile, nicht als Chip-Leiste.';

  @override
  String get coachListeningStep3Title => 'Zeile für Zeile';

  @override
  String get coachListeningStep3Body =>
      'Nach oben wischen für die nächste Zeile. Doppeltipp ist ein Like, nicht die Wortliste.';

  @override
  String get coachHangulTitle => 'Drei Tabs zum Hangul-Lernen';

  @override
  String get coachHangulBody =>
      'Übersicht zeigt alle Zeichen · Karten helfen beim Üben · Schreiben trainiert den Strich';

  @override
  String get coachGrammarStep1Title => 'Karte umdrehen';

  @override
  String get coachGrammarStep1Body =>
      'Tippe für Erklärung und Beispiele auf die Karte. Wische nach links zur nächsten und nach rechts zur vorherigen Karte.';

  @override
  String get coachGrammarStep2Title => 'Filtern & markieren';

  @override
  String get coachGrammarStep2Body =>
      'Nach dem Umdrehen kannst du nach oben wischen, wenn du das Muster verstanden hast. Für manche Karten gibt es eine kurze Übung.';

  @override
  String get coachSmalltalkStep1Title => 'Thema auswählen';

  @override
  String get coachSmalltalkStep1Body =>
      'Tippe auf das Themenfeld, um aus 18 Kategorien zu wählen';

  @override
  String get coachSmalltalkStep2Title => 'Aussprache & Wörterbuch';

  @override
  String get coachSmalltalkStep2Body =>
      'Tippe auf eine Karte, um sie anzuhören. Mit ＋ speicherst du den Ausdruck in deiner Wortliste.';

  @override
  String get coachScenarioStep1Title => 'Schritt für Schritt';

  @override
  String get coachScenarioStep1Body =>
      'Vokabeln → Dialog → Grammatik → Quests → Ergebnis. Geh diese Schritte der Reihe nach durch.';

  @override
  String get coachScenarioStep2Title => 'Weiter & Fortschritt';

  @override
  String get coachScenarioStep2Body =>
      'Tippe Weiter zum nächsten Schritt · der Balken oben zeigt deinen Fortschritt';

  @override
  String get coachReviewStep1Title => 'Karte aufdecken';

  @override
  String get coachReviewStep1Body =>
      'Denk zuerst an die Bedeutung. Tippe dann auf die Karte, um die Antwort zu sehen.';

  @override
  String get coachReviewStep2Title => 'Gewusst oder nicht?';

  @override
  String get coachReviewStep2Body =>
      '\"Gewusst\" verlängert das Intervall · \"Nicht gewusst\" bringt die Karte früher zurück. Nach dem Umdrehen geht auch Wischen: rechts = gewusst, links = nicht gewusst.';

  @override
  String get coachLegacyVocabTitle => 'Karteikarte';

  @override
  String get coachLegacyVocabBody =>
      'Antippen = umdrehen · lang halten = langsam vorlesen lassen';

  @override
  String get coachLearningPathTitle => 'Dein Lernpfad';

  @override
  String get coachLearningPathBody =>
      'Starte beim hervorgehobenen aktuellen Schritt und arbeite dich von dort aus weiter.';

  @override
  String get coachBookshelfStep1Title => 'Wortliste erstellen';

  @override
  String get coachBookshelfStep1Body =>
      'Tippe auf ＋ oben rechts, um eine eigene Wortliste anzulegen';

  @override
  String get coachBookshelfStep2Title => 'Gespeicherte Wörter suchen';

  @override
  String get coachBookshelfStep2Body =>
      'Tippe auf 🔍, um alle gespeicherten Wörter zu durchsuchen und nach Wortart zu filtern';

  @override
  String get coachCpEditStep1Title => 'Wörter hinzufügen';

  @override
  String get coachCpEditStep1Body =>
      'Tippe auf ＋ Wort hinzufügen · oder importiere per CSV · Foto · Auto-Ausfüllen';

  @override
  String get coachCpEditStep2Title => '4 Lernmodi';

  @override
  String get coachCpEditStep2Body =>
      'Karten · Zuordnen · Schreiben · Quiz. Wähle den Modus, der zu dir passt.';

  @override
  String get coachCpPlayTitle => 'Karteikarten lernen';

  @override
  String get coachCpPlayBody =>
      'Antippen = Karte umdrehen · \"Gewusst\" = Wort zum Wiederholen hinzufügen';

  @override
  String get coachCpQuizTitle => 'Bedeutung erraten';

  @override
  String get coachCpQuizBody =>
      'Wähle die richtige Bedeutung. Dein Ergebnis wird für die Wiederholung gespeichert.';

  @override
  String get coachCpMatchingTitle => 'Paare zuordnen';

  @override
  String get coachCpMatchingBody =>
      'Tippe links ein koreanisches Wort an, dann rechts die passende Bedeutung';

  @override
  String get coachCpTypingTitle => 'Wort eintippen';

  @override
  String get coachCpTypingBody =>
      'Sieh die Bedeutung und tippe das koreanische Wort ein. Das trainiert mehr als bloßes Wiedererkennen.';

  @override
  String get coachHardWordsTitle => 'Hartnäckige Wörter';

  @override
  String get coachHardWordsBody =>
      'Hier findest du Wörter, die dir noch schwerfallen. Du kannst sie gezielt wiederholen.';

  @override
  String get coachDojangTitle => 'Dancheong-Stempel sammeln';

  @override
  String get coachDojangBody =>
      'Schließe Vokabelpacks ab, um alle 25 Stempel freizuschalten';

  @override
  String get coachGyeStep1Title => 'Wochenziel';

  @override
  String get coachGyeStep1Body =>
      'Hier seht ihr euren gemeinsamen Fortschritt. Zusammen bleibt ihr leichter dran.';

  @override
  String get coachGyeStep2Title => 'Sticker senden';

  @override
  String get coachGyeStep2Body =>
      'Tippe auf den Smiley-Button, um einen Sticker zur Motivation zu senden';

  @override
  String get coachProfileTitle => 'Dein Konto';

  @override
  String get coachProfileBody =>
      'Verbinde dich mit Google. So bleiben Streak und Vokabeln bei einem Handywechsel erhalten.';

  @override
  String get coachStatsTitle => 'Lernstatistiken';

  @override
  String get coachStatsBody =>
      'Streak, XP und Trefferquote zeigen, wie weit du schon gekommen bist';

  @override
  String get coachQuestsTitle => 'Quests & Belohnungen';

  @override
  String get coachQuestsBody =>
      'Erledige Quests und erhalte Dekorationen für deine Hanok-Stuben';

  @override
  String get coachScenariosTitle => 'Situationsgespräche';

  @override
  String get coachScenariosBody =>
      'Tippe auf ein Szenario und übe echte Alltagssituationen. Alle Niveaus sind direkt verfügbar.';

  @override
  String get questRebuildRecordingInstruction =>
      'Bilde den Satz aus der Aufnahme nach. Achte auf die Reihenfolge der Wörter.';

  @override
  String get questSatzBauenInstruction =>
      'Tippe die Wörter in der richtigen Reihenfolge an';

  @override
  String get questCheckAnswer => 'Antwort prüfen';

  @override
  String get questReplayAudio => 'Erneut anhören';

  @override
  String get questListenAudio => 'Audio anhören';

  @override
  String get questBuildAnswerLabel => 'Deine Antwort bauen';

  @override
  String get questEmptyAnswerSlot => 'Leerer Antwortplatz';

  @override
  String get diktatInstruction => 'Hör zu und tippe, was du hörst';

  @override
  String get diktatAnswerLabel => 'Deine koreanische Antwort';

  @override
  String get diktatListenSlow => 'Audio langsam anhören';

  @override
  String get diktatSpacingHint => 'Fast! Achte auf die Wortabstände';

  @override
  String get diktatShowMeaning => 'Bedeutung zeigen';

  @override
  String get diktatMeaningKo => 'Auf Koreanisch';

  @override
  String get diktatSpellingHint => 'Fast richtig. Achte auf die Schreibweise.';

  @override
  String get questDiagOrder =>
      'Die Wörter stimmen, aber die Reihenfolge noch nicht.';

  @override
  String get questDiagParticle => 'Fast! Achte auf die Partikel (조사)';

  @override
  String get questDiagCount => 'Achte auf die Anzahl der Wörter';

  @override
  String get questDiagWord =>
      'Ein Wort passt nicht. Schau dir das markierte Wort an.';

  @override
  String get scenarioRoleplayTitle => 'Rollenspiel';

  @override
  String get scenarioRoleplayHint =>
      'Jetzt bist du dran. Baue die Antwort aus den Kacheln.';

  @override
  String get scenarioRoleplayTurn => 'Deine Antwort';

  @override
  String get scenarioRoleplayDoneTitle => 'Rollenspiel geschafft!';

  @override
  String get scenarioRoleplayDoneBody => 'Du hast das Gespräch selbst geführt.';

  @override
  String get scenarioWriteAfterRoleplayTitle =>
      'Antworte mit deinen eigenen Worten';

  @override
  String get scenarioWriteAfterRoleplayBody =>
      'Schreibe eine kurze koreanische Antwort für diese Situation. Die freiwillige Prüfung beeinflusst deine Punktzahl nicht.';

  @override
  String get scenarioWriteAfterRoleplayInputLabel => 'Dein koreanischer Satz';

  @override
  String get scenarioWriteAfterRoleplayInputHint =>
      'Schreibe eine kurze Antwort auf Koreanisch';

  @override
  String get scenarioWriteAfterRoleplayCheck => 'Satz prüfen';

  @override
  String get scenarioWriteAfterRoleplayChecking => 'Wird geprüft…';

  @override
  String get scenarioWriteAfterRoleplayDownload =>
      'Prüfung auf das Gerät laden';

  @override
  String get scenarioWriteAfterRoleplayDownloading => 'Prüfung wird geladen…';

  @override
  String get scenarioWriteAfterRoleplayOriginalLabel => 'Dein Original';

  @override
  String get scenarioWriteAfterRoleplaySuggestionLabel => 'Vorschlag';

  @override
  String get scenarioWriteAfterRoleplayChangesLabel => 'Geprüfte Änderungen';

  @override
  String get scenarioWriteAfterRoleplayChangeReasonUnavailable =>
      'Die Prüfung auf dem Gerät liefert keinen verifizierten Grund für jede einzelne Änderung.';

  @override
  String get scenarioWriteAfterRoleplaySceneGrammarReference =>
      'Grammatikhilfe aus dieser Szene';

  @override
  String get scenarioWriteAfterRoleplayWhyLabel => 'Grammatik dieser Szene';

  @override
  String get scenarioWriteAfterRoleplayNoChanges =>
      'Keine Änderung vorgeschlagen.';

  @override
  String get scenarioWriteAfterRoleplayFallbackTitle => 'Mit dieser Szene üben';

  @override
  String get scenarioWriteAfterRoleplayFallbackBody =>
      'Die automatische Prüfung ist hier nicht verfügbar. Du kannst deinen Satz trotzdem mit der belegten Szenensprache und Grammatik vergleichen.';

  @override
  String get scenarioWriteAfterRoleplayDownloadRequired =>
      'Lade die Prüfung auf das Gerät, bevor du deinen Satz prüfst.';

  @override
  String get scenarioWriteAfterRoleplayReady =>
      'Die Prüfung ist bereit. Tippe noch einmal auf Satz prüfen.';

  @override
  String get scenarioWriteAfterRoleplayAskCompanion =>
      'Nach der Grammatik dieser Szene fragen';

  @override
  String get scenarioWriteAfterRoleplayCompanionTitle =>
      'Erklärung aus dieser Szene';

  @override
  String get testerFeedbackCardTitle => 'Tiger-Check';

  @override
  String get testerFeedbackCardBody =>
      'Zwei kurze Auswahlen helfen uns, Hangul Sori besser zu machen.';

  @override
  String get testerFeedbackCardCta => 'Gib dem Tiger einen Hinweis';

  @override
  String get testerFeedbackCategoryBug => 'Fehler melden';

  @override
  String get testerFeedbackCategoryContent => 'Lerninhalt bewerten';

  @override
  String get testerFeedbackCategoryOther => 'Etwas anderes';

  @override
  String get testerFeedbackIssueAreaLabel => 'Was betrifft das Problem?';

  @override
  String get testerFeedbackIssueAreaUi => 'Anzeige';

  @override
  String get testerFeedbackIssueAreaAnswer => 'Antwort';

  @override
  String get testerFeedbackIssueAreaAudio => 'Audio';

  @override
  String get testerFeedbackIssueAreaTranslation => 'Übersetzung';

  @override
  String get testerFeedbackIssueAreaNavigation => 'Navigation';

  @override
  String get testerFeedbackIssueAreaOther => 'Etwas anderes';

  @override
  String get testerFeedbackContentSignalLabel =>
      'Wie war diese Übung für dich?';

  @override
  String get testerFeedbackContentSignalTooEasy => 'Zu leicht';

  @override
  String get testerFeedbackContentSignalRight => 'Genau richtig';

  @override
  String get testerFeedbackContentSignalTooHard => 'Zu schwer';

  @override
  String get testerFeedbackContentSignalUnclear => 'Unklar';

  @override
  String get testerFeedbackContentFocusLabel => 'Woran lag es?';

  @override
  String get testerFeedbackContentFocusExplanation => 'Erklärung';

  @override
  String get testerFeedbackContentFocusExamples => 'Beispiele';

  @override
  String get testerFeedbackContentFocusQuestions => 'Aufgaben';

  @override
  String get testerFeedbackContentFocusPace => 'Tempo';

  @override
  String get testerFeedbackContentFocusAudio => 'Audio';

  @override
  String get testerFeedbackContentFocusTranslation => 'Übersetzung';

  @override
  String get testerFeedbackContentFocusOther => 'Etwas anderes';

  @override
  String get testerFeedbackPulseLearningPrompt =>
      'Wie war diese Übung für dich?';

  @override
  String get testerFeedbackPulseBookPrompt =>
      'Wie zuverlässig wirkte dieses Ergebnis?';

  @override
  String get testerFeedbackPulseQuestPrompt => 'Hat sich diese Quest gelohnt?';

  @override
  String get testerFeedbackPulseMilestonePrompt =>
      'Hat dich diese Feier motiviert?';

  @override
  String get testerFeedbackPulseReasonPrompt => 'Woran lag es?';

  @override
  String get testerFeedbackPulsePositiveReasonPrompt =>
      'Was hat gut funktioniert?';

  @override
  String get testerFeedbackExperienceReasonPrompt =>
      'Was hat deine Einschätzung beeinflusst?';

  @override
  String get testerFeedbackBookSignalPositive => 'Wirkt richtig';

  @override
  String get testerFeedbackBookSignalMixed => 'Teilweise richtig';

  @override
  String get testerFeedbackBookSignalNegative => 'Wirkt nicht richtig';

  @override
  String get testerFeedbackBookSignalUnsure => 'Nicht sicher';

  @override
  String get testerFeedbackQuestSignalPositive => 'Sehr motivierend';

  @override
  String get testerFeedbackQuestSignalMixed => 'Nettes Extra';

  @override
  String get testerFeedbackQuestSignalNegative => 'Nicht motivierend';

  @override
  String get testerFeedbackQuestSignalUnsure => 'Nicht verstanden';

  @override
  String get testerFeedbackMilestoneSignalPositive => 'Hat mich gefreut';

  @override
  String get testerFeedbackMilestoneSignalMixed => 'Schön';

  @override
  String get testerFeedbackMilestoneSignalNegative => 'Zu viel';

  @override
  String get testerFeedbackMilestoneSignalUnsure => 'Nicht bedeutsam';

  @override
  String get testerFeedbackExperienceFocusKoreanText => 'Koreanischer Text';

  @override
  String get testerFeedbackExperienceFocusWordMeanings => 'Wortbedeutungen';

  @override
  String get testerFeedbackExperienceFocusGrammar => 'Grammatik';

  @override
  String get testerFeedbackExperienceFocusTranslation => 'Übersetzung';

  @override
  String get testerFeedbackExperienceFocusResultMissing => 'Ergebnis fehlt';

  @override
  String get testerFeedbackExperienceFocusGoal => 'Ziel';

  @override
  String get testerFeedbackExperienceFocusDifficulty => 'Schwierigkeit';

  @override
  String get testerFeedbackExperienceFocusReward => 'Belohnung';

  @override
  String get testerFeedbackExperienceFocusInstructions => 'Anleitung';

  @override
  String get testerFeedbackExperienceFocusLength => 'Dauer';

  @override
  String get testerFeedbackExperienceFocusTiming => 'Zeitpunkt';

  @override
  String get testerFeedbackExperienceFocusVisuals => 'Optik';

  @override
  String get testerFeedbackExperienceFocusMessage => 'Text';

  @override
  String get testerFeedbackExperienceFocusFrequency => 'Häufigkeit';

  @override
  String get testerFeedbackExperienceFocusOther => 'Etwas anderes';

  @override
  String get testerFeedbackBugExpectedLabel => 'Was sollte passieren?';

  @override
  String get testerFeedbackBugExpectedHint =>
      'Beschreibe kurz das erwartete Verhalten.';

  @override
  String get testerFeedbackBugActualLabel => 'Was ist stattdessen passiert?';

  @override
  String get testerFeedbackBugActualHint =>
      'Beschreibe kurz das tatsächliche Verhalten.';

  @override
  String get testerFeedbackBugFrequencyLabel => 'Wie oft ist das passiert?';

  @override
  String get testerFeedbackBugFrequencyEveryTime => 'Jedes Mal';

  @override
  String get testerFeedbackBugFrequencySometimes => 'Manchmal';

  @override
  String get testerFeedbackBugFrequencyOnce => 'Einmal';

  @override
  String get testerFeedbackBugImpactLabel =>
      'Wie stark hat es dich beeinträchtigt?';

  @override
  String get testerFeedbackBugImpactCanContinue => 'Ich konnte weitermachen';

  @override
  String get testerFeedbackBugImpactSlowsLearning => 'Es hat mich aufgehalten';

  @override
  String get testerFeedbackBugImpactBlocksLearning =>
      'Ich konnte nicht weitermachen';

  @override
  String get testerFeedbackBugRequired =>
      'Fülle bitte alle Pflichtfelder des Fehlerberichts aus.';

  @override
  String get testerFeedbackMessageLabel => 'Optionaler Hinweis';

  @override
  String get testerFeedbackMessageHint => 'Möchtest du noch etwas ergänzen?';

  @override
  String get testerFeedbackOtherMessageLabel => 'Dein Hinweis';

  @override
  String get testerFeedbackOtherMessageHint =>
      'Was möchtest du uns noch sagen?';

  @override
  String get testerFeedbackMessageRequired =>
      'Bitte schreibe eine kurze Nachricht.';

  @override
  String get testerFeedbackContentFeedbackRequired =>
      'Wähle bitte ein Signal und einen Schwerpunkt aus.';

  @override
  String get testerFeedbackMessageTooLong =>
      'Deine Nachricht darf höchstens 1.000 Zeichen lang sein.';

  @override
  String get testerFeedbackSubmit => 'Check senden';

  @override
  String get testerFeedbackCancel => 'Abbrechen';

  @override
  String get testerFeedbackBack => 'Zurück';

  @override
  String get testerFeedbackSubmitting => 'Feedback wird gesendet …';

  @override
  String get testerFeedbackSubmitted =>
      'Danke. Dein Feedback hilft uns, besser zu werden.';

  @override
  String get testerFeedbackStampAccepted => 'Stempel gesammelt!';

  @override
  String get testerFeedbackPending =>
      'Auf diesem Gerät gespeichert. Wir senden es, sobald du wieder online bist.';

  @override
  String get testerFeedbackSubmitFailed =>
      'Feedback konnte noch nicht gesendet werden.';

  @override
  String get testerFeedbackRetry => 'Erneut versuchen';

  @override
  String get testerFeedbackPrivacyReminder =>
      'Nenne bitte keine Kontaktdaten, Antworten, persönlichen Daten oder Screenshots.';

  @override
  String get testerFeedbackMissionScenario => 'Ein Szenario abschließen';

  @override
  String get testerFeedbackMissionWordWork => 'Mit Wörtern üben';

  @override
  String get testerFeedbackMissionListening => 'Eine Hörübung abschließen';

  @override
  String get testerFeedbackMissionGames => 'Eine Spielrunde abschließen';

  @override
  String get testerFeedbackMissionLanguageForm => 'Grammatik oder Hangul üben';

  @override
  String get testerFeedbackCompleteGrammar => 'Grammatikübung abschließen';

  @override
  String get testerFeedbackCompleteDailyHangul =>
      'Heutiges Zeichen abschließen';

  @override
  String get testerFeedbackPromptScenario =>
      'Gab es eine Stelle, die du in dieser Situation wirklich sagen würdest?';

  @override
  String get testerFeedbackPromptWordWork =>
      'Fühlen sich diese Wörter nützlich und einprägsam an?';

  @override
  String get testerFeedbackPromptGrammar =>
      'Machen Erklärung und Beispiele die Regel verständlich?';

  @override
  String get testerFeedbackPromptHangul =>
      'Fühlt sich die Verbindung zwischen Buchstabenform und Laut natürlich an?';

  @override
  String get testerFeedbackPromptGame =>
      'Würdest du dieses Spiel noch einmal spielen? Was würdest du ändern?';

  @override
  String get testerFeedbackPromptListening =>
      'Sind Tempo und Stimmen gut verständlich?';

  @override
  String get testerFeedbackPromptGeneric =>
      'Was würde diese Lernaktivität besser machen?';

  @override
  String testerFeedbackPassportProgress(int completed, int total) {
    return 'Testerpass $completed / $total';
  }

  @override
  String testerFeedbackNextMission(String mission) {
    return 'Nächste Beta-Mission: $mission';
  }

  @override
  String get placementTitle => 'Kurzer Einstufungscheck';

  @override
  String get placementSkip => 'Das weiß ich noch nicht';

  @override
  String get placementScope =>
      '18 Fragen von A1 bis C2. Für eine Empfehlung brauchst du auf jeder Stufe bis dahin mindestens zwei richtige Antworten. Der Check prüft das Verstehen, nicht das Sprechen oder Schreiben, und ist kein Sprachzertifikat.';

  @override
  String get coursePreviewTitle => 'Lerninhalte ansehen';

  @override
  String get coursePreviewBody =>
      'Entdecke Themen, Lernziele und Übungen von A1 bis C2. Das Anschauen ändert weder deinen Startpunkt noch deinen Lernfortschritt.';

  @override
  String get hanokHowTitle => 'Wie wächst mein Hanok?';

  @override
  String get hanokHowBody =>
      'Öffne deinen Lernpfad und schließe eine Lerneinheit mit den zugehörigen Übungen und Prüfungen ab. Abgeschlossene Einheiten von A1 bis B2 bringen den Hanok hier voran. Ein höher gewählter Startpunkt oder das Wiederholen einer bereits abgeschlossenen Einheit bringt keinen zusätzlichen Baufortschritt. Die Bauphasen kannst du auch separat erkunden; allein durch das Anschauen wächst dein Hanok nicht.';

  @override
  String get hanokHowAction => 'Meinen Lernpfad öffnen';

  @override
  String get dictionaryOfflineSourceRole =>
      'Offline-Prüfung von Nomen für die Wortkette; nur Stichwörter, keine Definitionen.';

  @override
  String placementProgress(Object current, Object total) {
    return 'Frage $current von $total';
  }

  @override
  String get placementNoRecording =>
      'Keine Aufnahme. Wähle einfach die beste Antwort.';

  @override
  String get placementSeeRecommendation => 'Empfehlung ansehen';

  @override
  String get placementRecommendedStart => 'Empfohlener Start';

  @override
  String placementScoreSummary(Object correct, Object total) {
    return 'Du hattest $correct von $total richtig. Das ist nur eine Empfehlung: Du kannst jede Stufe wählen.';
  }

  @override
  String placementStartAt(Object level) {
    return 'Mit $level starten';
  }

  @override
  String get placementChooseYourself => 'Oder selbst wählen';

  @override
  String get courseMissionTitle => 'Deine nächste Mission';

  @override
  String get courseMissionTitleShort => 'Lernpfad-Mission';

  @override
  String get courseMissionLoadError =>
      'Der Lernpfad konnte nicht geladen werden.';

  @override
  String get courseMissionCompleteTitle => 'Mission abgeschlossen';

  @override
  String get courseMissionCompleteBody =>
      'Du hast alle Lernschritte dieser Mission abgeschlossen.';

  @override
  String get courseMissionNow => 'jetzt';

  @override
  String get courseMissionPreviewTag => 'Vorschau';

  @override
  String get courseMissionStartPractice => 'Übung starten';

  @override
  String courseMissionBriefScene(String scene) {
    return 'Deine nächste Szene: $scene';
  }

  @override
  String courseMissionBriefTime(int minutes) {
    return '$minutes Min. bis zur Szene';
  }

  @override
  String courseMissionBriefStepMeta(int current, int total, int minutes) {
    return 'Schritt $current von $total · $minutes Min.';
  }

  @override
  String courseMissionBriefRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere Schritte bleiben nach diesem Überblick bereit.',
      one: '1 weiterer Schritt bleibt nach diesem Überblick bereit.',
    );
    return '$_temp0';
  }

  @override
  String get courseMissionBriefStart => 'Schritt 1 starten';

  @override
  String get courseMissionBriefWhy => 'Warum diese Szene?';

  @override
  String get courseMissionBriefStepVocab => 'Schlüsselwörter hören';

  @override
  String get courseMissionBriefStepGrammar => 'Den Satz bauen';

  @override
  String get courseMissionBriefStepCloze => 'Fehlende Wörter wählen';

  @override
  String get courseMissionBriefStepSatz => 'Den Satz zusammensetzen';

  @override
  String get courseMissionBriefStepScenario => 'In der Szene sprechen';

  @override
  String get courseMissionBriefStepSmalltalk => 'In der Situation antworten';

  @override
  String get courseMissionBriefListenTitle => 'Höre die Situation';

  @override
  String get courseMissionBriefListenBody => 'Erkenne die höfliche Form';

  @override
  String get courseMissionBriefBuildTitle => 'Baue deinen Satz';

  @override
  String get courseMissionBriefBuildBody => 'Wähle die fehlenden Wörter';

  @override
  String get courseMissionBriefCheckpointTitle => 'Mach den Abschlusscheck';

  @override
  String get courseMissionBriefCheckpointBody =>
      'Löse die letzte Aufgabe dieser Mission';

  @override
  String get courseMissionBriefSceneTitle => 'Sprich in der Szene';

  @override
  String get courseMissionBriefSceneBody => 'Eine echte Antwort, kein Raten';

  @override
  String get courseMissionBriefListenCta => 'Jetzt hören';

  @override
  String get courseMissionBriefBuildCta => 'Jetzt bauen';

  @override
  String get courseMissionBriefCheckpointCta => 'Abschlusscheck starten';

  @override
  String get courseMissionBriefSceneCta => 'Szene beginnen';

  @override
  String courseMissionBriefMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String get courseMissionPreviewNotice =>
      'Du kannst diese Mission ansehen. Punkte und Fortschritt zählen erst, wenn sie aktiv ist.';

  @override
  String get courseReassessmentTitle => 'Fähigkeit nachweisen';

  @override
  String get courseReassessmentEyebrow => 'PRODUKTIVER NACHWEIS';

  @override
  String get courseReassessmentLoading => 'Deine Aufgabe wird vorbereitet.';

  @override
  String get courseReassessmentLoadError =>
      'Dieser Nachweis konnte nicht sicher geladen werden.';

  @override
  String get courseReassessmentError =>
      'Der Nachweis konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String courseReassessmentStep(int current, int total) {
    return 'Nachweis $current von $total';
  }

  @override
  String courseReassessmentProjectStep(int current, int total) {
    return 'Projektschritt $current von $total';
  }

  @override
  String get courseReassessmentRole => 'Deine Rolle';

  @override
  String get courseReassessmentPrivacy =>
      'Freie Texte und Notizen werden weder an Firebase noch an Analytics gesendet. Ein verifizierter Sprechnachweis bleibt deaktiviert, bis die gesonderte Einwilligung und der datensparsame Dienst bereit sind.';

  @override
  String get courseReassessmentAnswer => 'Deine koreanische Antwort';

  @override
  String get courseReassessmentAnswerHint =>
      'Schreibe die Aussage in deinen eigenen Worten.';

  @override
  String courseReassessmentLength(int minimum, int maximum) {
    return '$minimum bis $maximum koreanische Zeichen';
  }

  @override
  String courseReassessmentEvidencePoint(int index) {
    return 'Belegpunkt $index';
  }

  @override
  String get courseReassessmentEvidencePointHint =>
      'Formuliere diesen Punkt auf Koreanisch und übernimm ihn in deine Gesamtantwort.';

  @override
  String get courseReassessmentSourceForPoint => 'Quelle für diesen Punkt';

  @override
  String get courseReassessmentSources => 'Materialien vergleichen';

  @override
  String courseReassessmentSource(int index) {
    return 'Quelle $index';
  }

  @override
  String get courseReassessmentProjectReviewTitle =>
      'Quellen vor der Antwort prüfen';

  @override
  String get courseReassessmentProjectReviewBody =>
      'Lies jede neu eingeführte Quelle und öffne ihren Herkunftshinweis. Gespeichert werden nur die Quellen-IDs, nicht deine Notizen.';

  @override
  String get courseReassessmentProjectMarkReviewed =>
      'Ich habe diese Quelle gelesen und verglichen';

  @override
  String get courseReassessmentProjectShowProvenance => 'Herkunft anzeigen';

  @override
  String get courseReassessmentProjectHideProvenance => 'Herkunft ausblenden';

  @override
  String get courseReassessmentProjectCompleteReview =>
      'Quellenprüfung abschließen';

  @override
  String get courseReassessmentProjectReviewing => 'Quellen werden geprüft …';

  @override
  String get courseReassessmentProjectReviewIncomplete =>
      'Lies jede Quelle und öffne jeden Herkunftshinweis, bevor du fortfährst.';

  @override
  String get courseReassessmentConnectSources =>
      'Beziehungen zwischen den Quellen markieren';

  @override
  String get courseReassessmentRelationship => 'Rolle dieser Quelle';

  @override
  String get courseReassessmentSubmit => 'Antwort prüfen';

  @override
  String get courseReassessmentSubmitEvidence => 'Quellenverknüpfung prüfen';

  @override
  String get courseReassessmentChecking => 'Wird geprüft …';

  @override
  String get courseReassessmentOralUnavailableTitle =>
      'Verifizierter Sprechnachweis ist noch nicht verfügbar';

  @override
  String get courseReassessmentOralUnavailableBody =>
      'Die aktuelle zehnsekündige Nachsprechübung trainiert nur die Aussprache und darf dieses Fähigkeitssiegel nicht vergeben. Eine eigene 45- bis 120-sekündige freie Sprechprüfung wird erst nach Prüfung von Einwilligung, Datenschutz und Bewertung freigeschaltet.';

  @override
  String get courseReassessmentPrerequisiteTitle =>
      'Ein früherer Nachweis fehlt noch';

  @override
  String get courseReassessmentPrerequisiteBody =>
      'Schließe zuerst den verknüpften Nachweis ab. Dein Lernpfad-Zeiger wird dabei nicht zurückgesetzt.';

  @override
  String get courseReassessmentOpenPrerequisite => 'Fehlenden Nachweis öffnen';

  @override
  String get courseReassessmentPassedTitle => 'Nachweis bestanden';

  @override
  String courseReassessmentPassedBody(int score) {
    return '$score %. Nur das Ergebnis und seine genaue Aufgabenherkunft wurden gespeichert.';
  }

  @override
  String get courseReassessmentTryAgainTitle => 'Noch nicht sicher genug';

  @override
  String courseReassessmentTryAgainBody(int score) {
    return '$score %. Deine Antwort wurde nicht gespeichert. Du kannst sie direkt überarbeiten.';
  }

  @override
  String get courseReassessmentContinue => 'Nächsten Nachweis öffnen';

  @override
  String get courseReassessmentRetry => 'Antwort überarbeiten';

  @override
  String get courseReassessmentFinish => 'Fertig';

  @override
  String get courseReassessmentCompleteTitle =>
      'Sprechen und Schreiben bestätigt';

  @override
  String get courseReassessmentCompleteBody =>
      'Alle erforderlichen produktiven Nachweise für diese Fähigkeit sind geprüft. Deine Lernpfad-Position ist unverändert geblieben.';

  @override
  String get courseReassessmentModeGuidedProduction =>
      'Geführte eigene Antwort';

  @override
  String get courseReassessmentModeDictation => 'Diktat';

  @override
  String get courseReassessmentModeConnectedProduction =>
      'Zusammenhängend schreiben';

  @override
  String get courseReassessmentModeOpenWriting => 'Offen schreiben';

  @override
  String get courseReassessmentModeOral => 'Mündlich vortragen';

  @override
  String get courseReassessmentModeConnectedEvidence => 'Quellen verknüpfen';

  @override
  String get courseReassessmentRoleSupport => 'stützt die Aussage';

  @override
  String get courseReassessmentRoleContrast => 'zeigt einen Gegensatz';

  @override
  String get courseReassessmentRoleLimitation => 'begrenzt die Aussage';

  @override
  String get courseReassessmentRoleComplement => 'ergänzt die Aussage';

  @override
  String get courseReassessmentRoleContext => 'liefert Kontext';

  @override
  String get courseReassessmentRoleStakeholder =>
      'zeigt eine betroffene Perspektive';

  @override
  String get courseReassessmentRoleCounterexample =>
      'liefert ein Gegenbeispiel';

  @override
  String get courseSectionToday => 'Was heute zählt';

  @override
  String get courseSectionFamilies => 'Ausdrucksfamilien';

  @override
  String get courseSectionSurfaces => 'Karten aus dem echten Alltag';

  @override
  String get courseSectionRepair => 'Kurz korrigieren';

  @override
  String get courseSectionPractice => 'Missionsübungen';

  @override
  String get coursePracticeVocab => 'Wortschatz üben';

  @override
  String get coursePracticeGrammar => 'Grammatikkarten';

  @override
  String get coursePracticeCloze => 'Lückentext';

  @override
  String get coursePracticeSatz => 'Satz bauen';

  @override
  String get coursePracticeScenario => 'Szenario-Checkpoint';

  @override
  String get coursePracticeSmalltalk => 'Small Talk';

  @override
  String get courseCheckpointCheck => 'Kurz prüfen';

  @override
  String get courseCheckpointGrammarPrompt =>
      'Welches Muster passt zu diesem Beispiel?';

  @override
  String get courseCheckpointSmalltalkPrompt =>
      'Für welche Beziehung ist dieser Satz sicher?';

  @override
  String get courseCheckpointCorrect =>
      'Richtig. Diese Mission hat einen Nachweis erhalten.';

  @override
  String get courseCheckpointIncorrect =>
      'Noch einmal ansehen. Die sichere Wahl ist markiert.';

  @override
  String get courseCheckpointSaved => 'In dieser Sitzung bereits gespeichert.';

  @override
  String get courseCheckpointSaveError =>
      'Dein Fortschritt konnte nicht gespeichert werden. Bitte versuche es noch einmal.';

  @override
  String get courseStatePreview => 'Vorschau';

  @override
  String get courseStateIntroduced => 'Eingeführt';

  @override
  String get courseStatePractice => 'Üben';

  @override
  String get courseStateCheckpointPassed => 'Checkpoint geschafft';

  @override
  String get courseStateReviewDue => 'Kurz korrigieren';

  @override
  String get courseStateStable => 'Sicher';

  @override
  String get courseAxisBatchim => 'Endkonsonant (받침)';

  @override
  String get courseAxisSentenceRole => 'Satzrolle';

  @override
  String get courseAxisRelationship => 'Beziehung und Situation';

  @override
  String get courseAxisSetting => 'Ort und Anlass';

  @override
  String get courseUsageOfficial => 'offizieller Rahmen';

  @override
  String get courseUsageEverydayPolite => 'höflicher Alltag';

  @override
  String get courseUsageCloseOnly => 'nur bei enger Beziehung';

  @override
  String get courseUsageOfficialOrService => 'offiziell oder im Service';

  @override
  String get courseUsageFriendlyPolite => 'freundlich und höflich';

  @override
  String get courseUsageServiceRequest => 'Service-Anfrage';

  @override
  String get courseUsagePaymentNotice => 'Zahlungshinweis';

  @override
  String get moduleBadgeNew => 'NEU';

  @override
  String get moduleBadgeDue => 'FÄLLIG';

  @override
  String get homeMadangEyebrow => 'Heute im Sarangbang';

  @override
  String get homeSarangbangCta => 'Im Sarangbang lernen';

  @override
  String get homeTodayEyebrow => 'Deine Handlung für heute';

  @override
  String get homeTodayFirst => 'Heute zuerst';

  @override
  String get homeTodayMissionStart => 'Diese Szene beginnen';

  @override
  String get homeTodayCourseAction => 'Diese Handlung üben';

  @override
  String get homeTodayPackAction => 'Diese Wörter üben';

  @override
  String get homeTodayReviewAction => 'Wiederholen';

  @override
  String get homeTodayScenarioAction => 'Diese Szene üben';

  @override
  String get homeTodayPackDescription =>
      'Übe die Wörter, die du als Nächstes brauchst.';

  @override
  String homeTodayReviewMission(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Wörter im Kontext wiederholen',
      one: '1 Wort im Kontext wiederholen',
    );
    return '$_temp0';
  }

  @override
  String get homeTodayReviewDescription =>
      'Gib deinen sicheren Sätzen eine Stimme.';

  @override
  String homeTodayReviewLead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Wörter sind bereit, bevor etwas Neues dazukommt.',
      one: '1 Wort ist bereit, bevor etwas Neues dazukommt.',
    );
    return '$_temp0';
  }

  @override
  String get homeTodayNextAction => 'Deine nächste Handlung';

  @override
  String get homeTodayReviewReasonTitle => 'Warum heute wiederholen?';

  @override
  String get homeTodayReviewReason =>
      'Damit Begrüßungen, Bitten und Antworten in der nächsten Szene schneller verfügbar sind.';

  @override
  String get homeTodayReviewTime =>
      'ca. 3 Minuten · danach geht dein Weg weiter';

  @override
  String get homeUnavailableEyebrow => 'Verbindung pausiert';

  @override
  String get homeUnavailableTitle => 'Dein Weg wartet auf dich.';

  @override
  String get homeUnavailableDescription =>
      'Neue Gruppen- und Kontoaktionen brauchen kurz Internet. Deine gespeicherten Wiederholungen sind bereit.';

  @override
  String get homeUnavailableDescriptionNoReview =>
      'Neue Gruppen- und Kontoaktionen brauchen kurz Internet. Versuche die Verbindung erneut.';

  @override
  String get homeUnavailableSafeTitle => 'Jetzt sicher möglich';

  @override
  String get homeUnavailableSafeBody =>
      'Gespeicherte Wörter wiederholen und bisherige Inhalte ansehen.';

  @override
  String get homeUnavailableCta => 'Gespeicherte Wörter wiederholen';

  @override
  String get homeUnavailableRetry => 'Erneut verbinden';

  @override
  String get homeUnavailableRetryGeneric => 'Erneut versuchen';

  @override
  String get homeRemoteUnavailableEyebrow => 'Dienst kurz pausiert';

  @override
  String get homeRemoteUnavailableTitle => 'Dein Weg bleibt erhalten.';

  @override
  String get homeRemoteUnavailableDescription =>
      'Der Onlinedienst antwortet gerade nicht. Deine gespeicherten Wiederholungen sind bereit.';

  @override
  String get homeRemoteUnavailableDescriptionNoReview =>
      'Der Onlinedienst antwortet gerade nicht. Versuche es gleich noch einmal.';

  @override
  String get homeLocalUnavailableEyebrow => 'Heute braucht einen neuen Versuch';

  @override
  String get homeLocalUnavailableTitle =>
      'Dein gespeichertes Lernen bleibt sicher.';

  @override
  String get homeLocalUnavailableDescription =>
      'Heute konnte nicht aus den lokalen Lerndaten vorbereitet werden. Deine gespeicherten Wiederholungen sind weiterhin bereit.';

  @override
  String get homeLocalUnavailableDescriptionNoReview =>
      'Heute konnte nicht aus den lokalen Lerndaten vorbereitet werden. Versuche, es erneut zu laden.';

  @override
  String get homeEmptyCta => 'Gespeicherte Wörter wiederholen';

  @override
  String get homeTodayScenarioDescription =>
      'Höre zu, wähle und sprich die Szene.';

  @override
  String get homeHanokPreviewTitle => 'Mein Hanok';

  @override
  String get homeHanokPreviewBody => 'Dein Lernen lässt deinen Hanok wachsen.';

  @override
  String get homeHanokPreviewCta => 'Mein Hanok öffnen';

  @override
  String homeFocusDate(String weekday) {
    return 'Heute · $weekday';
  }

  @override
  String get homeFocusBuildTitle => 'Dein Haus wächst mit echtem Können.';

  @override
  String get homeFocusMore => 'Weitere Lernmöglichkeiten';

  @override
  String get homeFocusLess => 'Weitere Lernmöglichkeiten ausblenden';

  @override
  String get homeFocusLaterTitle => 'Später heute';

  @override
  String homeFocusLaterBody(int count) {
    return '$count Wiederholungen bleiben nach deiner ersten Handlung bereit.';
  }

  @override
  String get sarangbangTitle => 'Studierstube';

  @override
  String get sarangbangEmptyTitle => 'Noch nichts zum Einrichten';

  @override
  String get sarangbangEmptyBody =>
      'Schließe Quests ab und öffne dein Bojagi-Bündel. Danach kannst du die Stube einrichten.';

  @override
  String get sarangbangPickTitle => 'Was soll hierhin?';

  @override
  String get sarangbangClear => 'Platz frei lassen';

  @override
  String get sarangbangHubDesc => 'Lerne im Sarangbang weiter.';

  @override
  String get bojagiTitle => 'Bojagi-Bündel';

  @override
  String get bojagiPickTitle => 'Such dir eins aus';

  @override
  String bojagiChooseDecoration(String name) {
    return '$name auswählen';
  }

  @override
  String get bojagiAllOwnedTitle => 'Nichts Neues drin';

  @override
  String get bojagiRetry => 'Nochmal versuchen';

  @override
  String get bojagiClaimedTitle => 'Bekommen!';

  @override
  String bojagiClaimedAnnouncement(String name) {
    return 'Bekommen: $name';
  }

  @override
  String get bojagiGoToRoom => 'In der Stube aufstellen';

  @override
  String get bojagiCollectionCompleteTitle => 'Sammlung vollständig';

  @override
  String get hanokWorldTitle => 'Meine Hanok-Welt';

  @override
  String get ilduWorldTitle => 'Mein Ildu Gotaek';

  @override
  String get ilduWorldPanHint =>
      'Wische seitwärts, um den nächsten Hof zu sehen.';

  @override
  String get ilduWorldRotateBuildingHint =>
      'Verschiebe es auf der Karte mit einem Finger; ändere seine Größe mit zwei Fingern; wische über die Vorschau, um es zu drehen.';

  @override
  String get ilduWorldZoomInBuilding => 'Gebäude vergrößern';

  @override
  String get ilduWorldZoomOutBuilding => 'Gebäude verkleinern';

  @override
  String get ilduWorldResetBuildingZoom => 'Zoom zurücksetzen';

  @override
  String get ilduWorldBuildingScale => 'Gebäudegröße';

  @override
  String get ilduWorldShrinkBuilding => 'Gebäude verkleinern';

  @override
  String get ilduWorldEnlargeBuilding => 'Gebäude vergrößern';

  @override
  String get ilduWorldGateHeritageDetail =>
      'Außen bleiben die Spruchtafeln 忠孝傳家 erhalten; innen hängen fünf Jeongnyeo-Gedenktafeln über dem Tor.';

  @override
  String get ilduWorldEvidenceNote =>
      'Nur bestätigtes Lernen lässt Gebäude erscheinen.';

  @override
  String ilduWorldBuiltCount(int built, int total) {
    return '$built von $total Gebäuden';
  }

  @override
  String get ilduWorldOpenState => 'Geöffnet';

  @override
  String get ilduWorldPlannedState => 'Bauplatz';

  @override
  String get ilduWorldRecommended => 'Als Nächstes empfohlen';

  @override
  String get ilduWorldStartRecommended => 'Empfohlene Mission starten';

  @override
  String get ilduWorldExplore => 'Ort erkunden';

  @override
  String get ilduWorldDecorate => 'Hof gestalten';

  @override
  String get ilduWorldCulture => 'Kultureller Kontext';

  @override
  String get ilduWorldLockedEyebrow => 'Eine Levelwahl allein öffnet nichts';

  @override
  String ilduWorldLockedTitle(Object level) {
    return 'Schließe bestätigte Lernschritte auf $level ab.';
  }

  @override
  String get ilduWorldLockedBody =>
      'Bestätigte Lernnachweise machen aus diesem Bauplatz ein vollständiges Gebäude. Einstufung und freies Ansehen zählen nicht.';

  @override
  String get ilduWorldLockedCta => 'Passende Mission ansehen';

  @override
  String get ilduWorldDecorBody =>
      'Größe und Ausrichtung bleiben fest. Ziehe ein Stück frei innerhalb der erlaubten Höfe.';

  @override
  String get ilduWorldDecorDone => 'Fertig';

  @override
  String get ilduWorldDecorPlace => 'Platzieren';

  @override
  String get ilduWorldDecorAfterEstate => 'Nach allen elf Gebäuden';

  @override
  String get ilduWorldSaveError =>
      'Die Hofgestaltung konnte nicht lokal gespeichert werden.';

  @override
  String get hanokWorldIntro =>
      'Setz dein Lernen dort fort, wo dein Hanok wächst. Jedes gebaute Gebäude führt dich zu einem Bereich von Hangul Sori.';

  @override
  String get hanokWorldLegacyTitle => 'Dein Hof wächst';

  @override
  String get hanokWorldLegacyBody =>
      'Schließe A1 und A2 ab. Mit deinem ersten Fortschritt in B1 öffnet sich die große Hanok-Karte.';

  @override
  String get hanokWorldOpenSarangbang => 'Im Sarangbang lernen';

  @override
  String get hanokWorldProgress => 'Baufortschritt deiner Hanok';

  @override
  String hanokWorldOpenPlace(String place) {
    return 'Nach $place gehen';
  }

  @override
  String get sarangbangStudyTitle => 'Sarangbang';

  @override
  String get sarangbangStudyIntroTitle => 'Was du heute gelernt hast';

  @override
  String get sarangbangStudyIntroBody =>
      'Hier findest du deine heutigen Lernfortschritte.';

  @override
  String get sarangbangStudySceneLabel => 'Dein Lernzimmer';

  @override
  String get sarangbangStudyFurnish => 'Studierstube einrichten';

  @override
  String get sarangbangFurnishTitle => 'Einrichten';

  @override
  String get sarangbangFurnishBody =>
      'Du erhältst neue Gegenstände als klar gekennzeichnete Belohnungen.';

  @override
  String get sarangbangFurnishLockedTitle =>
      'Erst das Sarangchae, dann die Einrichtung';

  @override
  String get sarangbangFurnishLockedBody =>
      'Deine Gegenstände sind gut aufgehoben. Sobald das Sarangchae fertig gebaut ist, kannst du sie hier aufstellen.';

  @override
  String get sarangbangStoredTitle => 'Heute gesammelt';

  @override
  String get sarangbangStoredEmpty =>
      'Neue Ausdrücke und gemeisterte Szenen erscheinen hier, sobald du sie freigeschaltet hast.';

  @override
  String sarangbangStoredBody(Object detail) {
    return '$detail · Deine aktuelle Szene bleibt auf der Startseite ausgewählt.';
  }

  @override
  String sarangbangStoredRecord(int expressions, int scenes, int beams) {
    String _temp0 = intl.Intl.pluralLogic(
      expressions,
      locale: localeName,
      other: '$expressions Ausdrücke',
      one: '1 Ausdruck',
      zero: 'Keine Ausdrücke',
    );
    String _temp1 = intl.Intl.pluralLogic(
      scenes,
      locale: localeName,
      other: '$scenes gemeisterte Szenen',
      one: '1 gemeisterte Szene',
      zero: 'keine gemeisterte Szene',
    );
    String _temp2 = intl.Intl.pluralLogic(
      beams,
      locale: localeName,
      other: '$beams Balken im Bauplan',
      one: '1 Balken im Bauplan',
      zero: 'kein Balken im Bauplan',
    );
    return '$_temp0 · $_temp1 · $_temp2';
  }

  @override
  String get sarangbangOpenToday => 'Zur heutigen Szene';

  @override
  String get sarangbangReturnCourtyard => 'Zum Hof';

  @override
  String get personalRoomAnbangTitle => 'Anbang';

  @override
  String get personalRoomDaecheongTitle => 'Daecheongmaru';

  @override
  String get personalRoomAnbangBody =>
      'Ein ruhiger Innenraum für die Wörter und Momente, die du bewahrst.';

  @override
  String get personalRoomDaecheongBody =>
      'Eine offene Halle, in der dein Lernweg weitergeht.';

  @override
  String get personalRoomEmptyHint =>
      'Öffne ein Bojagi-Bündel, um dein erstes Einrichtungsstück zu erhalten.';

  @override
  String get personalRoomAnbangStudy => 'Meine Sammlung entdecken';

  @override
  String get personalRoomDaecheongStudy => 'Lernweg fortsetzen';

  @override
  String get personalRoomEditorHint =>
      'Ziehe ein Stück frei durch den Raum. Mit zwei Fingern kannst du es drehen und vergrößern. Die Werkzeugleiste funktioniert auch ohne Gesten.';

  @override
  String get personalRoomInventoryTitle => 'Meine Gestaltungskiste';

  @override
  String get personalRoomInventoryDecorations => 'Einrichtung';

  @override
  String get personalRoomInventoryStickers => 'Sticker';

  @override
  String get personalRoomInventoryStamps => 'Stempel';

  @override
  String get personalRoomNoDecorations =>
      'Noch keine Einrichtung. Öffne ein Bojagi-Bündel, um ein Stück zu erhalten.';

  @override
  String get personalRoomNoStamps =>
      'Noch keine Dancheong-Stempel. Schließe ein Wortpaket ab, um einen zu erhalten.';

  @override
  String personalRoomSelectedItem(String item) {
    return 'Ausgewählt: $item';
  }

  @override
  String get personalRoomMoveLeft => 'Nach links';

  @override
  String get personalRoomMoveRight => 'Nach rechts';

  @override
  String get personalRoomMoveUp => 'Nach oben';

  @override
  String get personalRoomMoveDown => 'Nach unten';

  @override
  String get personalRoomMakeSmaller => 'Verkleinern';

  @override
  String get personalRoomMakeLarger => 'Vergrößern';

  @override
  String get personalRoomRotateLeft => 'Nach links drehen';

  @override
  String get personalRoomRotateRight => 'Nach rechts drehen';

  @override
  String get personalRoomSendBackward => 'Eine Ebene nach hinten';

  @override
  String get personalRoomBringForward => 'Eine Ebene nach vorn';

  @override
  String get personalRoomRemoveItem => 'In die Kiste zurücklegen';

  @override
  String personalRoomAddItem(String item) {
    return '$item in den Raum stellen';
  }

  @override
  String get personalRoomItemInUse => 'Bereits in einem Zimmer';

  @override
  String get personalRoomStickerLimit =>
      'Hier kann kein weiteres Exemplar platziert werden. Lege zuerst etwas zurück.';

  @override
  String get personalRoomSaveFailed =>
      'Die Anordnung konnte nicht gespeichert werden. Versuch es noch einmal.';

  @override
  String get personalRoomFutureLayout =>
      'Diese Anordnung stammt aus einer neueren App-Version und bleibt schreibgeschützt.';

  @override
  String get personalRoomSelectItemHint => 'Zum Anordnen auswählen';

  @override
  String get personalRoomStickerFallback => 'Sticker';

  @override
  String get personalRoomStampFallback => 'Dancheong-Stempel';

  @override
  String get decorNameMunbangsau => 'Schreibzeug';

  @override
  String get decorNameSeoan => 'Schreibpult';

  @override
  String get decorNameChaekgado => 'Bücherwand-Wandschirm';

  @override
  String get decorNameGatBuchae => 'Hut und Fächer';

  @override
  String get decorNameJagaeMungap => 'Perlmutt-Truhe';

  @override
  String get decorNameSoban => 'Tabletttisch';

  @override
  String get decorNameSagunjaMaehwa => 'Pflaumenblüten-Bild';

  @override
  String get decorNameSagunjaNan => 'Orchideen-Bild';

  @override
  String get decorNameSagunjaGuk => 'Chrysanthemen-Bild';

  @override
  String get decorNameSagunjaJuk => 'Bambus-Bild';

  @override
  String get decorNamePyeonaek => 'Namenstafel';

  @override
  String get decorNameJangdokdae => 'Krugterrasse';

  @override
  String get decorNameMaehwa => 'Pflaumenbaum';

  @override
  String get decorNameSonamu => 'Alte Kiefer';

  @override
  String get decorNamePond => 'Teich & Karpfen';

  @override
  String get decorNameSeokdeung => 'Steinlaterne';

  @override
  String get decorNamePunggyeong => 'Windspiel';

  @override
  String get decorNameDoldam => 'Steinmauer';

  @override
  String get decorNameKkachiNest => 'Elsternnest';

  @override
  String get decorNameDokkaebiFire => 'Irrlicht';

  @override
  String get decorNameSeollalFlag => 'Seollal-Yutspiel';

  @override
  String get decorNameChuseokMoon => 'Chuseok-Vollmond';

  @override
  String get decorNameHangeuldayPlaque => 'Hangul-Tag Sejong-Tafel';

  @override
  String get decorNameKite => 'Kinder-Tag Drachen';

  @override
  String get decorNameSabangtakja => 'Regal';

  @override
  String get decorNameBoryoSet => 'Sitzpolster-Set';

  @override
  String get decorNameBangseokPair => 'Sitzkissen';

  @override
  String get decorNameBandaji => 'Klapptruhe';

  @override
  String get decorNameHwaro => 'Kohlebecken';

  @override
  String get decorNameDeungjan => 'Öllampe';

  @override
  String get decorNameGeomungo => 'Geomungo-Zither';

  @override
  String get decorNameBaduk => 'Baduk-Brett';

  @override
  String get decorNameMokchim => 'Holzkissen';

  @override
  String get decorNameByeongpungSmall => 'Kleiner Wandschirm';

  @override
  String get decorNameGobi => 'Briefhalter';

  @override
  String get decorNameHyangno => 'Räuchergefäß';

  @override
  String get decorNameFallback => 'Dekoration';

  @override
  String get decorTermMunbangsau => 'Munbangsau · 문방사우';

  @override
  String get decorTermSeoan => 'Seoan · 서안';

  @override
  String get decorTermChaekgado => 'Chaekgado · 책가도';

  @override
  String get decorTermGatBuchae => 'Gat-Buchae · 갓·부채';

  @override
  String get decorTermJagaeMungap => 'Jagae Mungap · 자개 문갑';

  @override
  String get decorTermSoban => 'Soban · 소반';

  @override
  String get decorTermSagunjaMaehwa => 'Maehwa · 매화';

  @override
  String get decorTermSagunjaNan => 'Nancho · 난초';

  @override
  String get decorTermSagunjaGuk => 'Gukhwa · 국화';

  @override
  String get decorTermSagunjaJuk => 'Daenamu · 대나무';

  @override
  String get decorTermPyeonaek => 'Pyeonaek · 편액';

  @override
  String get decorTermJangdokdae => 'Jangdokdae · 장독대';

  @override
  String get decorTermMaehwa => 'Maehwa · 매화';

  @override
  String get decorTermSonamu => 'Nosong · 노송';

  @override
  String get decorTermPond => 'Yeonmot · 연못';

  @override
  String get decorTermSeokdeung => 'Jangmyeongdeung · 장명등';

  @override
  String get decorTermPunggyeong => 'Punggyeong · 풍경';

  @override
  String get decorTermDoldam => 'Doldam · 돌담';

  @override
  String get decorTermKkachiNest => 'Kkachi-Dungji · 까치 둥지';

  @override
  String get decorTermDokkaebiFire => 'Dokkaebi-bul · 도깨비불';

  @override
  String get decorTermSeollalFlag => 'Yunnori · 윷놀이';

  @override
  String get decorTermChuseokMoon => 'Boreumdal · 보름달';

  @override
  String get decorTermHangeuldayPlaque => 'Sejong Pyeonaek · 세종 편액';

  @override
  String get decorTermKite => 'Yeon · 연';

  @override
  String get decorTermSabangtakja => 'Sabangtakja · 사방탁자';

  @override
  String get decorTermBoryoSet => 'Boryo · 보료';

  @override
  String get decorTermBangseokPair => 'Bangseok · 방석';

  @override
  String get decorTermBandaji => 'Bandaji · 반닫이';

  @override
  String get decorTermHwaro => 'Hwaro · 화로';

  @override
  String get decorTermDeungjan => 'Deungjandae · 등잔대';

  @override
  String get decorTermGeomungo => 'Geomungo · 거문고';

  @override
  String get decorTermBaduk => 'Badukpan · 바둑판';

  @override
  String get decorTermMokchim => 'Mokchim · 목침';

  @override
  String get decorTermByeongpungSmall => 'Sobyeongpung · 소병풍';

  @override
  String get decorTermGobi => 'Gobi · 고비';

  @override
  String get decorTermHyangno => 'Hyangno · 향로';

  @override
  String get stickerNameTigerCheer => 'Jubelnder Tiger';

  @override
  String get stickerNameTigerClap => 'Klatschender Tiger';

  @override
  String get stickerNameTigerSurprised => 'Überraschter Tiger';

  @override
  String get stickerNameTigerSad => 'Trauriger Tiger';

  @override
  String get stickerNameTigerLove => 'Verliebter Tiger';

  @override
  String get stickerNameMagpieDance => 'Tanzende Elster';

  @override
  String get stickerNameMagpieWave => 'Winkende Elster';

  @override
  String get stickerNameMagpieSleep => 'Schlafende Elster';

  @override
  String get stickerNameMagpieSing => 'Singende Elster';

  @override
  String get stickerNameMagpieEncourage => 'Aufmunternde Elster';

  @override
  String get stickerNameDancheongFlower => 'Dancheong-Blüte';

  @override
  String get stickerNameDancheongStar => 'Dancheong-Stern';

  @override
  String get stickerNameDancheongCloud => 'Dancheong-Wolke';

  @override
  String get stickerNameDancheongLantern => 'Dancheong-Laterne';

  @override
  String get stickerNameDancheongHanji => 'Hanji-Papier';

  @override
  String get stickerNameHangulKk => 'ㅋㅋ · Lautes Lachen';

  @override
  String get stickerNameHangulHh => 'ㅎㅎ · Leises Kichern';

  @override
  String get stickerNameHangulFighting => '화이팅! · Du schaffst das';

  @override
  String get stickerNameHangulBest => '최고! · Einfach spitze';

  @override
  String get stickerNameHangulGood => '굿 · Gut gemacht';

  @override
  String get stickerNameFoodTteok => 'Tteok-Reiskuchen';

  @override
  String get stickerNameFoodTea => 'Koreanischer Tee';

  @override
  String get stickerNameFoodKimbap => 'Gimbap';

  @override
  String get stickerNameFoodHotteok => 'Hotteok';

  @override
  String get stickerNameFoodSikhye => 'Sikhye-Reisgetränk';

  @override
  String get stickerNameStampWellDone => 'Stempel · Sehr gut gemacht';

  @override
  String get stickerNameStampFighting => 'Stempel · Du schaffst das';

  @override
  String get stickerNameStampLove => 'Stempel · Mit Liebe';

  @override
  String get stickerNameStampCheer => 'Stempel · Applaus';

  @override
  String get stickerNameStampHappy => 'Stempel · Glücklich';

  @override
  String get stampMotifLotus => 'Lotus-Dancheong';

  @override
  String get stampMotifChrysanthemum => 'Chrysanthemen-Dancheong';

  @override
  String get stampMotifPlum => 'Pflaumenblüten-Dancheong';

  @override
  String get stampMotifBamboo => 'Bambus-Dancheong';

  @override
  String get stampMotifCloud => 'Wolken-Dancheong';

  @override
  String get stampMotifOctagon => 'Achteck-Dancheong';

  @override
  String get stampMotifMountain => 'Berg-Dancheong';

  @override
  String get stampMotifManja => 'Manja-Dancheong';

  @override
  String get stampMotifVine => 'Ranken-Dancheong';

  @override
  String get stampMotifChilbo => 'Chilbo-Dancheong';

  @override
  String get stampMotifGwigap => 'Gwigap-Dancheong';

  @override
  String get stampMotifWave => 'Wellen-Dancheong';

  @override
  String get stampMotifTaegeuk => 'Taegeuk-Dancheong';

  @override
  String get stampMotifPeony => 'Pfingstrosen-Dancheong';

  @override
  String get stampMotifChangsal => 'Fenstergitter-Dancheong';

  @override
  String get stampMotifSuryeon => 'Seerosen-Dancheong';

  @override
  String get stampMotifNoemun => 'Noemun-Dancheong';

  @override
  String get stampMotifMugunghwa => 'Mugunghwa-Dancheong';

  @override
  String get stampMotifMoran => 'Moran-Dancheong';

  @override
  String get stampMotifMunbangsau => 'Vier Schätze des Studierzimmers';

  @override
  String get stampMotifBok => 'Glückszeichen Bok (福)';

  @override
  String get stampMotifCrane => 'Fliegender Kranich';

  @override
  String get stampMotifWadang => 'Lächelnder Dachziegel';

  @override
  String get stampMotifYeopjeon => 'Drei Yeopjeon-Münzen';

  @override
  String get stampMotifSoban => 'Soban-Tisch';

  @override
  String get gyeDedicationTitle => 'Gemeinsame Ausstellung';

  @override
  String get gyeDedicationAction => 'Ausstellen';

  @override
  String get gyeDedicationPickerBody =>
      'Wähle eine Zimmerdekoration für den gemeinsamen Hof. Sie bleibt in deiner privaten Sammlung.';

  @override
  String get gyeDedicationEmpty =>
      'Öffne zuerst ein Bojagi-Bündel, um eine Zimmerdekoration zu erhalten.';

  @override
  String get gyeDedicationWithdraw => 'Aus der Ausstellung nehmen';

  @override
  String get gyeDedicationKeepOwned =>
      'Deine Dekoration bleibt in deinem privaten Raum.';

  @override
  String get gyeDedicationConfirmTitle => 'Diese Dekoration im Hof zeigen?';

  @override
  String gyeDedicationConfirmBody(String decoration) {
    return 'Alle in diesem Gye können $decoration im gemeinsamen Hof sehen. Deine private Sammlung und dein Raum bleiben unverändert.';
  }

  @override
  String get gyeDedicationWithdrawConfirmBody =>
      'Dieses Ausstellungsstück aus dem gemeinsamen Hof nehmen? Deine private Dekoration bleibt dir erhalten.';

  @override
  String get gyeDedicationConfirm => 'Im Hof zeigen';

  @override
  String get gyeDedicationUpdateFailed =>
      'Die Ausstellung konnte nicht aktualisiert werden. Versuche es gleich noch einmal.';

  @override
  String get gyeDedicationConflict =>
      'Die Ausstellung wurde an anderer Stelle geändert. Hier ist der aktuelle Stand.';

  @override
  String get gyeDedicationRetry => 'Erneut versuchen';

  @override
  String get accountLinkUnavailableTitle => 'Verbindung derzeit nicht möglich';

  @override
  String get accountLinkUnavailableBody =>
      'Die Cloud-Dienste sind auf diesem Gerät nicht verfügbar, deshalb konnte die Anmeldung nicht gestartet werden. Dein Lernfortschritt bleibt lokal gespeichert. Prüfe deine Internetverbindung und starte die App neu.';

  @override
  String get accountLinkOfflineTitle => 'Keine Internetverbindung';

  @override
  String get accountLinkOfflineBody =>
      'Für das Verbinden eines Kontos wird Internet benötigt. Dein Fortschritt bleibt auf diesem Gerät gespeichert.';

  @override
  String get accountLinkFailedTitle => 'Verbinden fehlgeschlagen';

  @override
  String get accountLinkFailedBody =>
      'Der Vorgang konnte nicht abgeschlossen werden. Bitte versuche es in einem Moment erneut.';

  @override
  String get soriStageNavToday => 'Heute';

  @override
  String get soriStageNavLearn => 'Lernen';

  @override
  String get soriStageNavGames => 'Spiele';

  @override
  String get soriStageNavHanok => 'Hanok';

  @override
  String get soriStageNavGye => 'Gye';

  @override
  String get soriStageNavRewards => 'Belohnungen';

  @override
  String get fiveTabsPrevious => 'Bisher gelernt';

  @override
  String get fiveTabsPreviousEmpty =>
      'Dein erster geübter Ausdruck erscheint hier.';

  @override
  String get fiveTabsDailyTasks => 'Lernaufgaben';

  @override
  String get fiveTabsHanokTasks => 'Hanok-Aufgaben';

  @override
  String get fiveTabsOwned => 'In deiner Sammlung';

  @override
  String get fiveTabsExample => 'Übungsbeispiel';

  @override
  String get fiveTabsHearingQuestion => 'Was hörst du?';

  @override
  String get fiveTabsAllScenarios => 'Alle Szenarien';

  @override
  String get fiveTabsAllListening => 'Alle Hörübungen';

  @override
  String get fiveTabsFirstUnit => 'Erste neue Einheit';

  @override
  String get fiveTabsSecondUnit => 'Zweite neue Einheit';

  @override
  String get fiveTabsCredited => 'Gutgeschrieben';

  @override
  String get fiveTabsPending => 'Noch offen';

  @override
  String get fiveTabsChoosePack => 'Wortpaket wählen';

  @override
  String fiveTabsNeedWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mindestens $count Wörtern',
      one: 'mindestens einem Wort',
    );
    return 'Für diese Übung brauchst du ein Paket mit $_temp0.';
  }

  @override
  String get soriStageProfileTooltip => 'Profil';

  @override
  String get soriStageTodayEyebrow => 'HEUTE';

  @override
  String get soriStageTodayTitle => 'Ein Satz. Ein Bauteil.';

  @override
  String get soriStageTodayEmpty =>
      'Wähle eine kurze Aktivität und baue an deiner Hanok weiter.';

  @override
  String get soriStageMissionAction => 'Heutige Mission starten';

  @override
  String get soriStageTodayMissionEyebrow => 'HEUTIGE MISSION';

  @override
  String get soriStageMissionStart => 'Starten';

  @override
  String get hanokStageNameEmpty => 'Bauplatz';

  @override
  String get hanokStageNameFoundation => 'Fundament';

  @override
  String get hanokStageNamePillars => 'Säulen';

  @override
  String get hanokStageNameBeams => 'Balken';

  @override
  String get hanokStageNameThatchRoof => 'Strohdach';

  @override
  String get hanokStageNameTileRoofPartial => 'Erste Ziegel';

  @override
  String get hanokStageNameTileRoofComplete => 'Ziegeldach';

  @override
  String get hanokStageNameDancheong => 'Dancheong';

  @override
  String get hanokStageNameGate => 'Tor';

  @override
  String get hanokStageNameWindows => 'Fenster';

  @override
  String get hanokStageNameSideBuilding => 'Sarangchae';

  @override
  String get hanokStageNameJongga => 'Jongga-Haus';

  @override
  String get hanokStageTermEmpty => 'Bauplatz';

  @override
  String get hanokStageTermFoundation => 'Fundament';

  @override
  String get hanokStageTermPillars => 'Säulen';

  @override
  String get hanokStageTermBeams => 'Balken';

  @override
  String get hanokStageTermThatchRoof => 'Strohdach';

  @override
  String get hanokStageTermTileRoofPartial => 'Erste Ziegel';

  @override
  String get hanokStageTermTileRoofComplete => 'Ziegeldach';

  @override
  String get hanokStageTermDancheong => 'Dancheong · 단청';

  @override
  String get hanokStageTermGate => 'Tor';

  @override
  String get hanokStageTermWindows => 'Fenster';

  @override
  String get hanokStageTermSideBuilding => 'Sarangchae · 사랑채';

  @override
  String get hanokStageTermJongga => 'Jongga · 종가';

  @override
  String get soriStageBojagiTitle => 'Ein Bojagi wartet';

  @override
  String get soriStageBojagiBody =>
      'Wähle eines von drei Stücken für dein Zimmer.';

  @override
  String get soriStageOpenBojagi => 'Bojagi öffnen';

  @override
  String get soriStageHanokNow => 'Dein Hanok';

  @override
  String get soriStageClosestQuests => 'Fast geschafft';

  @override
  String get soriStageNextQuests => 'Als Nächstes';

  @override
  String soriStageMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String get soriStagePossibleReward => 'Mögliche Belohnung';

  @override
  String soriStageOpenActivity(String activity) {
    return '$activity öffnen';
  }

  @override
  String soriStageActivityDetails(String activity) {
    return 'Details zu $activity';
  }

  @override
  String get soriStageHanokUpdating =>
      'Hanok-Vorschau · die neue Ansicht entsteht.';

  @override
  String sarangchaeConstructionProgress(int earned, int total) {
    return '$earned von $total Bauabschnitten';
  }

  @override
  String get sarangchaeConstructionStages => 'Bauabschnitte';

  @override
  String get sarangchaeLessonLanguage => 'Lernsprache';

  @override
  String sarangchaeStageTransition(int before, int after) {
    return 'Bauabschnitt $before → Bauabschnitt $after';
  }

  @override
  String sarangchaeStageUnlocked(int stage) {
    return 'Bauabschnitt $stage freigeschaltet';
  }

  @override
  String sarangchaeStageLocked(int stage) {
    return 'Bauabschnitt $stage ist noch gesperrt';
  }

  @override
  String get sarangchaeStartMission =>
      'Schließe eine Lernmission ab, um dein Sarangchae zu beginnen.';

  @override
  String sarangchaeNewStages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Bauabschnitte',
      one: '1 neuer Bauabschnitt',
    );
    return '$_temp0';
  }

  @override
  String get soriStageOpenMap => 'Hanok-Karte öffnen';

  @override
  String get soriStageRooms => 'Räume und Einrichtung';

  @override
  String get soriStageGyeFlow =>
      'Mission abschließen → Laterne → gemeinsame Hanok';

  @override
  String get soriStageGyeUpdating => 'Der gemeinsame Hof wird gerade erneuert.';

  @override
  String get pronunciationTitle => 'Aussprache-Studio';

  @override
  String get pronunciationPhrasesLoading =>
      'Ausspracheübungen werden geladen …';

  @override
  String get pronunciationPhrasesUnavailableTitle =>
      'Ausspracheübungen nicht verfügbar';

  @override
  String get pronunciationPhrasesUnavailableBody =>
      'Die Ausspracheübungen konnten nicht geladen werden. Bitte versuche es noch einmal.';

  @override
  String get pronunciationPhrasesEmptyTitle => 'Noch keine Ausspracheübungen';

  @override
  String get pronunciationPhrasesEmptyBody =>
      'Für deinen Lernstand sind gerade keine geprüften Sätze verfügbar.';

  @override
  String get pronunciationListen => 'Anhören';

  @override
  String get pronunciationRecord => 'Meine Stimme aufnehmen';

  @override
  String get pronunciationRecording => 'Aufnahme läuft…';

  @override
  String get pronunciationAssessing => 'Bewertung wird erstellt…';

  @override
  String get pronunciationStop => 'Aufnahme stoppen';

  @override
  String get pronunciationNextPhrase => 'Nächster Satz';

  @override
  String get pronunciationConsentTitle => 'Deine Stimme bewerten lassen?';

  @override
  String get pronunciationConsentBody =>
      'Mit deiner gesonderten Einwilligung werden eine Aufnahme von höchstens 10 Sekunden und der angezeigte koreanische Satz sicher an Microsoft Azure Speech in der Region Deutschland West-Mitte gesendet. Hangul Sori speichert weder Aufnahme noch Satz auf seinem Server. Nur die Bewertungen und eine ID gegen Doppelzählung werden auf diesem Gerät gespeichert. Du kannst ohne Bewertung üben und die Einwilligung in den Einstellungen widerrufen.';

  @override
  String get pronunciationConsentAccept =>
      'Ich stimme zu und möchte eine Bewertung';

  @override
  String get pronunciationConsentDecline => 'Ohne Bewertung üben';

  @override
  String get pronunciationPermissionDenied =>
      'Der Mikrofonzugriff wurde nicht erlaubt. Anhören und Nachsprechen bleiben verfügbar.';

  @override
  String get pronunciationAssessmentUnavailable =>
      'Die Bewertung ist gerade nicht verfügbar. Deine normale Übung bleibt möglich.';

  @override
  String get pronunciationRateLimited =>
      'Du hast das Bewertungslimit erreicht. Übe weiter und versuche es später erneut.';

  @override
  String get pronunciationRecordAgain => 'Neu aufnehmen';

  @override
  String get pronunciationRetrySameRecording =>
      'Dieselbe Aufnahme erneut bewerten';

  @override
  String get pronunciationRecorderFailureTitle =>
      'Aufnahme konnte nicht starten';

  @override
  String get pronunciationRecorderFailureBody =>
      'Die Aufnahme konnte nicht gestartet werden. Prüfe dein Mikrofon und versuche es noch einmal.';

  @override
  String get pronunciationInvalidRequestTitle => 'Neue Aufnahme nötig';

  @override
  String get pronunciationInvalidRequestBody =>
      'Diese Aufnahme konnte nicht sicher bewertet werden. Nimm den Satz bitte noch einmal auf.';

  @override
  String get pronunciationAuthenticationRequiredTitle =>
      'Sichere Anmeldung noch nicht bereit';

  @override
  String get pronunciationAuthenticationRequiredBody =>
      'Für die Bewertung braucht die App ihre anonyme Anmeldung. Deine Aufnahme bleibt hier bereit; versuche es erneut, sobald die Verbindung steht.';

  @override
  String get pronunciationUnavailableTitle =>
      'Bewertung gerade nicht erreichbar';

  @override
  String get pronunciationUnavailableBody =>
      'Deine Aufnahme bleibt bereit. Sende dieselbe Aufnahme erneut, sobald der Dienst erreichbar ist.';

  @override
  String get pronunciationRateLimitedTitle => 'Bewertungslimit erreicht';

  @override
  String get pronunciationRateLimitedBody =>
      'Deine Aufnahme bleibt auf diesem Bildschirm bereit. Versuche es später erneut oder lerne ohne Bewertung weiter.';

  @override
  String get pronunciationUnknownTitle => 'Bewertung nicht abgeschlossen';

  @override
  String get pronunciationUnknownBody =>
      'Es wurde keine Bewertung gespeichert. Versuche dieselbe Aufnahme noch einmal.';

  @override
  String get pronunciationScore => 'Aussprachebewertung';

  @override
  String get pronunciationScorePassed =>
      'Bestanden. Diese Bewertung zählt einmal für deine Aussprache-Quest.';

  @override
  String get pronunciationScoreTryAgain =>
      'Gute Übung. Erreiche beim nächsten Mal mindestens 80, um die Quest fortzusetzen.';

  @override
  String get pronunciationAccuracy => 'Genauigkeit';

  @override
  String get pronunciationFluency => 'Sprechfluss';

  @override
  String get pronunciationCompleteness => 'Vollständigkeit';

  @override
  String get settingsPronunciationConsentTitle =>
      'Einwilligung zur Sprachbewertung';

  @override
  String get settingsPronunciationConsentDesc =>
      'Erlaube freiwillige Aufnahmen von höchstens 10 Sekunden zur Bewertung durch Azure Speech in Deutschland West-Mitte. Ausschalten verhindert weitere Bewertungen.';

  @override
  String get settingsPronunciationConsentOff =>
      'Sprachbewertung ist aus. Anhören und Nachsprechen bleiben verfügbar.';

  @override
  String get soriStageReceiptEyebrow => 'GERADE VERÄNDERT';

  @override
  String get soriStageReceiptTitle => 'Dein Lernen hat den Weg weitergebracht.';

  @override
  String get soriStageReceiptSemantics => 'Erhaltene Belohnungen';

  @override
  String get soriStageReceiptContinue => 'Weiter';

  @override
  String get soriStageBrandLabel => 'SORI STAGE';

  @override
  String get soriStageActivityInProgress => 'In Arbeit';

  @override
  String get soriStageActivityCompleted => 'Abgeschlossen';

  @override
  String soriStageActivityTitle(String activityId) {
    String _temp0 = intl.Intl.selectLogic(activityId, {
      'course': 'Lernpfad',
      'hangul': 'Hangul',
      'calligraphy': 'Buchstabe des Tages',
      'pronunciation': 'Aussprache',
      'vocab_packs': 'Wortpakete',
      'srs': 'Wiederholen',
      'hard_words': 'Schwierige Wörter',
      'word_web': 'Nuancen & Gegenteile',
      'grammar': 'Grammatik',
      'listening': 'Hören',
      'scenarios': 'Alltagsszenen',
      'smalltalk': 'Small Talk',
      'book_capture': 'Buch fotografieren',
      'vocab_notebook': 'Vokabelheft',
      'bookshelf': 'Bücherregal',
      'word_search': 'Wortsuche',
      'my_words': 'Meine Wörter',
      'daily_game': 'Tageschallenge',
      'chosung': 'Anlaut-Quiz',
      'syllable_cross': 'Silben-Rätsel',
      'cloze': 'Lückentext',
      'speed_match': 'Blitz-Paare',
      'sentence_arcade': 'Satz-Arcade',
      'kkeunmari': 'Kkeunmari',
      'custom_practice': 'Eigene Wörter üben',
      'other': 'Lernaktivität',
    });
    return '$_temp0';
  }

  @override
  String soriStageActivityDescription(String activityId) {
    String _temp0 = intl.Intl.selectLogic(activityId, {
      'course': 'Dein geführter Weg durch echte Situationen.',
      'hangul': 'Silben bauen und sicher lesen.',
      'calligraphy': 'Jeden Tag ein Schriftzeichen entdecken.',
      'pronunciation': 'Hören, aufnehmen und vergleichen.',
      'vocab_packs': 'Wörter nach Alltagsthema lernen.',
      'srs': 'Wörter genau im richtigen Moment auffrischen.',
      'hard_words': 'Gezielt an deinen Stolperwörtern arbeiten.',
      'word_web': 'Synonyme, Gegenteile und Wendungen zu deinen Wörtern.',
      'grammar': 'Muster verstehen und direkt anwenden.',
      'listening': 'Kurze natürliche Sätze sicher erkennen.',
      'scenarios': 'Café, Verkehr und Gespräche üben.',
      'smalltalk': 'Kurze Gespräche flüssig verbinden.',
      'book_capture': 'Wörter aus deinem Material übernehmen.',
      'vocab_notebook': 'Dein Heft fotografieren und genau diese Wörter üben.',
      'bookshelf': 'Eigene Seiten und Wortlisten verwalten.',
      'word_search': 'Ein Wort und seine Lernwege finden.',
      'my_words': 'Suchen, Regal und schwierige Wörter an einem Ort.',
      'daily_game': 'Ein kurzer Mix für heute.',
      'chosung': 'Wörter an ihren Anfangslauten erkennen.',
      'syllable_cross': 'Silben kombinieren und Wörter finden.',
      'cloze': 'Das passende Wort im Satz abrufen.',
      'speed_match': 'Bedeutungen schnell und sicher verbinden.',
      'sentence_arcade': 'Sätze unter Zeitdruck richtig bauen.',
      'kkeunmari': 'Eine Wortkette gegen den Tiger spielen.',
      'custom_practice':
          'Quiz, Matching und Tippen mit deinen gespeicherten Wörtern.',
      'other': 'Weiterlernen.',
    });
    return '$_temp0';
  }

  @override
  String soriStageCatalogCopy(String copyKey) {
    String _temp0 = intl.Intl.selectLogic(copyKey, {
      'firstCompletion': 'Beim ersten Abschluss',
      'finishSession': 'Wenn du die Runde abschließt',
      'verifiedLearning': 'Nach einem bestätigten Lernerfolg',
      'rewardXp': 'Lern-XP',
      'rewardQuest': 'Quest',
      'rewardHanok': 'Hanok-Bauteil',
      'rewardStamp': 'Dojang-Stempel',
      'rewardBest': 'Persönliche Bestleistung',
      'rewardNone': 'Keine direkte Belohnung',
      'rewardQuestProgress': 'Quest-Fortschritt',
      'rewardHanokPiece': 'Neues Hanok-Bauteil',
      'rewardBojagi': 'Bojagi',
      'rewardGyeLantern': 'Gye-Laterne',
      'rewardYeopjeon': 'Yeopjeon',
      'other': 'Belohnung',
    });
    return '$_temp0';
  }

  @override
  String questActionLabel(String actionKey) {
    String _temp0 = intl.Intl.selectLogic(actionKey, {
      'openQuests': 'Quests öffnen',
      'openVocabulary': 'Wortpakete öffnen',
      'openScenarios': 'Alltagsszenen öffnen',
      'practicePronunciation': 'Aussprache üben',
      'playKkeunmari': 'Kkeunmari spielen',
      'openHangul': 'Hangul öffnen',
      'openCalligraphy': 'Buchstabe des Tages öffnen',
      'openToday': 'Heutige Mission öffnen',
      'openGye': 'Gye öffnen',
      'playChosung': 'Anlaut-Quiz spielen',
      'other': 'Öffnen',
    });
    return '$_temp0';
  }

  @override
  String questSeasonOpens(String date) {
    return 'Öffnet am $date';
  }

  @override
  String soriStagePreviewCopy(String copyKey) {
    String _temp0 = intl.Intl.selectLogic(copyKey, {
      'todayEyebrow': 'HEUTE',
      'todayTitle': 'Ein Satz. Ein Bauteil.',
      'nearComplete': 'Fast geschafft',
      'cafeOrder': 'Im Café bestellen',
      'strongWords': 'Starke Alltagswörter',
      'sevenDayStreak': 'Sieben Tage dranbleiben',
      'lessonEyebrow': 'LEKTION 2 VON 4',
      'lessonPhrase': '덜 맵게 해 주세요',
      'listen': 'Hören',
      'naturalTempo': 'Natürliches Tempo',
      'speak': 'Sprechen',
      'rhythmMouth': 'Rhythmus und Mundbild',
      'remember': 'Erinnern',
      'withoutHelp': 'Ohne Hilfe abrufen',
      'beginListening': 'Mit Hören beginnen',
      'receiptEyebrow': 'GERADE VERÄNDERT',
      'receiptTitle': 'Dein Satz trägt jetzt das Dach.',
      'beamStage': 'DAECHEONG · BALKEN 3',
      'newBeam': '1 neuer Balken im Bauplan',
      'xpEarned': 'Lern-XP +12',
      'completedMission': 'für die abgeschlossene Mission',
      'questEarned': 'Quest-Fortschritt +1',
      'scenarioProgress': 'Alltagsszenen · 4 von 10',
      'hanokEarned': 'Hanok-Bauteil +1',
      'verifiedSpeaking': 'durch bestätigtes Sprechen',
      'continueToday': 'Weiter zu Heute',
      'journeyEyebrow': 'DEIN WEG',
      'journeyTitle': 'Alles Lernen baut am selben Ort.',
      'missionEyebrow': 'WENIGER SCHARF BESTELLEN',
      'missionTitle': 'Hören. Sprechen. Im Alltag anwenden.',
      'missionReward': 'Abschließen → Lern-XP + verifizierter Fortschritt',
      'missionStart': 'Mission starten',
      'bojagiWaiting': '1 Bojagi wartet',
      'bojagiBody': 'Wähle eines von drei Stücken für dein Zimmer.',
      'other': 'Sori-Stage-Vorschau',
    });
    return '$_temp0';
  }

  @override
  String soriStagePreviewProgress(int current, int target) {
    return '$current von $target';
  }

  @override
  String get soriStageActivityStart => 'Starten';

  @override
  String get soriStageActivityLocked => 'Gesperrt';

  @override
  String culturalHelpSemantics(String term) {
    return 'Mehr über $term erfahren';
  }

  @override
  String get culturalMeaningLabel => 'Was ist das?';

  @override
  String get culturalStoryLabel => 'Warum war das wichtig?';

  @override
  String get culturalClose => 'Kulturgeschichte schließen';

  @override
  String get culturalObjectHint => 'Neugierig? Tippe auf einen Gegenstand.';

  @override
  String get culturalObjectHintDismiss => 'Hinweis schließen';

  @override
  String get vocabNotebookTitle => 'Vokabelheft';

  @override
  String get vocabNotebookDesc =>
      'Dein Heft fotografieren und genau diese Wörter üben.';

  @override
  String get vocabNotebookPreviewCta => 'Diese Wörter übernehmen';

  @override
  String vocabNotebookResultHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Wörter aus deinem Heft. Genau diese Wörter übst du danach.',
      one: '1 Wort aus deinem Heft. Genau diese Wörter übst du danach.',
    );
    return '$_temp0';
  }

  @override
  String get vocabNotebookDefaultName => 'Mein Vokabelheft';

  @override
  String get vocabNotebookEmptyTitle => 'Keine Wortpaare gefunden';

  @override
  String get vocabNotebookEmptyBody =>
      'Schreib Koreanisch und die Bedeutung in eine Zeile, zum Beispiel: 학교 - Schule. Dann übernimm genau diese Wörter.';

  @override
  String get vocabNotebookPracticeCta => 'Genau diese Wörter üben';

  @override
  String vocabNotebookPracticeHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Wörter aus deinem Heft. Spiele damit, statt neue Vokabeln zu bekommen.',
      one: '1 Wort aus deinem Heft. Spiele damit, statt neue Vokabeln zu bekommen.',
    );
    return '$_temp0';
  }

  @override
  String get vocabNotebookAddPhoto => 'Weitere Seite fotografieren';

  @override
  String get vocabNotebookDropWord => 'Wort weglassen';

  @override
  String get vocabNotebookKeepWord => 'Wort behalten';

  @override
  String get vocabNotebookNuanceCta => 'Hanja und Nuancen';

  @override
  String get vocabNotebookNuanceTitle => 'Ähnlich, aber nicht gleich';

  @override
  String get vocabNotebookNuanceEmptyTitle => 'Noch kein Vergleich';

  @override
  String get vocabNotebookNuanceEmptyBody =>
      'Fotografiere oder importiere Wörter, die nah beieinanderliegen. Hanja zeigt dann die andere Nuance oder die förmlichere Stufe.';

  @override
  String get vocabNotebookSaveFailed =>
      'Die Wörter konnten nicht gespeichert werden. Versuch es noch einmal.';

  @override
  String get vocabNotebookNoHanja => 'kein Hanja';

  @override
  String get vocabNotebookStudioCta => 'Spiel aus diesen Wörtern bauen';

  @override
  String get vocabNotebookStudioTitle => 'Mein Wortspiel';

  @override
  String get vocabNotebookStudioHint =>
      'Wähl die Wörter aus deinem Heft. Danach spielst du nur mit denen, und mit Sätzen, Dialogen und Nuancen-Übungen, die wir dafür schon haben.';

  @override
  String get vocabNotebookStudioSelectAll => 'Alle nehmen';

  @override
  String get vocabNotebookStudioSelectNone => 'Keine';

  @override
  String get vocabNotebookStudioOwnGames => 'Mit deinen Bedeutungen';

  @override
  String get vocabNotebookStudioCorpusGames => 'Mit unseren Sätzen';

  @override
  String get vocabNotebookStudioCorpusHint =>
      'Nur vorhandene Sätze, Dialoge und Nuancen-Übungen. Es kommen keine neuen Wörter dazu.';

  @override
  String get vocabNotebookStudioLoading => 'Vorhandene Spiele laden …';

  @override
  String vocabNotebookStudioCloze(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lückentext · $count Sätze',
      one: 'Lückentext · 1 Satz',
    );
    return '$_temp0';
  }

  @override
  String vocabNotebookStudioSatz(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Satz bauen · $count Sätze',
      one: 'Satz bauen · 1 Satz',
    );
    return '$_temp0';
  }

  @override
  String vocabNotebookStudioSpeed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Blitz-Paare · $count Wörter',
      one: 'Blitz-Paare · 1 Wort',
    );
    return '$_temp0';
  }

  @override
  String vocabNotebookStudioChosung(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Anlaut-Quiz · $count Wörter',
      one: 'Anlaut-Quiz · 1 Wort',
    );
    return '$_temp0';
  }

  @override
  String get vocabNotebookStudioNoCorpus =>
      'Für diese Wörter haben wir noch keinen fertigen Satz. Spiel oben mit deinen eigenen Bedeutungen.';

  @override
  String get vocabNotebookStudioLoadFailed =>
      'Einige unserer Sätze konnten nicht geladen werden. Verbindung prüfen und noch einmal versuchen.';

  @override
  String vocabNotebookStudioSmalltalk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Smalltalk · $count Sätze',
      one: 'Smalltalk · 1 Satz',
    );
    return '$_temp0';
  }

  @override
  String vocabNotebookStudioPronunciation(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aussprache · $count Sätze',
      one: 'Aussprache · 1 Satz',
    );
    return '$_temp0';
  }

  @override
  String vocabNotebookStudioScenarios(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Szenario · $count Szenen',
      one: 'Szenario · 1 Szene',
    );
    return '$_temp0';
  }

  @override
  String vocabNotebookStudioWordWeb(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nuancen & Gegenteile · $count Wörter',
      one: 'Nuancen & Gegenteile · 1 Wort',
    );
    return '$_temp0';
  }

  @override
  String get ttsUnavailableChannelOff =>
      'Aussprache ist stumm geschaltet. Einstellungen → Ton';

  @override
  String get ttsUnavailableQuota =>
      'Heutiges Sprachlimit erreicht. Morgen geht es weiter.';

  @override
  String get ttsUnavailableSession =>
      'Deine Sitzung konnte nicht bestätigt werden. Öffne die App erneut und versuch es noch einmal.';

  @override
  String get ttsUnavailablePolicy =>
      'Neue Audioaufnahmen sind vorübergehend pausiert. Vorhandene Aufnahmen kannst du weiter anhören.';

  @override
  String get ttsUnavailableHourlyQuota =>
      'Für diese Stunde ist das Sprachlimit erreicht. Versuch es später noch einmal.';

  @override
  String get ttsUnavailablePending =>
      'Die Stimme wird gerade erzeugt. Gleich nochmal antippen.';

  @override
  String get ttsUnavailableOffline =>
      'Aussprache nicht verfügbar. Bist du online?';

  @override
  String get ttsUnavailableAudio =>
      'Audio ist gerade nicht verfügbar. Bitte versuche es erneut.';

  @override
  String get mediaPhraseTitle => 'Medien-Sätze';

  @override
  String get mediaPhraseDesc =>
      'Übe Originalzeilen aus Interviews, Podcasts, Dokus und Debatten aus allen Niveaustufen.';

  @override
  String get mediaPhraseContext => 'Situation';

  @override
  String get mediaPhraseLoading => 'Medien-Sätze werden geladen …';

  @override
  String get mediaPhraseUnavailable =>
      'Die Medien-Sätze konnten nicht geladen werden. Bitte versuche es erneut.';

  @override
  String get mediaPhraseEmptyTitle => 'Noch kein Medien-Satz verfügbar';

  @override
  String get mediaPhraseEmpty => 'Zurzeit sind keine Medien-Sätze verfügbar.';

  @override
  String mediaPhraseProgress(int current, int total) {
    return '$current von $total';
  }

  @override
  String mediaPhraseListenTarget(String phrase) {
    return '$phrase anhören';
  }

  @override
  String get mediaPhrasePrevious => 'Zurück';

  @override
  String get mediaPhraseNext => 'Weiter';

  @override
  String get onboardingV2BrandLatin => 'Hangeul Sori';

  @override
  String get onboardingV2BrandKorean => '한글소리';

  @override
  String get onboardingV2SyllableGa => '가';

  @override
  String get onboardingV2Back => 'Zurück';

  @override
  String get onboardingV2Next => 'Weiter';

  @override
  String get onboardingV2Loading => 'Deine Anleitung wird vorbereitet …';

  @override
  String get onboardingV2Saving => 'Deine Auswahl wird gespeichert …';

  @override
  String get onboardingV2CourseHistoryConflict =>
      'Zu diesem Lernpfad-Start gibt es bereits Lernfortschritt. Behalte zum Abschließen der Einrichtung die aktuelle Stufe; später kannst du den Lernpfad in den Einstellungen ausdrücklich neu starten.';

  @override
  String get onboardingV2StoryFinish => 'Meinen Start auswählen';

  @override
  String onboardingV2StoryProgress(int current, int total) {
    return 'Seite $current von $total';
  }

  @override
  String get onboardingV2Story1Eyebrow => 'Dein wachsendes Hanok';

  @override
  String get onboardingV2Story1Title =>
      'Mit deinem Koreanisch wächst dein Hanok.';

  @override
  String get onboardingV2Story1Body =>
      'Lerne ein Wort und sieh, was sich verändert.';

  @override
  String get onboardingV2Story1Status =>
      'Vorschau: Echte Bauteile entstehen nur durch bestätigte Lernleistungen.';

  @override
  String get onboardingV2Story1HeroSemantics =>
      'Vorschau eines Hanok, das mit bestätigten Lernleistungen wächst.';

  @override
  String get onboardingV2Story1Item1Title => 'Stufenweg A1 bis C2';

  @override
  String get onboardingV2Story1Item1Body =>
      'Lernziele und Alltagsszenen bauen aufeinander auf.';

  @override
  String get onboardingV2Story1Item2Title => 'Dein Buch fotografieren';

  @override
  String get onboardingV2Story1Item2Body =>
      'Nur erfasst, wenn du die Kamera öffnest.';

  @override
  String get onboardingV2Story1Item3Title => 'Text auf dem Gerät erkennen';

  @override
  String get onboardingV2Story1Item3Body =>
      'Texterkennung läuft auf deinem Gerät; diese Anleitung fragt nicht nach Kamerazugriff.';

  @override
  String get onboardingV2Story1Item4Title => 'Ergebnisse nach Typ';

  @override
  String get onboardingV2Story1Item4Body =>
      'Bei Analysieren geht der Text an einen Analysedienst in der EU und wird nach Wörtern, Ausdrücken, Grammatik und Sätzen sortiert.';

  @override
  String get onboardingV2Story1CurriculumClaim =>
      'Ein Curriculum nach den CEFR-Handlungszielen und dem Koreanischen Standardcurriculum des National Institute of Korean Language.';

  @override
  String get onboardingV2Story1CurriculumSourcesAction => 'Quellen ansehen';

  @override
  String get onboardingV2Story1CurriculumSourcesTitle =>
      'Grundlage des Stufencurriculums';

  @override
  String get onboardingV2Story1CurriculumSourcesBody =>
      'Die Zuordnung ist teilweise; diese Quellen dienen zur Orientierung, nicht als Zertifizierung oder vollständige Prüfungsabdeckung.';

  @override
  String get onboardingV2Story1CurriculumCefrAuthority => 'Europarat · CEFR';

  @override
  String get onboardingV2Story1CurriculumNiklAuthority =>
      'National Institute of Korean Language';

  @override
  String get onboardingV2Story1CurriculumDocument => 'Offizielles Dokument';

  @override
  String get onboardingV2Story1CurriculumVersion => 'Version';

  @override
  String get onboardingV2Story1CurriculumCheckedAt => 'Quelle geprüft am';

  @override
  String get onboardingV2Story1CurriculumUrl => 'URL';

  @override
  String onboardingV2Story1CurriculumOpenSource(String sourceTitle) {
    return 'Quelle öffnen: $sourceTitle';
  }

  @override
  String get onboardingV2Story1CurriculumSourcesClose => 'Quellen schließen';

  @override
  String get onboardingV2Story2Eyebrow => 'Klang und Schrift';

  @override
  String get onboardingV2Story2Title => 'Baue dein erstes Wort: 문.';

  @override
  String get onboardingV2Story2Body =>
      'Setze ㅁ, ㅜ und ㄴ zu 문 zusammen. Hör dir das Wort danach an.';

  @override
  String get onboardingV2Story2HeroSemantics =>
      'Interaktive Vorschau: Mieum, U und Nieun werden zum Wort 문 zusammengesetzt.';

  @override
  String get onboardingV2Story2Item1Title => 'Hangeul';

  @override
  String get onboardingV2Story2Item1Body =>
      'Konsonanten und Vokale erkennen und zusammensetzen.';

  @override
  String get onboardingV2Story2Item2Title => 'Schreiben';

  @override
  String get onboardingV2Story2Item2Body =>
      'Zeichen nachfahren und anschließend selbst schreiben.';

  @override
  String get onboardingV2Story2Item3Title => 'Hören & Aussprache';

  @override
  String get onboardingV2Story2Item3Body =>
      'Beispiele anhören und die eigene Aufnahme vergleichen.';

  @override
  String get onboardingV2Story2Item4Title => 'Szenarien nach Level';

  @override
  String get onboardingV2Story2Item4Body =>
      'Alltagssituationen und Kategorien passend zum gewählten Level öffnen.';

  @override
  String get onboardingV2Story3Eyebrow => 'Wiederholen';

  @override
  String get onboardingV2Story3Title => 'Was bedeutet 문?';

  @override
  String get onboardingV2Story3Body => 'Dreh die Karte um: 문 bedeutet Tür.';

  @override
  String get onboardingV2Story3HeroSemantics =>
      'Wortkarte für 문. Antippen zeigt die deutsche Bedeutung Tür.';

  @override
  String get onboardingV2Story3Item1Title => 'Karte wenden';

  @override
  String get onboardingV2Story3Item1Body =>
      'Antippen zeigt die andere Kartenseite.';

  @override
  String get onboardingV2Story3Item2Title => 'Weiterwischen';

  @override
  String get onboardingV2Story3Item2Body =>
      'Wischen bewegt dich durch den Stapel.';

  @override
  String get onboardingV2Story3Item3Title => 'Herz = Favorit';

  @override
  String get onboardingV2Story3Item3Body =>
      'Du merkst dir etwas ohne neue Wiederholungsaufgabe.';

  @override
  String get onboardingV2Story3Item4Title =>
      'Lesezeichen = zum Lernen speichern';

  @override
  String get onboardingV2Story3Item4Body =>
      'Bei Wortkarten speichert das Lesezeichen das Wort in einem Wortpaket; andere Inhalte behalten ihren echten Typ.';

  @override
  String get onboardingV2Story3Status =>
      'Jetzt verfügbar: Favoriten, gespeicherte Inhalte und fällige Wörter sind getrennte Ansichten in der Lernsammlung. Die aktuelle Wiederholung unterstützt nur Wörter; andere Inhalte bleiben ohne vorgetäuschte Wiederholungsaktion gespeichert.';

  @override
  String get onboardingV2Story4Eyebrow => 'Demo';

  @override
  String get onboardingV2Story4Title =>
      'Demo: Erkenne 문. Lass dein Hanok wachsen.';

  @override
  String get onboardingV2Story4Body =>
      'Wähle 문, sieh die neue Tür und öffne dann das Bojagi.';

  @override
  String get onboardingV2Story4HeroSemantics =>
      'Lerndemo: 문 erkennen, den sichtbaren Hanok-Ausbau ansehen und danach ein Bojagi öffnen.';

  @override
  String get onboardingV2Story4Status =>
      'Demo: Hier werden weder Fortschritt noch Belohnungen gutgeschrieben.';

  @override
  String get onboardingV2Story4CatalogTitle =>
      'Mögliche Belohnungen aktueller Aktivitäten';

  @override
  String onboardingV2Story4CatalogBody(int count) {
    return 'Beispiele aus $count aktuellen Aktivitäten. Ansehen verändert nichts.';
  }

  @override
  String onboardingV2Story4PossibleReward(String reward) {
    return 'Mögliche Belohnung: $reward';
  }

  @override
  String get onboardingV2Story4Item1Title => '문 erkennen';

  @override
  String get onboardingV2Story4Item1Body => 'Wähle das Wort 문.';

  @override
  String get onboardingV2Story4Item2Title => 'XP & persönliche Bestwerte';

  @override
  String get onboardingV2Story4Item2Body =>
      'Sie halten deine Aktivität und eigene Entwicklung fest.';

  @override
  String get onboardingV2Story4Item3Title => 'Quests & Stempel';

  @override
  String get onboardingV2Story4Item3Body =>
      'Nur ausgewiesene Aktivitäten können diese Belohnungen enthalten.';

  @override
  String get onboardingV2Story4Item4Title => 'Bojagi & Accessoires';

  @override
  String get onboardingV2Story4Item4Body =>
      'Sammelobjekte werden später zum Gestalten verwendet.';

  @override
  String get onboardingV2Story5Eyebrow => 'Kulturerbe-Reise';

  @override
  String get onboardingV2Story5Title => '문 führt dich zum großen Tor.';

  @override
  String get onboardingV2Story5Body => 'Entdecke das 솟을대문 von Ildu Gotaek.';

  @override
  String get onboardingV2Story5HeroSemantics =>
      'Vorschau des 솟을대문 von Ildu Gotaek, verbunden mit dem gelernten Wort 문.';

  @override
  String get onboardingV2Story5Status =>
      'Erste Reise · Ildu Gotaek · In Vorbereitung';

  @override
  String get onboardingV2Story5Item1Title => 'Ankommen';

  @override
  String get onboardingV2Story5Item1Body =>
      'Gesammelte Stempel und offene Stationen.';

  @override
  String get onboardingV2Story5Item2Title => 'Lernen';

  @override
  String get onboardingV2Story5Item2Body =>
      'Ausgewiesene Belohnungen können Accessoires enthalten.';

  @override
  String get onboardingV2Story5Item3Title => 'Vertiefen';

  @override
  String get onboardingV2Story5Item3Body =>
      'Setze Accessoires an vorgesehenen Orten ein.';

  @override
  String get onboardingV2Story5Item4Title => 'Weitere Kapitel';

  @override
  String get onboardingV2Story5Item4Body =>
      'Zahl und Reihenfolge stehen noch nicht fest.';

  @override
  String get onboardingV2Story5PreviewLabel => 'Das Tor mit 문 ansehen';

  @override
  String get onboardingV2Story5InPreparationLabel => 'In Vorbereitung';

  @override
  String get onboardingV2Story5AssetReviewNote =>
      'Nur bereits freigegebene Grafiken; historische Namen und Quellen sind belegt.';

  @override
  String get onboardingV2Story5SourcesAction => 'Quellen und Angaben';

  @override
  String onboardingV2Story5SourcesTitle(String estateName) {
    return 'Quellen zu $estateName';
  }

  @override
  String get onboardingV2Story5SourcesBody =>
      'Sie belegen Namen und Kontext, darunter die Verbindung zum Gelehrten Jeong Yeo-chang und die Nutzung als Drehort. Der Registerstatus erlaubt nur Zitate; weitere Rechte sind nicht zugesichert.';

  @override
  String get onboardingV2Story5SourceInstitution => 'Institution';

  @override
  String get onboardingV2Story5SourceYear => 'Jahr';

  @override
  String onboardingV2Story5SourceYearValue(int year, String basis) {
    return '$year ($basis)';
  }

  @override
  String get onboardingV2Story5SourceYearPublished => 'veröffentlicht';

  @override
  String get onboardingV2Story5SourceYearUpdated => 'aktualisiert';

  @override
  String get onboardingV2Story5SourceYearAccessed => 'abgerufen';

  @override
  String get onboardingV2Story5SourceTitle => 'Quellentitel';

  @override
  String get onboardingV2Story5SourceAuthor => 'Urheber';

  @override
  String get onboardingV2Story5SourceLicense => 'Lizenzstatus';

  @override
  String get onboardingV2Story5SourceLicenseKoglType1 => 'KOGL Typ 1';

  @override
  String get onboardingV2Story5SourceLicenseCitationOnly =>
      'Nur Zitat; weitergehende Nutzungsrechte nicht zugesichert';

  @override
  String get onboardingV2Story5SourceLicenseSeparatelyApproved =>
      'Nutzung separat freigegeben';

  @override
  String get onboardingV2Story5SourceUrl => 'URL';

  @override
  String onboardingV2Story5OpenSource(String sourceTitle) {
    return 'Quelle öffnen: $sourceTitle';
  }

  @override
  String get onboardingV2Story5SourcesClose => 'Quellen schließen';

  @override
  String get onboardingV2SetupEyebrow => 'Dein persönlicher Start';

  @override
  String get onboardingV2SetupTitle => 'Dein Ziel und dein Startpunkt';

  @override
  String get onboardingV2SetupBody =>
      'Dein Ziel sortiert nur Tipps und Empfehlungen um; alles andere bleibt gleich.';

  @override
  String get onboardingV2SetupPurposeHeading => 'Wofür lernst du?';

  @override
  String get onboardingV2SetupLevelHeading => 'Wo startest du?';

  @override
  String get onboardingV2SetupLevelHelp =>
      'Wähle, was zu deinem Können passt; du kannst es später in den Einstellungen ändern.';

  @override
  String get onboardingV2SetupSelectLevelPrompt =>
      'Wähle ein Level für Beispiel und Lernziele.';

  @override
  String get onboardingV2SetupExampleLabel => 'Beispiel auf diesem Level';

  @override
  String get onboardingV2SetupCanDoLabel => 'Das kannst du ungefähr schon';

  @override
  String get onboardingV2SetupLearnHereLabel => 'Damit beginnst du hier';

  @override
  String get onboardingV2SetupCompareAction => 'Level vergleichen';

  @override
  String get onboardingV2SetupCompareTitle => 'Welcher Startpunkt passt?';

  @override
  String get onboardingV2SetupCompareBody =>
      'Deine Wahl ist dein Lernstart, kein Kenntnisnachweis; Lernpfad-Start und Stöber-Level bleiben später einzeln änderbar.';

  @override
  String get onboardingV2SetupCompareClose => 'Vergleich schließen';

  @override
  String get onboardingV2SetupContinue => 'Auswahl übernehmen';

  @override
  String get onboardingV2LevelA1ExampleKo => '안녕하세요.';

  @override
  String get onboardingV2LevelA2ExampleKo => '아메리카노 한 잔 주세요.';

  @override
  String get onboardingV2LevelB1ExampleKo => '어제 친구와 영화를 봤어요.';

  @override
  String get onboardingV2LevelB2ExampleKo => '회의가 길어져서 조금 늦을 것 같아요.';

  @override
  String get onboardingV2LevelC1ExampleKo => '확인된 사실과 현재의 해석을 나누어 설명하겠습니다.';

  @override
  String get onboardingV2LevelC2ExampleKo =>
      '침묵을 동의로 보면 질문의 틀만으로도 참여를 제한할 수 있습니다.';

  @override
  String get onboardingV2PurposeLifeTravelTitle => 'Alltag & Reise';

  @override
  String get onboardingV2PurposeLifeTravelBody =>
      'Bestellen, Wege finden und tägliche Situationen meistern';

  @override
  String get onboardingV2PurposePeopleCultureTitle => 'Menschen & Kultur';

  @override
  String get onboardingV2PurposePeopleCultureBody =>
      'Gespräche, Beziehungen und kulturelle Zusammenhänge';

  @override
  String get onboardingV2PurposeStudyWorkTitle => 'Studium & Beruf';

  @override
  String get onboardingV2PurposeStudyWorkBody =>
      'Sicher auftreten in Kurs, Studium und Beruf';

  @override
  String get onboardingV2PurposeKContentTitle => 'K-Content';

  @override
  String get onboardingV2PurposeKContentBody =>
      'Musik, Serien, Filme, Podcasts und Interviews verstehen';

  @override
  String get onboardingV2CompanionEyebrow => 'Dein Lernfreund';

  @override
  String get onboardingV2CompanionTitle => 'Wer lernt mit dir?';

  @override
  String get onboardingV2CompanionBody =>
      'Wähle den Lernfreund, dessen Rhythmus zu dir passt.';

  @override
  String get onboardingV2CompanionEqualNote =>
      'Beide begleiten denselben Lernweg. Inhalte und Belohnungen sind gleich; du kannst später wechseln.';

  @override
  String get onboardingV2CompanionContinue => 'Auswahl bestätigen';

  @override
  String get onboardingV2CompanionTaegoRhythm =>
      'Ruhig und Schritt für Schritt';

  @override
  String get onboardingV2CompanionTaegoBody =>
      'Klare Hinweise, ein Schritt nach dem anderen.';

  @override
  String get onboardingV2CompanionTaegoSelected => 'Taego wurde ausgewählt.';

  @override
  String get onboardingV2CompanionJoyRhythm => 'Kurz und direkt ins Üben';

  @override
  String get onboardingV2CompanionJoyBody =>
      'Kurze Impulse, direkt ins Ausprobieren.';

  @override
  String get onboardingV2CompanionJoySelected => 'Joy wurde ausgewählt.';

  @override
  String get onboardingV2ConfirmationEyebrow => 'Bereit für den Start';

  @override
  String get onboardingV2ConfirmationBody =>
      'Dein Lernfreund ist bereit. Beginnen wir mit deinem ersten Lernmoment.';

  @override
  String get onboardingV2ConfirmationStart => 'Gemeinsam starten';

  @override
  String get onboardingV2ConfirmationChange => 'Anderen Lernfreund wählen';

  @override
  String get settingsLearningLevelsSection => 'Lernstufen';

  @override
  String get settingsCourseStartTitle => 'Startpunkt im Lernpfad';

  @override
  String get settingsCourseStartDescription =>
      'Wähle die Stufe, auf der du weiterlernen möchtest. Deine abgeschlossenen Lektionen und Übungsergebnisse bleiben gespeichert.';

  @override
  String get settingsBrowseLevelTitle => 'Stufe zum Stöbern';

  @override
  String get settingsBrowseLevelDescription =>
      'Filtert nur Bibliotheken und Szenarien. Dein Lernpfad-Fortschritt bleibt unverändert.';

  @override
  String get settingsRecheckLevelTitle => 'Mein Level neu einschätzen';

  @override
  String get settingsRecheckLevelDescription =>
      'Probiere 18 Fragen von A1 bis C2. Das Ergebnis empfiehlt einen Startpunkt fürs Lernen; du kannst auch eine andere Stufe wählen.';

  @override
  String get settingsCompanionVisibleTitle => 'Lernfreund anzeigen';

  @override
  String get settingsCompanionVisibleDescription =>
      'Blende deinen Lernfreund ein oder aus, ohne die gewählte Figur zu ändern.';

  @override
  String get settingsGuideSection => 'App-Anleitung';

  @override
  String get settingsGuideTitle => 'Hangul-Sori-Anleitung öffnen';

  @override
  String get settingsGuideDescription =>
      'Sieh jederzeit nach, wie Lernen, Spiele, gespeicherte Inhalte, Belohnungen, dein Buch und wichtige Einstellungen funktionieren.';

  @override
  String get settingsCourseStartConfirmTitle =>
      'Startpunkt im Lernpfad ändern?';

  @override
  String settingsCourseStartConfirmDescription(String level) {
    return 'Möchtest du auf Stufe $level weiterlernen? Deine abgeschlossenen Lektionen, Übungsergebnisse und Belohnungen bleiben erhalten.';
  }

  @override
  String get settingsCourseStartConfirmAction => 'Startpunkt ändern';

  @override
  String get guideHubAppBarTitle => 'App-Anleitung';

  @override
  String get guideHubEyebrow => 'Sicher loslegen';

  @override
  String get guideHubTitle => 'Finde jede wichtige Funktion';

  @override
  String get guideHubDescription =>
      'Öffne ein Thema genau dann, wenn du es brauchst. Vorschauen und angekündigte Funktionen werden klar gekennzeichnet und verhalten sich nie wie fertige Funktionen.';

  @override
  String get guideCompletedLabel => 'Abgeschlossen';

  @override
  String get guideRestoreTodayCard =>
      'Start-Anleitung wieder auf Heute anzeigen';

  @override
  String get guideTodayCardRestoredStatus =>
      'Die Start-Anleitung wird wieder auf Heute angezeigt.';

  @override
  String get guidePreferenceWriteFailed =>
      'Die Einstellung der Anleitung konnte nicht gespeichert werden. Es wurde nichts geändert. Bitte versuche es erneut.';

  @override
  String get guideFeatureNotAvailable =>
      'Dieses Thema ist als Vorschau oder angekündigte Funktion markiert und lässt sich noch nicht als fertige Funktion öffnen.';

  @override
  String get guideAvailabilityLive => 'Jetzt verfügbar';

  @override
  String get guideAvailabilityPreview => 'Vorschau';

  @override
  String get guideAvailabilityComingSoon => 'In Vorbereitung';

  @override
  String get guideAvailabilityUnavailable => 'Nicht verfügbar';

  @override
  String get guideOpenAction => 'Anleitung ansehen';

  @override
  String get guidePreviewAction => 'Vorschau ansehen';

  @override
  String get guideDetailsAction => 'Status ansehen';

  @override
  String get guideModuleEyebrow => 'Thema im Überblick';

  @override
  String get guideModuleStepsTitle => 'Das solltest du zuerst wissen';

  @override
  String get guideModuleActionsTitle => 'Einen Bereich öffnen';

  @override
  String get guideModulePassiveNotice =>
      'Diese Erklärung fragt nicht nach Kamera- oder Mikrofonzugriff, spielt kein Audio ab, verändert keinen Lernfortschritt und vergibt keine Belohnungen.';

  @override
  String guideScenarioCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Szenarien',
      one: '1 Szenario',
    );
    return '$_temp0';
  }

  @override
  String get guideModulePersonalizedStartStep1 =>
      'Dein Lernziel ändert die Reihenfolge der Empfehlungen und dieser Startliste. Schwierigkeit, XP und Belohnungen bleiben gleich.';

  @override
  String get guideModulePersonalizedStartStep2 =>
      'Der Lernpfad-Startpunkt setzt nach deiner Bestätigung fest, wo dein Lernpfad beginnt. Die Stufe zum Stöbern filtert nur Bibliotheken und Szenarien.';

  @override
  String get guideModuleLearnStep1 =>
      'Hangeul-Übersicht, Karten und Schreiben sind getrennte Reiter. Öffne nur die Übung, die du gerade brauchst.';

  @override
  String get guideModuleLearnStep2 =>
      'Unter Lernen findest du außerdem Hören, Aussprache und Szenarien nach Level. Kategorien stammen aus dem aktuellen Katalog; diese Anleitung erfindet keine Zuordnung.';

  @override
  String get guideModuleLearnStep3 =>
      'Ein Zielbereich kann seinen eigenen kontextbezogenen Hinweis einblenden. Die Anleitung schickt dich nie automatisch durch mehrere Bereiche und setzt bereits abgeschlossene Hinweise nicht zurück.';

  @override
  String get guideModuleMyBookStep1 =>
      'Kamera oder Galerie wählst du erst nach dem Öffnen der Aufnahme. Die Texterkennung läuft auf deinem Gerät; vor der Analyse prüfst du den erkannten koreanischen Text.';

  @override
  String get guideModuleMyBookStep2 =>
      'Wenn du Analysieren wählst, kann der erkannte Text an einen Analysedienst in der EU gesendet werden. Das fotografierte Bild bleibt auf deinem Gerät.';

  @override
  String get guideModuleMyBookStep3 =>
      'Unterstützte Seitenergebnisse, Wörter, Ausdrücke, Grammatik und Sätze lassen sich mit den heutigen Werkzeugen speichern. Diese Anleitung verspricht und erzeugt keine neuen KI-Übungen.';

  @override
  String get guideModuleCardsStep1 =>
      'Tippe auf eine Lernkarte, um sie umzudrehen. Wische, um zur nächsten Karte zu wechseln.';

  @override
  String get guideModuleCardsStep2 =>
      'Ein Herz ist ein unverbindlicher Favorit und startet nie die verteilte Wiederholung. Ein Lesezeichen speichert unterstützte Inhalte in deiner Lernsammlung.';

  @override
  String get guideModuleCardsStep3 =>
      'Die Lernsammlung trennt Favoriten, Gespeichertes und heute Fälliges. Der direkte Wiederholungsweg unterstützt derzeit fällige Wörter; andere gespeicherte Typen bleiben sichtbar und werden nicht als Wortwiederholung ausgegeben.';

  @override
  String get guideModuleGamesStep1 =>
      'Hinweise helfen während eines Spiels. Ihre Nutzung zählt aber nicht als selbstständiger Abruf oder als Beherrschung.';

  @override
  String get guideModuleGamesStep2 =>
      'XP, persönliche Rekorde und Quest-Fortschritt entstehen nur durch unterstützte abgeschlossene Aktivitäten. Das Ansehen dieser Anleitung vergibt nichts.';

  @override
  String get guideModuleGamesStep3 =>
      'Stempel können mit Bojagi und Dekorationen verbunden sein. Im Hanok-Bereich siehst du das derzeit verfügbare Stempelbuch, Inventar und die Raumgestaltung.';

  @override
  String get guideModuleSettingsStep1 =>
      'Lernpfad-Startpunkt und Stufe zum Stöbern sind getrennte Einstellungen: Die eine ändert den Lernpfad nach Bestätigung, die andere nur Inhaltsfilter.';

  @override
  String get guideModuleSettingsStep2 =>
      'Ausgewählte Figur und Figurenanzeige sind getrennt. Du kannst Taego oder Joy behalten und die Figur auf dem Bildschirm ausblenden.';

  @override
  String get guideModuleSettingsStep3 =>
      'Lege das allgemeine Sprechtempo in den Einstellungen fest. Unterstützte Audioseiten haben zusätzlich einen Geschwindigkeits-Chip; die App-Anleitung kannst du jederzeit in den Einstellungen erneut öffnen.';

  @override
  String get guideModuleActionCourseStart => 'Lernpfad-Startpunkt';

  @override
  String get guideModuleActionBrowseLevel => 'Stufe zum Stöbern';

  @override
  String get guideModuleActionHangulOverview => 'Hangeul-Übersicht';

  @override
  String get guideModuleActionHangulCards => 'Hangeul-Karten';

  @override
  String get guideModuleActionHangulWrite => 'Hangeul schreiben üben';

  @override
  String get guideModuleActionLearnStage => 'Lernen öffnen';

  @override
  String get guideModuleActionCaptureTextbook => 'Lehrbuchseite aufnehmen';

  @override
  String get guideModuleActionStudyLibrary => 'Lernsammlung öffnen';

  @override
  String get guideModuleActionGamesStage => 'Spiele öffnen';

  @override
  String get guideModuleActionHanokStage => 'Stempel und Dekoration öffnen';

  @override
  String get guideModuleActionCompanion => 'Figur und Anzeige';

  @override
  String get guideModuleActionVoiceSpeed => 'Sprechtempo';

  @override
  String get guideModuleActionGuideSettings =>
      'App-Anleitung in den Einstellungen';

  @override
  String get guideTopicPersonalizedStartTitle => 'Ein Start, der zu mir passt';

  @override
  String get guideTopicPersonalizedStartDescription =>
      'Erfahre, wie dein Ziel die Startliste und Empfehlungen sortiert und warum Lernpfad-Startpunkt und Stufe zum Stöbern verschieden sind.';

  @override
  String get guideTopicLearnTitle => 'Lernen';

  @override
  String get guideTopicLearnDescription =>
      'Finde Hangeul-Zeichen, Schreiben, Hören, Aussprache sowie Szenarien und Kategorien für dein Level.';

  @override
  String get guideTopicMyBookTitle => 'Mein Buch';

  @override
  String get guideTopicMyBookDescription =>
      'Fotografiere freiwillig eine Seite. Die Texterkennung läuft auf deinem Gerät. Wählst du Analysieren, kann der erkannte Text an einen Analysedienst in der EU gesendet werden. Unterstützte Ergebnisse kannst du anschließend speichern. Diese Anleitung fragt nicht nach Kamerazugriff.';

  @override
  String get guideTopicCardsAndMemoryTitle => 'Karten und Gedächtnis';

  @override
  String get guideTopicCardsAndMemoryDescription =>
      'Tippe zum Wenden und wische weiter. Ein Herz ist ein unverbindlicher Favorit und startet keine Wiederholung. Ein Lesezeichen hält unterstützte Inhalte in deiner Lernsammlung fest. Dort findest du Favoriten, gespeicherte Wörter, Grammatik, Sätze, Ausdrücke und Hangeul sowie unterstützte Wörter, die zur Wiederholung fällig sind.';

  @override
  String get guideTopicGamesAndRewardsTitle => 'Spielen und Belohnungen';

  @override
  String get guideTopicGamesAndRewardsDescription =>
      'Sieh, wie Hinweise, XP, persönliche Rekorde, Quests, Stempel, Bojagi, Accessoires und Raumgestaltung mit echten Lernaktivitäten zusammenhängen.';

  @override
  String get guideTopicSettingsTitle => 'Meine Einstellungen';

  @override
  String get guideTopicSettingsDescription =>
      'Ändere Lernpfad-Startpunkt, Stufe zum Stöbern, Figur, Figurenanzeige und Sprechtempo in den Einstellungen. Auf unterstützten Audioseiten kannst du das Tempo außerdem direkt über den Geschwindigkeits-Chip ändern oder diese Anleitung erneut öffnen.';

  @override
  String get studyLibraryAppBarTitle => 'Lernsammlung';

  @override
  String get studyLibraryEyebrow => 'FAVORITEN & GESPEICHERT';

  @override
  String get studyLibraryTitle => 'Alles, was du behalten möchtest';

  @override
  String get studyLibraryDescription =>
      'Favoriten und gespeicherte Lerninhalte bleiben getrennt. So entscheidest du, was nur interessant ist und was in deine Lernsammlung gehört.';

  @override
  String get studyLibraryRefresh => 'Lernsammlung aktualisieren';

  @override
  String get studyLibraryHeartMeaningTitle => 'Herz = Favorit';

  @override
  String get studyLibraryHeartMeaningBody =>
      'Ein Herz hält etwas griffbereit. Es fügt den Inhalt niemals automatisch zur Wiederholung hinzu.';

  @override
  String get studyLibraryBookmarkMeaningTitle =>
      'Lesezeichen = zum Lernen gespeichert';

  @override
  String get studyLibraryBookmarkMeaningBody =>
      'Gespeicherte Inhalte behalten ihren echten Typ: Wort, Grammatik, Satz, Ausdruck oder Hangeul.';

  @override
  String get studyLibraryFavoritesTab => 'Favoriten';

  @override
  String get studyLibrarySavedTab => 'Gespeichert';

  @override
  String get studyLibraryDueTab => 'Heute fällig';

  @override
  String get studyLibraryViewSelectorLabel => 'Ansicht der Lernsammlung wählen';

  @override
  String studyLibraryViewChoice(String view, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
    );
    return '$view, $_temp0';
  }

  @override
  String studyLibraryViewSelected(String view, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge angezeigt',
      one: '1 Eintrag angezeigt',
    );
    return '$view. $_temp0';
  }

  @override
  String get studyLibraryFavoritesDescription =>
      'Ein Herz ist ein unverbindlicher Favorit. Favoriten starten von allein keine Wiederholung.';

  @override
  String get studyLibrarySavedDescription =>
      'Gespeicherte Wörter, Grammatik, Sätze, Ausdrücke und Hangeul behalten ihren eigenen Inhaltstyp.';

  @override
  String get studyLibraryDueDescription =>
      'Hier erscheinen nur gespeicherte Wörter, die die aktuelle Wort-Wiederholung sicher unterstützt. Andere Inhalte bleiben gespeichert, bis eine passende Übungsform verfügbar ist.';

  @override
  String get studyLibraryFavoriteStatus => 'Favorit';

  @override
  String get studyLibrarySavedStatus => 'Gespeichert';

  @override
  String get studyLibraryDueStatus => 'Fällig';

  @override
  String get studyLibraryTypeWord => 'Wort';

  @override
  String get studyLibraryTypeGrammar => 'Grammatik';

  @override
  String get studyLibraryTypeSentence => 'Satz';

  @override
  String get studyLibraryTypeExpression => 'Ausdruck';

  @override
  String get studyLibraryTypeHangul => 'Hangeul';

  @override
  String get studyLibraryLoading => 'Deine Lernsammlung wird geladen …';

  @override
  String get studyLibraryLoadErrorTitle =>
      'Die Lernsammlung konnte nicht geladen werden';

  @override
  String get studyLibraryLoadErrorBody =>
      'Es wurde nichts verändert. Versuch noch einmal, deine lokalen Favoriten und gespeicherten Inhalte zu laden.';

  @override
  String get studyLibraryFavoritesEmptyTitle => 'Noch keine Favoriten';

  @override
  String get studyLibraryFavoritesEmptyBody =>
      'Tippe bei unterstützten Inhalten auf ein Herz, um sie hier ohne zusätzliche Wiederholungen griffbereit zu halten.';

  @override
  String get studyLibrarySavedEmptyTitle => 'Noch nichts gespeichert';

  @override
  String get studyLibrarySavedEmptyBody =>
      'Lesezeichen, deine Wortpakete und unterstützte Inhalte aus deinem Buch erscheinen hier mit ihrem echten Inhaltstyp.';

  @override
  String get studyLibraryDueEmptyTitle => 'Für heute ist alles erledigt';

  @override
  String get studyLibraryDueEmptyBody =>
      'Keine unterstützten gespeicherten Wörter sind fällig. Grammatik, Sätze, Ausdrücke und Hangeul bleiben sicher gespeichert, ohne als Wörter ausgegeben zu werden.';

  @override
  String get studyLibraryUnresolvedTitle => 'Quellinhalt nicht verfügbar';

  @override
  String studyLibraryUnresolvedBody(String id) {
    return 'Dieser Favorit bleibt erhalten, aber sein ursprünglicher Inhalt ($id) kann derzeit nicht angezeigt werden.';
  }

  @override
  String get studyLibraryBookmarkUnavailableTitle =>
      'Einige gespeicherte Lesezeichen sind nicht verfügbar';

  @override
  String get studyLibraryBookmarkCorruptBody =>
      'Die Lesezeichendaten konnten nicht gelesen werden und blieben unverändert. Änderungen an Lesezeichen sind gesperrt; Favoriten und andere lokale Quellen werden weiterhin angezeigt.';

  @override
  String get studyLibraryBookmarkFutureBody =>
      'Diese Lesezeichen wurden von einer neueren App-Version geschrieben und blieben unverändert. Änderungen an Lesezeichen sind gesperrt; Favoriten und andere lokale Quellen werden weiterhin angezeigt.';

  @override
  String get studyLibrarySaveBookmark => 'Lesezeichen speichern';

  @override
  String get studyLibraryRemoveBookmark => 'Lesezeichen entfernen';

  @override
  String studyLibrarySaveBookmarkFor(String title) {
    return 'Lesezeichen für $title speichern';
  }

  @override
  String studyLibraryRemoveBookmarkFor(String title) {
    return 'Nur das Lesezeichen für $title entfernen';
  }

  @override
  String get studyLibraryBookmarkSavedStatus =>
      'Lesezeichen gespeichert. Dein Herz und alle Quellsammlungen bleiben unverändert.';

  @override
  String get studyLibraryBookmarkRemovedStatus =>
      'Lesezeichen entfernt. Dein Herz, Bücherregal, deine Wortpakete und der Wiederholungsverlauf bleiben unverändert.';

  @override
  String get studyLibraryBookmarkWriteBlocked =>
      'Solange die Lesezeichendaten nicht verfügbar sind, können Lesezeichen nicht geändert werden. Nichts wurde überschrieben.';

  @override
  String get studyLibraryBookmarkWriteError =>
      'Das Lesezeichen konnte nicht geändert werden. Deine vorhandenen Lerndaten wurden nicht verändert.';

  @override
  String get studyLibraryStartWordReview => 'Heutige Wort-Wiederholung öffnen';

  @override
  String get studyLibraryReviewScopeNote =>
      'Dadurch öffnet sich der bestehende Wort-Wiederholungsstapel. Gespeicherte Grammatik, Sätze, Ausdrücke und Hangeul werden nicht als Wörter ausgegeben.';

  @override
  String get todayGuideTitle => 'Die App kennenlernen';

  @override
  String get todayGuideDescription =>
      'Die Anleitungsthemen sind passend zu deinem Lernziel sortiert, damit du mit dem Wichtigsten beginnen kannst.';

  @override
  String todayGuideProgress(int completed, int total) {
    return '$completed von $total Themen abgeschlossen';
  }

  @override
  String get todayGuideOpenHub => 'Vollständige App-Anleitung öffnen';

  @override
  String get todayGuideDismiss => 'Start-Anleitung schließen';

  @override
  String get todayGuideDismissedStatus =>
      'Start-Anleitung geschlossen. Als Nächstes kommt dein heutiges Lernen.';

  @override
  String get homeActionLabel => 'Zur Startseite';

  @override
  String get homeActionConfirmTitle => 'Runde verlassen?';

  @override
  String get homeActionConfirmBody =>
      'Dein Fortschritt in dieser Runde geht verloren, wenn du jetzt zur Startseite gehst.';

  @override
  String get homeActionConfirmLeave => 'Zur Startseite';

  @override
  String get homeActionConfirmStay => 'Weiterspielen';

  @override
  String get closeActionLabel => 'Schließen';

  @override
  String get savedAddTranslation => 'Übersetzung ergänzen';

  @override
  String get booksSavedOtherLanguage =>
      'Diese Seite wurde in einer anderen Sprache gespeichert. Du siehst den koreanischen Text und die verfügbaren deutschen Übersetzungen.';

  @override
  String get savedOriginalMeaning => 'Ursprünglich gespeicherte Bedeutung';

  @override
  String get pronunciationRequestScore => 'Bewertung anfordern';

  @override
  String get savedTranslationUnavailable =>
      'Noch keine deutsche Übersetzung gespeichert.';

  @override
  String get flashcardRomanizationFront => 'Auf der Vorderseite anzeigen';

  @override
  String get pronunciationFinishingRecording => 'Aufnahme wird beendet…';

  @override
  String get pronunciationReplayUnavailable =>
      'Deine Aufnahme konnte nicht abgespielt werden. Versuche es erneut oder nimm sie neu auf.';

  @override
  String get flashcardRomanizationBack => 'Auf der Rückseite anzeigen';

  @override
  String get ttsUnavailablePlayback =>
      'Der Ton konnte auf diesem Gerät nicht abgespielt werden. Prüfe die Lautstärke oder verbundene Kopfhörer und versuche es erneut.';

  @override
  String get pronunciationReplayStop => 'Meine Aufnahme stoppen';

  @override
  String get flashcardRomanization => 'Umschrift';

  @override
  String get onboardingV2ComposeGa => 'Verbinden';

  @override
  String get onboardingV2PlayGa => '문 anhören';

  @override
  String get onboardingV2AudioPlaying => 'Wird abgespielt …';

  @override
  String get onboardingV2AudioUnavailable =>
      'Ton gerade nicht verfügbar. Du kannst es erneut versuchen oder weitergehen.';

  @override
  String get onboardingV2RecognitionPrompt => 'Welches Wort bedeutet „Tür“?';

  @override
  String get onboardingV2RecognitionRetry =>
      'Fast! Suche ㅁ + ㅜ + ㄴ. Versuch es noch einmal.';

  @override
  String get onboardingV2RecognitionCorrect =>
      'Richtig! Sieh, wie dein Hanok wächst.';

  @override
  String get onboardingV2UnwrapGift => 'Bojagi öffnen';

  @override
  String get onboardingV2GiftOpened => 'Bojagi geöffnet';

  @override
  String get onboardingV2RewardDemoNote =>
      'Nur eine Vorschau. Keine XP, Gegenstände oder Hanok-Bauteile.';

  @override
  String get onboardingV2DetailsAction => 'Details';

  @override
  String get onboardingV2GiftOpening => 'Das Bojagi öffnet sich …';

  @override
  String get onboardingV2DiscoverGift => 'Geschenk entdecken';

  @override
  String get onboardingV2ReplayDemo => 'Demo wiederholen';

  @override
  String get privacyChoicePending => 'Deine Auswahl wird gespeichert.';

  @override
  String get privacyChoiceUnconfirmed =>
      'Deine Auswahl konnte nicht vollständig angewendet werden. Bitte versuche es erneut. Die Erfassung bleibt aus.';

  @override
  String get privacyWithdrawalUnconfirmed =>
      'Die Erfassung ist für diese Sitzung aus. Dein Widerruf konnte nicht sicher gespeichert werden. Bitte versuche es vor dem Schließen der App erneut.';

  @override
  String get privacyApplicationUnconfirmed =>
      'Deine Auswahl ist gespeichert. Die Erhebung ist in dieser App gesperrt, aber die Anwendung der Einstellung konnte nicht bestätigt werden. Bitte versuche es erneut.';

  @override
  String get phaseTasksTitle => 'Phase-Aufgaben';

  @override
  String get phaseTasksScope =>
      'Übungen und strukturierte Bewertungen. Freie Antworten werden nicht automatisch als beherrscht gewertet.';

  @override
  String get phaseTaskPractice => 'Üben';

  @override
  String get phaseTaskAssessment => 'Bewerten';

  @override
  String get phaseTaskSubmit => 'Antworten prüfen und speichern';

  @override
  String get phaseTaskRetry => 'Noch einmal versuchen';

  @override
  String get phaseTaskPassed => 'Bewertete Kriterien erfüllt';

  @override
  String get phaseTaskNeedsPractice => 'Noch üben: Prüfe die Erklärungen.';

  @override
  String get phaseTaskUnscored =>
      'Versuch gespeichert · Bedeutung nicht automatisch bewertet';

  @override
  String get phaseTaskPlay => 'Anhören';

  @override
  String get phaseTaskRomanizationToggle => 'Umschrift';

  @override
  String phaseTaskExampleListen(String text) {
    return 'Beispiel anhören: $text';
  }

  @override
  String get phaseTaskRecord => 'Aufnehmen';

  @override
  String get phaseTaskStop => 'Aufnahme beenden';

  @override
  String get phaseTaskReplay => 'Aufnahme anhören';

  @override
  String get phaseTaskError =>
      'Das hat nicht geklappt. Prüfe Ton, Mikrofon und Verbindung und versuche es erneut.';

  @override
  String get phaseTaskAccountChanged =>
      'Dein Konto hat sich geändert. Öffne die Aufgabe erneut.';

  @override
  String get phaseTaskRecordingNotice =>
      'Deine Aufnahme bleibt auf deinem Gerät. Zum Abspielen kann die App vorübergehend eine Datei anlegen.';

  @override
  String get phaseStepDone => 'Schritt abgeschlossen';

  @override
  String phaseStepNext(String title) {
    return 'Nächster Schritt: $title';
  }

  @override
  String get phaseTaskHistory => 'Bewertete Kriterien bereits erfüllt';

  @override
  String get phaseTaskAudioRequired => 'Höre zuerst die Aufnahme an.';

  @override
  String get phaseTaskPracticeComplete =>
      'Übung gespeichert. Der Punktwert gilt für diese Übung.';

  @override
  String get phaseTaskCriterionPassed => 'Kriterium erfüllt';

  @override
  String get phaseTaskCriterionRequired => 'Pflichtkriterium';

  @override
  String get phaseTaskCriterionUnscored =>
      'Diese Formulierung ist nicht automatisch bewertbar.';

  @override
  String get phaseTaskEarlierRevision =>
      'Früherer Versuch gespeichert · Aufgabe inzwischen überarbeitet';

  @override
  String get sarangchaeLanguageKorean => '한국어';

  @override
  String get sarangchaeLanguageGerman => 'Deutsch';

  @override
  String get sarangchaeLanguageEnglish => 'English';

  @override
  String get ilduConstructionTitle => 'So entsteht ein Hanok';

  @override
  String get ilduConstructionIntro =>
      'Entdecke, wie die Gebäude eines Hanok entstehen. Erkunde ihre Wohn-, Arbeits-, Vorrats- und Ritualräume und übe dabei Koreanisch.';

  @override
  String ilduConstructionStep(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String get ilduConstructionPrevious => 'Vorheriger Schritt';

  @override
  String get ilduConstructionNext => 'Nächster Schritt';

  @override
  String get ilduConstructionCorrect =>
      'Richtig. Zeige auf diese Stelle im Bild.';

  @override
  String get ilduConstructionTryAgain =>
      'Schau dir das Bild an und versuche es noch einmal.';

  @override
  String get ilduConstructionScene => 'Die Situation';

  @override
  String get ilduConstructionTerms => 'Bauteile kennenlernen';

  @override
  String get ilduConstructionCulture => 'Der Ort und seine Bedeutung';

  @override
  String get ilduConstructionEmptyTitle => 'Ein freier Bauplatz';

  @override
  String get ilduConstructionEmptyBody =>
      'Noch steht hier kein Gebäude. Schau zu, wie es Schritt für Schritt entsteht.';

  @override
  String get ilduConstructionStart => 'Mit dem Bau beginnen';

  @override
  String get phaseTaskLeaveTitle => 'Aufgabe verlassen?';

  @override
  String get phaseTaskLeaveBody =>
      'Nicht abgegebene Aufnahmen und noch nicht gespeicherte Antworten können verloren gehen. Trotzdem verlassen?';

  @override
  String get learningFocusDestinationUnavailable =>
      'Diese Übung konnte nicht geöffnet werden. Versuch es bitte erneut.';

  @override
  String learningFocusMinutes(int minutes) {
    return 'Ca. $minutes Min.';
  }

  @override
  String get catalogDetails => 'Details';

  @override
  String get catalogHowItWorks => 'So funktioniert’s';

  @override
  String get catalogStartSession => 'Runde starten';

  @override
  String get catalogRecentlyOpened => 'Zuletzt geöffnet';

  @override
  String get catalogChoosePractice => 'Selbst üben';

  @override
  String get catalogWords => 'Wörter';

  @override
  String get catalogListen => 'Hören';

  @override
  String get catalogHangul => 'Hangul';

  @override
  String get catalogReview => 'Wiederholen';

  @override
  String get catalogWordsSection => 'Wörter & Sätze';

  @override
  String get catalogListenSection => 'Hören & Sprechen';

  @override
  String get catalogHangulSection => 'Hangul & Schreiben';

  @override
  String get catalogReviewSection => 'Wiederholen & eigene Wörter';

  @override
  String get catalogAnotherRound => 'Noch eine Runde?';

  @override
  String get catalogProgressUnavailable =>
      'Dein Fortschritt konnte nicht geladen werden. Du kannst trotzdem üben.';

  @override
  String catalogBestScore(int count) {
    return 'Bestleistung: $count';
  }

  @override
  String catalogPacksCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pakete abgeschlossen',
      one: '1 Paket abgeschlossen',
    );
    return '$_temp0';
  }

  @override
  String catalogScenesCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Szenen abgeschlossen',
      one: '1 Szene abgeschlossen',
    );
    return '$_temp0';
  }

  @override
  String catalogPronunciationPassed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ausspracheprüfungen bestanden',
      one: '1 Ausspracheprüfung bestanden',
    );
    return '$_temp0';
  }

  @override
  String catalogDaysPracticed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'An $count Tagen geübt',
      one: 'An 1 Tag geübt',
    );
    return '$_temp0';
  }

  @override
  String get learningFocusStart => 'Jetzt lernen';

  @override
  String get learningFocusViewCourse => 'Lernpfad ansehen';

  @override
  String learningFocusCoursePosition(String level, int number) {
    return '$level · Einheit $number';
  }

  @override
  String get catalogImageUnavailable => 'Bild fehlt';

  @override
  String get todayGuideExpand => 'Alle Themen anzeigen';

  @override
  String get todayGuideCollapse => 'Nur nächstes Thema anzeigen';

  @override
  String soriStageConfirmedUnits(int built, int total) {
    return '$built / $total Lernpfad-Einheiten bestätigt';
  }

  @override
  String get soriStageOpenHanok => 'Hanok ansehen';

  @override
  String get soriStageHanokLearningSummary => 'Was du gelernt hast';

  @override
  String get soriStageHanokProgressUnavailable =>
      'Dein Lernfortschritt konnte nicht geladen werden.';

  @override
  String get soriStageHanokNoUnits =>
      'Noch keine Lernpfad-Einheiten verfügbar.';

  @override
  String get soriStageNoQuests => 'Noch keine';

  @override
  String get gyeRootPurpose => 'Gemeinsam auf ein Wochenziel hinarbeiten.';

  @override
  String get gyeRootPrivacy => 'Deine Antworten und Ergebnisse bleiben privat.';

  @override
  String get soriStageHanokTasks => 'Aufgaben';

  @override
  String get soriStageHanokStamps => 'Stempel';

  @override
  String get soriStageHanokGifts => 'Geschenke';

  @override
  String get onboardingDemoUnavailable =>
      'Dieses Beispiel ist gerade nicht verfügbar.';

  @override
  String get onboardingDemoPrevious => 'Zurück';

  @override
  String get onboardingDemoNext => 'Weiter';

  @override
  String get onboardingDemoReset => 'Neu';

  @override
  String get onboardingDemoWords => 'Wörter';

  @override
  String get onboardingDemoCourse => 'Lernweg';

  @override
  String get onboardingDemoSmalltalk => 'Smalltalk';

  @override
  String get onboardingDemoScenario => 'Szenario';

  @override
  String get onboardingDemoListen => 'Hören';

  @override
  String get onboardingDemoSpeak => 'Sprechen';

  @override
  String get onboardingDemoRead => 'Lesen';

  @override
  String get onboardingDemoWrite => 'Schreiben';

  @override
  String get onboardingDemoAudioUnavailable => 'Ton gerade nicht verfügbar.';

  @override
  String get onboardingDemoYourTurn => 'Ich bin dran';

  @override
  String get onboardingDemoListenThenSpeak =>
      'Erst hören. Dann selbst sprechen.';

  @override
  String get onboardingDemoModel => 'Vorbild zeigen';

  @override
  String get onboardingDemoNoRecording => 'Für dich sprechen · ohne Aufnahme';

  @override
  String get onboardingDemoStop => 'Stopp';

  @override
  String get onboardingDemoAgain => 'Noch einmal';

  @override
  String get onboardingDemoKorean => 'Koreanisch';

  @override
  String get onboardingDemoMeaning => 'Bedeutung';

  @override
  String get onboardingDemoYourReply => 'Deine Antwort';

  @override
  String get onboardingDemoPartner => 'Dein Gegenüber';

  @override
  String get onboardingDemoTrace => 'Mit dem Finger nachzeichnen';

  @override
  String get onboardingDemoShowMe => 'Strichfolge zeigen';

  @override
  String get onboardingDemoBag => 'Tasche';

  @override
  String get onboardingDemoTree => 'Baum';

  @override
  String get onboardingDemoDad => 'Papa';

  @override
  String get onboardingDemoDuck => 'Ente';

  @override
  String get onboardingDemoSound => 'Laut';

  @override
  String get onboardingDemoWord => 'Wort';

  @override
  String get onboardingJourneyStartTitle => 'Dein Koreanisch.\nDein Rhythmus.';

  @override
  String get onboardingJourneyReturningHint => 'Bei deinem Können anknüpfen.';

  @override
  String onboardingJourneyStartWith(String name) {
    return 'Mit $name beginnen';
  }

  @override
  String get onboardingJourneyMethod => 'Der Aufbau';

  @override
  String get onboardingJourneyMethodBody =>
      'Lernziele, Wortschatz und Grammatik bauen aufeinander auf. Koreanische Lehrpläne und der europäische Referenzrahmen dienen als Orientierung. A1 bis C2 bezeichnen die Lernstufen in dieser App.';

  @override
  String get onboardingJourneyFromBook => 'Aus deinem Buch';

  @override
  String get onboardingJourneyPhotoAgain => 'Foto erneut ansehen';

  @override
  String get onboardingJourneyListen => 'Anhören';

  @override
  String get onboardingJourneyMeaning => 'Bedeutung';

  @override
  String get onboardingJourneySamplePage => 'Beispielseite';

  @override
  String get onboardingJourneyTakePhoto => 'Beispielfoto aufnehmen';

  @override
  String get onboardingJourneySave => 'Als Lernkarte merken';

  @override
  String get onboardingJourneySaved => 'In dieser Vorschau gemerkt';

  @override
  String get onboardingJourneySampleOnly =>
      'Beispiel · Fotografieren. Anhören. Mitlernen.';

  @override
  String get onboardingJourneyDoor => 'Die Tür';

  @override
  String get onboardingJourneyVeranda => 'Erhöhte Veranda';

  @override
  String get onboardingJourneyBookCaptureShort => 'Foto aufnehmen';

  @override
  String get onboardingJourneyBookCardShort => 'Als Lernkarte';

  @override
  String get onboardingJourneyBookSavedShort => 'Vorschaukarte';

  @override
  String get onboardingJourneyHanokPlacesShort => 'Räume';

  @override
  String get onboardingJourneyHanokGrowthShort => 'Wachsen';

  @override
  String get onboardingJourneyHanokHouseShort => 'Haus · 16';

  @override
  String get onboardingJourneyHanokGateShort => 'Tor · 12';

  @override
  String get onboardingJourneyHanokPickPlace => 'Raum antippen';

  @override
  String get onboardingJourneyRoom => 'Das Zimmer';

  @override
  String get onboardingJourneyPlace => 'Dein Ort';

  @override
  String get onboardingJourneyGrowth => 'So wächst er';

  @override
  String get onboardingJourneyFutureStages =>
      'Die weiteren Bauschritte bleiben eine Überraschung.';

  @override
  String get onboardingJourneyPeek =>
      'Ein kleiner Einblick in dein koreanisches Haus.';

  @override
  String get onboardingJourneyGrowthLink =>
      'Mit deinen Lernzielen wächst dein Hanok.';

  @override
  String get questUnavailableTitle => 'Diese Übung ist nicht verfügbar';

  @override
  String get questUnavailableBody => 'Geh zurück und wähle eine andere Übung.';

  @override
  String get contentLearningGoals => 'Themen-Lernziele';

  @override
  String get contentLearningGoalIntro =>
      'Wie viele Lektionen möchtest du pro Tag lernen? Jedes Niveau hat sein eigenes Ziel.';

  @override
  String contentLearningGoal(String level) {
    return '$level · Tagesziel';
  }

  @override
  String contentLearningGoalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Lektionen',
      one: '1 Lektion',
    );
    return '$_temp0';
  }

  @override
  String get contentLearningFree => 'Frei lernen';

  @override
  String get contentLearningEditGoal => 'Ziel ändern';

  @override
  String contentLearningToday(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total Lektionen',
      one: '1 Lektion',
    );
    return 'Heute: $done von $_temp0';
  }

  @override
  String contentLearningPackProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total Lektionen',
      one: '1 Lektion',
    );
    return '$done von $_temp0 abgeschlossen';
  }

  @override
  String get contentLearningResume => 'Fortsetzen';

  @override
  String get contentLearningStart => 'Lektion beginnen';

  @override
  String get contentLearningLearn => 'Lernen';

  @override
  String get contentLearningPractice => 'Üben';

  @override
  String get contentLearningYourTurn => 'Jetzt bist du dran';

  @override
  String get contentLearningNext => 'Weiter';

  @override
  String get contentLearningPrevious => 'Zurück';

  @override
  String get contentLearningCheck => 'Prüfen';

  @override
  String get contentLearningFinish => 'Lektion abschließen';

  @override
  String get contentLearningDone => 'Lektion abgeschlossen';

  @override
  String get contentLearningTodayDone => 'Dein Tagesziel ist erreicht';

  @override
  String contentLearningResult(int correct, int total) {
    return '$correct von $total Antworten richtig. Die Lektion zählt unabhängig vom Ergebnis.';
  }

  @override
  String get contentLearningExit => 'Zur Themenübersicht';

  @override
  String get contentLearningEndToday => 'Für heute fertig';

  @override
  String get contentLearningPracticePending =>
      'Ausdrücke gelernt · Übungen noch offen';

  @override
  String get contentLearningListeningPending =>
      'Fertig gehört · Übungen noch offen';

  @override
  String get contentLearningNeedsReview => 'Abgeschlossen · Wiederholung nötig';

  @override
  String get contentLearningReviewMistakes => 'Fehler wiederholen';

  @override
  String get contentLearningReviewTopic =>
      'Gelerntes zu diesem Thema wiederholen';

  @override
  String get contentLearningNextTopicLesson => 'Nächste Lektion zum Thema';

  @override
  String get contentLearningEnd =>
      'Alle Lektionen dieses Themas sind abgeschlossen. Du kannst Gelerntes jederzeit wiederholen.';

  @override
  String get contentLearningEmpty =>
      'Für dieses Niveau sind noch keine Lektionen verfügbar.';

  @override
  String get contentLearningError =>
      'Das hat nicht geklappt. Dein letzter gespeicherter Stand bleibt erhalten. Versuche es noch einmal.';

  @override
  String get contentLearningRetry => 'Erneut versuchen';

  @override
  String get contentLearningAudio => 'Anhören';

  @override
  String get contentLearningAudioError =>
      'Die Aufnahme konnte nicht abgespielt werden. Tippe zum erneuten Versuch auf Anhören.';

  @override
  String get contentLearningTranslation => 'Übersetzung zeigen';

  @override
  String get contentLearningUsage => 'Verwendung und Varianten';

  @override
  String get contentLearningEvidence => 'Stelle im Dialog';

  @override
  String get contentLearningCorrect => 'Richtig';

  @override
  String get contentLearningIncorrect => 'Schau dir die Erklärung an';

  @override
  String get contentLearningOrder =>
      'Setze die Wörter in die richtige Reihenfolge. Tippe auf ein gewähltes Wort, um es zurückzulegen.';

  @override
  String contentLearningPosition(int current, int total) {
    return '$current von $total';
  }

  @override
  String get contentLearningReviewEmpty =>
      'Hier gibt es noch keine gelernten Aufgaben zum Wiederholen.';

  @override
  String get contentLearningYou => 'Du';

  @override
  String get contentLearningNarrator => 'Erzählung';

  @override
  String get contentLearningReviewNext => 'Nächste Wiederholung';

  @override
  String get contentLearningReviewDone => 'Wiederholung abgeschlossen';

  @override
  String get contentLearningPlayAll => 'Ab hier abspielen';

  @override
  String get contentLearningPause => 'Pause';

  @override
  String get contentLearningExpressions => 'Wichtige Ausdrücke';

  @override
  String get contentLearningRoleplay => 'Freiwillig: Gespräch üben';

  @override
  String get contentLearningGrammar => 'Freiwillig: Grammatik ansehen';

  @override
  String get contentLearningRoleplayHint =>
      'Antworte laut auf die vorige Zeile. Du kannst die ursprüngliche Antwort danach aufdecken.';

  @override
  String get contentLearningReveal => 'Antwort aufdecken';

  @override
  String get contentLearningBackResult => 'Zurück zum Ergebnis';

  @override
  String contentLearningReviewResult(int correct, int total) {
    return '$correct von $total Antworten richtig. Deine Wiederholung verändert das Tagesziel nicht.';
  }

  @override
  String contentLearningExpressionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ausdrücke',
      one: '1 Ausdruck',
    );
    return '$_temp0';
  }

  @override
  String contentLearningScenarioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gespräche',
      one: '1 Gespräch',
    );
    return '$_temp0';
  }

  @override
  String contentLearningShortLesson(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ausdrücke',
      one: '1 Ausdruck',
    );
    return 'Kurze Lektion · $_temp0';
  }

  @override
  String get contentLearningLearnAgain => 'Noch einmal lernen';

  @override
  String get contentLearningListenAgain => 'Noch einmal hören';

  @override
  String get kkeunmariSelectionHint =>
      'Du spielst mit deinen ausgewählten Wörtern, die im geprüften Spielwörterbuch stehen. Mindestens zwei müssen sich verbinden lassen.';

  @override
  String get kkeunmariSelectionEmpty =>
      'In deiner Auswahl gibt es noch keine Wortkette. Wähle mindestens zwei Wörter aus dem Spielwörterbuch, bei denen die letzte Silbe des einen die erste des anderen ist.';

  @override
  String get kkeunmariNotInSelection =>
      'Dieses Wort gehört nicht zu deiner Auswahl für diese Runde.';

  @override
  String get hanokAssetsImageLoading => 'Hanok-Bild wird vorbereitet…';

  @override
  String get hanokAssetsCellularNeeded =>
      'Bei mobilen Daten oder einer unbekannten Verbindung musst du diesen Download ausdrücklich starten.';

  @override
  String get hanokAssetsDownloadNow => 'Laden';

  @override
  String get hanokAssetsRetry => 'Erneut versuchen';

  @override
  String get hanokAssetsImageFailed =>
      'Dieses Hanok-Bild ist gerade nicht verfügbar.';

  @override
  String get hanokAssetsStorageFull =>
      'Für dieses Hanok-Bild ist nicht genug Speicherplatz frei.';

  @override
  String get hanokAssetsNetworkFailed =>
      'Das Hanok-Bild konnte nicht heruntergeladen werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get hanokDownloadsTitle => 'Hanok-Bilder';

  @override
  String get hanokDownloadsIntro =>
      'Lade große Hanok-Bilder nach Gebäude herunter, damit sie auch ohne Verbindung verfügbar bleiben.';

  @override
  String get hanokDownloadsWebSessionNotice =>
      'Im Browser sind heruntergeladene Bilder nur in dieser Sitzung verfügbar. Der Browser kann sie am Sitzungsende löschen.';

  @override
  String get hanokDownloadsRemovalNotice =>
      'Wenn du heruntergeladene Bilder entfernst, musst du sie später erneut herunterladen. Dein Lernfortschritt bleibt unverändert.';

  @override
  String get hanokDownloadsLoading => 'Hanok-Bilder werden geprüft…';

  @override
  String get hanokDownloadsLoadFailed =>
      'Die Liste der Hanok-Downloads konnte nicht geladen werden.';

  @override
  String hanokDownloadsSize(String size) {
    return 'Größe: $size';
  }

  @override
  String get hanokDownloadsIncluded => 'In der App enthalten';

  @override
  String get hanokDownloadsAllIncluded =>
      'Alle Hanok-Bilder sind bereits in der App enthalten. Ein zusätzlicher Download ist nicht nötig.';

  @override
  String hanokDownloadsDownloading(String available, String total) {
    return '$available von $total werden vorbereitet';
  }

  @override
  String get hanokDownloadsAvailableOffline =>
      'Heruntergeladen und offline verfügbar';

  @override
  String get hanokDownloadsAvailableThisSession =>
      'In dieser Browser-Sitzung verfügbar';

  @override
  String hanokDownloadsPartial(String available, String total) {
    return '$available von $total sind verfügbar';
  }

  @override
  String get hanokDownloadsNotDownloaded => 'Nicht heruntergeladen';

  @override
  String get hanokDownloadsRemove => 'Heruntergeladene Daten entfernen';

  @override
  String get hanokDownloadsRemoveFailed =>
      'Die heruntergeladenen Daten konnten nicht entfernt werden. Versuche es erneut.';

  @override
  String get hanokDownloadsSettingsSection => 'Offline-Bilder';

  @override
  String get hanokDownloadsSettingsTitle => 'Hanok-Downloads';

  @override
  String get hanokDownloadsSettingsSubtitle =>
      'In der App enthaltene und nach Gebäude heruntergeladene Bilder verwalten';

  @override
  String get yeopjeonConstructionComplete => 'Dieses Gebäude ist fertig!';

  @override
  String get practiceToneTitle => 'Ausdruck und Situation';

  @override
  String get practiceSituation => 'Die Situation';

  @override
  String get practiceIntent => 'Was möchtest du erreichen?';

  @override
  String get practiceExpression => 'Wähle deine Formulierung';

  @override
  String get practiceEffect => 'So kann es ankommen';

  @override
  String get practiceGrammarCorrect => 'Grammatisch korrekt.';

  @override
  String get practiceAssemble => 'Setze deine nächste Antwort zusammen';

  @override
  String get practiceShowEffect => 'Wirkung der Antwort ansehen';

  @override
  String get practiceReset => 'Wörter zurücklegen';

  @override
  String get practiceCheck => 'Antwort prüfen und speichern';

  @override
  String get practiceOrderRetry =>
      'Die Wortfolge passt noch nicht. Lege die Wörter zurück und versuche es erneut.';

  @override
  String get practiceIntentRetry =>
      'Die Formulierung ist möglich, erfüllt aber noch nicht das Ziel dieser Situation. Wähle deine Absicht erneut.';

  @override
  String get practiceSaved => 'Übung gespeichert';

  @override
  String get practiceSaveFailed =>
      'Die Übung konnte nicht gespeichert werden. Deine Antwort bleibt für einen erneuten Versuch hier.';

  @override
  String get practiceRetrySave => 'Speichern erneut versuchen';

  @override
  String get practiceToSarangbang => 'In der Sarangbang wieder üben';

  @override
  String get practiceTransfer => 'In einer anderen Situation antworten';

  @override
  String get practiceAssisted => 'Mit Hilfe abgeschlossen';

  @override
  String get practiceIndependent => 'Selbstständig abgeschlossen';

  @override
  String get practiceViewed => 'Angesehen';

  @override
  String get practiceHistoryTitle => 'Deine Übungen im Raum';

  @override
  String get practiceHistoryOpen => 'Übungen wieder aufnehmen';

  @override
  String get practiceHistoryEmpty =>
      'Hier findest du deine Smalltalk-Übungen und Silben-Rätsel mit Hilfe.';

  @override
  String get practicePuzzleReplay => 'Dieses Rätsel selbstständig lösen';

  @override
  String get practiceUnavailable =>
      'Diese Übung ist in dieser Inhaltsversion nicht verfügbar.';

  @override
  String get practiceBackCases => 'Weitere Situationen';

  @override
  String get practiceChooseAgain => 'Absicht erneut wählen';

  @override
  String get practiceHintMeaning => 'Satzhinweis ansehen';

  @override
  String get practiceHintCrossing => 'Kreuzungsfelder ansehen';

  @override
  String get practiceHintReveal => 'Silbe zeigen · direkte Hilfe';

  @override
  String get practiceHintPlace =>
      'Lege die passende Silbe selbst ins markierte Feld.';

  @override
  String get practiceHintNoCrossing => 'Dieses Wort hat kein Kreuzungsfeld.';

  @override
  String get practiceReplaySaved => 'Dein Ergebnis wurde gespeichert.';

  @override
  String get practiceSilbenLabel => 'Silben-Rätsel';

  @override
  String get practiceReadError =>
      'Die Übungsdaten konnten nicht gelesen werden.';

  @override
  String get practiceHistoryStart => 'Smalltalk mit der Hahoe-Maske üben';

  @override
  String get personaMeetPeopleTitle => 'Menschen kennenlernen';

  @override
  String get personaMeetPeopleSubtitle =>
      'Lerne elf Menschen kennen und finde ein Gespräch mit ihnen.';

  @override
  String personaOpenProfile(String name) {
    return 'Mehr über $name';
  }

  @override
  String get personaInterests => 'Interessen';

  @override
  String get personaConnections => 'Menschen im Umfeld';

  @override
  String personaTalkWith(String name) {
    return 'Mit $name sprechen';
  }

  @override
  String personaPlayRole(String name) {
    return 'Als $name sprechen';
  }

  @override
  String get personaListen => 'Gespräch anhören';

  @override
  String personaYourRole(String name) {
    return 'Deine Rolle in dieser Szene: $name';
  }

  @override
  String personaConversationsWith(String name) {
    return 'Gespräche mit $name';
  }

  @override
  String personaLearnerRoles(String name) {
    return 'Szenen, in denen du $name spielst';
  }

  @override
  String get personaLearnerRolesHint =>
      'Hier übernimmst du diese Rolle und sprichst mit jemand anderem.';

  @override
  String get personaNoConversations =>
      'Ein Gespräch mit dieser Person wird noch vorbereitet.';

  @override
  String get personaListeningUnavailable =>
      'Die Hörlektion zu dieser Szene wird noch vorbereitet.';

  @override
  String get scenariosLevelFilter => 'Sprachniveau';

  @override
  String get scenariosChooseTopic => 'Wähle ein Thema';

  @override
  String get scenariosChangeTopic => 'Anderes Thema wählen';

  @override
  String scenariosConversationCount(int count) {
    return '$count Gespräche';
  }

  @override
  String get scenariosOneConversation => '1 Gespräch';

  @override
  String get personaMeetPeopleCompactSubtitle =>
      '11 Profile · Gespräche & Hören';

  @override
  String get dancheongTitle => 'Dancheong-Atelier';

  @override
  String get dancheongPatterns => 'Muster';

  @override
  String get dancheongArtwork => 'Kunstwerke';

  @override
  String get dancheongPreview => 'Vorschau deines Kunstwerks';

  @override
  String get dancheongIntro =>
      'Dein Ildu-Hanok wächst mit jedem Lernschritt. Aus deinen gesammelten Mustern entsteht hier ein eigenes Kunstwerk.';

  @override
  String get dancheongCreate => 'Kunstwerk gestalten';

  @override
  String get dancheongFirstMaterial =>
      'Lerne weiter und sammle dein erstes Muster. Danach kannst du es in allen drei Vorlagen verwenden.';

  @override
  String get dancheongLearn => 'Zum Lernpfad';

  @override
  String get dancheongExamples => 'Inspiration · Beispiele';

  @override
  String get dancheongExampleNote =>
      'Diese fertigen Beispielbilder zeigen die Richtung. Ihre Motive und die feste koreanische Schrift sind keine einzeln freigeschalteten Materialien.';

  @override
  String get dancheongEmptyArtwork =>
      'Deine Kunstwerke und Entwürfe erscheinen hier.';

  @override
  String get dancheongDraft => 'Entwurf weiterführen';

  @override
  String get dancheongEditor => 'Dein Kunstwerk';

  @override
  String get dancheongTemplate => 'Komposition';

  @override
  String get dancheongFlower => 'Blütenkranz';

  @override
  String get dancheongBrocade => 'Seidenmuster';

  @override
  String get dancheongLetter => 'Motiv & Hangul';

  @override
  String get dancheongFormat => 'Bildformat';

  @override
  String get dancheongPortrait => 'Beitrag · 4:5';

  @override
  String get dancheongStory => 'Story · 9:16';

  @override
  String get dancheongMaterials => 'Deine Materialien · bis zu 4 Muster';

  @override
  String get dancheongKoreanText => 'Koreanischer Text · optional';

  @override
  String get dancheongTranslation => 'Übersetzung · optional';

  @override
  String get dancheongTranslationLanguage => 'Sprache der Übersetzung';

  @override
  String get dancheongSignature => 'Dein Name · optional';

  @override
  String get dancheongSaveDraft => 'Entwurf speichern';

  @override
  String get dancheongFinish => 'Kunstwerk fertigstellen';

  @override
  String get dancheongSaved => 'Entwurf gespeichert';

  @override
  String get dancheongSaving => 'Entwurf wird gespeichert …';

  @override
  String get dancheongError =>
      'Das hat nicht geklappt. Dein bisher gespeicherter Entwurf bleibt erhalten. Versuche es erneut.';

  @override
  String get dancheongBlocked =>
      'Deine Kunstwerke sind während des Kontowechsels nicht verfügbar. Öffne das Atelier danach erneut.';

  @override
  String get dancheongDamaged =>
      'Gespeicherte Atelier-Daten können nicht gelesen werden. Die Daten bleiben erhalten.';

  @override
  String get dancheongMissing => 'Dieses Kunstwerk ist nicht mehr verfügbar.';

  @override
  String get dancheongEdit => 'Bearbeiten';

  @override
  String get dancheongDelete => 'Löschen';

  @override
  String get dancheongShare => 'Teilen vorbereiten';

  @override
  String get dancheongShareTitle => 'Dein Kunstwerk teilen';

  @override
  String get dancheongShareImage => 'Bild teilen / speichern';

  @override
  String get dancheongCaption => 'Begleittext · separat kopieren';

  @override
  String get dancheongCaptionLanguage => 'Sprache des Begleittexts';

  @override
  String get dancheongCopyCaption => 'Begleittext kopieren';

  @override
  String get dancheongCopied => 'Begleittext kopiert';

  @override
  String get dancheongHandedOff =>
      'Bild an die Freigabe übergeben. Wähle dort deine App oder Speichern.';

  @override
  String get dancheongDismissed =>
      'Freigabe geschlossen. Dein Kunstwerk bleibt gespeichert.';

  @override
  String get dancheongUnavailable =>
      'Die Freigabe ist hier nicht verfügbar. Du kannst das Bild herunterladen und den Begleittext kopieren.';

  @override
  String get dancheongDownload => 'PNG herunterladen';

  @override
  String get dancheongShareNote =>
      'Das PNG enthält nur dein Kunstwerk. Begleittext, Hashtags und Links werden separat kopiert.';

  @override
  String get dancheongEntry => 'Aus Mustern wird Kunst';

  @override
  String get dancheongEntryAction => 'Atelier öffnen';

  @override
  String get dancheongReceipt => 'Mit deinem Muster gestalten';

  @override
  String get dancheongLimit => 'Wähle höchstens vier Muster.';

  @override
  String get dancheongExportData => 'Atelier-Daten kopieren';

  @override
  String get dancheongPublicTitle => 'Dieses Kunstwerk öffentlich teilen?';

  @override
  String get dancheongPublicBody =>
      'Alle mit dem Link können dieses Bild und die darin enthaltenen Texte sehen. Du kannst den Link später deaktivieren. Bereits gespeicherte Kopien bleiben bestehen.';

  @override
  String get dancheongPublicConfirm => 'Link veröffentlichen';

  @override
  String get dancheongPublicCancel => 'Abbrechen';

  @override
  String get dancheongPublicAction => 'Öffentlichen Link erstellen';

  @override
  String get dancheongPublicCopy => 'Öffentlichen Link kopieren';

  @override
  String get dancheongPublicRevoke => 'Öffentlichen Link deaktivieren';

  @override
  String get dancheongPublicRevoked =>
      'Der öffentliche Link ist deaktiviert. Dein privates Kunstwerk bleibt gespeichert.';

  @override
  String get dancheongPublicTooLarge =>
      'Dieses Original ist größer als die 4-MB-Grenze für öffentliche Links. Du kannst es unverändert als PNG teilen oder speichern.';

  @override
  String get dancheongDefaultCaption =>
      'Mein Dancheong-Kunstwerk, gestaltet mit Mustern aus meinem Koreanisch-Lernweg.\n#Dancheong #HangulSori #KoreanArt';

  @override
  String get dancheongBorder => 'Rahmen';

  @override
  String get dancheongBorderFlow => 'Fließendes Seidenmuster';

  @override
  String get dancheongBorderRibbon => 'Farbbänder & Geometrie';

  @override
  String get dancheongBorderLotus => 'Lotus & Ranken';

  @override
  String get dancheongBorderNone => 'Ohne Rahmen';

  @override
  String get dancheongFrameNote =>
      'Rahmen und große Zierblüte gehören zur Gestaltung. Die kleinen Medaillons zeigen deine gesammelten Muster.';

  @override
  String get dancheongPublicReady => 'Dein öffentlicher Link ist bereit.';

  @override
  String get dancheongTextFit =>
      'Der Text passt noch nicht ins Bild. Kürze ihn oder nutze weniger Zeilenumbrüche. Dein Entwurf bleibt erhalten.';

  @override
  String get dancheongCapacity =>
      'Dein Atelier ist voll (30 Entwürfe oder 100 fertige Versionen). Lösche unter Kunstwerke einen gespeicherten Eintrag, um Platz zu schaffen.';

  @override
  String get dancheongManage => 'Gespeicherte Kunstwerke verwalten';

  @override
  String get dancheongLeaveTitle => 'Ohne Speichern verlassen?';

  @override
  String get dancheongLeaveNote =>
      'Diese ungespeicherten Änderungen gehen verloren. Bereits gespeicherte Entwürfe bleiben erhalten.';

  @override
  String get dancheongLeave => 'Ohne Speichern verlassen';

  @override
  String get dancheongDeleteDraftNote =>
      'Diesen gespeicherten Entwurf löschen? Das lässt sich nicht rückgängig machen.';

  @override
  String get dancheongDeleteArtworkNote =>
      'Diese fertige Version und ihre gespeicherten Begleittexte löschen? Ihre öffentlichen Links werden ebenfalls deaktiviert. Bereits von anderen gespeicherte Kopien bleiben erhalten.';

  @override
  String get cultureHaechiName => 'Haechi';

  @override
  String get cultureHahoeMaskName => 'Hahoe-Maske';

  @override
  String get cultureDokkaebiName => 'Dokkaebi';

  @override
  String get cultureHaechiLineKo => '차근차근 쌓아 가자.';

  @override
  String get cultureHaechiLine => 'Ein Schritt nach dem anderen.';

  @override
  String get cultureHahoeMaskHintKo => '상대와 상황에 맞는 말투를 골라 보세요.';

  @override
  String get cultureHahoeMaskHint =>
      'Wähle einen Ton, der zur Person und zur Situation passt.';

  @override
  String get cultureDokkaebiLineKo => '한 문제씩 풀어 볼까?';

  @override
  String get cultureDokkaebiLine =>
      'Wollen wir eine Aufgabe nach der anderen lösen?';

  @override
  String get catalogQuickStart => 'Direkt loslegen';

  @override
  String get catalogDiscover => 'Schon ausprobiert?';

  @override
  String get catalogNotNow => 'Später';

  @override
  String get settingsGroupAccount => 'Profil & Konto';

  @override
  String get settingsGroupLearning => 'Lernen';

  @override
  String get settingsGroupControls => 'Sprache, Ton & Bedienung';

  @override
  String get settingsGroupPrivacy => 'Speicher & Datenschutz';

  @override
  String get settingsGroupHelp => 'Hilfe & App-Infos';

  @override
  String get practiceReplayGesture => 'Fächergeste wiederholen';

  @override
  String get practiceDokkaebiMeet => 'Den Dokkaebi kennenlernen';

  @override
  String get practiceDokkaebiAbout => 'Dein Rätselgefährte';

  @override
  String get practiceDokkaebiGesture => 'Den Schwung ansehen';

  @override
  String get practiceDokkaebiReturn => 'Zurück zum Rätsel';

  @override
  String get practiceDokkaebiTopicTales => 'Märchen';

  @override
  String get practiceDokkaebiTopicHome => 'Haus & Glück';

  @override
  String get practiceDokkaebiTopicLearning => 'Lernfreund';

  @override
  String get practiceDokkaebiTalesTitle =>
      'Zauber, Schabernack und eine Brücke';

  @override
  String get practiceDokkaebiTalesBody =>
      'In koreanischen Erzählungen schenkt der Dokkaebi Reichtum, fordert Menschen zum Ringkampf heraus oder setzt nachts eine Brücke wieder instand. Hilfsbereit, verspielt und manchmal leicht zu überlisten.';

  @override
  String get practiceDokkaebiHomeTitle => 'Ein Beschützer? Manchmal, ja.';

  @override
  String get practiceDokkaebiHomeBody =>
      'Auf Jeju wurde der Dokkaebi in manchen Glaubenstraditionen auch als Schutzgeist eines Hauses verehrt. Seine Rolle ist je nach Region und Erzählung verschieden.';

  @override
  String get practiceDokkaebiLearningTitle => 'Wir knobeln zusammen';

  @override
  String get practiceDokkaebiLearningBody =>
      'Satzhinweis → Kreuzungsfelder → eine Silbe. Du setzt die Plättchen selbst. Hinweise sind kostenlos.';

  @override
  String get practiceDokkaebiLearningNote =>
      'Im Sarangbang übst du später allein weiter. Gespeicherte Erfolge feiern wir gemeinsam.';

  @override
  String get practiceDokkaebiAppStory => 'Eine neue Rolle in Hangul Sori.';

  @override
  String get practiceDokkaebiFireAction => '도깨비불 entdecken';

  @override
  String get practiceDokkaebiFireWord => '도깨비불 · das Dokkaebifeuer';

  @override
  String get practiceDokkaebiRoofAction => 'Und die Dachziegel?';

  @override
  String get practiceDokkaebiRoofBody =>
      'Diese Dachziegel tragen ein ausdrucksstarkes Gesicht. Das Motiv steht für das Abwehren böser Einflüsse. Es ist nicht automatisch das Bild eines Dokkaebi.';

  @override
  String get practiceDokkaebiFolkloreSource => 'Quelle: 한국민족문화대백과사전';

  @override
  String get practiceDokkaebiMuseumSource => 'Quelle: 국립중앙박물관';

  @override
  String get practiceDokkaebiFormAction => 'Eine andere Gestalt ansehen';

  @override
  String get practiceDokkaebiFormReturn => 'Zur freundlichen Gestalt';

  @override
  String get practiceDokkaebiFormNote =>
      'Eine Fantasiegestalt für Hangul Sori.';

  @override
  String practiceHintWordPath(int count, int row, int column) {
    return '$count Silben · Start: Zeile $row, Spalte $column';
  }

  @override
  String get welcomeTitle => 'Willkommen bei\nHangul Sori.';

  @override
  String get welcomeBody =>
      'Entdecke Koreanisch, Kultur und\ndein wachsendes Hanok-Abenteuer.';

  @override
  String get welcomeStart => 'Los geht’s';

  @override
  String get welcomeLater => 'Später';

  @override
  String get welcomeLaterHint => 'Erst ausprobieren, danach einrichten.';

  @override
  String get welcomeCharacters =>
      'Baekho und die neue Elster begrüßen dich im Hanok.';

  @override
  String get onboardingCBookBody =>
      'Mach ein Foto. TalSunbi erklärt jedes Wort.';

  @override
  String get onboardingCBookSummary => 'Aus deinen Büchern lernen.';

  @override
  String get onboardingCChange => 'Ändern';

  @override
  String get onboardingCGamesBody => 'Deine Wörter werden zum Spiel.';

  @override
  String get onboardingCGamesSummary => '8 Spiele. Viele Aha-Momente!';

  @override
  String get onboardingCGyeBody =>
      'Finde später deine Lerngruppe. Du kannst alleine starten.';

  @override
  String get onboardingCGyeTitle => 'Auch gemeinsam: Gye';

  @override
  String get onboardingCHanokBody => 'Lerne, sammle und gestalte dein Zuhause.';

  @override
  String get onboardingCHanokSummary => 'Mit Yeopjeon wächst dein Hanok.';

  @override
  String get onboardingCInterest => 'Was ist dir wichtig?';

  @override
  String get onboardingCJoyRole => 'Deine neugierige Begleiterin';

  @override
  String get onboardingCLater => 'Du kannst das später ändern.';

  @override
  String get introLevelLater => 'Du kannst es später ändern.';

  @override
  String get onboardingJourneyBeginnerHint => 'Ich fange neu an';

  @override
  String get onboardingCPathBody => 'Vom ersten Laut bis zum echten Gespräch.';

  @override
  String get onboardingCPathSummary => 'Ein klarer Lernweg.';

  @override
  String get onboardingCSoundBody => 'Hör hin und sprich nach.';

  @override
  String get onboardingCSoundSummary => 'Zwei Zeichen. Ein Klang.';

  @override
  String get onboardingCStartLevel => 'Dein Startniveau';

  @override
  String get onboardingCTaegoRole => 'Dein ruhiger Begleiter';

  @override
  String get onboardingCtaGames => 'Spiele entdecken';

  @override
  String get onboardingCtaTry => 'Kurz ausprobieren';

  @override
  String get onboardingCBrand => 'EINLEITUNG';

  @override
  String get onboardingCPathTitle => 'Ein Weg, der\nzu dir passt.';

  @override
  String get onboardingCSoundTitle => 'Dein erster\nKlang.';

  @override
  String get onboardingCGamesTitle => 'Spielend\nbleibt mehr.';

  @override
  String get onboardingCBookTitle => 'Dein Buch\nlernt mit.';

  @override
  String get onboardingCHanokTitle => 'Dein Lernen\nwird sichtbar.';

  @override
  String get onboardingCCompanionTitle => 'Ein Freund\nan deiner Seite.';

  @override
  String get introNew => 'Ganz neu';

  @override
  String get introNewHint => 'Mit Hangul anfangen';

  @override
  String get introA2Hint => 'Du kennst die Grundlagen.';

  @override
  String get introChooseLevel => 'Startniveau wählen';

  @override
  String get introApplyLevel => 'Niveau übernehmen';

  @override
  String get introGreetingTranslation => 'Guten Tag';

  @override
  String get onboardingCDiscover => 'Entdecken';

  @override
  String get onboardingCPractice => 'Üben';

  @override
  String get onboardingCRetain => 'Behalten';

  @override
  String get onboardingCPhoto => 'Foto';

  @override
  String get onboardingCUnderstand => 'Verstehen';

  @override
  String get onboardingCRemember => 'Merken';

  @override
  String get onboardingCBuild => 'Bauen';

  @override
  String get onboardingCCollect => 'Sammeln';

  @override
  String get onboardingCCreate => 'Gestalten';

  @override
  String get grammarBookExample => 'Beispiel';

  @override
  String get atelierAutoOff => 'Auto weiter: Aus';

  @override
  String get atelierAutoOn => 'Auto weiter: An';

  @override
  String get atelierDemoShort => 'Vormachen';

  @override
  String get atelierDemoEnd => 'Vorführung beenden';

  @override
  String get atelierDemoNext => 'Nächster Strich';

  @override
  String get atelierDemoRestart => 'Neu vorführen';

  @override
  String get atelierDifficult => 'Schwierige';

  @override
  String get atelierDiscover => 'Silben entdecken';

  @override
  String get atelierFlipHint => 'Tippen zum Umdrehen';

  @override
  String get atelierKnown => 'Gewusst';

  @override
  String get atelierMore => 'Mehr';

  @override
  String get atelierNotYet => 'Nicht gewusst';

  @override
  String get atelierRandom => 'Zufällige Karte';

  @override
  String get atelierRemember => 'Merken';

  @override
  String get atelierSaveFailed =>
      'Noch nicht gespeichert. Bitte erneut versuchen.';

  @override
  String get atelierShare => 'Teilen';

  @override
  String get atelierSkip => 'Überspringen';

  @override
  String get atelierStructure => 'Silbenaufbau';

  @override
  String get atelierUseInChart => 'In der Silbentafel auswählen';

  @override
  String get atelierWatchBrush => 'Zuerst ansehen. Dann selbst schreiben.';

  @override
  String cHangulCardsReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kartenaktionen in dieser Übung',
      one: '1 Kartenaktion in dieser Übung',
    );
    return '$_temp0';
  }

  @override
  String get cHangulCompleted => 'Hangul-Übung abgeschlossen';

  @override
  String get cHangulHardCharacters => 'Nur schwierige Zeichen';

  @override
  String get cHangulKeepPractising => 'Du kannst jederzeit weiterüben.';

  @override
  String get cHangulListen => 'Anhören';

  @override
  String get cHangulListenWord => 'Wort anhören';

  @override
  String get cHangulSelectionTitle => 'Kartenauswahl';

  @override
  String cHangulWritingLettersReceipt(int letters) {
    String _temp0 = intl.Intl.pluralLogic(
      letters,
      locale: localeName,
      other: '$letters Buchstaben geübt',
      one: '1 Buchstabe geübt',
    );
    return '$_temp0';
  }

  @override
  String cHangulWritingReceipt(int letters, int strokes, String mode) {
    String _temp0 = intl.Intl.pluralLogic(
      letters,
      locale: localeName,
      other: '$letters Buchstaben geübt',
      one: '1 Buchstabe geübt',
    );
    String _temp1 = intl.Intl.pluralLogic(
      strokes,
      locale: localeName,
      other: '$strokes Strichversuche',
      one: '1 Strichversuch',
    );
    return '$_temp0 · $_temp1 · $mode';
  }

  @override
  String cHangulWritingStrokesReceipt(int strokes, String mode) {
    String _temp0 = intl.Intl.pluralLogic(
      strokes,
      locale: localeName,
      other: '$strokes Strichversuche',
      one: '1 Strichversuch',
    );
    return '$_temp0 · $mode';
  }

  @override
  String get c5AllLearningActivities => 'Alle Lernangebote';

  @override
  String get c5AllGames => 'Alle Spiele';

  @override
  String onboardingHangulEquationSemantics(String title, String previewLabel) {
    return '$title. ㄱ + ㅏ = 가. 가 · ga. $previewLabel';
  }

  @override
  String get ilduR16Title => 'Ildu-Gotaek';

  @override
  String get ilduR16Explore => 'Ildu-Gotaek entdecken';

  @override
  String get ilduR16Reference => 'Vollendetes Anwesen · Architekturansicht';

  @override
  String get ilduR16ReferenceBody =>
      'Entdecke die Gebäude und ihren kulturellen Hintergrund. Diese Ansicht ist unabhängig von deinem Baufortschritt.';

  @override
  String get ilduR16Enlarge => 'Anwesen vergrößern';

  @override
  String get ilduR16Building => 'Ein Gebäude auswählen';

  @override
  String get ilduR16AboutSpace => 'Der Ort und seine Geschichte';

  @override
  String get ilduR16Practice => 'Gelerntes wiederholen';

  @override
  String get ilduR16Sarangchae => 'Sarangchae · Gästetrakt';

  @override
  String get ilduR16Changgo => 'Changgo · Lagerhaus';

  @override
  String get ilduR16Jungmunganchae => 'Jungmunganchae · Innerer Torbau';

  @override
  String get ilduR16Araechae => 'Araechae · Unterer Wohntrakt';

  @override
  String get ilduR16SouthToilet => 'Südliche Toilette';

  @override
  String get ilduR16Anchae => 'Anchae · Innerer Wohntrakt';

  @override
  String get ilduR16AnchaeStore => 'Vorratsraum des Anchae';

  @override
  String get ilduR16NorthToilet => 'Nördliche Toilette';

  @override
  String get ilduR16Gokgan => 'Gokgan · Getreidespeicher';

  @override
  String get ilduR16Ansarang => 'Ansarangchae · Innerer Gästetrakt';

  @override
  String get ilduR16Sadang => 'Sadang · Ahnenschrein';

  @override
  String get accountRecoveryTitle => 'Wo möchtest du weiterlernen?';

  @override
  String get accountRecoveryBody =>
      'Gespeicherte Übungen aus beiden Lernständen bleiben erhalten. Du wählst den Startpunkt für deinen Lernpfad.';

  @override
  String get accountRecoveryDevice => 'Dieses Gerät';

  @override
  String get accountRecoveryCloud => 'Cloud';

  @override
  String accountRecoveryCompletedUnits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einheiten geschafft',
      one: '1 Einheit geschafft',
      zero: 'Noch keine Einheit geschafft',
    );
    return '$_temp0';
  }

  @override
  String get accountRecoveryUnavailableChoice =>
      'Dieser Startpunkt passt nicht zu deinen gespeicherten Abschlüssen.';

  @override
  String get accountRecoveryUnknownLevel => 'Startpunkt nicht verfügbar';

  @override
  String get accountRecoveryCountUnavailable =>
      'Gespeicherte Einheiten nicht verfügbar';

  @override
  String get accountRecoveryConfirm => 'Bestätigen';

  @override
  String get accountRecoveryReview => 'Lernstand prüfen';

  @override
  String get accountRecoveryPendingTitle =>
      'Sicherung braucht deine Aufmerksamkeit';

  @override
  String get accountRecoveryPendingBody =>
      'Die letzten Lernstände konnten noch nicht sicher verbunden werden. Prüfe die gespeicherten Startpunkte.';

  @override
  String get accountRecoveryWorking => 'Lernstand wird geprüft …';

  @override
  String get accountRecoveryUnavailable =>
      'Dein Lernstand kann gerade nicht geprüft werden. Versuche es erneut.';

  @override
  String get accountRecoveryBlocked =>
      'Deine gespeicherten Lernstände brauchen noch eine Prüfung. Sie bleiben erhalten.';

  @override
  String get accountRecoveryStale =>
      'Dein Lernstand hat sich inzwischen geändert. Prüfe ihn bitte noch einmal.';

  @override
  String get accountRecoveryReady =>
      'Der Lernstand ist verbunden. Du kannst jetzt sichern.';

  @override
  String get accountRecoveryBackupWaiting =>
      'Verbunden; Sicherung wartet auf Prüfung';

  @override
  String get accountRecoveryResumeTitle => 'Bestätigte Auswahl fortsetzen?';

  @override
  String get accountRecoveryResumeBody =>
      'Deine Auswahl wurde bereits gespeichert. Du kannst denselben Vorgang fortsetzen. Der Startpunkt wird dabei nicht neu gewählt.';

  @override
  String get accountRecoveryResumeConfirm => 'Bestätigte Auswahl fortsetzen';

  @override
  String get todayFirstSyllable => 'Deine erste Silbe';

  @override
  String get todayFirstSyllableBody => 'Höre und verbinde zwei Zeichen.';

  @override
  String get todayStartHangul => 'Hangul starten';

  @override
  String get todayStartReview => 'Jetzt wiederholen';

  @override
  String get todayYourHanok => 'Dein Hanok';

  @override
  String get todayDetails => 'Dein Tag im Überblick';

  @override
  String get todayProgress => 'Lernfortschritt';

  @override
  String get najeonChestTitle => 'Schatztruhe';

  @override
  String get najeonChestLoading => 'Deine Schatztruhe wird vorbereitet …';

  @override
  String get najeonChestOpenHint => 'Tippe auf die Truhe, um sie zu öffnen.';

  @override
  String get najeonChestOpen => 'Truhe öffnen';

  @override
  String get najeonChestPickBody =>
      'Wähle ein Stück für dein Zimmer. Die anderen Stücke können in einer späteren Schatztruhe wiederkommen.';

  @override
  String get rewardChestCoinsSaved =>
      'Diese Yeopjeon sind bereits sicher in deinem Guthaben.';

  @override
  String get najeonChestEmptyTitle => 'Keine Schatztruhe wartet';

  @override
  String get najeonChestEmptyBody =>
      'Schließe eine Quest ab. Dafür bekommst du eine Schatztruhe.';

  @override
  String get najeonChestAllOwnedBody =>
      'Du besitzt bereits alle drei Stücke aus dieser Schatztruhe.';

  @override
  String get najeonChestProblemTitle =>
      'Die Schatztruhe lässt sich gerade nicht öffnen';

  @override
  String get najeonChestProblemBody =>
      'Versuch es gleich noch einmal. Deine Schatztruhe geht dabei nicht verloren.';

  @override
  String get najeonChestNext => 'Nächste Truhe öffnen';

  @override
  String get najeonChestCollectionCompleteBody =>
      'Du besitzt bereits alle Einrichtungsstücke. Lege diese Schatztruhe ab, um weiterzumachen.';

  @override
  String get najeonChestArchive => 'Truhe ablegen';

  @override
  String get najeonChestHelpTitle => 'Najeon · 나전';

  @override
  String get najeonChestHelpBody =>
      'Bei Najeon werden dünne Stücke aus Muschelschalen zu Mustern geschnitten und in eine Lackoberfläche eingelegt. Die schimmernden Einlagen nennt man Perlmutt.';

  @override
  String get todayCompanionSubtitle => 'Dein Koreanisch wächst.';

  @override
  String get todayNextStage => 'Deine nächste Etappe';

  @override
  String get todayTreasureTitle => 'Deine Schatztruhe';

  @override
  String todayTreasureReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warten auf dich',
      one: '1 wartet auf dich',
    );
    return '$_temp0';
  }

  @override
  String get todayTreasureCollection => 'Sammlung';

  @override
  String get todayExploreGames => 'Spiele entdecken';

  @override
  String get todayMissionGreetingTitle => 'Heute sagst du Hallo';

  @override
  String get todayMissionGreetingBody =>
      'Begrüße jemanden und stelle eine kurze Frage.';

  @override
  String get todayMissionPlansTitle => 'Ein Plan mit Freunden';

  @override
  String get todayMissionPlansBody =>
      'Schlage ein Treffen vor und ändere den Termin.';

  @override
  String get todayMissionRequestsTitle => 'Klar miteinander planen';

  @override
  String get todayMissionRequestsBody =>
      'Formuliere eine Bitte und handle eine Lösung aus.';

  @override
  String get todayMissionPolicyTitle => 'Regeln gemeinsam gestalten';

  @override
  String get todayMissionPolicyBody =>
      'Wäge Positionen ab und begründe einen Vorschlag.';

  @override
  String get todayMissionAuthorityTitle => 'Wo Zuständigkeit endet';

  @override
  String get todayMissionAuthorityBody =>
      'Prüfe Mandate und unterscheide ihre Grenzen.';

  @override
  String get todayMissionReviewTitle => 'Was bleibt, wächst';

  @override
  String get todayResumeStage => 'Fortsetzen';

  @override
  String get todayTreasureOpen => 'Öffnen';

  @override
  String get todayBeginStage => 'Los geht’s';

  @override
  String get listeningShelfPhone => 'Anrufe';

  @override
  String get listeningFlowFollow => 'Zur aktuellen Nachricht';

  @override
  String get listeningShelfShopping => 'Einkauf';

  @override
  String get listeningFlowResult => 'Ergebnis';

  @override
  String get listeningShelfFamily => 'Erster Besuch';

  @override
  String get listeningShelfArrival => 'Ankunft';

  @override
  String get listeningShelfEthics => 'Forschungsethik';

  @override
  String get listeningShelfExplore => 'Entdecken';

  @override
  String get listeningShelfUncertainty => 'Unsicherheit';

  @override
  String get listeningShelfRestaurant => 'Restaurant';

  @override
  String get listeningShelfPrompt => 'Wähle dein nächstes Gespräch.';

  @override
  String get listeningShelfDiscourse => 'Vorannahmen';

  @override
  String get listeningShelfSources => 'Zitate & Quellen';

  @override
  String get listeningShelfMemory => 'Erinnerung';

  @override
  String get listeningShelfFocus => 'IM FOKUS';

  @override
  String get listeningShelfGreeting => 'Begrüßung';

  @override
  String get listeningFlowChoose => 'DEINE LEKTION';

  @override
  String get listeningShelfHealth => 'Arzt & Sport';

  @override
  String get listeningShelfCritique => 'Kunstkritik';

  @override
  String get listeningShelfRecord => 'Aktenlücken';

  @override
  String get listeningShelfWork => 'Im Job';

  @override
  String get listeningShelfMethod => 'Methodik';

  @override
  String get listeningFlowUnderstand => 'Verstehen';

  @override
  String get listeningRecoverySaving => 'Wird gespeichert …';

  @override
  String get listeningRecoverySaveFailed => 'Noch nicht gespeichert.';

  @override
  String get listeningServiceRole => 'Service';

  @override
  String get listeningRecoveryDone => 'Lektion abgeschlossen';

  @override
  String get listeningRecoverySavingBody =>
      'Deine Eingaben bleiben unverändert. Bitte kurz warten.';

  @override
  String get listeningRecoverySaveBody =>
      'Deine Antworten bleiben hier erhalten. Bitte versuche es erneut.';

  @override
  String get listeningRecoverySaved => 'Antworten gespeichert.';

  @override
  String get listeningRecoveryAnswers => 'Deine Antworten';

  @override
  String listeningRecoveryScore(int correct, int total) {
    return '$correct von $total richtig';
  }

  @override
  String get listeningRecoverySaveRetry => 'Erneut speichern';

  @override
  String get listeningRecoveryWait => 'Bitte kurz warten';

  @override
  String get listeningRecoveryStay => 'Hier bleiben';

  @override
  String get listeningRecoveryAudioFailed => 'Ton gerade nicht verfügbar.';

  @override
  String get listeningRecoveryAudioBody => 'Erneut versuchen oder weiterlesen.';

  @override
  String get listeningRecoveryAudioRetry => 'Ton wiederholen';

  @override
  String get listeningRecoveryRead => 'Weiterlesen';

  @override
  String get listeningRecoveryPractice => 'Noch einmal üben';

  @override
  String get listeningRecoveryTopics => 'Zu den Themen';

  @override
  String get listeningRecoveryMore => 'Vertiefen';

  @override
  String listeningRecoveryRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Antworten kannst du noch üben.',
      one: 'Eine Antwort kannst du noch üben.',
    );
    return '$_temp0';
  }

  @override
  String get grammarPlanTitle => 'Dein\nGrammatik­plan';

  @override
  String get grammarPlanSetupHint =>
      'Wähle dein Niveau und dein tägliches Pensum.';

  @override
  String get grammarPlanPatternsPerDayLabel => 'Muster pro Tag';

  @override
  String grammarPlanDailyPreview(int n) {
    return '$n Muster pro Tag';
  }

  @override
  String get grammarPlanPaceChangeHint =>
      'Dein Tempo lässt sich jederzeit ändern.';

  @override
  String grammarPlanLevelCount(String level, int count) {
    return '$level · $count Muster';
  }

  @override
  String get grammarPlanSaveErrorTitle => 'Fortschritt nicht gespeichert';

  @override
  String get grammarPlanSelectionRetained => 'Deine Auswahl bleibt erhalten.';

  @override
  String get wordWebCloseConfirmBody =>
      'Dein Fortschritt in dieser Runde geht verloren, wenn du zur Wortliste zurückkehrst.';

  @override
  String get wordWebCloseConfirmLeave => 'Zur Wortliste';

  @override
  String get wortpaketeOverview => 'Dein Wortschatz';

  @override
  String get wortpaketeChooseLevel => 'Wähle ein Niveau';

  @override
  String get wortpaketeSearchAll => 'Thema oder Wort suchen';

  @override
  String wortpaketeSearchLevel(String level) {
    return 'In $level suchen';
  }

  @override
  String get wortpaketeTopics => 'Themen';

  @override
  String get wortpaketeGreetingPackGoal =>
      'Grüßen, danken und sich verabschieden';

  @override
  String get wortpaketeLearnProgressHint => 'Wort ansehen und anhören';

  @override
  String get wortpaketeRevealFirst => 'Erst aufdecken, dann einschätzen.';

  @override
  String wortpaketeOpenNumberedPack(int number) {
    return 'Paket $number öffnen';
  }

  @override
  String wortpaketeTopicsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Themen',
      one: '1 Thema',
    );
    return '$_temp0';
  }

  @override
  String wortpaketeAllTopicsCount(int count) {
    return 'Alle $count ansehen';
  }

  @override
  String get wortpaketeNoResults => 'Keine passenden Themen oder Wörter';

  @override
  String wortpaketePacks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pakete',
      one: '1 Paket',
    );
    return '$_temp0';
  }

  @override
  String wortpaketeWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter',
      one: '1 Wort',
    );
    return '$_temp0';
  }

  @override
  String get wortpaketeSearchClear => 'Suche löschen';

  @override
  String wortpaketePackNumber(int number) {
    return 'Paket $number';
  }

  @override
  String get wortpaketeLevelGoalA1 => 'Erste Gespräche';

  @override
  String get wortpaketeLevelGoalA2 => 'Alltag meistern';

  @override
  String get wortpaketeLevelGoalB1 => 'Erfahrungen austauschen';

  @override
  String get wortpaketeLevelGoalB2 => 'Begründen & diskutieren';

  @override
  String get wortpaketeLevelGoalC1 => 'Präzise argumentieren';

  @override
  String get wortpaketeLevelGoalC2 => 'Bedeutung differenzieren';

  @override
  String get wortpaketeLevelHintA1 => 'Begrüßung · Essen · Alltag';

  @override
  String get wortpaketeLevelHintA2 => 'Wohnen · Kleidung · Beruf';

  @override
  String get wortpaketeLevelHintB1 => 'Arbeit · Medien · Gesellschaft';

  @override
  String get wortpaketeLevelHintB2 => 'Gesellschaft · Umwelt · Denken';

  @override
  String get wortpaketeLevelHintC1 => 'Forschung · Risiko · Teilhabe';

  @override
  String get wortpaketeLevelHintC2 => 'Deutung · Erinnerung · Ethik';

  @override
  String wortpaketeTopicName(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'a1_greetings': 'Begrüßung & Höflichkeit',
      'a1_food': 'Essen & Trinken',
      'a1_home_daily': 'Zuhause & Alltag',
      'a1_transport': 'Verkehr & Bewegung',
      'a2_home': 'Wohnen',
      'a2_clothing': 'Kleidung',
      'a2_restaurant': 'Im Restaurant',
      'a2_work': 'Beruf',
      'b1_work_career': 'Karriere & Büro',
      'b1_media_culture': 'Medien & Kultur',
      'b1_tech_society': 'Technologie & Gesellschaft',
      'b1_city_places': 'Stadt & Orte',
      'b2_society': 'Gesellschaft',
      'b2_thinking': 'Denken',
      'b2_environment': 'Umwelt',
      'b2_work': 'Beruf',
      'c1_evidence_reasoning': 'Forschung & Evidenz',
      'c1_accessible_participation': 'Teilhabe',
      'c1_risk_communication': 'Risiko­kommunikation',
      'c1_sustainable_tradeoffs': 'Nachhaltigkeit',
      'c2_language_framing': 'Sprache & Deutung',
      'c2_narrative_perspective': 'Erzählperspektive',
      'c2_institutional_mediation': 'Vermittlung',
      'c2_technology_ethics': 'Technikethik',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String wortpaketeTopicGoal(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'a1_greetings': 'Grüßen und danken',
      'a1_food': 'Essen und Getränke benennen',
      'a1_home_daily': 'Über den Alltag sprechen',
      'a1_transport': 'Verkehrsmittel benennen',
      'a2_home': 'Räume beschreiben',
      'a2_clothing': 'Kleidung benennen',
      'a2_restaurant': 'Über Zutaten sprechen',
      'a2_work': 'Arbeitstermine besprechen',
      'b1_work_career': 'Berufserfahrungen schildern',
      'b1_media_culture': 'Medieninhalte beschreiben',
      'b1_tech_society': 'Über Beiträge sprechen',
      'b1_city_places': 'Orte beschreiben',
      'b2_society': 'Konflikte einordnen',
      'b2_thinking': 'Standpunkte begründen',
      'b2_environment': 'Umweltfolgen diskutieren',
      'b2_work': 'Verträge besprechen',
      'c1_evidence_reasoning': 'Studien beurteilen',
      'c1_accessible_participation': 'Zugangshürden benennen',
      'c1_risk_communication': 'Unsicherheit benennen',
      'c1_sustainable_tradeoffs': 'Folgekosten abwägen',
      'c2_language_framing': 'Framing erkennen',
      'c2_narrative_perspective': 'Erinnerung reflektieren',
      'c2_institutional_mediation': 'Interessen verhandeln',
      'c2_technology_ethics': 'Entscheidungen prüfen',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get approvedQuizTitle => 'Wörter-Quiz';

  @override
  String approvedQuizCorrect(int count) {
    return '$count richtig';
  }

  @override
  String get approvedQuizChooseMeaning => 'Wähle die Bedeutung.';

  @override
  String get approvedGameListen => 'Anhören';

  @override
  String get approvedMatchingTitle => 'Paare finden';

  @override
  String get approvedMatchingInstruction =>
      'Erst Koreanisch, dann die Bedeutung.';

  @override
  String approvedMatchingCounter(int count, int total) {
    return '$count von $total Paaren';
  }

  @override
  String get approvedMatchingPickKorean => 'Tippe auf ein koreanisches Wort.';

  @override
  String get approvedMatchingPickMeaning =>
      'Wähle jetzt die passende Bedeutung.';

  @override
  String get approvedMatchingRetry => 'Tippe auf die passende Bedeutung.';

  @override
  String get approvedMatchingFound => 'Ein Paar gefunden.';

  @override
  String get pronunciationPracticeRhythm => 'Satzrhythmus üben';

  @override
  String get pronunciationCompareVoices => 'Stimmen vergleichen';

  @override
  String get pronunciationModelListen => 'Satz hören';

  @override
  String get pronunciationOriginalListen => 'Original hören';

  @override
  String get pronunciationOwnListen => 'Meine Aufnahme hören';

  @override
  String get pronunciationRecordingReady => 'Aufnahme bereit';

  @override
  String get pronunciationNoScoring => 'Ohne automatische Bewertung.';

  @override
  String get pronunciationMaxDuration =>
      'Max. 10 Sek. · Danach Aufnahme vergleichen.';

  @override
  String get pronunciationNextSentence => 'Nächster Satz';

  @override
  String get pronunciationFocusConditional =>
      'Nach dem Bedingungssatz kurz pausieren.';

  @override
  String get pronunciationFocusH => 'Aussprache von ㅎ';

  @override
  String get pronunciationFocusNasal => 'Nasalisierung';

  @override
  String get pronunciationFocusTense => 'Anspannung der Konsonanten';

  @override
  String get pronunciationFocusLink => 'Lautverbindung';

  @override
  String get pronunciationHeader => 'Aussprache';

  @override
  String get pronunciationRecordShort => 'Aufnehmen';

  @override
  String get pronunciationRecordAgainShort => 'Erneut aufnehmen';

  @override
  String get hangulStartTitle => 'Hangul-Start';

  @override
  String get hangulStartOverviewLabel => 'Hangul-Start · 14 kurze Lektionen';

  @override
  String get hangulStartResume => 'Weiterlernen';

  @override
  String get hangulStartAlreadyRead => 'Ich kann Hangul schon lesen → Kurztest';

  @override
  String get hangulStartNextLetters => 'Als Nächstes:';

  @override
  String get hangulStartDurationWithAudio => 'ca. 6 Minuten · mit Ton';

  @override
  String get hangulStartTodayAtelier => 'Hangul-Atelier';

  @override
  String get hangulStartTodayAtelierDetail => 'Hören & schreiben';

  @override
  String get hangulStartTodayDirectA11 => 'A1.1 direkt';

  @override
  String get hangulStartA11CardTitle => 'Sich vorstellen';

  @override
  String get hangulStartA11Steps => '4 Schritte';

  @override
  String get hangulStartTodayHanok => 'Dein Hanok';

  @override
  String get hangulStartMapSummary => '14 Lektionen · Reihenfolge empfohlen';

  @override
  String hangulStartBandTitle(int number, String title) {
    return 'Teil $number · $title';
  }

  @override
  String get hangulStartFirstSyllableExplanation =>
      'ㅏ ist ein Vokal. Am Silbenanfang ist ㅇ stumm.';

  @override
  String get hangulStartContextWords => 'Wörter und Ausdrücke lesen';

  @override
  String get hangulOriginsLabel => 'Hangul entdecken';

  @override
  String get hangulOriginsLetterTitle => 'Eine Nachricht für dich';

  @override
  String get hangulOriginsLetterBody =>
      '안녕 ist ein lockeres Hallo. Koreanisch ist die Sprache. Hangul ist die Schrift.';

  @override
  String get hangulOriginsHistoryTitle => 'Warum entstand Hangul?';

  @override
  String get hangulOriginsHistoryBody =>
      'Viele Menschen konnten chinesische Schriftzeichen nur schwer lernen. König Sejong schuf Hangul, damit mehr Menschen ihre eigenen Worte aufschreiben konnten.';

  @override
  String get hangulOriginsHistoryDates =>
      '1443 fertiggestellt, 1446 als Hunminjeongeum veröffentlicht.';

  @override
  String get hangulOriginsSoundTitle => 'Vom Laut zur Form';

  @override
  String get hangulOriginsSoundBody =>
      'Sag mmm. Deine Lippen schließen sich. Die Form von ㅁ ist dem Mund nachempfunden.';

  @override
  String get hangulOriginsVowelTitle => 'Wie ㅏ entstand';

  @override
  String get hangulOriginsVowelBody =>
      'Früher stand rechts vom senkrechten Strich ein Punkt. Heute ist es ein kurzer Strich. ㅏ klingt wie das a in Vater.';

  @override
  String get hangulOriginsBuildTitle => 'Bau eine Silbe';

  @override
  String get hangulOriginsBuildBody =>
      'Lies zuerst ㅁ links und dann ㅏ rechts. Wie klingt die Silbe?';

  @override
  String get hangulOriginsTryAgain =>
      'Beginne links mit m und lies dann rechts a. Versuch es noch einmal.';

  @override
  String get hangulOriginsResultTitle => 'Deine erste Silbe!';

  @override
  String get hangulOriginsResultBody =>
      'Du hast 마 gelesen! Der Konsonant ㅁ und der Vokal ㅏ bilden zusammen einen Silbenblock.';

  @override
  String get hangulStartLessonNoun => 'Lektion';

  @override
  String get hangulStartGoal => 'Was du lernst';

  @override
  String get hangulStartBeginLesson => 'Lektion starten';

  @override
  String get hangulStartNext => 'Weiter';

  @override
  String get hangulStartLessonDone => 'Lektion abgeschlossen';

  @override
  String get hangulStartAllDone => 'Hangul-Start abgeschlossen';

  @override
  String get hangulStartAssemblyTitle => 'Setze die Silbe zusammen';

  @override
  String get hangulStartAssemblyBody =>
      'Tippe auf die Zeichen und setze sie in die freien Felder.';

  @override
  String get hangulStartAssemblyReset => 'Teile neu legen';

  @override
  String get hangulStartAssemblyHint => 'Zeig mir einen Hinweis';

  @override
  String get hangulStartListenSound => 'Laut anhören';

  @override
  String get hangulStartListenWord => 'Wort anhören';

  @override
  String get hangulStartContrastTitle => 'Welche Silbe hörst du?';

  @override
  String get hangulStartReplaySlow => 'Erneut anhören · 0,75×';

  @override
  String get hangulStartCorrect => 'Richtig:';

  @override
  String get hangulStartIncorrect => 'Noch nicht richtig';

  @override
  String get hangulStartReplayHeard => 'Gehört:';

  @override
  String get hangulStartReplaySelected => 'Gewählt:';

  @override
  String get hangulStartAspiratedFeedback =>
      'Bei ㅋ kommt ein Luftstoß hinterher. Halte die Hand vor den Mund.';

  @override
  String get hangulStartSoundPlain => 'weich';

  @override
  String get hangulStartSoundAspirated => 'behaucht';

  @override
  String get hangulStartSoundTense => 'gespannt';

  @override
  String get hangulStartFinalTitle => 'So klingt der Schlusslaut';

  @override
  String get hangulStartCheckAnswer => 'Antwort prüfen';

  @override
  String get hangulStartTestTitle => 'Hangul-Kurztest';

  @override
  String get hangulStartTestLead => 'Kannst du schon Hangul lesen?';

  @override
  String get hangulStartTestCount => '10 Fragen';

  @override
  String get hangulStartTestNoRomanization => 'Ohne Umschrift';

  @override
  String get hangulStartTestPassing => 'Ab 8 richtig geht es mit A1.1 weiter.';

  @override
  String get hangulStartTestAction => 'Test starten';

  @override
  String get hangulStartPreferLessons => 'Lieber erst den Hangul-Start machen';

  @override
  String get hangulStartTestPrompt => 'Hör zu und wähle das Wort.';

  @override
  String get hangulStartTestListen => 'Anhören';

  @override
  String get hangulStartTestPassed => 'Kurztest bestanden';

  @override
  String get hangulStartTestPractice => 'Übe weiter';

  @override
  String get hangulStartReviewTopic => 'Zum Wiederholen';

  @override
  String get hangulStartContinueA11 => 'Weiter mit A1.1';

  @override
  String get hangulStartSkipToA11 => 'Trotzdem mit A1.1 beginnen';

  @override
  String get hangulStartGoMap => 'Zur Lernkarte';

  @override
  String get hangulStartRetry => 'Erneut versuchen';

  @override
  String get hangulStartLoadError =>
      'Hangul-Start konnte nicht geladen werden.';

  @override
  String get hangulStartAudioError =>
      'Der Ton konnte nicht abgespielt werden. Versuche es erneut.';

  @override
  String get hangulStartSaveError =>
      'Dein Fortschritt konnte nicht gespeichert werden. Versuche es erneut.';

  @override
  String hangulStartPlaysLeft(int remaining, int maximum) {
    return 'Noch $remaining von $maximum';
  }

  @override
  String hangulStartDoneCount(int done, int total) {
    return '$done von $total abgeschlossen';
  }

  @override
  String get hangulStartChooseLesson => 'Lektion auswählen';

  @override
  String get hangulStartTryParts => 'Prüfe die Reihenfolge der Zeichen.';

  @override
  String get hangulStartAudioBusy => 'Ton wird geladen …';

  @override
  String get hangulStartReplayLesson => 'Lektion wiederholen';

  @override
  String get courseStudyTitle => 'Lernpfad Koreanisch';

  @override
  String get courseScenarioToday => 'Szene des Tages';

  @override
  String get courseActivityFree => 'Frei üben';

  @override
  String get courseActivityEmpty =>
      'Für diese Aktivität brauchst du mehr Material aus deinen Einheiten.';

  @override
  String get courseObjectivePractice => 'Übungen zum Lernziel';

  @override
  String get courseCoreWords => 'Grundwortschatz';

  @override
  String get courseAdditionalWords => 'Erweiterter Wortschatz';

  @override
  String get courseStudyBrowse => 'Alle Stufen erkunden';

  @override
  String get courseStudyFreeNote =>
      'Hier kannst du jede Einheit ausprobieren. Wir speichern, wo du im Lernpfad aufgehört hast.';

  @override
  String get courseStudyGames => 'Mit Gelerntem üben';

  @override
  String get courseStudyGamesEmpty =>
      'Lies zuerst die Erklärung in deiner aktuellen Einheit. Danach kannst du hier damit üben.';

  @override
  String get courseStudyLegacy => 'Bisheriger Lernpfad';

  @override
  String get courseStudyStory => 'Wie Hangeul entstand';

  @override
  String get courseStudyAssemble => 'Deine erste Silbe';

  @override
  String get courseStudyRecall => 'Aus dem Gedächtnis';

  @override
  String get courseStudyTransfer => 'Selbst anwenden';

  @override
  String get courseStudyGate => 'Stufenrückblick';

  @override
  String get courseStudyGateDone => 'Stufenrückblick abgeschlossen';

  @override
  String get courseStudyCompare => 'Mit dem Beispiel vergleichen';

  @override
  String get courseStudySpoken => 'Ich habe laut geantwortet';

  @override
  String get courseStudySelfChecked => 'Ich habe meine Antwort verglichen';

  @override
  String get courseStudySelfNote =>
      'Vergleiche deine Antwort mit dem Beispiel und den Hinweisen. Du schätzt selbst ein, was dir schon gelingt.';

  @override
  String get courseStudyModel => 'Beispielantwort';

  @override
  String get courseStudyAnswer => 'Deine Antwort';

  @override
  String get courseStudyReview => 'Erklärung noch einmal lesen';

  @override
  String get courseStudyReturn => 'Zurück zur Aufgabe';

  @override
  String get courseStudyReviewTitle => 'Noch einmal ansehen';

  @override
  String get courseStudyStartExercise => 'Zur ersten Aufgabe';

  @override
  String get courseStudyStartNext => 'Im Lernpfad weiterlernen';

  @override
  String get courseStudyFinished => 'Du hast alle Stufen bearbeitet.';

  @override
  String get courseStudyTranscript => 'Hörtext';

  @override
  String get courseStudyListenFirst => 'Hör dir zuerst die Aufnahme an.';

  @override
  String get courseStudySpeaker => 'Am Mikrofon';

  @override
  String get courseStudyLegacyPractice => 'Schon im bisherigen Lernpfad geübt';

  @override
  String get courseStudyAssembleHint =>
      'Tippe die beiden Buchstaben in der richtigen Reihenfolge an.';

  @override
  String get courseStudyCheckpointRetry => 'Offene Aufgaben noch einmal üben';

  @override
  String courseStudyCount(int current, int total) {
    return 'Aufgabe $current von $total';
  }

  @override
  String get courseStudySource => 'Koreanischer Text';

  @override
  String get courseStudySilentPlay => 'Stumme Szenen ansehen';

  @override
  String get courseStudySceneDescription => 'Szenenbeschreibungen lesen';

  @override
  String get courseStudyMotionPause => 'Pause';

  @override
  String get courseStudyMotionResume => 'Fortsetzen';

  @override
  String get courseStudyMotionUnavailable =>
      'Die Szenen konnten nicht abgespielt werden. Ihre Beschreibungen findest du in der Aufgabe.';

  @override
  String get courseStudyExamples => 'Beispiele';

  @override
  String get courseStudySavedReview => 'Einheit bearbeitet';

  @override
  String get courseStudyRetrySound => 'Aufnahme erneut abspielen';

  @override
  String get courseStudyCompletedPractice => 'Übung beendet';

  @override
  String get courseStudyCheckpointsScope =>
      'Offene Aufgaben vergleichst du selbst mit einem Beispiel. Dafür gibt es keine Bewertung.';

  @override
  String get courseStudyStopAudio => 'Wiedergabe stoppen';

  @override
  String get courseStudyBuildSentence => 'Sätze aus dieser Lektion bauen';

  @override
  String get courseReadFirst => 'Lies das Wort zuerst selbst laut.';

  @override
  String get courseReadModelFirst =>
      'Hör zuerst zu. Sprich das Wort dann nach.';

  @override
  String get courseCheckReading => 'Aussprache vergleichen';

  @override
  String get fiveTabsCollected => 'Gesammelt';

  @override
  String get fiveTabsBojagiReady => 'Bojagi bereit';

  @override
  String get fiveTabsPreview => 'Vorschau';

  @override
  String get fiveTabsStillOpen => 'Noch offen';

  @override
  String get fiveTabsCollectionChest => 'Sammeltruhe · Geschenk auspacken';

  @override
  String get fiveTabsOpenGroup => 'Gruppe öffnen';

  @override
  String fiveTabsConstructionStage(int stage) {
    return 'Baustufe $stage';
  }

  @override
  String get hanokRuinGateTitle => 'Das Tor steht wieder';

  @override
  String get hanokRuinGateBody =>
      'Dokkaebi hat es aufgebaut. Nur der Riegel sitzt noch schief.';

  @override
  String get hanokRuinGateNote =>
      'Dieses Gehöft ist eine Erinnerung. Das echte Ildu Gotaek steht bis heute in Hamyang.';

  @override
  String get hanokRuinGateAction => 'Tor öffnen';

  @override
  String get hanokRuinDeskTitle => 'Das alte Buch';

  @override
  String get hanokRuinDeskBody =>
      'Auf dem Pult liegt ein Buch. Seine Schrift ist verschwunden.';

  @override
  String get hanokRuinDeskAction => 'Buch öffnen';

  @override
  String get hanokRuinBookScene => 'Ein altes, leeres Buch';

  @override
  String get hanokRuinLettersTitle => 'Setz das erste Zeichen ein';

  @override
  String get hanokRuinLetterCircle => 'Kreis, stummer Anlaut';

  @override
  String get hanokRuinLetterVowel => 'Vokal a';

  @override
  String get hanokRuinSyllableTitle => '„아!“';

  @override
  String get hanokRuinSyllableBody =>
      'So klingt das erste Zeichen: a, wie in „Tag“. Das Buch erinnert sich wieder.';

  @override
  String get hanokRuinSyllableAction => 'Weiter';

  @override
  String get hanokRuinStonesTitle => 'Erst wird aufgeräumt';

  @override
  String get hanokRuinStonesBody =>
      'Dokkaebi packt mit an. Was noch etwas taugt, hebt ihr auf.';

  @override
  String get hanokRuinStonesAction => 'Steine aussuchen';

  @override
  String get hanokRuinWeedsTitle => 'Sortiert und gestapelt';

  @override
  String get hanokRuinWeedsTerm => 'Stein';

  @override
  String get hanokRuinWeedsBody =>
      'Steine, Ziegel und Holz bleiben im Hof. Ihr braucht sie noch.';

  @override
  String get hanokRuinWeedsAction => 'Gras schneiden';

  @override
  String get hanokRuinSweepTitle => 'Der Bauplatz kommt zum Vorschein';

  @override
  String get hanokRuinSweepTerm => 'Gras, Unkraut';

  @override
  String get hanokRuinSweepBody =>
      'Unter dem Gras lag der Platz für ein ganzes Haus.';

  @override
  String get hanokRuinSweepAction => 'Hof fegen';

  @override
  String get hanokRuinCleanTitle => 'Der Hof ist sauber';

  @override
  String get hanokRuinCleanTerm => 'Hof';

  @override
  String get hanokRuinCleanBody => 'Jetzt kann hier etwas Neues stehen.';

  @override
  String get hanokRuinCleanAction => 'Zur ersten Lektion';

  @override
  String get hanokRuinMaterial1Title => 'Pflöcke und Strohseil';

  @override
  String get hanokRuinMaterial1Body =>
      'Damit steckst du ab, wo die Räume liegen.';

  @override
  String get hanokRuinMaterial2Title => 'Steine für den Unterbau';

  @override
  String get hanokRuinMaterial2Body => 'Sie heben das Haus über den Hof.';

  @override
  String get hanokRuinMaterial3Title => 'Steine für die Stützen';

  @override
  String get hanokRuinMaterial3Body =>
      'Unter jeder Holzstütze liegt später einer davon.';

  @override
  String get hanokRuinMaterial4Title => 'Ein Stamm auf Böcken';

  @override
  String get hanokRuinMaterial4Body =>
      'Sein Fuß wird Stück für Stück dem Stein angepasst.';

  @override
  String get hanokRuinMaterial5Title => 'Stämme für die Stützen';

  @override
  String get hanokRuinMaterial5Body =>
      'Sie sind geschält und liegen trocken auf Balken.';

  @override
  String get hanokRuinMaterial6Title => 'Balken mit Zapfen';

  @override
  String get hanokRuinMaterial6Body =>
      'Sie greifen in die Stützen und halten sie zusammen.';

  @override
  String get hanokRuinMaterial7Title => 'Der Firstbalken';

  @override
  String get hanokRuinMaterial7Body =>
      'Mit weißem Tuch umwickelt wartet er auf seinen Platz ganz oben.';

  @override
  String get hanokRuinMaterial8Title => 'Dünne Stämme für das Dach';

  @override
  String get hanokRuinMaterial8Body => 'Sie werden zu Dachsparren.';

  @override
  String get hanokRuinMaterial9Title => 'Bretter und Matten';

  @override
  String get hanokRuinMaterial9Body => 'Sie schließen das Dach von oben.';

  @override
  String get hanokRuinMaterial10Title => 'Erde für das Dach';

  @override
  String get hanokRuinMaterial10Body => 'Sie kommt unter die Ziegel.';

  @override
  String get hanokRuinMaterial11Title => 'Neue Dachziegel';

  @override
  String get hanokRuinMaterial11Body => 'Jetzt wird das Dach dicht.';

  @override
  String get hanokRuinMaterial12Title => 'Lehm mit Stroh';

  @override
  String get hanokRuinMaterial12Body => 'Daraus werden die Wände.';

  @override
  String get hanokRuinMaterial13Title => 'Flache Steine';

  @override
  String get hanokRuinMaterial13Body =>
      'Sie kommen unter den Boden der Zimmer.';

  @override
  String get hanokRuinMaterial14Title => 'Dielen aus Holz';

  @override
  String get hanokRuinMaterial14Body =>
      'Sie werden zum offenen Boden, auf dem man sitzt.';

  @override
  String get hanokRuinMaterial15Title => 'Türen mit Papier';

  @override
  String get hanokRuinMaterial15Body =>
      'Durch das Papier kommt weiches Licht ins Zimmer.';

  @override
  String get hanokRuinMaterial16Title => 'Die Namenstafel';

  @override
  String get hanokRuinMaterial16Body => 'Sie kommt als Letztes an das Haus.';

  @override
  String hanokRuinPay(int cost, String coin) {
    return 'Für $cost $coin holen';
  }

  @override
  String get hanokRuinCoinName => 'Yeopjeon';

  @override
  String get hanokRuinNextMaterial => 'Nächstes Material';

  @override
  String get hanokRuinStudy => 'Nächste Lektion';

  @override
  String get hanokRuinStudyHint =>
      'Die nächste Bauphase wartet in deinem Lernbuch.';

  @override
  String get hanokRuinWallGo => 'Zur Hofmauer';

  @override
  String get hanokRuinWall1Title => 'Eine Lücke in der Mauer';

  @override
  String get hanokRuinWall1Body =>
      'Das Haus steht. Die Mauer daneben ist noch eingestürzt.';

  @override
  String get hanokRuinWall1Action => 'Steine herbringen';

  @override
  String get hanokRuinWall2Title => 'Stein auf Stein';

  @override
  String get hanokRuinWall2Body =>
      'Das sind die Steine vom ersten Tag. Du hast sie selbst aufgehoben.';

  @override
  String get hanokRuinWall2Action => 'Weiter mauern';

  @override
  String get hanokRuinWall3Title => 'Der Hof ist wieder ein Hof';

  @override
  String get hanokRuinWall3Term => 'Steinmauer';

  @override
  String get hanokRuinWall3Body =>
      'Als Nächstes: 창고, der Speicher. Auch dort wird zuerst aufgeräumt.';

  @override
  String get hanokRuinEstate => 'Ganzes Gehöft';

  @override
  String get hanokRuinEstateBack => 'Zurück zum Hof';

  @override
  String get hanokRuinValleyScene =>
      'Das Tal: Reisfelder, Strohdachhäuser und Berge um das zerstörte Gehöft';

  @override
  String get hanokRuinPlotScene =>
      'Das Gehöft von oben: elf Plätze, nur das Tor steht von Anfang an';

  @override
  String get hanokRuinPlotGate =>
      'Steht wieder. Nur der Riegel sitzt noch schief.';

  @override
  String get hanokRuinPlotStart => 'Hier fängst du an.';

  @override
  String get hanokRuinPlotBuilding => 'Hier baust du gerade.';

  @override
  String get hanokRuinPlotDone => 'Dein erstes Haus steht.';

  @override
  String hanokRuinPlotStages(int count, int total) {
    return '$count von $total Bauphasen';
  }

  @override
  String hanokRuinPlotEmpty(int number, int total) {
    return 'Platz $number von $total. Hier liegen nur noch Steine.';
  }

  @override
  String get hanokRuinRoom => 'Ins Studierzimmer';

  @override
  String get hanokRuinNameGate => 'Soteuldaemun';

  @override
  String get hanokRuinNameSarangchae => 'Sarangchae';

  @override
  String get hanokRuinNameChanggo => 'Changgo';

  @override
  String get hanokRuinNameJungmunganchae => 'Jungmunganchae';

  @override
  String get hanokRuinNameAraechae => 'Araechae';

  @override
  String get hanokRuinNameSouthPrivy => 'Südlicher Abort';

  @override
  String get hanokRuinNameAnchae => 'Anchae';

  @override
  String get hanokRuinNameAnchaeStore => 'Speicher der Anchae';

  @override
  String get hanokRuinNameNorthPrivy => 'Nördlicher Abort';

  @override
  String get hanokRuinNameGotganchae => 'Gotganchae';

  @override
  String get hanokRuinNameAnsarangchae => 'Ansarangchae';

  @override
  String get hanokRuinNameSadang => 'Sadang';

  @override
  String get hanokBuildLine01 =>
      'Nach dieser Einheit steckst du die Räume deines Hauses ab.';

  @override
  String get hanokBuildLine02 =>
      'Nach dieser Einheit baust du den steinernen Unterbau.';

  @override
  String get hanokBuildLine03 =>
      'Nach dieser Einheit legst du die Fundamentsteine.';

  @override
  String get hanokBuildLine04 =>
      'Nach dieser Einheit passt du die Holzstützen an die Steine an.';

  @override
  String get hanokBuildLine05 =>
      'Nach dieser Einheit stellst du die Holzstützen auf.';

  @override
  String get hanokBuildLine06 =>
      'Nach dieser Einheit verbindest du die Stützen mit Balken.';

  @override
  String get hanokBuildLine07 =>
      'Nach dieser Einheit richtest du den Firstbalken auf.';

  @override
  String get hanokBuildLine08 =>
      'Nach dieser Einheit bringst du die Dachsparren an.';

  @override
  String get hanokBuildLine09 =>
      'Nach dieser Einheit verlegst du die Unterlage für die Dachziegel.';

  @override
  String get hanokBuildLine10 =>
      'Nach dieser Einheit kommt die Erdschicht aufs Dach.';

  @override
  String get hanokBuildLine11 =>
      'Nach dieser Einheit deckst du das Dach mit Ziegeln.';

  @override
  String get hanokBuildLine12 =>
      'Nach dieser Einheit ziehst du die Lehmwände hoch.';

  @override
  String get hanokBuildLine13 =>
      'Nach dieser Einheit bekommt dein Haus eine Fußbodenheizung.';

  @override
  String get hanokBuildLine14 =>
      'Nach dieser Einheit bekommt dein Haus einen Platz zum Ausruhen.';

  @override
  String get hanokBuildLine15 =>
      'Nach dieser Einheit setzt du Türen und Fenster ein.';

  @override
  String get hanokBuildLine16 =>
      'Nach dieser Einheit stellst du dein Sarangchae fertig.';

  @override
  String get hanokMomentTitle => 'Das wartet jetzt auf dich';

  @override
  String get hanokMomentBody =>
      'Das Material liegt im Hof bereit. In deinem Hanok baust du damit weiter.';

  @override
  String get hanokVoicePrompt =>
      'Sprich das Wort nach oder hör einfach zu. Beides zählt.';

  @override
  String get hanokVoiceSaid => 'Ich hab’s gesagt';

  @override
  String get hanokVoiceListenOnly => 'Nur zuhören';

  @override
  String get hanokVoiceNoSound =>
      'Der Ton ist gerade nicht verfügbar. Du kannst trotzdem weitermachen.';

  @override
  String get hanokRuinStudyFirst => 'Weiterlernen';

  @override
  String hanokRuinPayThem(int cost, String coin) {
    return 'Für $cost $coin holen';
  }

  @override
  String get hanokRuinWakeTitle => 'TalSunbi ist wach';

  @override
  String get hanokRuinWakeBody =>
      'Dokkaebis alter Freund hat lange in diesem Buch geschlafen.';

  @override
  String get hanokRuinWakeAction => 'Zurück in den Hof';

  @override
  String get travelerTitle => 'Wähle deine Reisefigur';

  @override
  String get travelerWomen => 'Frauen';

  @override
  String get travelerMen => 'Männer';

  @override
  String get travelerHint => 'Wer reist für dich mit? Tippe auf ein Bild.';

  @override
  String get travelerStart => 'Reise beginnen';

  @override
  String get travelerProfileEntry => 'Reisefigur';

  @override
  String get travelerMagnolia =>
      'Cremefarbene Jacke mit gestickten Blüten, weinroter Rock';

  @override
  String get travelerWillow => 'Helle Jacke mit grünen Bündchen, grüner Rock';

  @override
  String get travelerRiver => 'Hellblaue Jacke, dunkelvioletter Rock';

  @override
  String get travelerAzalea =>
      'Korallenrote Jacke mit gestickten Blüten, rosa Rock';

  @override
  String get travelerPersimmon =>
      'Ockerfarbene Jacke mit gestickten Blüten, rostroter Rock';

  @override
  String get travelerPlumBlossom =>
      'Fliederfarbene Jacke mit gestickten Blüten, violetter Rock';

  @override
  String get travelerPine =>
      'Dunkelgrüner Mantel mit weiten Ärmeln, helle Hose';

  @override
  String get travelerMidnight => 'Dunkelblauer Mantel, helle Hose';

  @override
  String get travelerMaple =>
      'Rostroter Mantel, helle Hose, sitzt auf einer Holzbank';

  @override
  String get travelerHarvest =>
      'Ockerfarbene Weste über blauer Jacke, braune Hose';

  @override
  String get travelerReed =>
      'Sandfarbener Mantel mit weiten Ärmeln, graue Hose';

  @override
  String get travelerMoonrise =>
      'Pflaumenfarbener Mantel und schwarzer Hut mit breiter Krempe';

  @override
  String get hanokChanggoVinesTitle => 'Hier soll der Speicher hin';

  @override
  String get hanokChanggoVinesBody =>
      'Ranken haben alles überwuchert. Zieht alle zusammen!';

  @override
  String get hanokChanggoVinesButton => 'Kräftig ziehen';

  @override
  String get hanokChanggoStonesTitle => 'Alle auf dem Hosenboden!';

  @override
  String get hanokChanggoStonesGloss => 'Ranke';

  @override
  String get hanokChanggoStonesBody =>
      'Die Ranken sind weg. Darunter liegen Steine.';

  @override
  String get hanokChanggoStonesButton => 'Steine umdrehen';

  @override
  String get hanokChanggoGroundTitle => 'Hier wohnt schon jemand';

  @override
  String get hanokChanggoGroundGloss => 'Kröte';

  @override
  String get hanokChanggoGroundBody =>
      'Die Kröte will nicht weg. Sie bekommt einen Platz im Schatten.';

  @override
  String get hanokChanggoGroundButton => 'Boden feststampfen';

  @override
  String get hanokChanggoReadyTitle => 'Der Boden ist fest';

  @override
  String get hanokChanggoReadyGloss => 'Bauplatz';

  @override
  String get hanokChanggoReadyBody => 'Jetzt kann hier gebaut werden.';

  @override
  String get hanokChanggoSignsTitle => 'Die Schilder sind durcheinander';

  @override
  String get hanokChanggoSignsBody =>
      'Dokkaebi hat sie geschrieben. Bring die Silben in die richtige Reihenfolge.';

  @override
  String hanokChanggoSignsMeaning(String gloss) {
    return 'Auf dem Schild soll stehen: $gloss';
  }

  @override
  String get hanokChanggoSignsAgain =>
      'Hör noch einmal hin. Welche Silbe kommt zuerst?';

  @override
  String get hanokChanggoSignWood => 'Holz, Baum';

  @override
  String get hanokChanggoSignTool => 'Werkzeug';

  @override
  String get hanokChanggoSignFloor => 'Holzboden';

  @override
  String get hanokChanggoMaterial1Title => 'Ein Haufen Feldsteine';

  @override
  String get hanokChanggoMaterial1Body =>
      'Jeder sieht anders aus. Sie kommen so in den Sockel, wie sie sind.';

  @override
  String get hanokChanggoResult1Title => 'Steine, wie sie sind';

  @override
  String get hanokChanggoResult1Gloss => 'unbehauener Stein';

  @override
  String get hanokChanggoResult1Body =>
      'Unbehauene Steine fassen einen langen, niedrigen Sockel ein.';

  @override
  String get hanokChanggoMaterial2Title => 'Vierzehn Stützen';

  @override
  String get hanokChanggoMaterial2Body =>
      'Sieben kommen nach vorn, sieben nach hinten.';

  @override
  String get hanokChanggoResult2Title => 'Stützen in zwei Reihen';

  @override
  String get hanokChanggoResult2Gloss => 'Holzstütze';

  @override
  String get hanokChanggoResult2Body =>
      'Vierzehn Stützen teilen das Haus in sechs Felder.';

  @override
  String get hanokChanggoMaterial3Title => 'Lange und kurze Hölzer';

  @override
  String get hanokChanggoMaterial3Body =>
      'Aus den langen werden Pfetten, aus den kurzen Balken.';

  @override
  String get hanokChanggoResult3Title => 'Alles hängt zusammen';

  @override
  String get hanokChanggoResult3Gloss => 'Pfette';

  @override
  String get hanokChanggoResult3Body =>
      'Die Pfetten werden später das lange Dach tragen.';

  @override
  String get hanokChanggoMaterial4Title => 'Bündel von Dachsparren';

  @override
  String get hanokChanggoMaterial4Body =>
      'Dafür taugen nur dünne, gerade Stämme.';

  @override
  String get hanokChanggoResult4Title => 'Das Dach reicht weiter';

  @override
  String get hanokChanggoResult4Gloss => 'Dachüberstand';

  @override
  String get hanokChanggoResult4Body =>
      'Die Sparren ragen über die Wand hinaus und halten den Regen ab.';

  @override
  String get hanokChanggoMaterial5Title => 'Breite Bretter';

  @override
  String get hanokChanggoMaterial5Body =>
      'Sie werden dicht an dicht auf die Sparren gelegt.';

  @override
  String get hanokChanggoResult5Title => 'Brett für Brett wird es dunkler';

  @override
  String get hanokChanggoResult5Gloss => 'Dachschalung';

  @override
  String get hanokChanggoResult5Body =>
      'Die Bretter tragen später die Dachziegel.';

  @override
  String get hanokChanggoMaterial6Title => 'Neue Ziegel fürs Dach';

  @override
  String get hanokChanggoMaterial6Body =>
      'Reihe für Reihe decken sie das lange Dach.';

  @override
  String get hanokChanggoResult6Title => 'Die höchste Linie des Dachs';

  @override
  String get hanokChanggoResult6Gloss => 'Dachfirst';

  @override
  String get hanokChanggoResult6Body =>
      'Wo sich beide Dachflächen treffen, liegt der First.';

  @override
  String get hanokChanggoMaterial7Title => 'Bretter, Latten und Stroh';

  @override
  String get hanokChanggoMaterial7Body =>
      'Drei Felder bleiben offen. Dort kommen später die Türen hin.';

  @override
  String get hanokChanggoResult7Title => 'Wände gegen Wind und Regen';

  @override
  String get hanokChanggoResult7Gloss => 'Bretterwand';

  @override
  String get hanokChanggoResult7Body =>
      'Vorn stehen Bretterwände, an der Seite eine dicke Lehmwand.';

  @override
  String get hanokChanggoMaterial8Title => 'Sechs Türflügel';

  @override
  String get hanokChanggoMaterial8Body =>
      'Sie sind aus Brettern gebaut und haben Griffe aus Eisen.';

  @override
  String get hanokChanggoResult8Title => 'Dein Speicher ist fertig';

  @override
  String get hanokChanggoResult8Gloss => 'Brettertür';

  @override
  String get hanokChanggoResult8Body =>
      'Drei Türen mit je zwei Flügeln. Das erste Feld bleibt ein offener Schuppen.';

  @override
  String get hanokChanggoBoxTitle => 'Da stand eben eine Kiste';

  @override
  String get hanokChanggoBoxBody =>
      'Sie war mit einer Schnur verknotet. Wer sie hingestellt hat, weißt du nicht.';

  @override
  String get hanokChanggoBoxButton => 'Nur das notieren';

  @override
  String get hanokChanggoOpen => 'Speicher öffnen';

  @override
  String get hanokChanggoPouchTitle => 'Ein leerer Beutel';

  @override
  String get hanokChanggoPouchBody =>
      'Dokkaebi weiß selbst nicht, warum er ihn behalten muss. Jetzt liegt er in seinem Fach.';

  @override
  String get hanokChanggoPouchButton => 'Gut aufbewahren';

  @override
  String get hanokChanggoWall1Title => 'Eine Kröte im Weg';

  @override
  String get hanokChanggoWall1Body =>
      'Hier soll die Mauer hin. Die Kröte bleibt sitzen.';

  @override
  String get hanokChanggoWall1Button => 'Steine setzen';

  @override
  String get hanokChanggoWall2Title => 'Hier bleibt ein Loch';

  @override
  String get hanokChanggoWall2Body =>
      'Ein flacher Stein liegt jetzt über der Kröte wie ein Dach.';

  @override
  String get hanokChanggoWall2Button => 'Lücken füllen';

  @override
  String get hanokChanggoWall3Title => 'Eine Tür für die Kröte';

  @override
  String get hanokChanggoWall3Gloss => 'Mauer';

  @override
  String get hanokChanggoWall3Body =>
      'Als Nächstes: 중문간채, das zweite Tor auf dem Weg ins Innere.';

  @override
  String get hanokBuildLine17 =>
      'Nach dieser Einheit setzt du den Steinsockel für den Speicher.';

  @override
  String get hanokBuildLine18 =>
      'Nach dieser Einheit stellst du die Stützen für den Speicher auf.';

  @override
  String get hanokBuildLine19 =>
      'Nach dieser Einheit verbindest du die Stützen mit Balken und Pfetten.';

  @override
  String get hanokBuildLine20 =>
      'Nach dieser Einheit bringst du die Dachsparren am Speicher an.';

  @override
  String get hanokBuildLine21 =>
      'Nach dieser Einheit legst du die Bretter aufs Speicherdach.';

  @override
  String get hanokBuildLine22 =>
      'Nach dieser Einheit deckst du den Speicher mit Ziegeln.';

  @override
  String get hanokBuildLine23 =>
      'Nach dieser Einheit schließt du drei Wände des Speichers.';

  @override
  String get hanokBuildLine24 =>
      'Nach dieser Einheit hängst du die Türen ein und stellst den Speicher fertig.';

  @override
  String get hanokRuinPlotNext => 'Hier geht es weiter.';

  @override
  String get hanokRuinPlotStands => 'Dieses Haus steht wieder.';

  @override
  String get hanokJungmunTilesTitle => 'Hör dir die Ziegel an';

  @override
  String get hanokJungmunTilesBody =>
      'Klingt ein Ziegel hell, ist er noch heil.';

  @override
  String get hanokJungmunTilesButton => 'Ziegel abklopfen';

  @override
  String get hanokJungmunBranchesTitle => 'Nur die heilen bleiben';

  @override
  String get hanokJungmunBranchesGloss => 'Klang, Laut';

  @override
  String get hanokJungmunBranchesBody =>
      'Es sind nicht viele, aber ihr hebt sie auf. Auch die Erde braucht ihr noch, für die Wände.';

  @override
  String get hanokJungmunBranchesButton => 'Holz wegräumen';

  @override
  String get hanokJungmunPathTitle => 'Der Weg ist frei';

  @override
  String get hanokJungmunPathGloss => 'Ast, Zweig';

  @override
  String get hanokJungmunPathBody =>
      'Nur Joy hängt mit einem langen Ast noch irgendwo fest.';

  @override
  String get hanokJungmunPathButton => 'Alten Weg suchen';

  @override
  String get hanokJungmunReadyTitle => 'Die Füße wissen es noch';

  @override
  String get hanokJungmunReadyGloss => 'Weg';

  @override
  String get hanokJungmunReadyBody =>
      'Dokkaebi hebt immer an derselben Stelle den Fuß. Hier ging es durch.';

  @override
  String get hanokJungmunMaterial1Title => 'Wieder Pflöcke und Strohseil';

  @override
  String get hanokJungmunMaterial1Body =>
      'Diesmal steckst du zuerst den Weg ab, dann die Zimmer.';

  @override
  String get hanokJungmunResult1Title => 'Zuerst bleibt der Weg frei';

  @override
  String get hanokJungmunResult1Gloss => 'Durchgang';

  @override
  String get hanokJungmunResult1Body =>
      'Neben den beiden Zimmern bleibt Platz zum Durchgehen.';

  @override
  String get hanokJungmunMaterial2Title => 'Unbehauene Steine';

  @override
  String get hanokJungmunMaterial2Body =>
      'Dieser Sockel wird viel höher als der vom Speicher.';

  @override
  String get hanokJungmunResult2Title => 'Hoch über dem Hof';

  @override
  String get hanokJungmunResult2Gloss => 'Steintreppe';

  @override
  String get hanokJungmunResult2Body =>
      'Zu einem hohen Sockel gehört eine Treppe.';

  @override
  String get hanokJungmunMaterial3Title => 'Holz für vierzehn Stützen';

  @override
  String get hanokJungmunMaterial3Body =>
      'Manche stehen später am Zimmer, andere am Tor.';

  @override
  String get hanokJungmunResult3Title => 'Gleiche Stützen, verschiedene Plätze';

  @override
  String get hanokJungmunResult3Gloss => 'Holzstütze';

  @override
  String get hanokJungmunResult3Body =>
      'Vierzehn Stützen teilen Maru, Zimmer und Durchgang.';

  @override
  String get hanokJungmunMaterial4Title => 'Lange und kurze Hölzer';

  @override
  String get hanokJungmunMaterial4Body =>
      'Oben auf den Stützen greifen sie ineinander.';

  @override
  String get hanokJungmunResult4Title => 'Man erkennt schon das Haus';

  @override
  String get hanokJungmunResult4Gloss => 'Holzgerüst';

  @override
  String get hanokJungmunResult4Body =>
      'Lange und kurze Hölzer werden zum Gerüst.';

  @override
  String get hanokJungmunMaterial5Title => 'Bündel von Dachsparren';

  @override
  String get hanokJungmunMaterial5Body =>
      'Vom Speicher kennst du das schon. Diesmal geht es schneller.';

  @override
  String get hanokJungmunResult5Title => 'Zwei Seiten, ein Dach';

  @override
  String get hanokJungmunResult5Gloss => 'Satteldach';

  @override
  String get hanokJungmunResult5Body =>
      'Vorn und hinten fällt das Dach ab, oben treffen sich beide Seiten.';

  @override
  String get hanokJungmunMaterial6Title => 'Bretter für das Dach';

  @override
  String get hanokJungmunMaterial6Body =>
      'Sie decken den Himmel zwischen den Sparren zu.';

  @override
  String get hanokJungmunResult6Title => 'Endlich ein Dach über dem Kopf';

  @override
  String get hanokJungmunResult6Gloss => 'Dach';

  @override
  String get hanokJungmunResult6Body =>
      'Die Bretter liegen, und im Durchgang wird es schattig.';

  @override
  String get hanokJungmunMaterial7Title => 'Neue Dachziegel';

  @override
  String get hanokJungmunMaterial7Body =>
      'Dieses Dach bekommt lauter neue Ziegel.';

  @override
  String get hanokJungmunResult7Title => 'Ein Weg für den Regen';

  @override
  String get hanokJungmunResult7Gloss => 'Rinne zwischen den Ziegelreihen';

  @override
  String get hanokJungmunResult7Body =>
      'Zwischen den Ziegelreihen läuft der Regen ab.';

  @override
  String get hanokJungmunMaterial8Title => 'Flechtwerk, Stroh und Lehm';

  @override
  String get hanokJungmunMaterial8Body =>
      'Bambus und Zweige werden verflochten, darauf kommt Lehm mit Stroh.';

  @override
  String get hanokJungmunResult8Title => 'Jetzt sieht man nicht mehr hinein';

  @override
  String get hanokJungmunResult8Gloss => 'weiß verputzte Wand';

  @override
  String get hanokJungmunResult8Body =>
      'Geflecht, Lehm und Putz: Schon gibt es zwei Zimmer.';

  @override
  String get hanokJungmunMaterial9Title => 'Flache Steine für den Boden';

  @override
  String get hanokJungmunMaterial9Body =>
      'Je flacher, desto besser. Die Wärme zieht in diese Steine.';

  @override
  String get hanokJungmunResult9Title => 'Steine, die man nicht mehr sieht';

  @override
  String get hanokJungmunResult9Gloss => 'Steinplatte unter dem warmen Boden';

  @override
  String get hanokJungmunResult9Body =>
      'Flache Steine tragen den Boden der beiden Zimmer. Vom ersten Probefeuer steigt Rauch auf.';

  @override
  String get hanokJungmunMaterial10Title => 'Dielenbretter';

  @override
  String get hanokJungmunMaterial10Body =>
      'Sie kommen ans südliche Ende. Dort bleibt es ohne Wände.';

  @override
  String get hanokJungmunResult10Title => 'Ein guter Platz zum Warten';

  @override
  String get hanokJungmunResult10Gloss => 'Dielenbrett';

  @override
  String get hanokJungmunResult10Body => 'Über die offene Diele weht der Wind.';

  @override
  String get hanokJungmunMaterial11Title => 'Türen aus Holz und Papier';

  @override
  String get hanokJungmunMaterial11Body =>
      'Sie sind für die Zimmer. Der Durchgang bekommt zwei Flügel aus Holz.';

  @override
  String get hanokJungmunResult11Title => 'Ein Schritt darüber';

  @override
  String get hanokJungmunResult11Gloss => 'Türschwelle';

  @override
  String get hanokJungmunResult11Body =>
      'Über der geschwungenen Schwelle schließen sich zwei Torflügel.';

  @override
  String get hanokJungmunMaterial12Title => 'Besen und ein paar Ziegel';

  @override
  String get hanokJungmunMaterial12Body =>
      'Noch fegen und die Ziegel stapeln, dann ist es geschafft.';

  @override
  String get hanokJungmunResult12Title => 'Dein Jungmunganchae ist fertig';

  @override
  String get hanokJungmunResult12Gloss => 'Haus mit dem mittleren Tor';

  @override
  String get hanokJungmunResult12Body =>
      'Maru, Zimmer und Tor liegen unter einem Dach.';

  @override
  String get hanokJungmunTagsGo => 'Schilder aufhängen';

  @override
  String get hanokJungmunTagsTitle => 'Was ist was?';

  @override
  String get hanokJungmunTagsBody =>
      'Häng jedes Schild an seinen Platz. Dann verläuft sich niemand mehr.';

  @override
  String get hanokJungmunTagsRetry =>
      'Hör noch einmal hin. Welches Schild passt?';

  @override
  String get hanokJungmunTagGate => 'Tor, Tür';

  @override
  String get hanokJungmunTagRoom => 'Zimmer';

  @override
  String get hanokJungmunTagYard => 'Hof';

  @override
  String get hanokJungmunGatekeeperGo => 'Zum Durchgang';

  @override
  String get hanokJungmunGatekeeperTitle => 'Heute bewacht Dokkaebi das Tor';

  @override
  String get hanokJungmunGatekeeperBody =>
      'Sag ihm, wie du heißt. Wenn du etwas nicht verstehst, frag einfach nach.';

  @override
  String get hanokJungmunGatekeeperButton => 'Antworten';

  @override
  String get hanokJungmunGatekeeperWho => 'Wer bist du?';

  @override
  String get hanokJungmunGatekeeperAgain => 'Sag das bitte noch einmal.';

  @override
  String get hanokJungmunGatekeeperWind =>
      'Der Wind verschluckt, was Dokkaebi sagt.';

  @override
  String get hanokJungmunAskGo => 'Vor das Tor treten';

  @override
  String get hanokJungmunAskTitle => 'Darf ich hereinkommen?';

  @override
  String get hanokJungmunAskBody =>
      'Am Tor fragt man zuerst. Drinnen wartet Dokkaebi.';

  @override
  String get hanokJungmunAskButton => 'Über die Schwelle';

  @override
  String get hanokJungmunMemoryTitle => 'Jemand ist vorbeigelaufen';

  @override
  String get hanokJungmunMemoryBody =>
      'Du hast Regen und Schritte gehört und ein Tuch mit Büchern gesehen. Wer es war, weißt du nicht.';

  @override
  String get hanokJungmunRestTitle => 'Die Sonne ist zurück';

  @override
  String get hanokJungmunRestBody =>
      'Joy und Taego setzen sich zu Dokkaebi. Niemand sagt etwas.';

  @override
  String get hanokJungmunNextTitle => 'Dokkaebi zeigt schon weiter';

  @override
  String get hanokJungmunNextBody =>
      'Als Nächstes: 아랫채. Dokkaebi hat angeblich schon einen Zeitplan.';

  @override
  String get hanokBuildLine25 =>
      'Nach dieser Einheit steckst du den Weg am mittleren Tor ab.';

  @override
  String get hanokBuildLine26 =>
      'Nach dieser Einheit setzt du den hohen Steinsockel am mittleren Tor.';

  @override
  String get hanokBuildLine27 =>
      'Nach dieser Einheit stellst du vierzehn Stützen auf den hohen Sockel.';

  @override
  String get hanokBuildLine28 =>
      'Nach dieser Einheit verbindest du die Stützen am mittleren Tor zu einem Gerüst.';

  @override
  String get hanokBuildLine29 =>
      'Nach dieser Einheit bringst du die Dachsparren am mittleren Tor an.';

  @override
  String get hanokBuildLine30 =>
      'Nach dieser Einheit legst du die Bretter aufs Dach am mittleren Tor.';

  @override
  String get hanokBuildLine31 =>
      'Nach dieser Einheit deckst du das Dach am mittleren Tor mit Ziegeln.';

  @override
  String get hanokBuildLine32 =>
      'Nach dieser Einheit bekommen die beiden Zimmer am mittleren Tor ihre Wände.';

  @override
  String get hanokBuildLine33 =>
      'Nach dieser Einheit legst du flache Steine unter den warmen Boden der beiden Zimmer.';

  @override
  String get hanokBuildLine34 =>
      'Nach dieser Einheit verlegst du die Bretter für die offene Maru.';

  @override
  String get hanokBuildLine35 =>
      'Nach dieser Einheit hängst du die Torflügel und die Papiertüren ein.';

  @override
  String get hanokBuildLine36 =>
      'Nach dieser Einheit stellst du das Haus mit dem mittleren Tor fertig.';

  @override
  String get hanokAraeWellTitle => 'Ein Brunnen ist noch da';

  @override
  String get hanokAraeWellBody =>
      'Im hohen Gras steht ein alter Brunnen. Ruf doch mal hinein!';

  @override
  String get hanokAraeWellButton => 'Hineinrufen';

  @override
  String get hanokAraeGrassTitle => 'Joy trifft Joy';

  @override
  String get hanokAraeGrassBody =>
      'Joy ruft „누구예요?“, und „누구예요?“ kommt zurück. Jetzt ist das Gras dran.';

  @override
  String get hanokAraeGrassButton => 'Gras schneiden';

  @override
  String get hanokAraeGrassGloss => 'Echo';

  @override
  String get hanokAraeReadyTitle => 'Hier kommt das Haus hin';

  @override
  String get hanokAraeReadyBody =>
      'Hinter dem Brunnen ist jetzt viel Platz. Hier entstehen zwei Zimmer und ein Raum mit Holzboden.';

  @override
  String get hanokAraeReadyGloss => 'Brunnen';

  @override
  String get hanokAraeMaterial1Title => 'Pflöcke und ein Korb voll Seil';

  @override
  String get hanokAraeMaterial1Body =>
      'Das erste Seil spannst du ein paar Schritte hinter dem Brunnen.';

  @override
  String get hanokAraeMaterial2Title => 'Große, flache Natursteine';

  @override
  String get hanokAraeMaterial2Body =>
      'Sie werden nicht behauen. Du suchst für jeden den passenden Platz.';

  @override
  String get hanokAraeMaterial3Title => 'Dicke Stämme für die Stützen';

  @override
  String get hanokAraeMaterial3Body =>
      'Diesmal stellst du die Stützen auf und baust gleich das Bodengerüst.';

  @override
  String get hanokAraeMaterial4Title => 'Kantig gehauene Hölzer';

  @override
  String get hanokAraeMaterial4Body => 'Daraus werden Balken und Pfetten.';

  @override
  String get hanokAraeMaterial5Title => 'Rundhölzer für die Sparren';

  @override
  String get hanokAraeMaterial5Body =>
      'Leg Hölzer nebeneinander, die ungefähr gleich dick sind.';

  @override
  String get hanokAraeMaterial6Title => 'Bretter und dünne Hölzer';

  @override
  String get hanokAraeMaterial6Body =>
      'Damit deckst du die Sparren lückenlos ab.';

  @override
  String get hanokAraeMaterial7Title => 'Zwei Sorten Ziegel';

  @override
  String get hanokAraeMaterial7Body =>
      'Zuerst kommen die Rinnziegel, dann decken die runden Ziegel die Fugen.';

  @override
  String get hanokAraeMaterial8Title => 'Flechtwerk, Lehm und Stroh';

  @override
  String get hanokAraeMaterial8Body =>
      'Du schließt die Felder zwischen den Stützen. Wo Türen hinkommen, bleibt es offen.';

  @override
  String get hanokAraeMaterial9Title => 'Flache Steinplatten';

  @override
  String get hanokAraeMaterial9Body =>
      'Sie kommen nur in die beiden Zimmer. Der dritte Raum bekommt Dielen.';

  @override
  String get hanokAraeMaterial10Title => 'Dielen für die Veranda';

  @override
  String get hanokAraeMaterial10Body =>
      'Vor den Räumen entsteht ein schmaler, langer Holzboden.';

  @override
  String get hanokAraeMaterial11Title => 'Gittertüren mit Papier';

  @override
  String get hanokAraeMaterial11Body =>
      'Sie lassen Licht herein und halten den Wind draußen.';

  @override
  String get hanokAraeMaterial12Title => 'Besen und übrige Ziegel';

  @override
  String get hanokAraeMaterial12Body =>
      'Noch den Hof fegen und die Ziegel wegräumen, dann ist es geschafft.';

  @override
  String get hanokAraeResult1Gloss => 'Pflock';

  @override
  String get hanokAraeResult1Title => 'Drei Räume nebeneinander';

  @override
  String get hanokAraeResult1Body =>
      'Zwischen den Seilen erkennst du zwei Zimmer und den Raum mit Holzboden.';

  @override
  String get hanokAraeResult2Gloss => 'Naturstein';

  @override
  String get hanokAraeResult2Title => 'Ein niedriger Sockel';

  @override
  String get hanokAraeResult2Body =>
      'Am Rand liegen Natursteine, innen wird die Erde festgestampft.';

  @override
  String get hanokAraeResult3Gloss => 'Bodengerüst';

  @override
  String get hanokAraeResult3Title => 'Hier kommt der Boden hin';

  @override
  String get hanokAraeResult3Body =>
      'Unten verbinden Hölzer die Stützen. Sie tragen später den Boden.';

  @override
  String get hanokAraeResult4Gloss => 'Firstpfette';

  @override
  String get hanokAraeResult4Title => 'Das höchste Holz am Haus';

  @override
  String get hanokAraeResult4Body =>
      'Ganz oben liegt die Firstpfette. Jetzt steht fest, wie hoch das Dach wird.';

  @override
  String get hanokAraeResult5Gloss => 'Abstand';

  @override
  String get hanokAraeResult5Title => 'Schön in einer Reihe';

  @override
  String get hanokAraeResult5Body =>
      'Die Sparren liegen in gleichem Abstand. Dazwischen sieht man den Himmel.';

  @override
  String get hanokAraeResult6Gloss => 'Schatten';

  @override
  String get hanokAraeResult6Title => 'Unter dem Dach ist es schon kühl';

  @override
  String get hanokAraeResult6Body =>
      'Die Bretter halten die Sonne ab. Wo der Boden hinkommt, liegt jetzt Schatten.';

  @override
  String get hanokAraeResult7Gloss => 'Rinnziegel';

  @override
  String get hanokAraeResult7Title => 'Jetzt darf es regnen';

  @override
  String get hanokAraeResult7Body =>
      'Rinnziegel und runde Ziegel liegen im Wechsel. Das Dach ist dicht.';

  @override
  String get hanokAraeResult8Gloss => 'Türrahmen';

  @override
  String get hanokAraeResult8Title => 'Weiße Wände, leere Türrahmen';

  @override
  String get hanokAraeResult8Body =>
      'Zwischen den weißen Wänden fehlen noch die Türen.';

  @override
  String get hanokAraeResult9Gloss => 'Wärme';

  @override
  String get hanokAraeResult9Title => 'Zimmer mit warmem Boden';

  @override
  String get hanokAraeResult9Body =>
      'Das Feuer heizt die Steine, und die Wärme hält lange an.';

  @override
  String get hanokAraeResult10Gloss => 'schmale Holzveranda';

  @override
  String get hanokAraeResult10Title => 'Ein Platz mit Blick zum Brunnen';

  @override
  String get hanokAraeResult10Body =>
      'Die Veranda ist fertig, und vor jedem Raum liegt ein Trittstein.';

  @override
  String get hanokAraeResult11Gloss => 'Gittertür';

  @override
  String get hanokAraeResult11Title => 'Licht in jeder Tür';

  @override
  String get hanokAraeResult11Body =>
      'Zwischen den feinen Stäben leuchtet das Papier.';

  @override
  String get hanokAraeResult12Gloss => 'unteres Haus';

  @override
  String get hanokAraeResult12Title => 'Dein Araechae ist fertig';

  @override
  String get hanokAraeResult12Body =>
      'Hinter dem Brunnen steht jetzt ein Haus mit drei Räumen.';

  @override
  String get hanokAraeScheduleGo => 'Zeitplan ansehen';

  @override
  String get hanokAraeScheduleTitle => 'Dokkaebis Zeitplan';

  @override
  String get hanokAraeScheduleBody =>
      '„Los geht es in aller Frühe!“ Eine Uhrzeit steht nirgends.';

  @override
  String get hanokAraeScheduleButton => 'Uhrzeit erfragen';

  @override
  String get hanokAraeScheduleTime => 'Um wie viel Uhr?';

  @override
  String get hanokAraeScheduleDay => 'An welchem Wochentag?';

  @override
  String get hanokAraeScheduleDayBody =>
      'Ihr einigt euch auf neun Uhr. Da ist es längst hell. Jetzt fehlt noch der Wochentag.';

  @override
  String get hanokAraeMemoryGo => 'In den Schatten';

  @override
  String get hanokAraeMemoryTitle => 'Schwarze Tusche über den Namen';

  @override
  String get hanokAraeMemoryBody =>
      'Ein verängstigtes Mädchen hat die Namen übermalt und ist mit einem Tuch voller Bücher weggelaufen. Warum, wisst ihr noch nicht.';

  @override
  String get hanokAraeTalkGo => 'Zu Dokkaebi gehen';

  @override
  String get hanokAraeTalkTitle => '„Keiner hält zu mir!“';

  @override
  String get hanokAraeTalkBody =>
      'Dokkaebi sagt, das Mädchen habe die Bücher gestohlen. Aber sie sah ängstlich aus.';

  @override
  String get hanokAraeTalkButton => 'Ehrlich antworten';

  @override
  String get hanokAraeTalkGloss => 'Das weiß ich noch nicht.';

  @override
  String get hanokAraeRestTitle => 'Für heute ist es genug';

  @override
  String get hanokAraeRestBody =>
      'Dokkaebi dreht sich weg. Joy setzt sich still daneben.';

  @override
  String get hanokAraeNextTitle => 'Joy muss ganz dringend';

  @override
  String get hanokAraeNextBody => 'Als Nächstes: 측간, das Toilettenhäuschen.';

  @override
  String get hanokBuildLine37 =>
      'Nach dieser Einheit steckst du das untere Haus hinter dem Brunnen ab.';

  @override
  String get hanokBuildLine38 =>
      'Nach dieser Einheit setzt du den niedrigen Steinsockel für das untere Haus.';

  @override
  String get hanokBuildLine39 =>
      'Nach dieser Einheit stellst du die Stützen für das untere Haus auf und baust sein Bodengerüst.';

  @override
  String get hanokBuildLine40 =>
      'Nach dieser Einheit legst du die Firstpfette auf das untere Haus.';

  @override
  String get hanokBuildLine41 =>
      'Nach dieser Einheit bringst du die Dachsparren am unteren Haus an.';

  @override
  String get hanokBuildLine42 =>
      'Nach dieser Einheit deckst du die Sparren am unteren Haus mit Brettern ab.';

  @override
  String get hanokBuildLine43 =>
      'Nach dieser Einheit deckst du das untere Haus mit Ziegeln.';

  @override
  String get hanokBuildLine44 =>
      'Nach dieser Einheit bekommt das untere Haus weiße Wände.';

  @override
  String get hanokBuildLine45 =>
      'Nach dieser Einheit legst du die Steinplatten für den warmen Boden im unteren Haus.';

  @override
  String get hanokBuildLine46 =>
      'Nach dieser Einheit baust du die Holzveranda vor dem unteren Haus.';

  @override
  String get hanokBuildLine47 =>
      'Nach dieser Einheit hängst du die Gittertüren am unteren Haus ein.';

  @override
  String get hanokBuildLine48 =>
      'Nach dieser Einheit stellst du das untere Haus fertig.';

  @override
  String get hanokPrivyHurryTitle => 'Joy muss mal';

  @override
  String get hanokPrivyHurryBody =>
      'Aber hier gibt es noch keine. Joy ist schnell in den Wald geflogen.';

  @override
  String get hanokPrivyHurryButton => 'Platz suchen';

  @override
  String get hanokPrivyHurryGloss => 'Wo ist die Toilette?';

  @override
  String get hanokPrivyGrassTitle => 'Die Ecke im vorderen Hof';

  @override
  String get hanokPrivyGrassBody =>
      'Weit weg von den Zimmern, nah an der Mauer. Zuerst muss das Gras weg.';

  @override
  String get hanokPrivyGrassButton => 'Gras schneiden';

  @override
  String get hanokPrivyGrassGloss => 'Ecke';

  @override
  String get hanokPrivyReadyTitle => 'Hier kommt das Häuschen hin';

  @override
  String get hanokPrivyReadyBody =>
      'Es ist nicht weit vom großen Tor. So finden es auch Gäste leicht.';

  @override
  String get hanokPrivyReadyGloss => 'vorderer Hof';

  @override
  String get hanokPrivyBoastGo => 'Zu Dokkaebi gehen';

  @override
  String get hanokPrivyBoastTitle => '„So etwas brauche ich nicht!“';

  @override
  String get hanokPrivyBoastBody =>
      'Ein Schutzgeist sei immer gesund, sagt Dokkaebi. Hinter seinem Rücken versteckt er weiche Kakis.';

  @override
  String get hanokPrivyBoastButton => 'Nachfragen';

  @override
  String get hanokPrivyBoastGloss => 'Alles in Ordnung?';

  @override
  String get hanokPrivyAdviceGo => 'Dokkaebi helfen';

  @override
  String get hanokPrivyAdviceTitle => 'Dokkaebi hat Bauchweh';

  @override
  String get hanokPrivyAdviceBody =>
      'Er hat heimlich zu viele Kakis gegessen. Was könnte ihm helfen?';

  @override
  String get hanokPrivyAdviceButton => 'Rat geben';

  @override
  String get hanokPrivyAdviceGloss => 'Trink mal warmes Wasser.';

  @override
  String get hanokPrivyColdBody =>
      '„Warmes Wasser … das klingt nicht schlecht.“ Joy hat auch noch einen Rat.';

  @override
  String get hanokPrivyColdGloss => 'Du darfst nichts Kaltes essen.';

  @override
  String get hanokPrivyKnockGo => 'An die Tür klopfen';

  @override
  String get hanokPrivyKnockTitle => 'Klopf, klopf';

  @override
  String get hanokPrivyKnockBody =>
      'Joy ist zurück, aber die Tür ist zu. Klopf zweimal leise und frag nach.';

  @override
  String get hanokPrivyKnockButton => 'Fragen';

  @override
  String get hanokPrivyKnockGloss => 'Ist da jemand?';

  @override
  String get hanokPrivyBusyBody =>
      'Das ist Dokkaebi. Ein Schutzgeist braucht so etwas wohl doch.';

  @override
  String get hanokPrivyBusyGloss => 'Besetzt!';

  @override
  String get hanokPrivyRestTitle => '„Dein Rat war ganz brauchbar.“';

  @override
  String get hanokPrivyRestBody =>
      'Dokkaebi räumt still seinen Becher weg. Den Rücken dreht er euch nicht mehr zu.';

  @override
  String get hanokPrivyNextTitle => 'Im inneren Hof lacht jemand';

  @override
  String get hanokPrivyNextBody =>
      'Als Nächstes: 안채, das Haupthaus der Familie. Dabei ist dort niemand.';

  @override
  String get hanokPrivyMaterial1Title => 'Ein Haufen flacher Steine';

  @override
  String get hanokPrivyMaterial1Body =>
      'Für einen niedrigen Sockel und die Steine unter den Stützen.';

  @override
  String get hanokPrivyMaterial2Title => 'Kurze Hölzer für die Stützen';

  @override
  String get hanokPrivyMaterial2Body =>
      'Das Häuschen ist klein, also sind auch die Stützen kurz. Sechs brauchst du.';

  @override
  String get hanokPrivyMaterial3Title => 'Holz für Balken und Pfetten';

  @override
  String get hanokPrivyMaterial3Body =>
      'Leg es auf die Stützen und füg die Enden ineinander.';

  @override
  String get hanokPrivyMaterial4Title => 'Dünne Rundhölzer';

  @override
  String get hanokPrivyMaterial4Body =>
      'Das Dach fällt nach vier Seiten ab. Deshalb kommen Sparren an alle vier.';

  @override
  String get hanokPrivyMaterial5Title => 'Bretter fürs Dach';

  @override
  String get hanokPrivyMaterial5Body =>
      'Leg sie dicht an dicht, bis keine Lücke mehr zu sehen ist.';

  @override
  String get hanokPrivyMaterial6Title => 'Ein Stapel Ziegel';

  @override
  String get hanokPrivyMaterial6Body =>
      'Fang unten an der Traufe an und arbeite dich nach oben.';

  @override
  String get hanokPrivyMaterial7Title => 'Lehm, Stroh und weißer Kalk';

  @override
  String get hanokPrivyMaterial7Body =>
      'Mit einer Wand in der Mitte werden zwei Kabinen daraus.';

  @override
  String get hanokPrivyMaterial8Title => 'Zwei Brettertüren';

  @override
  String get hanokPrivyMaterial8Body =>
      'Diesmal ohne Papier. Hier soll ja niemand hineinschauen.';

  @override
  String get hanokPrivyMaterial9Title => 'Besen und übrige Ziegel';

  @override
  String get hanokPrivyMaterial9Body =>
      'Feg noch vor den Türen. Dann darfst du Joy rufen.';

  @override
  String get hanokPrivyResult1Gloss => 'Fundamentstein';

  @override
  String get hanokPrivyResult1Title => 'Niedrig, aber fest';

  @override
  String get hanokPrivyResult1Body =>
      'Wo gleich eine Stütze steht, liegt jetzt ein Stein.';

  @override
  String get hanokPrivyResult2Gloss => 'sechs Stück';

  @override
  String get hanokPrivyResult2Title => 'Alle Stützen stehen';

  @override
  String get hanokPrivyResult2Body => 'Drei vorn und drei hinten.';

  @override
  String get hanokPrivyResult3Gloss => 'Holzverbindung';

  @override
  String get hanokPrivyResult3Title => 'Holz greift in Holz';

  @override
  String get hanokPrivyResult3Body =>
      'Oben auf den Stützen greifen Balken und Pfetten ineinander.';

  @override
  String get hanokPrivyResult4Gloss => 'Gratsparren';

  @override
  String get hanokPrivyResult4Title => 'Vier Ecken zeigen nach oben';

  @override
  String get hanokPrivyResult4Body =>
      'An jeder Ecke trägt ein dicker Gratsparren die Traufe.';

  @override
  String get hanokPrivyResult5Gloss => 'Brett';

  @override
  String get hanokPrivyResult5Title => 'Kein Himmel mehr zu sehen';

  @override
  String get hanokPrivyResult5Body =>
      'Alle vier Dachflächen sind jetzt mit Brettern gedeckt.';

  @override
  String get hanokPrivyResult6Gloss => 'Walmdach';

  @override
  String get hanokPrivyResult6Title => 'Ein Dach nach vier Seiten';

  @override
  String get hanokPrivyResult6Body =>
      'Wenn es regnet, läuft das Wasser nach allen Seiten ab.';

  @override
  String get hanokPrivyResult7Gloss => 'Trennwand';

  @override
  String get hanokPrivyResult7Title => 'Zwei Kabinen, ein Dach';

  @override
  String get hanokPrivyResult7Body =>
      'Hinter den weißen Wänden steht eine Trennwand. Jetzt fehlen nur noch die Türen.';

  @override
  String get hanokPrivyResult8Gloss => 'Türangel';

  @override
  String get hanokPrivyResult8Title => 'Jetzt gehen die Türen zu';

  @override
  String get hanokPrivyResult8Body =>
      'Beide Brettertüren hängen in eisernen Angeln.';

  @override
  String get hanokPrivyResult9Gloss => 'Toilettenhäuschen';

  @override
  String get hanokPrivyResult9Title => 'Das Häuschen ist fertig';

  @override
  String get hanokPrivyResult9Body =>
      'In der Ecke des vorderen Hofs stehen jetzt zwei Kabinen. Heute sagt man 화장실.';

  @override
  String get hanokBuildLine49 =>
      'Nach dieser Einheit setzt du den Sockel für das Toilettenhäuschen.';

  @override
  String get hanokBuildLine50 =>
      'Nach dieser Einheit stellst du die sechs Stützen des Toilettenhäuschens auf.';

  @override
  String get hanokBuildLine51 =>
      'Nach dieser Einheit legst du Balken und Pfetten auf das Toilettenhäuschen.';

  @override
  String get hanokBuildLine52 =>
      'Nach dieser Einheit bringst du die Dachsparren am Toilettenhäuschen an.';

  @override
  String get hanokBuildLine53 =>
      'Nach dieser Einheit deckst du die Sparren am Toilettenhäuschen mit Brettern ab.';

  @override
  String get hanokBuildLine54 =>
      'Nach dieser Einheit deckst du das Toilettenhäuschen mit Ziegeln.';

  @override
  String get hanokBuildLine55 =>
      'Nach dieser Einheit bekommt das Toilettenhäuschen Wände und zwei Kabinen.';

  @override
  String get hanokBuildLine56 =>
      'Nach dieser Einheit hängst du die Türen am Toilettenhäuschen ein.';

  @override
  String get hanokBuildLine57 =>
      'Nach dieser Einheit stellst du das Toilettenhäuschen fertig.';

  @override
  String get hanokAnchaeHelloTitle => 'Keine Antwort';

  @override
  String get hanokAnchaeHelloBody =>
      'Eben hat hier doch noch jemand gelacht. Aber es ist niemand zu sehen.';

  @override
  String get hanokAnchaeHelloButton => 'Im Gras nachsehen';

  @override
  String get hanokAnchaeHelloGloss => 'Hallo, ist jemand da?';

  @override
  String get hanokAnchaeGrassTitle => 'Nur Gras und umgestürzte Balken';

  @override
  String get hanokAnchaeGrassBody =>
      'Hier stand das Haupthaus. Schneid das Gras und räum die Balken weg.';

  @override
  String get hanokAnchaeGrassButton => 'Platz freiräumen';

  @override
  String get hanokAnchaeGrassGloss => 'Innenhof';

  @override
  String get hanokAnchaeReadyTitle => 'Das längste Haus im Hof';

  @override
  String get hanokAnchaeReadyBody =>
      'Bis ans Ende des Hofs ist jetzt alles frei. Hier kommt das Haupthaus hin.';

  @override
  String get hanokAnchaeReadyGloss => 'Bauplatz';

  @override
  String get hanokAnchaeLaughGo => 'Genau hinhören';

  @override
  String get hanokAnchaeLaughTitle => 'Ein Kind lacht';

  @override
  String get hanokAnchaeLaughBody =>
      'Kleine Schritte laufen über den Hof. Wer das ist, wisst ihr noch nicht.';

  @override
  String get hanokAnchaeLaughButton => 'Sagen, was du hörst';

  @override
  String get hanokAnchaeLaughGloss => 'Ich höre jemanden lachen.';

  @override
  String get hanokAnchaeSlowBody =>
      '„Das Lachen haben wir gehört. Wer es war, finden wir mit der Zeit heraus“, sagt Sujin.';

  @override
  String get hanokAnchaeSlowGloss => 'Ich weiß nicht, wer das ist.';

  @override
  String get hanokAnchaeSunGo => 'Die Erinnerung ansehen';

  @override
  String get hanokAnchaeSunTitle => 'Sonne auf dem Holzboden';

  @override
  String get hanokAnchaeSunBody =>
      'Ein kleines Kind lernt hier schreiben. Dokkaebi, Taego und Joy albern mit ihm herum.';

  @override
  String get hanokAnchaeSunButton => 'Dokkaebi fragen';

  @override
  String get hanokAnchaeAskGo => 'Zu Dokkaebi gehen';

  @override
  String get hanokAnchaeAskTitle => '„Das kenne ich doch“';

  @override
  String get hanokAnchaeAskBody =>
      'Dokkaebi schaut zum Hof. Frag ihn, ob er das Lachen schon einmal gehört hat.';

  @override
  String get hanokAnchaeAskButton => 'Fragen';

  @override
  String get hanokAnchaeAskGloss => 'Hast du das schon einmal gehört?';

  @override
  String get hanokAnchaeSorryBody =>
      'Joy dachte, das Kind lacht Dokkaebi aus. Beim zweiten Hören lachen beide zusammen.';

  @override
  String get hanokAnchaeSorryButton => 'Richtigstellen';

  @override
  String get hanokAnchaeSorryGloss => 'Da habe ich etwas Falsches gesagt.';

  @override
  String get hanokAnchaeFamilyGo => 'Der Erinnerung zuhören';

  @override
  String get hanokAnchaeFamilyTitle => 'Jetzt ist alles ganz klar';

  @override
  String get hanokAnchaeFamilyBody =>
      'Das fragt das Mädchen Dokkaebi. „Ich bin ein Schutzgeist. So etwas brauche ich nicht!“';

  @override
  String get hanokAnchaeFamilyButton => 'Ihre Antwort hören';

  @override
  String get hanokAnchaeFamilyGloss => 'Hast du eine Familie?';

  @override
  String get hanokAnchaePromiseBody =>
      'Das sagt sie und strahlt übers ganze Gesicht.';

  @override
  String get hanokAnchaePromiseGloss => 'Dann bin ich eben deine Familie.';

  @override
  String get hanokAnchaeNameTitle => '„Yeoni. So hieß sie.“';

  @override
  String get hanokAnchaeNameBody =>
      'Dokkaebi steht lange im Hof. Ihr wollt gemeinsam herausfinden, warum Yeoni fortgegangen ist.';

  @override
  String get hanokAnchaeNextTitle => 'Das Haus, das sich an Yeoni erinnert';

  @override
  String get hanokAnchaeNextBody =>
      'Als Nächstes: 안채곳간채, der Speicher des Haupthauses.';

  @override
  String get hanokAnchaeMaterial1Title => 'Pflöcke und Strohseil';

  @override
  String get hanokAnchaeMaterial1Body =>
      'Allein die Vorderseite hat acht Felder. So lang war noch keine Schnur.';

  @override
  String get hanokAnchaeMaterial2Title => 'Runde Natursteine';

  @override
  String get hanokAnchaeMaterial2Body =>
      'Eine flache Reihe genügt. Das Haupthaus steht dicht am Boden.';

  @override
  String get hanokAnchaeMaterial3Title => 'Kantige Hölzer für die Stützen';

  @override
  String get hanokAnchaeMaterial3Body =>
      'Runde Stützen gibt es hier nicht. Alle sind viereckig.';

  @override
  String get hanokAnchaeMaterial4Title => 'Dicke Balken und lange Pfetten';

  @override
  String get hanokAnchaeMaterial4Body =>
      'Die Balken liegen quer zum Haus, die Pfetten längs.';

  @override
  String get hanokAnchaeMaterial5Title => 'Kräftige, gebogene Hölzer';

  @override
  String get hanokAnchaeMaterial5Body =>
      'Für jede Ecke des Dachs eines. Die Wölbung zeigt nach oben.';

  @override
  String get hanokAnchaeMaterial6Title => 'Ein Stapel gerader Rundhölzer';

  @override
  String get hanokAnchaeMaterial6Body =>
      'Sie sind lang genug, um vorn über die Stützen hinauszuragen.';

  @override
  String get hanokAnchaeMaterial7Title => 'Dünne Bretter';

  @override
  String get hanokAnchaeMaterial7Body =>
      'Sie kommen auf die Sparren. Das Dach ist lang, also brauchst du viele.';

  @override
  String get hanokAnchaeMaterial8Title => 'Viele Reihen Ziegel';

  @override
  String get hanokAnchaeMaterial8Body =>
      'Fang an der Traufe an und arbeite dich bis ganz nach oben.';

  @override
  String get hanokAnchaeMaterial9Title => 'Lehm, Kalk und dünne Stäbe';

  @override
  String get hanokAnchaeMaterial9Body =>
      'Auch zwischen den Zimmern und der Küche kommt eine Wand hin. Die Türen lässt du frei.';

  @override
  String get hanokAnchaeMaterial10Title => 'Ein Stapel kräftiger Bretter';

  @override
  String get hanokAnchaeMaterial10Body =>
      'Sie kommen über die Küche. So wird aus dem Platz unter dem Dach eine Kammer.';

  @override
  String get hanokAnchaeMaterial11Title => 'Flache Steinplatten';

  @override
  String get hanokAnchaeMaterial11Body =>
      'Unter diesen Steinen zieht später die Wärme der Feuerstelle durch.';

  @override
  String get hanokAnchaeMaterial12Title => 'Breite Dielen';

  @override
  String get hanokAnchaeMaterial12Body =>
      'Sie kommen in den großen offenen Raum zwischen den Zimmern.';

  @override
  String get hanokAnchaeMaterial13Title => 'Fenster und Türen mit Gitter';

  @override
  String get hanokAnchaeMaterial13Body =>
      'Die Zimmer bekommen Papiertüren, die Halle hinten Brettertüren.';

  @override
  String get hanokAnchaeMaterial14Title =>
      'Ein Besen und ein paar übrige Ziegel';

  @override
  String get hanokAnchaeMaterial14Body =>
      'Erst wird der Hof gefegt. Dann kommt unter die Traufe ein Bord für die kleinen Tische.';

  @override
  String get hanokAnchaeResult1Gloss => 'acht Felder';

  @override
  String get hanokAnchaeResult1Title => 'Die Schnur nimmt kein Ende';

  @override
  String get hanokAnchaeResult1Body =>
      'Zwischen zwei Stützen liegt ein Feld. Vorn zählst du acht.';

  @override
  String get hanokAnchaeResult2Gloss => 'Trittstein';

  @override
  String get hanokAnchaeResult2Title => 'Ein Platz für die Schuhe';

  @override
  String get hanokAnchaeResult2Body =>
      'Vor dem niedrigen Sockel liegen breite Trittsteine.';

  @override
  String get hanokAnchaeResult3Gloss => 'viereckige Stütze';

  @override
  String get hanokAnchaeResult3Title => 'Stütze an Stütze';

  @override
  String get hanokAnchaeResult3Body =>
      'Man ahnt schon, wo Zimmer hinkommen und wo es offen bleibt.';

  @override
  String get hanokAnchaeResult4Gloss => 'Hauptbalken';

  @override
  String get hanokAnchaeResult4Title => 'Das dickste Holz liegt oben';

  @override
  String get hanokAnchaeResult4Body =>
      'Der Hauptbalken über der Halle ist der stärkste im ganzen Haus.';

  @override
  String get hanokAnchaeResult5Gloss => 'Ecke';

  @override
  String get hanokAnchaeResult5Title => 'Vier Ecken fürs Dach';

  @override
  String get hanokAnchaeResult5Body =>
      'Oben läuft eine weitere Reihe Holz entlang, an den Ecken ragen Gratsparren nach außen.';

  @override
  String get hanokAnchaeResult6Gloss => 'einfache Traufe';

  @override
  String get hanokAnchaeResult6Title => 'Stell dich unter die Traufe';

  @override
  String get hanokAnchaeResult6Body =>
      'Hier liegt nur eine Lage Sparren. Das nennt man 홑처마.';

  @override
  String get hanokAnchaeResult7Gloss => 'Gefälle';

  @override
  String get hanokAnchaeResult7Title => 'Unter dem Dach wird es still';

  @override
  String get hanokAnchaeResult7Body =>
      'Die Bretter folgen dem Gefälle, und der Wind klingt auf einmal fern.';

  @override
  String get hanokAnchaeResult8Gloss => 'Fußwalmdach';

  @override
  String get hanokAnchaeResult8Title => 'Ein Dach mit zwei Gesichtern';

  @override
  String get hanokAnchaeResult8Body =>
      'Oben an den Seiten steht ein Dreieck, unten fällt das Dach nach allen vier Seiten ab.';

  @override
  String get hanokAnchaeResult9Gloss => 'Küche';

  @override
  String get hanokAnchaeResult9Title => 'Hinter der weißen Wand die Küche';

  @override
  String get hanokAnchaeResult9Body =>
      'Vorn hat die Küche dicke Bretter statt einer weißen Wand.';

  @override
  String get hanokAnchaeResult10Gloss => 'Dachkammer';

  @override
  String get hanokAnchaeResult10Title => 'Eine kleine Kammer über der Küche';

  @override
  String get hanokAnchaeResult10Body =>
      'Die Decke der Küche ist zugleich der Boden der Kammer. Jetzt ist Platz für Vorräte.';

  @override
  String get hanokAnchaeResult11Gloss => 'der wärmste Platz am Boden';

  @override
  String get hanokAnchaeResult11Title => 'Der wärmste Platz im Zimmer';

  @override
  String get hanokAnchaeResult11Body =>
      'Nah an der Feuerstelle wird der Boden zuerst warm. Diese Stelle heißt 아랫목.';

  @override
  String get hanokAnchaeResult12Gloss => 'offene Holzhalle';

  @override
  String get hanokAnchaeResult12Title => 'Platz für alle';

  @override
  String get hanokAnchaeResult12Body =>
      'Zwischen den Zimmern liegt jetzt ein großer Holzboden. Von hier siehst du den ganzen Innenhof.';

  @override
  String get hanokAnchaeResult13Gloss => 'koreanisches Papier';

  @override
  String get hanokAnchaeResult13Title => 'Zu und trotzdem hell';

  @override
  String get hanokAnchaeResult13Body =>
      'Das Papier lässt die Sonne sanft ins Zimmer.';

  @override
  String get hanokAnchaeResult14Gloss => 'Haupthaus';

  @override
  String get hanokAnchaeResult14Title => 'Dein Haupthaus ist fertig';

  @override
  String get hanokAnchaeResult14Body =>
      'Das Bord hängt, und in der Halle steht schon ein kleiner Tisch. Jetzt hat das Anwesen wieder eine Mitte.';

  @override
  String get hanokBuildLine58 =>
      'Nach dieser Einheit steckst du ab, wo das Haupthaus hinkommt.';

  @override
  String get hanokBuildLine59 =>
      'Nach dieser Einheit legst du den steinernen Sockel des Haupthauses.';

  @override
  String get hanokBuildLine60 =>
      'Nach dieser Einheit stellst du die Stützen des Haupthauses auf.';

  @override
  String get hanokBuildLine61 =>
      'Nach dieser Einheit legst du Balken und Pfetten auf das Haupthaus.';

  @override
  String get hanokBuildLine62 =>
      'Nach dieser Einheit baust du die vier Dachecken des Haupthauses.';

  @override
  String get hanokBuildLine63 =>
      'Nach dieser Einheit bringst du die Dachsparren am Haupthaus an.';

  @override
  String get hanokBuildLine64 =>
      'Nach dieser Einheit deckst du die Sparren am Haupthaus mit Brettern ab.';

  @override
  String get hanokBuildLine65 =>
      'Nach dieser Einheit deckst du das Haupthaus mit Ziegeln.';

  @override
  String get hanokBuildLine66 =>
      'Nach dieser Einheit bekommt das Haupthaus Wände und eine Küche.';

  @override
  String get hanokBuildLine67 =>
      'Nach dieser Einheit baust du Feuerstelle und Dachkammer im Haupthaus.';

  @override
  String get hanokBuildLine68 =>
      'Nach dieser Einheit bekommen die Zimmer im Haupthaus einen warmen Boden.';

  @override
  String get hanokBuildLine69 =>
      'Nach dieser Einheit legst du den Holzboden der offenen Halle.';

  @override
  String get hanokBuildLine70 =>
      'Nach dieser Einheit hängst du Türen und Fenster am Haupthaus ein.';

  @override
  String get hanokBuildLine71 =>
      'Nach dieser Einheit stellst du das Haupthaus fertig.';

  @override
  String get hanokStoreGrassTitle => 'Hier fehlt noch etwas';

  @override
  String get hanokStoreGrassBody =>
      'Im hohen Gras liegen Steine und alte Balken. Räum den Platz frei.';

  @override
  String get hanokStoreGrassButton => 'Platz freiräumen';

  @override
  String get hanokStoreGrassGloss => 'gegenüber';

  @override
  String get hanokStoreReadyTitle => 'Ein schmaler, langer Platz';

  @override
  String get hanokStoreReadyBody =>
      'Hier kommt der Speicher des Haupthauses hin.';

  @override
  String get hanokStoreReadyGloss => 'Speicher';

  @override
  String get hanokStoreMaterial1Title => 'Schnur für vier Felder';

  @override
  String get hanokStoreMaterial1Body =>
      'Schlag die Pflöcke ein und spann die Schnur. Vorn werden es vier Felder.';

  @override
  String get hanokStoreResult1Title => 'Mit Blick aufs Haupthaus';

  @override
  String get hanokStoreResult1Body =>
      'Innerhalb der Schnur entsteht der Speicher. Seine Vorderseite zeigt zum Haupthaus.';

  @override
  String get hanokStoreResult1Gloss => 'vier Felder';

  @override
  String get hanokStoreKnotTitle => 'Den Knoten kennst du';

  @override
  String get hanokStoreKnotBody =>
      'Joy hat die Spur eines Samenbeutels gefunden. Er war genauso verknotet wie der leere Beutel aus dem ersten Speicher.';

  @override
  String get hanokStoreKnotButton => 'Sagen, was du nicht weißt';

  @override
  String get hanokStoreKnotGloss => 'Das ist der gleiche Knoten.';

  @override
  String get hanokStoreSenderBody =>
      'Der gleiche Knoten heißt noch nicht, dass es dieselbe Person war.';

  @override
  String get hanokStoreSenderGloss => 'Wer das geschickt hat, weiß ich nicht.';

  @override
  String get hanokStoreMaterial2Title => 'Feldsteine in allen Größen';

  @override
  String get hanokStoreMaterial2Body =>
      'Die großen kommen an die Ecken, die kleinen in die Lücken.';

  @override
  String get hanokStoreResult2Title => 'Eine Stufe über dem Boden';

  @override
  String get hanokStoreResult2Body =>
      'Auf dem niedrigen Sockel zieht weniger Feuchtigkeit von unten hoch.';

  @override
  String get hanokStoreResult2Gloss => 'Feldstein';

  @override
  String get hanokStoreMaterial3Title => 'Zehn Stützen';

  @override
  String get hanokStoreMaterial3Body =>
      'Fünf kommen nach vorn, fünf nach hinten.';

  @override
  String get hanokStoreResult3Title => 'Jetzt siehst du die Felder';

  @override
  String get hanokStoreResult3Body =>
      'Zähl die Abstände zwischen den Stützen. Es sind vier.';

  @override
  String get hanokStoreResult3Gloss => 'Stütze';

  @override
  String get hanokStoreMaterial4Title => 'Holz für Balken und Pfetten';

  @override
  String get hanokStoreMaterial4Body =>
      'Die Balken sind leicht gebogen, so wie der Baum gewachsen ist.';

  @override
  String get hanokStoreResult4Title => 'Das Gerüst steht';

  @override
  String get hanokStoreResult4Body =>
      'Die Balken verbinden vorn und hinten, die Pfetten laufen längs.';

  @override
  String get hanokStoreResult4Gloss => 'Balken';

  @override
  String get hanokStoreMaterial5Title => 'Rundhölzer für die Sparren';

  @override
  String get hanokStoreMaterial5Body =>
      'Sie laufen vom First schräg nach vorn und nach hinten.';

  @override
  String get hanokStoreResult5Title => 'Nur zwei Dachflächen';

  @override
  String get hanokStoreResult5Body =>
      'Anders als beim Haupthaus fällt das Dach an den Seiten nicht ab.';

  @override
  String get hanokStoreResult5Gloss => 'Satteldach';

  @override
  String get hanokStoreMaterial6Title => 'Bretter fürs Dach';

  @override
  String get hanokStoreMaterial6Body => 'Sie decken die Sparren lückenlos ab.';

  @override
  String get hanokStoreResult6Title => 'Drinnen wird es kühl';

  @override
  String get hanokStoreResult6Body =>
      'Unter den Brettern liegt jetzt Schatten.';

  @override
  String get hanokStoreResult6Gloss => 'Dach';

  @override
  String get hanokStoreSeedsTitle => 'Jeden Frühling';

  @override
  String get hanokStoreSeedsBody =>
      'Nachdem Yeoni fort war, kam ein paarmal eine kurze Nachricht: Es geht ihr gut.';

  @override
  String get hanokStoreSeedsButton => 'Hören, was dann kam';

  @override
  String get hanokStoreSeedsGloss => 'Am Anfang kamen noch Nachrichten.';

  @override
  String get hanokStoreSpringBody =>
      'Jeden Frühling legte jemand sie vors Tor. Wer, weiß auch Dokkaebi nicht.';

  @override
  String get hanokStoreSpringGloss => 'Danach kamen nur noch Blumensamen.';

  @override
  String get hanokStoreMaterial7Title => 'Zwei Arten Ziegel';

  @override
  String get hanokStoreMaterial7Body =>
      'Die breiten bilden Rinnen, die runden decken die Fugen ab.';

  @override
  String get hanokStoreResult7Title => 'Jetzt darf es regnen';

  @override
  String get hanokStoreResult7Body =>
      'Das Wasser läuft in den Rinnen nach vorn und nach hinten ab.';

  @override
  String get hanokStoreResult7Gloss => 'Ziegelrinne';

  @override
  String get hanokStoreMaterial8Title => 'Erde für den Boden';

  @override
  String get hanokStoreMaterial8Body =>
      'Misch sie mit Kalk und Sand und stampf alles Schicht für Schicht fest.';

  @override
  String get hanokStoreResult8Title => 'Fest gestampft';

  @override
  String get hanokStoreResult8Body =>
      'Hier gibt es weder Bodenheizung noch Dielen. Der Kalk macht die Erde hell und fest.';

  @override
  String get hanokStoreResult8Gloss => 'Boden aus Erde';

  @override
  String get hanokStoreMaterial9Title => 'Bretter für die Wände';

  @override
  String get hanokStoreMaterial9Body =>
      'Unten kommen Bretter hin, oben Lehm. Auch innen wird in der Mitte abgeteilt.';

  @override
  String get hanokStoreResult9Title => 'Innen sind es zwei Räume';

  @override
  String get hanokStoreResult9Body => 'Nur drei Türöffnungen sind noch frei.';

  @override
  String get hanokStoreResult9Gloss => 'Bretterwand';

  @override
  String get hanokStoreMaterial10Title => 'Türen aus Brettern';

  @override
  String get hanokStoreMaterial10Body =>
      'Häng drei Paare ein. In die Seitenwände kommen kleine Fenster.';

  @override
  String get hanokStoreResult10Title => 'Alle drei Türen sind zu';

  @override
  String get hanokStoreResult10Body =>
      'Durch die kleinen Fenster kommt trotzdem Luft hinein.';

  @override
  String get hanokStoreResult10Gloss => 'Brettertür';

  @override
  String get hanokStoreMaterial11Title => 'Säcke aus Stroh und ein Tontopf';

  @override
  String get hanokStoreMaterial11Body =>
      'Leg Hölzer unter. Die Säcke sollen nicht direkt auf der Erde liegen.';

  @override
  String get hanokStoreResult11Title => 'Dein Speicher ist fertig';

  @override
  String get hanokStoreResult11Body =>
      'Eine Tür steht offen. Drinnen siehst du die Säcke aus Stroh.';

  @override
  String get hanokStoreResult11Gloss => 'Speicher des Haupthauses';

  @override
  String get hanokStoreBloomTitle => 'Bis die Blumen blühen';

  @override
  String get hanokStoreBloomBody =>
      'Dokkaebi ist schwach geworden und sät Blumen im verfallenen Hof. Erzähl der Reihe nach.';

  @override
  String get hanokStoreBloomButton => 'Weitererzählen';

  @override
  String get hanokStoreBloomGloss =>
      'Erst hat er die Samen gesät, dann hat er sie gegossen.';

  @override
  String get hanokStoreFlowerBody =>
      'Dokkaebi murmelt: „Wenn sie blühen, sieht es hier wenigstens ein bisschen schöner aus.“';

  @override
  String get hanokStoreFlowerGloss =>
      'Kaum war es Frühling, blühten die Blumen.';

  @override
  String get hanokStoreWonderTitle => '„Erst dachte ich, es wäre Yeoni“';

  @override
  String get hanokStoreWonderBody =>
      'Dokkaebi lief hinaus und rief: „Wer ist da?“ Aber niemand konnte ihn sehen oder hören.';

  @override
  String get hanokStoreNextTitle => 'Ein Speicher, der auf den Frühling wartet';

  @override
  String get hanokStoreNextBody =>
      'Als Nächstes: 북측 측간, das kleine Toilettenhäuschen beim Innenhof.';

  @override
  String get hanokStoreKnotGo => 'Den Knoten ansehen';

  @override
  String get hanokStoreSeedsGo => 'Die Erinnerung ansehen';

  @override
  String get hanokStoreBloomGo => 'Der Erinnerung zuhören';

  @override
  String get hanokBuildLine72 =>
      'Nach dieser Einheit steckst du ab, wo der zweite Speicher hinkommt.';

  @override
  String get hanokBuildLine73 =>
      'Nach dieser Einheit legst du den steinernen Sockel des zweiten Speichers.';

  @override
  String get hanokBuildLine74 =>
      'Nach dieser Einheit stellst du die Stützen des zweiten Speichers auf.';

  @override
  String get hanokBuildLine75 =>
      'Nach dieser Einheit legst du Balken und Pfetten auf den zweiten Speicher.';

  @override
  String get hanokBuildLine76 =>
      'Nach dieser Einheit bringst du die Dachsparren am zweiten Speicher an.';

  @override
  String get hanokBuildLine77 =>
      'Nach dieser Einheit deckst du die Sparren am zweiten Speicher mit Brettern ab.';

  @override
  String get hanokBuildLine78 =>
      'Nach dieser Einheit deckst du den zweiten Speicher mit Ziegeln.';

  @override
  String get hanokBuildLine79 =>
      'Nach dieser Einheit stampfst du den Boden des zweiten Speichers fest.';

  @override
  String get hanokBuildLine80 =>
      'Nach dieser Einheit bekommt der zweite Speicher seine Wände.';

  @override
  String get hanokBuildLine81 =>
      'Nach dieser Einheit hängst du die Türen am zweiten Speicher ein.';

  @override
  String get hanokBuildLine82 =>
      'Nach dieser Einheit stellst du den zweiten Speicher fertig.';
}
