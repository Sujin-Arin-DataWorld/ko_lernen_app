// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppL10nEn extends AppL10n {
  AppL10nEn([String locale = 'en']) : super(locale);

  @override
  String get spielprofilAllowLookup => 'Let people find me by my phone number';

  @override
  String get spielprofilLookupDescription =>
      'People who have saved your number can find you when they sync their contacts.';

  @override
  String get spielprofilNoContactMatches => 'No matching contacts found.';

  @override
  String get spielprofilContactsUnavailable =>
      'Contact discovery is currently unavailable.';

  @override
  String get spielprofilRetryContacts => 'Try again';

  @override
  String get spielprofilFacebookUnavailable =>
      'Facebook sign-in is currently unavailable. Choose another sign-in method or continue as a guest.';

  @override
  String get spielprofilTitleSelect => 'Who would you like to be?';

  @override
  String get spielprofilBodySelect =>
      'Choose a character that feels right for you.';

  @override
  String get spielprofilMore => 'Discover more';

  @override
  String get spielprofilFirstChoice => 'Back to the first selection';

  @override
  String get spielprofilChoose => 'That\'s me';

  @override
  String get spielprofilAlready => 'Already have an account?';

  @override
  String get spielprofilLogin => 'Sign in';

  @override
  String get spielprofilTitleProfile => 'What should we call you?';

  @override
  String get spielprofilName => 'Your game name';

  @override
  String get spielprofilAge => 'Your age';

  @override
  String get spielprofilYears => 'years';

  @override
  String get spielprofilLegalIntro =>
      'By registering with Hangul Sori, you agree to the';

  @override
  String get spielprofilTerms => 'Terms of Use';

  @override
  String get spielprofilLegalAnd => 'and the';

  @override
  String get spielprofilPrivacy => 'Privacy Policy';

  @override
  String get spielprofilLegalEnd => '.';

  @override
  String get spielprofilNext => 'Continue';

  @override
  String get spielprofilTitleAccount => 'How would you like to start?';

  @override
  String get spielprofilBodyAccount =>
      'With an account, you can keep learning across devices.';

  @override
  String get spielprofilGoogle => 'Register with Google';

  @override
  String get spielprofilFacebook => 'Register with Facebook';

  @override
  String get spielprofilApple => 'Register with Apple';

  @override
  String get spielprofilGuest => 'Continue as a guest';

  @override
  String get spielprofilTitleContacts => 'Learn Korean together';

  @override
  String get spielprofilBodyContacts =>
      'Find friends in your contacts who already learn with Hangul Sori.';

  @override
  String get spielprofilContacts => 'Sync contacts';

  @override
  String get spielprofilSkipContacts => 'Continue without syncing';

  @override
  String get spielprofilTitlePhone => 'What\'s your mobile number?';

  @override
  String get spielprofilBodyPhone =>
      'We\'ll send you a six-digit code by text message.';

  @override
  String get spielprofilPhone => 'Mobile number';

  @override
  String get spielprofilCountry => 'Country calling code';

  @override
  String get spielprofilSend => 'Request SMS code';

  @override
  String get spielprofilTitleCode => 'What\'s your code?';

  @override
  String get spielprofilBodyCode =>
      'Enter the six digits from the text message.';

  @override
  String get spielprofilCode => 'SMS code';

  @override
  String get spielprofilVerify => 'Confirm code';

  @override
  String get spielprofilResend => 'Resend code';

  @override
  String get spielprofilChangeNumber => 'Change number';

  @override
  String get spielprofilBadName => 'Enter your game name.';

  @override
  String get spielprofilBadAge => 'Enter an age between 1 and 120.';

  @override
  String get spielprofilBadCountry =>
      'Enter a valid country calling code, for example +49.';

  @override
  String get spielprofilBadPhone =>
      'Check your mobile number and country calling code.';

  @override
  String get spielprofilBadCode =>
      'Enter all six digits from the text message.';

  @override
  String get spielprofilServiceError =>
      'Something went wrong. Please try again.';

  @override
  String get spielprofilSmsFailed =>
      'We couldn\'t send the code. Check your number and try again.';

  @override
  String get spielprofilCodeFailed =>
      'We couldn\'t verify the code. Check the digits or request a new code.';

  @override
  String get spielprofilSmsSent => 'A new code has been requested.';

  @override
  String get spielprofilSaveError =>
      'Your profile couldn\'t be saved. Please try again.';

  @override
  String get spielprofilLoginGoogle => 'Sign in with Google';

  @override
  String get spielprofilLoginApple => 'Sign in with Apple';

  @override
  String get spielprofilLoginFacebook => 'Sign in with Facebook';

  @override
  String get spielprofilCharacter => 'Character';

  @override
  String get hanokTeaserTitle => 'A courtyard awaits you.';

  @override
  String get hanokTeaserBody =>
      'Your Hanok will open later. In the meantime, keep learning Korean.';

  @override
  String get hanokTeaserContinue => 'Keep learning';

  @override
  String get settingsHaptics => 'Touch feedback';

  @override
  String get settingsHapticsDesc =>
      'Gentle pulses for choices, correct answers and retries. Independent of sound.';

  @override
  String get settingsReducedMotion => 'Reduce movement';

  @override
  String get settingsReducedMotionDesc =>
      'Keep feedback visible with fewer moving effects. Your device setting is also respected.';

  @override
  String get yeopjeonTitle => 'My yeopjeon';

  @override
  String yeopjeonBalance(int count) {
    return '$count yeopjeon';
  }

  @override
  String yeopjeonEarned(int count) {
    return '+$count yeopjeon earned!';
  }

  @override
  String get yeopjeonIntro =>
      'Learn Korean, collect yeopjeon and build your hanok.';

  @override
  String yeopjeonBuild(int cost) {
    return 'Build next stage · $cost yeopjeon';
  }

  @override
  String yeopjeonProgress(int owned, int eligible) {
    return 'Built $owned / $eligible unlocked stages';
  }

  @override
  String get yeopjeonNeedLearning =>
      'Complete a learning path unit to unlock the next construction stage.';

  @override
  String yeopjeonNeedCoins(int count) {
    return '$count more yeopjeon to build. Continue learning!';
  }

  @override
  String get yeopjeonBuilt => 'A new part of your hanok is ready!';

  @override
  String get yeopjeonSaveFailed =>
      'Could not confirm this transaction. Retry to check your saved balance.';

  @override
  String get yeopjeonRules =>
      'First completed lesson of the day: 20 yeopjeon. A second different lesson: 10. New construction unlocks also bring building funds. Repeating a completed lesson does not pay again.';

  @override
  String get yeopjeonSarangchae => 'Sarangchae';

  @override
  String get yeopjeonB2 => 'Inner estate';

  @override
  String yeopjeonConstructionGoal(int cost) {
    return 'Next construction stage: $cost yeopjeon';
  }

  @override
  String get packCompletionRetired =>
      'This result is no longer active. Return to your vocabulary packs.';

  @override
  String get packCompletionPending =>
      'Your pack result is still being saved. You can retry saving it.';

  @override
  String get packCompletionSaved => 'Your pack result is saved.';

  @override
  String get packCompletionView => 'View result';

  @override
  String get srsRecoveryPending =>
      'Your last review is still being saved. Review progress will stay paused until it is recovered.';

  @override
  String get srsRecoveryBlocked =>
      'Your last review could not be recovered yet. Finish any pending account recovery, then try again.';

  @override
  String get srsRecoveryRetry => 'Retry saving review';

  @override
  String get learningPhasesTitle => '30 learning phases';

  @override
  String get learningPhasePracticeTitle =>
      'Free practice: related conversations';

  @override
  String get learningPhasePracticeScope =>
      'These conversations practise related topics and continue to use the existing mission checks. Assessments from available phase tasks are recorded separately.';

  @override
  String get learningPhaseImagePreparing => 'Image in preparation';

  @override
  String get accountAdditionalProviderTitle => 'Connect another sign-in method';

  @override
  String get accountAdditionalProviderConsent =>
      'First, verify your current account. Then Google or Apple will be connected to that same account. If Apple hides your email address, you also consent to associating your Apple identity with this account’s data. Your learning progress stays here.';

  @override
  String get accountProviderCollisionTitle =>
      'Already connected to another account';

  @override
  String get accountProviderCollisionBody =>
      'This sign-in method belongs to another account. Your current account and learning progress have not been replaced. Use a different sign-in method.';

  @override
  String get accountAppleConfigurationBody =>
      'Apple sign-in has not been configured in this app version yet. Use your current sign-in method for now or contact support.';

  @override
  String streakDisplay(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get streakDialogTitle => 'Keep your streak alive';

  @override
  String get streakDialogSubtitle => 'Learn every day and build your streak.';

  @override
  String get streakDialogEarned => 'Streaks unlock rewards';

  @override
  String streakDialogCurrent(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Current streak: $_temp0';
  }

  @override
  String streakDialogLastActivity(Object time) {
    return 'Last activity: $time';
  }

  @override
  String get streakDialogLearnNow => 'Learn now';

  @override
  String get characterSelectionTitle => 'Who\'s your study buddy?';

  @override
  String get companionNoneName => 'No learning companion';

  @override
  String get companionNoneDescription =>
      'You can choose Taego or Joy at any time later.';

  @override
  String get companionNeutralThinking => 'Preparing the next round…';

  @override
  String get homeMagpieBubbleStart => 'Let\'s take it one character at a time.';

  @override
  String get homeMagpieBubbleResume =>
      'Good to see you. Shall we review a little first?';

  @override
  String get homeLearnNowCtaMagpie => 'Continue calmly';

  @override
  String get homeFirstWeekTitle => 'Your first week';

  @override
  String get characterNameTiger => '태고';

  @override
  String get characterRomanTiger => 'Taego';

  @override
  String get characterTraitTiger => 'Reliable & brave';

  @override
  String get characterDescTiger =>
      'In Korean folk art, the tiger is the lord of the mountains. Taego is calm and steadfast. He stays by your side when learning gets difficult.';

  @override
  String get characterNameMagpie => '조이';

  @override
  String get characterRomanMagpie => 'Joy';

  @override
  String get characterTraitMagpie => 'Cheerful & lively';

  @override
  String get characterDescMagpie =>
      'In Korea, the magpie is a bird of good luck that brings happy news. Joy celebrates your progress and keeps lessons light.';

  @override
  String get characterSelectedTiger => 'You chose Taego.';

  @override
  String get characterSelectedMagpie => 'You chose Joy.';

  @override
  String get characterSelectionHint => 'Tap your study buddy';

  @override
  String get reviewTitle => 'Today\'s review';

  @override
  String get reviewEmptyTitle => 'All done!';

  @override
  String get reviewEmptyBody =>
      'No cards are due today. Play a game or learn a new pack. Those words will return here for review.';

  @override
  String get reviewDoneTitle => 'Nice work!';

  @override
  String get reviewDoneBody => 'You\'ve reviewed your due cards.';

  @override
  String get reviewBonusLabel => 'Phrase of the day';

  @override
  String get reviewHubTitle => 'Review';

  @override
  String get reviewArchiveTab => 'By topic';

  @override
  String reviewSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String reviewSelectedTopic(String topic) {
    return 'Selection: $topic';
  }

  @override
  String get reviewByDay => 'Find by study day';

  @override
  String get reviewArchiveTitle => 'Your learning archive';

  @override
  String get reviewArchiveSubtitle => 'Learned words by level and topic';

  @override
  String get reviewSelectAll => 'Select all';

  @override
  String get reviewClearSelection => 'Clear selection';

  @override
  String get reviewSelectHint => 'Choose words to review.';

  @override
  String get reviewSearchHint => 'Search words or topics';

  @override
  String get reviewOwnWords => 'My words & books';

  @override
  String get reviewArchiveEmpty => 'There are no learned words here yet.';

  @override
  String get reviewLoadError => 'The words could not be loaded.';

  @override
  String get reviewRetry => 'Try again';

  @override
  String get reviewNoTopic => 'More words';

  @override
  String get reviewPlayAudio => 'Play pronunciation';

  @override
  String get reviewHubTodayHeadline => 'Learned today';

  @override
  String get reviewHubEmptyToday =>
      'Nothing learned yet today. Start a lesson.';

  @override
  String get reviewHubCalendarTooltip => 'Calendar';

  @override
  String reviewHubDeckLabel(int words) {
    String _temp0 = intl.Intl.pluralLogic(
      words,
      locale: localeName,
      other: '$words words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String get homeReviewTitle => 'Today\'s review';

  @override
  String homeReviewDue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n words due',
      one: '1 word due',
    );
    return '$_temp0';
  }

  @override
  String get homeReviewDone => 'All reviewed today';

  @override
  String get settingsNotifSection => 'Reminder';

  @override
  String get settingsNotifTitle => 'Daily reminder';

  @override
  String get settingsNotifSubtitle => 'Taego reminds you to study';

  @override
  String get settingsNotifTime => 'Time';

  @override
  String get settingsNotifDenied =>
      'Notifications are disabled. Enable them in system settings.';

  @override
  String get notificationTitle => 'Hangul Sori';

  @override
  String get notificationBody =>
      'Taego is ready when you are. Time for Korean! 🐯';

  @override
  String get homeCourseDesc => 'Built around your weak spots and interests';

  @override
  String get settingsInterestsTitle => 'Interests';

  @override
  String get settingsInterestsSubtitle => 'Topics for your learning path';

  @override
  String get interestsSheetTitle => 'What are you into?';

  @override
  String get interestEveryday => 'Everyday';

  @override
  String get interestFoodShopping => 'Food & shopping';

  @override
  String get interestWorkStudy => 'Work & study';

  @override
  String get interestTravel => 'Travel & transport';

  @override
  String get interestFeelingsPeople => 'Feelings & people';

  @override
  String get interestHealthBody => 'Health & body';

  @override
  String get smalltalkTitle => 'Small talk';

  @override
  String get smalltalkEmpty => 'No phrases for this selection.';

  @override
  String get smalltalkReply => 'Sample answer';

  @override
  String get smalltalkPickCategory => 'Choose a topic';

  @override
  String get homeSmalltalkCardTitle => 'Small talk';

  @override
  String get homeSmalltalkCardDesc => 'Conversation starters by topic';

  @override
  String get appTitle => 'Learn Korean';

  @override
  String get welcomeMsg => 'Hi! You\'ve got this today 💪';

  @override
  String get footerCheer => 'Keep going. You\'ve got this. 🌟';

  @override
  String get sectionModules => 'Modules';

  @override
  String get sectionGames => 'Games';

  @override
  String get sectionStats => 'Statistics';

  @override
  String get moduleHangulTitle => 'Hangul';

  @override
  String get moduleHangulDesc => '14 consonants + 10 vowels';

  @override
  String get moduleVocabTitle => 'Vocabulary';

  @override
  String get moduleVocabDesc => '1,188 cards · A1 → C2 · TTS';

  @override
  String get moduleGrammarTitle => 'Grammar';

  @override
  String get moduleGrammarDesc => '176 patterns · A1 → C2';

  @override
  String get moduleListenTitle => 'Listening';

  @override
  String get moduleListenDesc => 'Hear and understand sentences';

  @override
  String get gameChosungTitle => 'First-sound quiz';

  @override
  String get gameChosungDesc => 'Guess the word from its initial consonants';

  @override
  String get gameWordleTitle => 'Syllable puzzle';

  @override
  String get gameWordleDesc => '2-3 syllables · 6 tries';

  @override
  String get navVocab => 'Vocab';

  @override
  String get navGrammar => 'Grammar';

  @override
  String get navListen => 'Listening';

  @override
  String get navHangul => 'Hangul';

  @override
  String get navChosung => 'First-sound quiz';

  @override
  String get navWordle => 'Syllable puzzle';

  @override
  String get navSettings => 'Settings';

  @override
  String get navStats => 'Stats';

  @override
  String get btnHoeren => 'Listen';

  @override
  String get btnSkip => 'Skip';

  @override
  String get btnSubmit => 'Check';

  @override
  String get btnNext => 'Next';

  @override
  String get btnPrev => 'Back';

  @override
  String get legacyVocabPrevious => 'Previous card';

  @override
  String get btnRandom => 'Random';

  @override
  String get btnGewusst => 'Got it!';

  @override
  String get btnNichtGewusst => 'Didn\'t know';

  @override
  String get btnNewGame => 'New game';

  @override
  String get btnConfirm => 'OK';

  @override
  String get btnCancel => 'Cancel';

  @override
  String get btnRetry => 'Try again';

  @override
  String get choiceSaveConfirmationFailed =>
      'We couldn’t confirm that your choice was saved. Please try again.';

  @override
  String get btnClose => 'Close';

  @override
  String get btnApply => 'Apply';

  @override
  String get btnPlay => 'Practice';

  @override
  String get btnDelete => 'Delete';

  @override
  String get gameLoading => 'Preparing game…';

  @override
  String gameRoundProgress(int current, int total) {
    return 'Round $current of $total';
  }

  @override
  String get bookshelfTitle => 'My bookshelf';

  @override
  String get bookshelfAddPage => 'Add page';

  @override
  String get bookshelfEmptyTitle => 'No pages yet';

  @override
  String get bookshelfEmptyBody =>
      'Snap your first textbook page. Detected words will appear here.';

  @override
  String get bookshelfEmptyCta => 'Snap a page';

  @override
  String get bookshelfEmptyPreview => 'Empty page';

  @override
  String get bookshelfSectionPages => 'Pages';

  @override
  String get bookshelfSectionCustomPacks => 'Custom packs';

  @override
  String bookshelfTileMeta(int words, int grammar, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      words,
      locale: localeName,
      other: '$words words',
      one: '1 word',
    );
    return '$_temp0 · $grammar grammar · $date';
  }

  @override
  String bookshelfPackMeta(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String bookshelfPackLearnedMeta(int learned, int total) {
    return '$learned of $total learned';
  }

  @override
  String get bookshelfPageTitle => 'Page';

  @override
  String get bookshelfPageNotFoundTitle => 'Page not found';

  @override
  String get bookshelfPageNotFoundBody => 'It may have been deleted.';

  @override
  String get bookshelfCreatePackCta => 'Create a custom pack from this page';

  @override
  String get bookshelfCreatePackTitle => 'New custom pack';

  @override
  String get bookshelfCreatePackName => 'Name';

  @override
  String bookshelfDefaultPackName(Object date) {
    return 'Pack $date';
  }

  @override
  String get bookshelfCreatePackSaved => 'Pack saved.';

  @override
  String get bookshelfDeletePageTitle => 'Delete page?';

  @override
  String get bookshelfDeletePageBody => 'The page will be permanently removed.';

  @override
  String get bookshelfDeletePackTitle => 'Delete pack?';

  @override
  String bookshelfDeletePackBody(Object name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get customPackPlayTitle => 'Custom pack practice';

  @override
  String get customPackNotFoundTitle => 'Pack not found';

  @override
  String get customPackNotFoundBody => 'It may have been deleted.';

  @override
  String get customPackEmptyTitle => 'Pack is empty';

  @override
  String get customPackEmptyBody => 'This pack has no words yet.';

  @override
  String get customPackResultTitle => 'Done';

  @override
  String get customPackResultDone => 'All cards done!';

  @override
  String customPackResultStats(int learned, int total) {
    return '$learned of $total marked as known';
  }

  @override
  String get customPackResultAgain => 'Go again';

  @override
  String get customPackResultBack => 'Back to bookshelf';

  @override
  String get homeBookCardTitle => 'Book page';

  @override
  String get homeBookCardDesc => 'Snap → words & grammar';

  @override
  String get homeBookshelfCardTitle => 'My bookshelf';

  @override
  String get homeBookshelfCardDesc => 'Saved pages & custom packs';

  @override
  String get homeQuestsCardTitle => 'Quests';

  @override
  String get homeQuestsCardDesc => 'Unlock more hanok decorations';

  @override
  String get settingsBookEndpointSection => 'Cloud analysis endpoint';

  @override
  String get settingsBookEndpointHint =>
      'Cloud Function URL (DeepL + OKT). Empty = offline grammar only.';

  @override
  String get settingsBookEndpointSave => 'Save';

  @override
  String get settingsBookEndpointSaved => 'Endpoint saved.';

  @override
  String get filterTitle => 'Filter';

  @override
  String get filterLevel => 'Level';

  @override
  String get filterTheme => 'Topic';

  @override
  String get filterType => 'Type';

  @override
  String get filterDifficulty => 'Difficulty';

  @override
  String get filterDirection => 'Front shows';

  @override
  String get filterAll => 'All';

  @override
  String get filterDirKoDe => '🇰🇷 Korean → 🇩🇪 German';

  @override
  String get filterDirDeKo => '🇩🇪 German → 🇰🇷 Korean';

  @override
  String get emptyVocab =>
      'No words match this filter.\nAdjust your selection.';

  @override
  String get emptyGrammar => 'No patterns match this filter.';

  @override
  String get loadingVocab => 'Loading vocabulary…';

  @override
  String get loadingGrammar => 'Loading grammar…';

  @override
  String get hintTapToFlip => 'Tap to flip';

  @override
  String get hintTapForExplanation => 'Tap for explanation';

  @override
  String get chosungQuestion => 'Which word?';

  @override
  String get chosungInputHint => 'Type in Korean…';

  @override
  String get chosungShowHint => 'Listen (hint)';

  @override
  String get chosungCorrect => '✓ Correct!';

  @override
  String get chosungAnswer => 'Answer';

  @override
  String get chosungEmptyBody =>
      'No suitable words are ready for this learning level yet.';

  @override
  String get chosungBackspace => 'Delete last character';

  @override
  String chosungCorrectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count correct answers',
      one: '1 correct answer',
    );
    return '$_temp0';
  }

  @override
  String chosungWrongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wrong answers',
      one: '1 wrong answer',
    );
    return '$_temp0';
  }

  @override
  String get chosungPadHiddenNote =>
      'From B1 onwards, there is no key helper. Type the word with your Korean keyboard.';

  @override
  String get wordleHowTitle => 'How to play';

  @override
  String get wordleHowIntro =>
      'Guess the Korean word in 6 tries. The colors give clues.';

  @override
  String get wordleHowExact => 'Exact';

  @override
  String get wordleHowExactDesc => 'Letter in the right position';

  @override
  String get wordleHowWrong => 'Wrong spot';

  @override
  String get wordleHowWrongDesc => 'Letter is in the word, but not here';

  @override
  String get wordleHowAbsent => 'Not in word';

  @override
  String get wordleHowAbsentDesc => 'Letter is not in the word';

  @override
  String get wordleHowOutro =>
      'A new word every day.\nUse shuffle for a random one.';

  @override
  String wordleErrorLength(int n) {
    return 'Please enter $n syllables';
  }

  @override
  String get wordleErrorHangul => 'Hangul only, please';

  @override
  String get wordleResultWin => 'You got it!';

  @override
  String get wordleResultLose => '😢 Out of tries';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'System language';

  @override
  String get settingsLanguageDe => 'Deutsch';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsTtsRate => 'Speech speed';

  @override
  String get ttsSpeedLabel => 'Speed';

  @override
  String ttsSpeedChip(String speed) {
    return '$speed×';
  }

  @override
  String get ttsSpeedSheetTitle => 'Speech speed';

  @override
  String get settingsSoundSection => 'Sound';

  @override
  String get settingsSoundMaster => 'Sound';

  @override
  String get settingsSoundMasterDesc => 'Turns all app sounds on or off';

  @override
  String get settingsSoundMasterVolume => 'Overall volume';

  @override
  String get settingsSoundGame => 'Game feedback';

  @override
  String get settingsSoundGameDesc => 'Correct, wrong, combo, level-up';

  @override
  String get settingsSoundCompanion => 'Study buddies';

  @override
  String get settingsSoundCompanionDesc =>
      'Tiger and magpie: greetings and cheers';

  @override
  String get settingsSoundAmbience => 'Background ambience';

  @override
  String get settingsSoundAmbienceDesc =>
      'Quiet Hanok atmosphere on some screens';

  @override
  String get settingsSoundCinematic => 'Intro on launch';

  @override
  String get settingsSoundCinematicDesc =>
      'The sound of the gate when the app opens';

  @override
  String get settingsSoundSpeech => 'Korean pronunciation';

  @override
  String get settingsSoundSpeechDesc => 'Reads Korean words aloud';

  @override
  String get settingsSoundSpeechWarn =>
      'Without this sound you won\'t hear any pronunciation';

  @override
  String get settingsSoundDuck => 'Quieter during pronunciation';

  @override
  String get settingsSoundDuckDesc =>
      'Background sounds get quieter while Korean is being read';

  @override
  String get settingsSoundRespectSilent => 'Respect silent mode';

  @override
  String get settingsSoundRespectSilentDesc =>
      'No sound while the device is muted';

  @override
  String get settingsReset => 'Reset all data';

  @override
  String get settingsResetConfirm =>
      'Really delete all learning progress? This cannot be undone.';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsOriginStoryTitle => 'Why Hangul Sori began';

  @override
  String get settingsOriginStorySubtitle => 'The idea behind the app';

  @override
  String get settingsOriginStoryBody =>
      'Founder Sujin Park created Hangul Sori around one practical promise: Korean study should connect sound, writing, real-life situations and the books you already use. The app brings those pieces into one learning path, from Hangul basics to level-based scenarios, pronunciation practice and review.';

  @override
  String get settingsOriginStoryFounder =>
      'Sujin Park · Founder of Hangul Sori';

  @override
  String settingsVersion(Object v) {
    return 'Version $v';
  }

  @override
  String get settingsVersionCopied => 'Version info copied';

  @override
  String get settingsPrivacyTitle => 'Privacy Policy';

  @override
  String get settingsUpdateTitle => 'Check for updates';

  @override
  String get settingsUpdateSubtitle =>
      'Get the newest version from Google Play';

  @override
  String get settingsUpdateChecking => 'Checking';

  @override
  String get settingsUpdateUpToDate => 'You already have the newest version.';

  @override
  String settingsUpdateAvailable(Object v) {
    return 'New version $v is here.';
  }

  @override
  String get settingsUpdateDialogTitle => 'Update available';

  @override
  String settingsUpdateDialogBody(Object v) {
    return 'Version $v will now be downloaded and installed through Google Play.';
  }

  @override
  String get settingsUpdateStart => 'Update now';

  @override
  String get settingsUpdateLater => 'Later';

  @override
  String get settingsUpdateDeclined => 'Update cancelled.';

  @override
  String get settingsUpdateFailed =>
      'The update did not work. Continue in the Play Store.';

  @override
  String get settingsUpdateUnavailable =>
      'Cannot check here. Look in the Play Store.';

  @override
  String get settingsPrivacySubtitle => 'Open privacy policy';

  @override
  String settingsPrivacyCopied(Object url) {
    return 'Link copied: $url';
  }

  @override
  String get settingsPrivacySection => 'Privacy';

  @override
  String get settingsAnalyticsTitle => 'Usage statistics';

  @override
  String get settingsAnalyticsDesc =>
      'Share anonymous app usage (Firebase Analytics)';

  @override
  String get settingsCrashTitle => 'Crash reports';

  @override
  String get settingsCrashDesc => 'Helps us fix bugs faster (Crashlytics)';

  @override
  String get settingsTermsTitle => 'Terms of Service';

  @override
  String get settingsImpressumTitle => 'Legal Notice (Impressum)';

  @override
  String get settingsLicensesTitle => 'Open-source licenses';

  @override
  String get settingsLicensesSubtitle => 'Bundled libraries';

  @override
  String get aiVoiceNoticeTitle => 'AI Voice';

  @override
  String get aiVoiceNoticeBody =>
      'The Korean voices in Hangul Sori are generated with Google Cloud Text-to-Speech (Chirp 3 HD). They are not recordings of a real speaker. Pronunciation and intonation may differ from natural speech.';

  @override
  String get aiVoiceNoticeFirstPlay => 'This voice is AI-generated.';

  @override
  String get settingsDataSourcesTitle => 'Data sources';

  @override
  String get settingsDataSourcesSubtitle =>
      'Dictionaries, frequency lists, translations';

  @override
  String get settingsDataSourcesIntro =>
      'This app\'s content is built on publicly available language data. Each source is listed below with its license and attribution.';

  @override
  String get settingsDataLicenseNote => 'CC BY-SA 2.0 KR Notice';

  @override
  String get settingsDataLicenseBody =>
      'Korean dictionary data (definitions, translations) is sourced from 우리말샘 (National Institute of Korean Language) under CC BY-SA 2.0 KR. Derivative content (such as the JSON files bundled with this app) is shared under the same license.';

  @override
  String get settingsKoglNote => 'KOGL Type 1 notice';

  @override
  String get settingsKoglBody =>
      'The A1 to C2 grading of the learning content relies on the vocabulary and grammar lists of the National Institute of Korean Language (2017 and 2023) and on textbooks and word lists from the King Sejong Institute Foundation. These works are provided under the Korea Open Government License Type 1 (attribution). The learning sentences in this app are original writing; where original text is reused, the source is noted with that content.';

  @override
  String get settingsDataSourcesSectionOpen => 'Open data & licences';

  @override
  String get settingsDataSourcesSectionKogl => 'Public data (KOGL Type 1)';

  @override
  String get settingsDataSourceRoleUrimalsaem =>
      'Korean definitions, English translations, vocabulary';

  @override
  String get settingsDataSourceRoleOpenKoreanText =>
      'Verified Korean noun dictionary (~140k entries)';

  @override
  String get settingsDataSourceRoleFrequencyWords =>
      'Korean word frequency ranking (OpenSubtitles)';

  @override
  String get settingsDataSourceRoleDeepL => 'Korean → German translation';

  @override
  String get settingsDataSourceLicenseDeepL =>
      'Translation output: factual data, attribution voluntary';

  @override
  String get settingsDataSourceRoleNikl2017 =>
      'Vocabulary (10,635) and grammar (336) grade lists: primary reference for A1 to C2 level grading';

  @override
  String get settingsDataSourceRoleNikl2023 =>
      'Basic vocabulary grade list (40,000 entries): fallback reference for level grading';

  @override
  String get settingsDataSourceRoleSejongConversation =>
      'Topic, grammar and vocabulary scope of the A1 units (seed only; every sentence in this app is original writing)';

  @override
  String get settingsDataSourceRoleSejongCulture =>
      'Culture vocabulary lists used to grade culture words';

  @override
  String get statsHeader => 'Your progress';

  @override
  String get statsCardsLearned => 'Cards learned';

  @override
  String get statsAccuracy => 'Accuracy';

  @override
  String get statsStreak => 'Streak';

  @override
  String get statsBestStreak => 'Best streak';

  @override
  String get statsStreakShield => 'Streak shield';

  @override
  String get statsStreakShieldHint => 'Shields one missed day.';

  @override
  String get statsWordleWins => 'Syllable puzzle wins';

  @override
  String get statsWordleStreak => 'Syllable puzzle streak';

  @override
  String get screenVocabTitle => 'Flashcards';

  @override
  String get screenGrammarTitle => 'Grammar';

  @override
  String get screenWordleTitle => 'Syllable puzzle';

  @override
  String get silbenPlaceInstruction => 'Choose a cell · tap a syllable';

  @override
  String get silbenPoolTitle => 'Your syllables';

  @override
  String get silbenEmptyBody =>
      'No syllable puzzles are ready for your learning level yet.';

  @override
  String silbenCellPosition(int row, int column) {
    return 'Row $row, column $column';
  }

  @override
  String silbenCellMembership(String memberships) {
    return 'Words: $memberships';
  }

  @override
  String silbenCellActiveWord(String word) {
    return 'Active word: $word';
  }

  @override
  String get silbenCellOpen => 'Open';

  @override
  String get silbenCellCorrect => 'Correct';

  @override
  String get silbenCellWrong => 'Incorrect';

  @override
  String get silbenDirectionHorizontal => 'Horizontal';

  @override
  String get silbenDirectionVertical => 'Vertical';

  @override
  String get screenHangulTitle => 'Hangul';

  @override
  String get filterOpenBtn => 'Open filter';

  @override
  String get hangulTabOverview => 'Overview';

  @override
  String get hangulTabCards => 'Cards';

  @override
  String get hangulTabWrite => 'Writing';

  @override
  String get hangulSyllableTableHint =>
      'Tap a syllable to hear it. Swipe sideways for more vowels.';

  @override
  String get hangulPronounceBtn => 'Pronounce';

  @override
  String get hangulRulesBody =>
      '① Top → Bottom   ② Horizontal → Vertical   ③ Left → Right';

  @override
  String get hangulStrokeOrderTitle => '📽 Stroke order (tap to replay)';

  @override
  String get hangulTraceTitle => 'Trace with your finger';

  @override
  String get hangulClearBtn => 'Clear';

  @override
  String get hangulChipConsonants => 'Consonants';

  @override
  String get hangulChipVowels => 'Vowels';

  @override
  String get hangulChipSyllables => 'Syllables';

  @override
  String get hangulCheckModeLabel => 'Stroke check';

  @override
  String get hangulCheckModePractice => 'Free practice';

  @override
  String get hangulCheckModeExam => 'Strict';

  @override
  String get hangulCheckModePracticeHint =>
      'You get hints, but nothing is erased.';

  @override
  String get hangulCheckModeExamHint =>
      'Order and direction both have to be right.';

  @override
  String hangulStrokeProgress(int current, int total) {
    return 'Stroke $current / $total';
  }

  @override
  String hangulStrokeNextHint(int index) {
    return 'Now draw stroke $index.';
  }

  @override
  String hangulStrokeWrongOrder(int drawn, int expected) {
    return 'That is stroke $drawn. Draw stroke $expected first.';
  }

  @override
  String hangulStrokeWrongDirection(int index) {
    return 'Right line, wrong direction. Stroke $index goes the other way.';
  }

  @override
  String hangulStrokeWrongShape(int index) {
    return 'That does not match any stroke. Look at stroke $index on the left.';
  }

  @override
  String get hangulStrokeTooShort =>
      'Too short. Draw the stroke in one motion.';

  @override
  String hangulStrokeLetterDone(Object letter) {
    return '$letter is done! On to the next one.';
  }

  @override
  String get chosungModeWithVowels => 'Initial + vowel';

  @override
  String get chosungModeInitialsOnly => 'Initials only';

  @override
  String get chosungSlotVowel => 'Vowel';

  @override
  String get chosungSlotBatchim => 'Batchim';

  @override
  String get errorUnknown => 'Unknown error';

  @override
  String questTypeUnsupported(Object type) {
    return 'Quest type \"$type\" is not available yet.';
  }

  @override
  String get customPackCsvHint => '안녕하세요, hello\\n사과, apple';

  @override
  String get packStateCleared => 'cleared';

  @override
  String get packStateAvailable => 'available';

  @override
  String packSemantics(Object title, Object state, int learned, int total) {
    return 'Pack $title, $state, $learned of $total learned';
  }

  @override
  String smalltalkUseWith(Object context) {
    return 'Use with: $context';
  }

  @override
  String get smalltalkSaferAlternativeAndNext =>
      'Safer alternative and next turn';

  @override
  String get smalltalkSaferAlternative => 'Safer alternative';

  @override
  String get smalltalkNextTurn => 'Next turn';

  @override
  String get smalltalkNextPhrase => 'Next phrase';

  @override
  String get smalltalkPreviousPhrase => 'Previous phrase';

  @override
  String wordleSyllableCount(int n) {
    return '$n-syllable word · 6 tries';
  }

  @override
  String wordleMeaning(Object german) {
    return 'Meaning: $german';
  }

  @override
  String wordleAnswerLabel(Object target) {
    return 'Answer: $target';
  }

  @override
  String wordleInputHint(int n) {
    return '$n syllables…';
  }

  @override
  String get wordleLegendCorrect => 'Right spot';

  @override
  String get wordleLegendPresent => 'Wrong spot';

  @override
  String get wordleLegendAbsent => 'Not in word';

  @override
  String get wordleSubmitBtn => 'Submit';

  @override
  String get wordleNewWordBtn => 'New word';

  @override
  String get wordleHelpTooltip => 'How to play';

  @override
  String get wordleShuffleTooltip => 'New word';

  @override
  String get settingsAdsSection => 'Ads';

  @override
  String get settingsShowAds => 'Show ads';

  @override
  String get settingsShowAdsDesc => 'Helps keep the app running';

  @override
  String get placeholderComingSoon => 'Coming soon 🚧';

  @override
  String get chosungSubmitBtn => 'Confirm';

  @override
  String get chosungHintBtn => 'Hint';

  @override
  String chosungAnswerLabel(Object word) {
    return 'Answer: $word';
  }

  @override
  String get chosungRoundDoneTitle => 'Round complete!';

  @override
  String chosungRoundAccuracy(int percent) {
    return '$percent% correct';
  }

  @override
  String chosungRoundAvgTime(Object seconds) {
    return 'Avg ${seconds}s per question';
  }

  @override
  String get chosungRoundContinue => 'Keep going';

  @override
  String chosungRoundLevelUp(Object level) {
    return 'Awesome! Try level $level.';
  }

  @override
  String chosungRoundKeepLevel(Object level) {
    return 'Nice work. Stay on level $level for now.';
  }

  @override
  String chosungRoundReview(Object level) {
    return 'No worries. Give level $level another try.';
  }

  @override
  String get statsSubtitle => 'Your learning progress';

  @override
  String get statsDays => 'Days';

  @override
  String get statsThisWeek => 'This week';

  @override
  String get statsCards => 'Cards';

  @override
  String get statsPercent => 'Accuracy';

  @override
  String get statsWins => 'Wins';

  @override
  String get statsEmpty =>
      'No data yet. Start with your first practice session. 🚀';

  @override
  String get statsVokSection => 'Vocabulary';

  @override
  String get statsGamesSection => 'Games';

  @override
  String get statsStreakSection => 'Streak';

  @override
  String statsBestLabel(int n) {
    return 'Best: $n';
  }

  @override
  String get vocabModeAll => 'All';

  @override
  String get vocabModeDue => 'Due today';

  @override
  String vocabDueBadge(int n) {
    return '$n due';
  }

  @override
  String vocabTodayBadge(int newCount, int reviewCount) {
    return 'Today ($newCount new · $reviewCount review)';
  }

  @override
  String get vocabDueEmpty => 'All done for today!\nCome back tomorrow.';

  @override
  String get vocabDueEmptyAction => 'Practice anyway';

  @override
  String get vocabPacksTitle => 'Vocab packs';

  @override
  String get vocabPacksLevelMenu => 'Switch level';

  @override
  String get vocabPacksScopedHint => 'Only packs for your current mission.';

  @override
  String get vocabPacksBrowseAllCta => 'Browse all vocab packs';

  @override
  String vocabPacksProgressLabel(int cleared, int total) {
    return '$cleared/$total packs cleared';
  }

  @override
  String get vocabPacksEmptyTitle => 'No packs yet';

  @override
  String get vocabPacksEmptyBody =>
      'No vocabulary prepared for this level yet.';

  @override
  String get bookCaptureTitle => 'Snap a page';

  @override
  String get bookCaptureHero => 'Snap a textbook page';

  @override
  String get bookCaptureSubtitle =>
      'Keep the page straight, sharp, and tightly cropped. The image stays on your device; only extracted text is analyzed.';

  @override
  String get bookCaptureCamera => 'Camera';

  @override
  String get bookCaptureGallery => 'From gallery';

  @override
  String get bookCaptureLoading => 'Reading text…';

  @override
  String get bookCaptureErrorNoKorean =>
      'No reliable Korean was detected. Retake the page straight on, sharper, and closer.';

  @override
  String get bookCaptureErrorPermission =>
      'Permission denied. You can grant it in Settings.';

  @override
  String get bookCaptureErrorQuota =>
      'Daily limit reached (20 pages). Come back tomorrow.';

  @override
  String get bookCaptureErrorOcr => 'Text recognition failed.';

  @override
  String get bookCaptureErrorUnknown => 'Unexpected error.';

  @override
  String get bookCropTitle => 'Crop area';

  @override
  String get bookPreviewTitle => 'Check the text';

  @override
  String bookPreviewHint(int count) {
    return '$count text lines detected. Compare and fix any errors.';
  }

  @override
  String get bookPreviewTextFieldHint => 'Korean text…';

  @override
  String get bookPreviewEditorLabel => 'Recognized text';

  @override
  String get bookPreviewQualityWarning =>
      'Uncertain or unsupported script was removed. Check the Korean text carefully before analysis.';

  @override
  String get bookPreviewSevereQualityWarning =>
      'The photo or text recognition is too uncertain. Retaking the photo is recommended. To continue anyway, first correct the OCR text yourself.';

  @override
  String get bookPreviewAnalyze => 'Analyze';

  @override
  String get bookPreviewRetake => 'Retake';

  @override
  String get bookResultTitle => 'Result';

  @override
  String get loadErrorTryAgain => 'Something went wrong. Please try again.';

  @override
  String get bookResultAnalyzing => 'Looking up words & grammar…';

  @override
  String bookResultFoundN(int n) {
    return '$n new words found';
  }

  @override
  String get dojangTitle => 'Stamp Book';

  @override
  String get dojangEmptyTitle => 'No stamps yet';

  @override
  String get dojangEmptyBody =>
      'Clear vocab packs to collect dancheong stamps.';

  @override
  String get dojangEmptyCta => 'Open vocabulary packs';

  @override
  String dojangProgress(int earned, int total) {
    return '$earned of $total stamps collected';
  }

  @override
  String get dojangSeriesDancheongTitle => 'Dancheong patterns';

  @override
  String get dojangSeriesDancheongBody =>
      'Traditional color and ornament motifs from the existing collection.';

  @override
  String get dojangSeriesLivingCultureTitle => 'Korean everyday culture';

  @override
  String get dojangSeriesLivingCultureBody =>
      'Objects, symbols, and auspicious motifs from learning, home, food, and daily life.';

  @override
  String dojangReconciled(int count) {
    return 'We found $count new stamps in your completed packs.';
  }

  @override
  String get gyeEntryTitle => 'Study Gye';

  @override
  String get gyeEntryDesc => 'Build a hanok together';

  @override
  String get gyeChooserTitle => 'Gye (study group)';

  @override
  String get gyeChooserCreate => 'Create a Gye';

  @override
  String get gyeChooserJoin => 'Join with code';

  @override
  String get gyeCreateTitle => 'Create Gye';

  @override
  String get gyeJoinTitle => 'Join Gye';

  @override
  String get gyeNameLabel => 'Gye name';

  @override
  String get gyeNameHint => 'e.g. Morning Tigers';

  @override
  String get gyeNicknameLabel => 'Your nickname';

  @override
  String get gyeNicknameHint => 'Shown to gye members';

  @override
  String get gyeCodeLabel => 'Entry code';

  @override
  String get gyeCodeInputLabel => '6-digit code';

  @override
  String get gyeCreateCta => 'Create';

  @override
  String get gyeJoinCta => 'Join';

  @override
  String get gyeCreatingLoading => 'Creating Gye…';

  @override
  String get gyeJoiningLoading => 'Joining Gye…';

  @override
  String get gyeCreatedTitle => 'Gye created!';

  @override
  String gyeCreatedAnnouncement(Object name, Object code) {
    return 'Gye $name was created. Entry code: $code.';
  }

  @override
  String get gyeShareCode => 'Share code';

  @override
  String get gyeInviteTitle => 'Invite friends';

  @override
  String get gyeInviteBody =>
      'Share the code with friends so they can join your gye.';

  @override
  String get gyeCopyCode => 'Copy code';

  @override
  String get gyeCodeCopied => 'Code copied';

  @override
  String gyeShareMessage(Object code) {
    return 'Join my Hangul Sori gye! Code: $code';
  }

  @override
  String gyeJoinedSnack(Object name) {
    return 'Joined $name!';
  }

  @override
  String get gyeErrNetwork => 'Network error. Please try again.';

  @override
  String get gyeErrNotFound => 'No gye found for that code.';

  @override
  String get gyeErrFull => 'This gye is full (max 10).';

  @override
  String get gyeErrTooMany => 'You can be in up to 3 gye at once.';

  @override
  String get gyeErrName => 'Please enter a valid gye name.';

  @override
  String get gyeErrNickname => 'Please enter a valid nickname.';

  @override
  String get gyeErrProfanity => 'Please choose a different word.';

  @override
  String get gyeErrAgeRestricted =>
      'Gye is for ages 16 and up. Because only your self-declared on-device birth year is stored, the conservative check unlocks at a year difference of at least 17.';

  @override
  String get gyeAgeYearTitle => 'Birth year';

  @override
  String get gyeAgeYearBody =>
      'Gye is for ages 16 and up. Your birth year is self-declared, stored only on this device, and is not identity verification. Without month and day, the conservative check unlocks at a year difference of at least 17.';

  @override
  String get privacyAgeYearBody =>
      'The app needs your age declaration before you can voluntarily enable usage statistics or crash reports. Your self-declared birth year stays on this device. Without month and day, these options unlock conservatively at a year difference of at least 17.';

  @override
  String get privacyAgeRestricted =>
      'Usage statistics and crash reports cannot be enabled with this age declaration. Because only the year is known, the app requires a year difference of at least 17.';

  @override
  String get gyeAgeYearHint => 'e.g. 2005';

  @override
  String get gyeOpenCta => 'Open gye';

  @override
  String get gyeTitle => 'Gye';

  @override
  String get gyeNotFoundTitle => 'Gye not found';

  @override
  String get gyeNotFoundBody => 'This gye may have been removed.';

  @override
  String gyeMembersN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get gyeWeeklyGoal => 'This week\'s goal';

  @override
  String get gyeNoGoal => 'No weekly goal set yet';

  @override
  String get gyeDureTitle => 'Together this week';

  @override
  String get gyeDureMe => 'Me';

  @override
  String get gyeDureEmpty => 'Nothing here yet. Clear a pack to get started.';

  @override
  String get gyeChallengeTitle => 'Everyone in?';

  @override
  String get gyeChallengeDone => 'Everyone\'s in!';

  @override
  String get dureTitleDuru => 'Pillar';

  @override
  String get dureTitleNewcomer => 'Newcomer';

  @override
  String get dureTitleSprout => 'Sprout';

  @override
  String get dureTitleHelper => 'Helper';

  @override
  String get gyeFeedTitle => 'Activity';

  @override
  String get gyeFeedEmpty =>
      'No activity yet. Clear packs together to grow the courtyard!';

  @override
  String gyeFeedPackCleared(Object name) {
    return '$name cleared a pack';
  }

  @override
  String gyeFeedQuest(Object name) {
    return '$name completed a quest';
  }

  @override
  String gyeFeedLevelUp(Object name) {
    return '$name leveled up';
  }

  @override
  String gyeFeedSticker(Object name) {
    return '$name sent a sticker';
  }

  @override
  String get gyeCheer1 => 'Together!';

  @override
  String get gyeCheer2 => 'You got this!';

  @override
  String get gyeCheer3 => 'We miss you!';

  @override
  String get gyeCheer4 => 'Almost there!';

  @override
  String get gyeCheer5 => 'Let\'s go!';

  @override
  String get gyeCheerTitle => 'Send cheer';

  @override
  String get gyeFeedGoalAchieved => 'Weekly goal reached! Your hanok grows.';

  @override
  String get gyeFeedAllIn => 'Everyone contributed this week!';

  @override
  String gyeFeedGoalAchievedMvp(int packs, Object mvp) {
    String _temp0 = intl.Intl.pluralLogic(
      packs,
      locale: localeName,
      other: '$packs packs',
      one: '1 pack',
    );
    return 'Weekly goal reached! $_temp0 · MVP $mvp';
  }

  @override
  String get gyeStickerSend => 'Send sticker';

  @override
  String get gyeStickerRateLimited =>
      'Too many stickers at once. Try again in a moment.';

  @override
  String get gyeStickerCatTiger => 'Tiger';

  @override
  String get gyeStickerCatMagpie => 'Magpie';

  @override
  String get gyeStickerCatDancheong => 'Dancheong';

  @override
  String get gyeStickerCatHangul => 'Hangul';

  @override
  String get gyeStickerCatFood => 'Food';

  @override
  String get gyeStickerCatStamp => 'Stamps';

  @override
  String get gyeLeave => 'Leave gye';

  @override
  String get gyeLeaveConfirm => 'Leave this gye?';

  @override
  String get gyeOwnerLeaveUnavailable =>
      'The owner cannot leave until ownership transfer or group deletion is available.';

  @override
  String get gyeMembersTitle => 'Members';

  @override
  String get gyeMemberSelf => 'You';

  @override
  String get gyeRoleOwner => 'Owner';

  @override
  String get gyeReportTitle => 'Report member';

  @override
  String get gyeReportReasonSpam => 'Spam';

  @override
  String get gyeReportReasonInappropriate => 'Inappropriate content';

  @override
  String get gyeReportReasonHarassment => 'Harassment';

  @override
  String get gyeReportReasonOther => 'Other';

  @override
  String get gyeReportNoteHint => 'Note (optional)';

  @override
  String get gyeReportSubmit => 'Report';

  @override
  String get gyeReportSent => 'Report submitted. Thank you.';

  @override
  String get gyeBlockTitle => 'Block member?';

  @override
  String get gyeBlockBody =>
      'You won\'t see this person\'s stickers, cheers or posts anymore. You can unblock them anytime in the member list.';

  @override
  String get gyeBlockConfirm => 'Block';

  @override
  String get gyeUnblock => 'Unblock';

  @override
  String get gyeBlockedLabel => 'Blocked';

  @override
  String get gyeBlockedSnack => 'Member blocked. Their posts are now hidden.';

  @override
  String gyeMvpCard(Object name, int packs) {
    String _temp0 = intl.Intl.pluralLogic(
      packs,
      locale: localeName,
      other: '$packs packs',
      one: '1 pack',
    );
    return 'A round of applause for $name: $_temp0 last week! 👏';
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
      other: '$days-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String gyeProfileWeekly(int packs) {
    String _temp0 = intl.Intl.pluralLogic(
      packs,
      locale: localeName,
      other: '$packs packs this week',
      one: '1 pack this week',
    );
    return '$_temp0';
  }

  @override
  String get gyeAllInCelebrate => 'Everyone contributed this week!';

  @override
  String get gyeReactTooltip => 'React';

  @override
  String get bookResultOfflineNotice =>
      'The server is unavailable. Only grammar patterns were detected offline.';

  @override
  String get bookResultCredentialsNotice =>
      'Secure analysis is unavailable on this device. Sign in, check the connection, and try again.';

  @override
  String get bookResultRateLimited =>
      'Cloud analysis limit reached. Please try again in a minute.';

  @override
  String get bookResultQualityNotice =>
      'Uncertain or non-Korean content was kept out of vocabulary, grammar, and audio.';

  @override
  String get bookResultAmbiguousWord =>
      'This word can have more than one meaning. Check which one fits the sentence.';

  @override
  String bookResultAlternativeWord(String word) {
    return '$word is also possible. Check which meaning fits the sentence.';
  }

  @override
  String get bookResultTranslationUnavailable =>
      'The translation service did not return every meaning. Check the result before saving or try again.';

  @override
  String get bookResultNoKoreanNotice =>
      'No reliable Korean text remained. Check the text or retake the page.';

  @override
  String get bookResultSectionWords => 'Words';

  @override
  String get bookResultSectionExpressions => 'Expressions';

  @override
  String get bookResultSectionGrammar => 'Grammar';

  @override
  String get bookResultOpenGrammar => 'Open grammar card';

  @override
  String get bookResultSectionSentences => 'Sentences';

  @override
  String bookStudyAskTitle(String name) {
    return 'Ask $name about this item';
  }

  @override
  String get bookStudyAskGenericTitle => 'Questions about this item';

  @override
  String get bookStudyAskButton => 'Ask your companion';

  @override
  String get bookStudyAskWhyForm => 'Why does this form look like this?';

  @override
  String get bookStudyAskExample => 'Show an example from this page';

  @override
  String get bookStudyAskCompare => 'Compare it with similar grammar';

  @override
  String get bookStudyAskQuiz => 'Give me a quick question';

  @override
  String get bookStudyAskMeaning => 'What does this mean?';

  @override
  String get bookStudyAskGrammarInSentence => 'Which grammar is used here?';

  @override
  String get bookStudyNoEvidence =>
      'I couldn\'t find evidence for that in this page analysis.';

  @override
  String get bookStudyAdditionalExample => 'Another verified example';

  @override
  String get bookStudyQuizPrompt =>
      'Answer using only the evidence on this page.';

  @override
  String get bookStudyShowAnswer => 'Show answer';

  @override
  String get bookStudyTaegoAnswerLead => 'Let\'s verify it step by step.';

  @override
  String get bookStudyJoyAnswerLead => 'Here\'s the short version!';

  @override
  String get bookStudyTaegoIntro =>
      'I\'ll point to the exact evidence in your result.';

  @override
  String get bookStudyJoyIntro => 'Let\'s look at the exact evidence together!';

  @override
  String get bookStudyGenericIntro =>
      'This answer uses only the validated analysis result.';

  @override
  String get bookStudyEvidenceLabel => 'Evidence from this page';

  @override
  String get bookResultSave => 'Save to my bookshelf';

  @override
  String get bookResultSaving => 'Saving page…';

  @override
  String get bookResultSaveUnresolved => 'Save status could not be confirmed';

  @override
  String get bookResultSaveUnresolvedBody =>
      'Check your bookshelf before trying to save this page again.';

  @override
  String get bookResultSaved => 'Page saved.';

  @override
  String get bookResultBackToCapture => 'Snap another page';

  @override
  String get questsTitle => 'Special quests';

  @override
  String get questsEmptyTitle => 'No quests yet';

  @override
  String get questsEmptyBody =>
      'Start a pack. Your quest progress will appear here.';

  @override
  String get questsSectionInProgress => 'In progress';

  @override
  String questsInProgressCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count quests in progress',
      one: '1 quest in progress',
    );
    return '$_temp0';
  }

  @override
  String questsRewardSemantics(String reward) {
    return 'Reward: $reward';
  }

  @override
  String get questsSectionAvailable => 'Available';

  @override
  String get questsSectionCompleted => 'Cleared';

  @override
  String get questsSectionSeasonalLocked => 'Seasonal (locked)';

  @override
  String get questsSeasonalBadge => 'Season';

  @override
  String get questsCompletionCelebration =>
      'New decoration for your room unlocked!';

  @override
  String get questsOpenGiftCta => 'Open the bundle';

  @override
  String get homeBojagiTitle => 'A gift is waiting';

  @override
  String homeBojagiBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bundles are waiting. Open them and furnish your room.',
      one: 'One bundle is waiting. Open it and furnish your room.',
    );
    return '$_temp0';
  }

  @override
  String get dojangDecorHintBody =>
      'Your collected Dancheong stamps are now decorating pieces too. Place them freely in your Sarangbang; they remain visible in the stamp book.';

  @override
  String get dojangDecorHintCta => 'Decorate the Sarangbang';

  @override
  String dojangStampEarned(String stamp) {
    return '$stamp, collected';
  }

  @override
  String dojangStampLocked(String stamp) {
    return '$stamp, not collected yet';
  }

  @override
  String get hanokStageEmpty => 'Preparing the plot';

  @override
  String get hanokStageFoundation => 'Laying foundation stones';

  @override
  String get hanokStagePillars => 'Raising pillars';

  @override
  String get hanokStageBeams => 'Building the roof frame';

  @override
  String get hanokStageThatch => 'Thatched roof finished';

  @override
  String get hanokStageTilePartial => 'Laying tiles';

  @override
  String get hanokStageTileComplete => 'Tile roof complete';

  @override
  String get hanokStageDancheong => 'Dancheong painted';

  @override
  String get hanokStageGate => 'Gate raised';

  @override
  String get hanokStageWindows => 'Lattice doors fitted';

  @override
  String get hanokStageSideBuilding => 'Side wing added';

  @override
  String get hanokStageJongga => 'Jongga complete';

  @override
  String get vocabPackPlayTitle => 'Pack practice';

  @override
  String get vocabPackFinishSaveError =>
      'Your progress could not be saved. Please try again.';

  @override
  String get vocabPackDontKnow => 'Don\'t know';

  @override
  String get vocabPackGotIt => 'Got it';

  @override
  String get deckActionSave => 'Save';

  @override
  String get contentActionFlip => 'Flip';

  @override
  String get contentActionLike => 'Like';

  @override
  String get contentActionShare => 'Share';

  @override
  String get contentActionBookmark => 'Save';

  @override
  String get contentActionBookmarkSaved => 'Saved';

  @override
  String get contentActionBookmarkUnsaved => 'Not saved';

  @override
  String get contentActionLikeLiked => 'Liked';

  @override
  String get contentActionLikeNotLiked => 'Not liked';

  @override
  String get speechIndicatorLabel => 'Read aloud';

  @override
  String get speechIndicatorSpeaking => 'Playing';

  @override
  String get speechIndicatorIdle => 'Not playing';

  @override
  String get speechIndicatorResolving => 'Loading';

  @override
  String contentShareBody(String korean, String gloss) {
    return '$korean\n$gloss\nhangul-sori.com';
  }

  @override
  String get contentShareFailedTitle => 'The image could not be shared';

  @override
  String get contentShareFailedBody => 'Try again or copy the text instead.';

  @override
  String get contentShareRetry => 'Try again';

  @override
  String get contentShareCopyText => 'Copy text';

  @override
  String get contentShareCopied => 'Text copied';

  @override
  String get contentShareCopyFailed => 'The text could not be copied.';

  @override
  String get deckFlipFirstHint => 'Tap the card to flip it first';

  @override
  String get coachSoriDeckTitle => 'Swipe to the next card';

  @override
  String get coachSoriDeckBody =>
      'Swipe up or down for the next card. ? flips, the heart likes for later, the bookmark adds to your wordbook.';

  @override
  String get coachSoriDeckBodyNoSave =>
      'Swipe up or down for the next card. ? flips, the heart likes for later.';

  @override
  String get vocabPackStageLearn => 'Learn';

  @override
  String get vocabPackStageQuiz => 'Quiz';

  @override
  String get vocabPackStageBoss => 'Boss';

  @override
  String get vocabPackQuizHint => 'Pick the right translation';

  @override
  String get vocabPackBossHint => 'Listen, then choose';

  @override
  String get vocabPackBossReplayAudio => 'Play again';

  @override
  String get vocabPackTapToFlip => 'Tap to flip';

  @override
  String get usageNoteTitle => 'Usage';

  @override
  String get usageNoteNuance => 'Nuance';

  @override
  String get usageNoteSituation => 'Typical situation';

  @override
  String get usageNotePatterns => 'Patterns';

  @override
  String get usageNoteCollocations => 'Collocations';

  @override
  String get usageNoteContrast => 'Contrast with';

  @override
  String get usageNoteExamples => 'Examples';

  @override
  String get vocabPackResultTitle => 'Result';

  @override
  String get vocabPackResultCleared => 'Pack completed!';

  @override
  String get vocabPackResultClearedAgain => 'Already completed. Nice review!';

  @override
  String get vocabPackResultRetry => 'So close. Try again!';

  @override
  String get vocabPackResultBossLabel => 'Boss accuracy';

  @override
  String get vocabPackResultQuizLabel => 'Quiz';

  @override
  String get vocabPackResultXpLabel => 'Reward';

  @override
  String vocabPackResultNextPack(Object next) {
    return 'Continue to \"$next\"';
  }

  @override
  String get vocabPackResultRetryCta => 'Try again';

  @override
  String get vocabPackResultRecallCta => 'Recall in Korean';

  @override
  String get vocabPackResultHardWordsCta => 'Practice tricky words';

  @override
  String get vocabPackResultBackToGrid => 'Back to packs';

  @override
  String get vocabPackResultGeschafft =>
      'Completed! Review these words again later.';

  @override
  String get vocabPackRecallTitle => 'From memory';

  @override
  String get vocabPackRecallIntro =>
      'Optional: read the meaning and type the Korean word.';

  @override
  String get vocabPackRecallPrompt => 'What is this in Korean?';

  @override
  String get vocabPackRecallInputHint => 'Type in Korean…';

  @override
  String get vocabPackRecallHintCta => 'Show first syllable';

  @override
  String vocabPackRecallHintLabel(Object hint) {
    return 'Starts with “$hint”';
  }

  @override
  String get vocabPackRecallShowAnswerCta => 'Show answer';

  @override
  String get vocabPackRecallCorrect => 'Correct. Recalled directly.';

  @override
  String get vocabPackRecallCorrectWithHint => 'Correct, with a hint.';

  @override
  String get vocabPackRecallIncorrect => 'Not quite.';

  @override
  String get vocabPackRecallRevealed => 'Answer shown.';

  @override
  String vocabPackRecallAnswer(Object answer) {
    return 'Correct: $answer';
  }

  @override
  String get vocabPackRecallDoneTitle => 'Recall practice complete';

  @override
  String vocabPackRecallDoneScore(int correct, int total) {
    return '$correct of $total recalled directly';
  }

  @override
  String get vocabPackRecallReviewLater => 'Review these words again later.';

  @override
  String get vocabPackRecallBackToResult => 'Back to result';

  @override
  String get vocabPackRecallNoBossWords =>
      'This pack has no Boss words for typing practice.';

  @override
  String get moduleStatsTitle => 'Statistics';

  @override
  String get moduleStatsDesc => 'Streak, cards, accuracy';

  @override
  String get settingsCloudSection => 'Cloud backup';

  @override
  String settingsCloudSignedIn(Object name) {
    return 'Signed in: $name';
  }

  @override
  String get settingsCloudSignInPrompt => 'Back up with Google';

  @override
  String get settingsCloudSignedInDesc => 'Your data is backed up to the cloud';

  @override
  String get settingsCloudSignInDesc =>
      'So your progress survives a phone change';

  @override
  String get settingsCloudBackupNow => 'Back up now';

  @override
  String get settingsCloudRestore => 'Restore from cloud';

  @override
  String get settingsCloudBackupSuccess => 'Backup successful ✓';

  @override
  String get settingsCloudRestoreSuccess => 'Restored ✓';

  @override
  String get settingsCloudRestoreEmpty => 'No cloud data';

  @override
  String settingsCloudAuthFailed(Object error) {
    return 'Sign-in failed: $error';
  }

  @override
  String get settingsCloudDeleteData => 'Delete cloud data';

  @override
  String get settingsCloudDeleteDataDesc =>
      'Removes your Firestore backup. Local progress stays on this device.';

  @override
  String get settingsCloudDeleteDataConfirmTitle => 'Delete cloud data?';

  @override
  String get settingsCloudDeleteDataConfirmBody =>
      'This deletes the cloud backup for your Firebase account. Your local progress on this device is kept.';

  @override
  String get settingsCloudDeleteDataSuccess => 'Cloud data deleted';

  @override
  String get settingsCloudDeleteDataFailed =>
      'Cloud data could not be deleted.';

  @override
  String get settingsAccountDelete => 'Delete account and all data';

  @override
  String get settingsAccountDeleteDesc =>
      'Deletes your Firebase account, cloud backup, and local progress.';

  @override
  String get settingsAccountDeleteConfirmTitle => 'Delete account permanently?';

  @override
  String get settingsAccountDeleteConfirmBody =>
      'This permanently deletes your Firebase account, cloud backup, and local learning data on this device. Google or Apple may ask you to sign in again to confirm.';

  @override
  String get settingsAccountDeleteSuccess =>
      'Deletion accepted. Local data cleared; server cleanup continues in the background.';

  @override
  String get settingsAccountDeleteAppleGuidance =>
      'After deleting your account here, check your Apple Account under Sign-In & Security > Sign in with Apple. If Hangul Sori is still listed, select it and stop using Sign in with Apple. You can delete your account here without opening these instructions.';

  @override
  String get settingsAccountDeleteAppleHelp => 'Open Apple instructions';

  @override
  String settingsAccountDeleteFailed(Object error) {
    return 'Deletion failed: $error';
  }

  @override
  String get settingsAccountDeletionTitle => 'Account & data deletion';

  @override
  String get settingsAccountDeletionSubtitle => 'Open account deletion page';

  @override
  String get statsGotIt => 'Got it';

  @override
  String get statsNotGotIt => 'Didn\'t know';

  @override
  String get statsSkipped => 'Skipped';

  @override
  String get statsCorrect => 'Correct';

  @override
  String get statsWrong => 'Wrong';

  @override
  String get statsLosses => 'Lost';

  @override
  String get statsBestShort => 'Best';

  @override
  String get statsWinRate => 'Win rate';

  @override
  String get onboardingPage1Title => 'Meet your study buddy';

  @override
  String get onboardingPage1Subtitle => 'Taego learns with you';

  @override
  String get onboardingPage2Title => '5 minutes a day';

  @override
  String get onboardingPage2Subtitle => 'Short enough to fit your day';

  @override
  String get onboardingPage3Title => 'Days in a row count';

  @override
  String get onboardingPage3Subtitle => 'Keep it up and you unlock rewards.';

  @override
  String get onboardingPage4Title => 'How much time do you have?';

  @override
  String get onboardingGoal5min => '5 minutes';

  @override
  String get onboardingGoal10min => '10 minutes';

  @override
  String get onboardingGoal15min => '15 minutes';

  @override
  String get onboardingFirstSceneTravelCanDo =>
      'I can answer politely at immigration.';

  @override
  String get onboardingFirstScenePeopleCanDo => 'I can introduce myself.';

  @override
  String get onboardingFirstSceneWorkCanDo =>
      'I can briefly introduce myself in class or at work.';

  @override
  String get onboardingCompanionChoose => 'Choose a study buddy';

  @override
  String get onboardingCompanionSkip => 'Not now';

  @override
  String get onboardingCompanionEyebrow => 'Your study buddy';

  @override
  String get onboardingCompanionPrompt =>
      'Choose Taego or Joy. Both can help, and you can decide later too.';

  @override
  String get onboardingCompanionSelectedTiger => 'Taego is coming with you.';

  @override
  String get onboardingCompanionSelectedMagpie => 'Joy is coming with you.';

  @override
  String get onboardingCompanionSelectionBody =>
      'You can change this later in your profile.';

  @override
  String get onboardingCompanionContinue => 'Go to Today with your buddy';

  @override
  String get onboardingCompanionChange => 'Choose again';

  @override
  String get firstVoiceStamp => 'FIRST\nVOICE';

  @override
  String get firstVoiceTitle => 'You understood your first Korean.';

  @override
  String get firstVoiceBody =>
      'You caught a Korean phrase and can use it in your scene.';

  @override
  String get firstVoicePhraseBody => 'a sentence you can now hear and answer.';

  @override
  String firstVoiceSceneSummary(int completed, int total) {
    return '$completed of $total tasks completed';
  }

  @override
  String get firstVoiceCanDo => 'I can greet someone kindly.';

  @override
  String get firstVoiceCanDoBody => 'Your A1 path begins with this scene.';

  @override
  String get firstVoiceCompanionTitle => 'Want a study buddy?';

  @override
  String get firstVoiceCompanionBody =>
      'They cheer you on and explain hints. You can decide later.';

  @override
  String get firstVoiceSkip => 'Go straight to Today';

  @override
  String get missionContextLabel => 'Current mission';

  @override
  String get courseMissionPath => 'Your mission path';

  @override
  String get courseMissionDetails => 'Mission details';

  @override
  String get courseMissionCheck => 'Check your understanding';

  @override
  String missionContextStep(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingLevelA1 => 'Beginner';

  @override
  String get onboardingLevelA2 => 'Basic';

  @override
  String get onboardingLevelB1 => 'Intermediate';

  @override
  String get onboardingLevelB2 => 'Advanced';

  @override
  String get onboardingLevelC1 => 'Proficient';

  @override
  String get onboardingLevelC2 => 'Expert';

  @override
  String get onboardingExampleA1Trans => 'Hello / Hi.';

  @override
  String get onboardingExampleA2Trans => 'An americano, please.';

  @override
  String get onboardingExampleB1Trans =>
      'Yesterday I watched a movie with a friend.';

  @override
  String get onboardingExampleB2Trans =>
      'The meeting is running long, so I\'ll be a bit late.';

  @override
  String get onboardingExampleC1Trans =>
      'I\'ll explain the confirmed facts and our current reading separately.';

  @override
  String get onboardingExampleC2Trans =>
      'If you take silence as yes, the way you ask can already shut people out.';

  @override
  String get onboardingLevelA1Can => 'You may know a few words already.';

  @override
  String get onboardingLevelA1Learn =>
      'Reading and writing Hangeul, introducing yourself, numbers.';

  @override
  String get onboardingLevelA2Can =>
      'You read Hangeul and know simple greetings.';

  @override
  String get onboardingLevelA2Learn =>
      'Ordering, shopping, asking for directions, the polite -요 form.';

  @override
  String get onboardingLevelB1Can =>
      'You handle simple everyday conversations.';

  @override
  String get onboardingLevelB1Learn =>
      'Telling stories, giving opinions, linking sentences, past tense.';

  @override
  String get onboardingLevelB2Can =>
      'You speak fluently about everyday topics.';

  @override
  String get onboardingLevelB2Learn =>
      'Work and news, nuance, idioms, honorifics.';

  @override
  String get onboardingLevelC1Can =>
      'You can talk through hard topics and say how sure you are.';

  @override
  String get onboardingLevelC1Learn =>
      'Evidence, uncertainty, inclusive systems, public explanations.';

  @override
  String get onboardingLevelC2Can =>
      'You can unpack assumptions, framing, and official language.';

  @override
  String get onboardingLevelC2Learn =>
      'Discourse, interpretation, technology ethics, accountable decisions.';

  @override
  String get homeHeroGreetingMorning => 'Good morning!';

  @override
  String get homeHeroGreetingAfternoon => 'Hi there!';

  @override
  String get homeHeroGreetingEvening => 'Good evening!';

  @override
  String get homeTigerBubbleStart => 'Up for 5 minutes of Korean?';

  @override
  String get homeTigerBubbleStreak => 'Streak\'s alive! Keep it going';

  @override
  String get homeTigerBubbleResume => 'Welcome back!';

  @override
  String get homeHeroActionContinue => 'Continue learning';

  @override
  String get homeHeroActionStart => 'New pack';

  @override
  String get homeShieldLabel => 'Shield';

  @override
  String get homePathSection => 'Your path';

  @override
  String get homePathLocked => 'Locked';

  @override
  String get homePathCurrent => 'Now';

  @override
  String get homeLearnNowCta => 'Learn now';

  @override
  String get homeTigerBubbleResumeSub => '5 minutes is all it takes!';

  @override
  String get homePathDone => 'Done';

  @override
  String get scenariosListTitle => 'Scenarios';

  @override
  String scenariosCardMeta(int xp) {
    return '5 to 7 minutes · +$xp XP';
  }

  @override
  String scenariosLevelBadge(Object level) {
    return 'Level $level';
  }

  @override
  String get scenariosEmpty => 'Coming soon 🚧';

  @override
  String get scenariosEmptyTitle => 'Coming soon';

  @override
  String get scenariosEmptyBody => 'New scenarios are on the way.';

  @override
  String get scenariosLoadFailedTitle => 'Hmm, something went wrong';

  @override
  String get statsFirstEntryTitle => 'Your progress starts here';

  @override
  String get statsFirstEntryBody =>
      'Finish a scenario. Your progress will appear here.';

  @override
  String get statsFirstEntryCta => 'Start your first scenario';

  @override
  String get settingsOfflineTitle => 'No connection';

  @override
  String get settingsOfflineBody =>
      'Cloud sync needs an active internet connection. Try again later.';

  @override
  String get vocabDueEmptyTitle => 'All done for today!';

  @override
  String get vocabDueEmptyBody =>
      'You finished your due cards. Come back tomorrow or learn new words.';

  @override
  String get moduleScenariosTitle => 'Scenarios';

  @override
  String get moduleScenariosDesc =>
      'Practice everyday situations: cafés, airports, introductions…';

  @override
  String get scenarioIntroTitle => 'Intro';

  @override
  String get scenarioVocabTitle => 'Vocabulary';

  @override
  String get scenarioGrammarTitle => 'Grammar';

  @override
  String get scenarioQuestsTitle => 'Mini-quests';

  @override
  String scenarioQuestProgress(int current, int total) {
    return '$current of $total';
  }

  @override
  String get scenarioCulturalNote => 'Culture note';

  @override
  String get scenarioCultureInSceneTitle => 'Culture in this scene';

  @override
  String get scenarioCultureInSceneBody =>
      'Explore the cultural terms you met in this conversation.';

  @override
  String get scenarioCultureTigerReaction =>
      'Taego quietly keeps this cultural note safe for you.';

  @override
  String get scenarioCultureMagpieReaction =>
      'Joy spotted a cultural detail and brought you the news.';

  @override
  String get scenarioCultureTransferTitle =>
      'Same intent, another relationship';

  @override
  String get scenarioCultureTransferBody =>
      'With the Hahoe scholar, try how the same request changes with a friend, parent or coworker.';

  @override
  String get scenarioCultureTransferAction => 'Practise the tone';

  @override
  String get cultureStoriesTitle => 'Culture stories';

  @override
  String get cultureStoriesBody =>
      'Culture from your completed real-life scenes is collected here.';

  @override
  String get cultureStoriesEmptyTitle => 'No culture stories yet';

  @override
  String get cultureStoriesEmptyBody =>
      'Complete a scene with a cultural term and it will appear here.';

  @override
  String get cultureStoriesHanokBody =>
      'Collect cultural terms from your completed scenes.';

  @override
  String get scenarioStartBtn => 'Let\'s go';

  @override
  String get scenarioNextBtn => 'Next';

  @override
  String get scenarioCompleteBtn => 'Complete';

  @override
  String get scenarioResultReturnBtn => 'Back to my path';

  @override
  String get scenarioSavedEyebrow => 'YOUR SCENE IS SAVED';

  @override
  String get scenarioSavedTitle => 'You can return to your Hanok now.';

  @override
  String get scenarioSavedPhrase => 'A phrase for your next scene';

  @override
  String get scenarioSavedStructure => 'Structure for this scene';

  @override
  String get scenarioSavedEmpty =>
      'Your practice is saved and ready for review.';

  @override
  String get scenarioSavedReturnHanok => 'Back to my Hanok';

  @override
  String get scenarioSavedRepeat => 'Practise this scene again';

  @override
  String get scenarioResultSaving => 'Saving this completed scene…';

  @override
  String get scenarioResultSavingTitle => 'Your scene is being saved';

  @override
  String get scenarioResultSavingAction => 'Saving…';

  @override
  String get scenarioResultSaveErrorTitle =>
      'Your scene has not been saved yet';

  @override
  String get scenarioResultSaveRetry => 'Try saving again';

  @override
  String get scenarioStructureChangedTitle => 'Your Hanok has changed.';

  @override
  String scenarioStructureChangedBody(String stage) {
    return 'New structure: $stage';
  }

  @override
  String get scenarioStructureUnchangedTitle =>
      'Your Hanok keeps its current structure.';

  @override
  String get scenarioStructureUnchangedBody =>
      'No new structure was unlocked by this checkpoint.';

  @override
  String get scenarioStructureUnavailableTitle => 'Your Hanok structure';

  @override
  String get scenarioStructureUnavailableBody =>
      'Open your Hanok to see the current verified construction.';

  @override
  String get scenarioCanDoVerifiedTitle => 'You can do this now.';

  @override
  String get scenarioCanDoVerifiedBody =>
      'This scene\'s checkpoint was saved independently.';

  @override
  String get scenarioCanDoReviewTitle => 'Not secure yet.';

  @override
  String get scenarioCanDoReviewBody =>
      'This checkpoint was saved, but it is below this mission\'s verified threshold. Practise the scene again.';

  @override
  String get scenarioCanDoPracticeTitle => 'Practice saved.';

  @override
  String get scenarioCanDoPracticeBody =>
      'This scene is stored as practice and does not change your learning path step.';

  @override
  String scenarioXpEarned(int xp) {
    return '+$xp XP';
  }

  @override
  String scenarioStarsLabel(int stars) {
    return '$stars of 3 stars';
  }

  @override
  String get scenarioRecapTitle => 'What you learned';

  @override
  String scenarioRecapWordsLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words practiced',
      one: '1 word practiced',
    );
    return '$_temp0';
  }

  @override
  String scenarioRecapAccuracyLine(int passed, int total) {
    return '$passed of $total quests on first try';
  }

  @override
  String scenarioRecapGrammarLine(String pattern) {
    return 'Grammar focus: $pattern';
  }

  @override
  String get scenarioNextRecommendedTitle => 'Suggested next';

  @override
  String get scenarioNextRecommendedCta => 'Open';

  @override
  String scenarioNextRecommendedAllDone(String level) {
    return 'All $level scenarios completed.';
  }

  @override
  String get questCorrect => 'Correct!';

  @override
  String get questWrong => 'Not quite';

  @override
  String get questNext => 'Next';

  @override
  String get questRetry => 'Try again';

  @override
  String get questAnswerSelected => 'Selected';

  @override
  String get questAnswerRevealed => 'The correct answer is shown.';

  @override
  String get questTryAgainHint => 'Almost. Try once more.';

  @override
  String get questViewResult => 'View result';

  @override
  String get questDontKnowYet => 'I don’t know yet';

  @override
  String get questListeningQuestion => 'What does this sentence mean?';

  @override
  String get questTypeListening => 'Listen';

  @override
  String get questTypeTranslation => 'Translate';

  @override
  String get questTypeCloze => 'Fill the gap';

  @override
  String get questTypeParticle => 'Choose a particle';

  @override
  String get questTypeBatchim => 'Add batchim';

  @override
  String get questTypeSentence => 'Build a sentence';

  @override
  String get questTypeDictation => 'Dictation';

  @override
  String get questTypeWriting => 'Write';

  @override
  String get diktatUseWordBlocks => 'No Korean keyboard? Use word blocks';

  @override
  String get diktatUseKeyboard => 'Type with the keyboard';

  @override
  String get particlePopHint => 'Choose the correct particle for the sentence.';

  @override
  String get particlePopExplanation =>
      'After consonant: 은/이/을 · After vowel: 는/가/를';

  @override
  String get settingsUserLevel => 'My level';

  @override
  String get settingsUserLevelChange => 'Change level';

  @override
  String get statsXpTitle => 'Learning points (XP)';

  @override
  String get statsXp => 'XP';

  @override
  String statsLevelLabel(int n) {
    return 'Level $n';
  }

  @override
  String statsToNextLevel(int n, int next) {
    return '$n XP to level $next';
  }

  @override
  String get statsScenariosCompleted => 'Scenarios completed';

  @override
  String get statsBadgesTitle => 'Badges';

  @override
  String get statsNoBadges =>
      'None yet. Complete a scenario to earn your first! 🚀';

  @override
  String statsWeekDaySemantics(String weekday, String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'todayCompleted': 'today, completed',
      'today': 'today',
      'completed': 'completed',
      'pending': 'not completed',
      'other': 'not completed',
    });
    return '$weekday: $_temp0';
  }

  @override
  String get homeRecommended => 'Recommended today';

  @override
  String get homeAllDone => 'All scenarios done!';

  @override
  String get homeNoScenario => 'Scenarios for your level coming soon';

  @override
  String get homeGreetingLearn => 'Practice Korean for everyday situations';

  @override
  String get homeTodaySection => 'Today';

  @override
  String get missionHeroCtaStart => 'Let\'s go';

  @override
  String get missionHeroCtaContinue => 'Continue';

  @override
  String missionHeroCourseMeta(int n, int total) {
    return 'Mission $n of $total';
  }

  @override
  String missionHeroPackMeta(Object level) {
    return 'Vocabulary pack · Level $level';
  }

  @override
  String missionHeroReviewTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Review $n words',
      one: 'Review 1 word',
    );
    return '$_temp0';
  }

  @override
  String get missionHeroReviewMeta => 'Today\'s review';

  @override
  String missionHeroScenarioMeta(Object level) {
    return 'Scenario · Level $level';
  }

  @override
  String get missionHeroAllDoneTitle => 'Done for today';

  @override
  String get missionHeroAllDoneBody =>
      'You are done for today. New missions are ready tomorrow.';

  @override
  String get missionHeroAnotherRound => 'One more round';

  @override
  String missionHeroSemantics(Object title, Object level) {
    return 'Next mission: $title, level $level';
  }

  @override
  String get settingsThemeTitle => 'Appearance';

  @override
  String get settingsThemeSystem => 'System default';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get dailyCharTitle => 'Character of the day';

  @override
  String get dailyCharSubtitle => 'Watch the stroke-order guide';

  @override
  String get dailyCharFallbackSubtitle => 'Look at today’s letter';

  @override
  String get dailyCharGuideHint => 'Done unlocks after the guide finishes.';

  @override
  String get dailyCharDoneToday => 'Done today ✓';

  @override
  String get dailyCharFinish => 'Done';

  @override
  String dailyCharStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days total',
      one: '1 day total',
    );
    return '$_temp0';
  }

  @override
  String get dailyCharGreatJob => 'Great job!';

  @override
  String get vocabModeFavorites => 'Saved';

  @override
  String vocabFavoritesBadge(int n) {
    return '$n';
  }

  @override
  String get vocabHearExample => 'Hear example';

  @override
  String get vocabSlowHint => 'Long press: slow';

  @override
  String get vocabEmptyFavorites =>
      'Nothing saved yet\nTap the bookmark to save words.';

  @override
  String get listeningTitle => 'Listening';

  @override
  String get listeningHubEyebrow => 'LISTEN';

  @override
  String get listeningSubtitle => 'Hear a scenario at natural speed';

  @override
  String get listeningSelectScenario => 'Choose scenario';

  @override
  String get listeningSpeedLabel => 'Speed';

  @override
  String get listeningSubtitleLabel => 'Subtitles';

  @override
  String get listeningSubtitleKo => 'Korean';

  @override
  String get listeningSubtitleNative => 'Translation';

  @override
  String get listeningSubtitleBoth => 'Both';

  @override
  String get listeningSubtitleOff => 'Off';

  @override
  String get listeningReplay => 'Replay';

  @override
  String get listeningDialogueStart => 'Listen to the dialogue';

  @override
  String get listeningSceneIntro => 'Scene';

  @override
  String get listeningParticipants => 'Speakers';

  @override
  String listeningLineCount(int n) {
    return '$n lines';
  }

  @override
  String get listeningPause => 'Pause';

  @override
  String get listeningResume => 'Resume listening';

  @override
  String get listeningShowTranslation => 'Show translation';

  @override
  String get listeningHideTranslation => 'Hide translation';

  @override
  String get listeningNarrator => 'Narrator';

  @override
  String get listeningSpeakerYou => 'You';

  @override
  String get scenarioAssignedRole => 'Your role in this scene';

  @override
  String get listeningReviewTitle => 'Review line by line';

  @override
  String get listeningReviewBody =>
      'Replay individual lines and open translations only when you need them.';

  @override
  String get listeningReviewCta => 'Review line by line';

  @override
  String get listeningBackToScroll => 'Back to the dialogue';

  @override
  String get listeningNextStory => 'Next story';

  @override
  String get listeningTtsFailedTitle => 'This line could not be played.';

  @override
  String get listeningTtsFailedBody =>
      'Try again or keep learning from the Korean text.';

  @override
  String get listeningRetry => 'Try again';

  @override
  String get listeningGotIt => 'Got it';

  @override
  String get listeningPrev => 'Back';

  @override
  String get listeningNext => 'Next';

  @override
  String listeningProgress(int i, int n) {
    return '$i/$n';
  }

  @override
  String get listeningCompleteTitle => 'Done!';

  @override
  String listeningCompleteBody(int n, int xp) {
    return 'Heard $n lines · +$xp XP';
  }

  @override
  String listeningCompleteReplayBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Heard $n lines · Reward already collected',
      one: 'Heard 1 line · Reward already collected',
    );
    return '$_temp0';
  }

  @override
  String get listeningPickFirst => 'Tap a shelf to start.';

  @override
  String get listeningEmptyTitle => 'No scenarios yet';

  @override
  String get listeningEmptyBody =>
      'Once scenarios are available, you can listen to them here.';

  @override
  String listeningLevelDrawer(String level, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Level $level, $count scenarios',
      one: 'Level $level, 1 scenario',
      zero: 'Level $level, not stocked yet',
    );
    return '$_temp0';
  }

  @override
  String get listeningShelfEmpty => 'not stocked yet';

  @override
  String listeningShelfScenarioCount(int n) {
    return '$n scenarios';
  }

  @override
  String listeningShelfCardSemantics(String label, int done, int total) {
    return '$label, $done of $total listened';
  }

  @override
  String get listeningShelfA1Transit => 'Getting on & off';

  @override
  String get listeningShelfA1Arrival => 'Taxi, airport & lodging';

  @override
  String get listeningShelfA1Counter => 'Shops & counters';

  @override
  String get listeningShelfA1Cafe => 'Café & snacks';

  @override
  String get listeningShelfA1Home => 'Home & front door';

  @override
  String get listeningShelfA1Greeting => 'Greetings & how to address people';

  @override
  String get listeningShelfA1Repair => 'I didn\'t catch that';

  @override
  String get listeningShelfA1Health => 'Pharmacy, weather & safety';

  @override
  String get listeningShelfA1Family => 'First visit to the partner\'s family';

  @override
  String get listeningShelfA1Numbers => 'Numbers & time';

  @override
  String get listeningShelfA1Phone => 'Calls & messages';

  @override
  String get listeningShelfA1Wayfinding => 'Directions & signs';

  @override
  String get listeningShelfA2Travel => 'Travel, lodging & lost items';

  @override
  String get listeningShelfA2Bank => 'Bank, mobile plans & fees';

  @override
  String get listeningShelfA2Shopping => 'Buying & paying';

  @override
  String get listeningShelfA2Cafe => 'Café & restaurant';

  @override
  String get listeningShelfA2Body => 'Body, doctor & sport';

  @override
  String get listeningShelfA2Neighbourhood => 'Building & neighbours';

  @override
  String get listeningShelfA2Work => 'First days at work';

  @override
  String get listeningShelfA2Plans => 'Plans & staying in touch';

  @override
  String get listeningShelfA2Family => 'Partner\'s family & holidays';

  @override
  String get listeningShelfA2Delivery => 'Deliveries & receiving';

  @override
  String get listeningShelfA2Enrolment => 'Enrolment & classes';

  @override
  String get listeningShelfA2Booking => 'Booking & rebooking';

  @override
  String get listeningShelfB1Repairs => 'Repairs & defects';

  @override
  String get listeningShelfB1Refund => 'Refunds & warranty';

  @override
  String get listeningShelfB1Receipts => 'Receipts & billing';

  @override
  String get listeningShelfB1Delay => 'Rescheduling & delays';

  @override
  String get listeningShelfB1Paperwork => 'Paperwork & authorisation';

  @override
  String get listeningShelfB1Team => 'Team & handover';

  @override
  String get listeningShelfB1Neighbours => 'Neighbours & shared spaces';

  @override
  String get listeningShelfB1Feelings => 'Feelings & relationships';

  @override
  String get listeningShelfB1Family =>
      'Closeness & distance with the partner\'s family';

  @override
  String get listeningShelfB1Insurance => 'Treatment & insurance';

  @override
  String get listeningShelfB1Incident => 'Accidents & reports';

  @override
  String get listeningShelfB1Cancellation => 'Cancelling & moving out';

  @override
  String get listeningShelfB2Meetings => 'Leading meetings';

  @override
  String get listeningShelfB2Evidence => 'Evidence & figures';

  @override
  String get listeningShelfB2Negotiation => 'Negotiating terms';

  @override
  String get listeningShelfB2Contracts => 'Contracts & signatures';

  @override
  String get listeningShelfB2Notices => 'Formal letters & objections';

  @override
  String get listeningShelfB2Escalation => 'Escalating while travelling';

  @override
  String get listeningShelfB2Medical => 'Medicine & billing';

  @override
  String get listeningShelfB2Public => 'Speaking & writing in public';

  @override
  String get listeningShelfB2Family => 'Boundaries with the partner\'s family';

  @override
  String get listeningShelfB2Hiring => 'Hiring & appraisal';

  @override
  String get listeningShelfB2Authorities => 'Authorities & permits';

  @override
  String get listeningShelfB2Privacy => 'Data & consent';

  @override
  String get listeningShelfC1Briefing => 'Briefing & the right to speak';

  @override
  String get listeningShelfC1Uncertainty => 'Uncertainty & sampling';

  @override
  String get listeningShelfC1Access => 'Access rights & deadlines';

  @override
  String get listeningShelfC1InvisibleLabor => 'Invisible labour in the family';

  @override
  String get listeningShelfC1Conflict => 'Conflicts of interest & bias';

  @override
  String get listeningShelfC1Policy => 'Interpretation & discretion';

  @override
  String get listeningShelfC1Consent => 'Informed consent';

  @override
  String get listeningShelfC1Critique => 'Cultural & art criticism';

  @override
  String get listeningShelfC1Mediation => 'Intercultural mediation';

  @override
  String get listeningShelfC1Methodology => 'Methodology & reproducibility';

  @override
  String get listeningShelfC1Facework => 'Objecting without loss of face';

  @override
  String get listeningShelfC1Attribution => 'Citation & source responsibility';

  @override
  String get listeningShelfC2Automation => 'Automated decisions';

  @override
  String get listeningShelfC2Records => 'Gaps in the record';

  @override
  String get listeningShelfC2Discourse => 'Assumptions in discourse';

  @override
  String get listeningShelfC2Authority => 'Limits & revocation of mandates';

  @override
  String get listeningShelfC2Impact => 'Unequal impact';

  @override
  String get listeningShelfC2Memory => 'Remembering places & names';

  @override
  String get listeningShelfC2Ethics => 'Research ethics & consent';

  @override
  String get listeningShelfC2History => 'Historiography & reconciliation';

  @override
  String get listeningShelfC2Translation => 'Aesthetics & untranslatability';

  @override
  String get listeningShelfC2Limitation => 'Time limits & prescription';

  @override
  String get listeningShelfC2Jurisdiction => 'Jurisdiction & boundaries';

  @override
  String get listeningShelfC2Representation => 'Who speaks for whom';

  @override
  String get listeningShelfSocialFriends => 'Friends & gaming';

  @override
  String get listeningShelfSocialDating => 'Dating & relationships';

  @override
  String get listeningShelfSocialFandom => 'Fandom & videos';

  @override
  String get listeningShelfShortA1Transit => 'Buses & trains';

  @override
  String get listeningShelfShortA1Arrival => 'Arrival';

  @override
  String get listeningShelfShortA1Counter => 'Shops & counters';

  @override
  String get listeningShelfShortA1Cafe => 'Café & snacks';

  @override
  String get listeningShelfShortA1Home => 'At home';

  @override
  String get listeningShelfShortA1Greeting => 'Greetings';

  @override
  String get listeningShelfShortA1Repair => 'Asking again';

  @override
  String get listeningShelfShortA1Health => 'Pharmacy';

  @override
  String get listeningShelfShortA1Family => 'First visit';

  @override
  String get listeningShelfShortA1Numbers => 'Numbers & time';

  @override
  String get listeningShelfShortA1Phone => 'Calls';

  @override
  String get listeningShelfShortA1Wayfinding => 'Directions';

  @override
  String get listeningShelfShortA2Travel => 'Travelling';

  @override
  String get listeningShelfShortA2Bank => 'Bank & phone';

  @override
  String get listeningShelfShortA2Shopping => 'Shopping';

  @override
  String get listeningShelfShortA2Cafe => 'Restaurant';

  @override
  String get listeningShelfShortA2Body => 'Doctor & sport';

  @override
  String get listeningShelfShortA2Neighbourhood => 'Neighbourhood';

  @override
  String get listeningShelfShortA2Work => 'At work';

  @override
  String get listeningShelfShortA2Plans => 'Making plans';

  @override
  String get listeningShelfShortA2Family => 'Holidays';

  @override
  String get listeningShelfShortA2Delivery => 'Deliveries';

  @override
  String get listeningShelfShortA2Enrolment => 'Enrolment';

  @override
  String get listeningShelfShortA2Booking => 'Bookings';

  @override
  String get listeningShelfShortB1Repairs => 'Repairs';

  @override
  String get listeningShelfShortB1Refund => 'Warranty';

  @override
  String get listeningShelfShortB1Receipts => 'Receipts';

  @override
  String get listeningShelfShortB1Delay => 'Delays';

  @override
  String get listeningShelfShortB1Paperwork => 'Paperwork';

  @override
  String get listeningShelfShortB1Team => 'Handover';

  @override
  String get listeningShelfShortB1Neighbours => 'Neighbours';

  @override
  String get listeningShelfShortB1Feelings => 'Feelings';

  @override
  String get listeningShelfShortB1Family => 'Closeness & distance';

  @override
  String get listeningShelfShortB1Insurance => 'Insurance';

  @override
  String get listeningShelfShortB1Incident => 'Accidents';

  @override
  String get listeningShelfShortB1Cancellation => 'Cancelling';

  @override
  String get listeningShelfShortB2Meetings => 'Meetings';

  @override
  String get listeningShelfShortB2Evidence => 'Figures & evidence';

  @override
  String get listeningShelfShortB2Negotiation => 'Negotiations';

  @override
  String get listeningShelfShortB2Contracts => 'Contracts';

  @override
  String get listeningShelfShortB2Notices => 'Objections';

  @override
  String get listeningShelfShortB2Escalation => 'Escalation';

  @override
  String get listeningShelfShortB2Medical => 'Medicine';

  @override
  String get listeningShelfShortB2Public => 'In public';

  @override
  String get listeningShelfShortB2Family => 'Boundaries';

  @override
  String get listeningShelfShortB2Hiring => 'Hiring';

  @override
  String get listeningShelfShortB2Authorities => 'Authorities';

  @override
  String get listeningShelfShortB2Privacy => 'Data privacy';

  @override
  String get listeningShelfShortC1Briefing => 'Right to speak';

  @override
  String get listeningShelfShortC1Uncertainty => 'Uncertainty';

  @override
  String get listeningShelfShortC1Access => 'Access rights';

  @override
  String get listeningShelfShortC1InvisibleLabor => 'Invisible labour';

  @override
  String get listeningShelfShortC1Conflict => 'Bias';

  @override
  String get listeningShelfShortC1Policy => 'Interpretation';

  @override
  String get listeningShelfShortC1Consent => 'Consent';

  @override
  String get listeningShelfShortC1Critique => 'Art criticism';

  @override
  String get listeningShelfShortC1Mediation => 'Mediation';

  @override
  String get listeningShelfShortC1Methodology => 'Methodology';

  @override
  String get listeningShelfShortC1Facework => 'Saving face';

  @override
  String get listeningShelfShortC1Attribution => 'Citing sources';

  @override
  String get listeningShelfShortC2Automation => 'Automation';

  @override
  String get listeningShelfShortC2Records => 'Record gaps';

  @override
  String get listeningShelfShortC2Discourse => 'Assumptions';

  @override
  String get listeningShelfShortC2Authority => 'Mandates';

  @override
  String get listeningShelfShortC2Impact => 'Unequal impact';

  @override
  String get listeningShelfShortC2Memory => 'Remembrance';

  @override
  String get listeningShelfShortC2Ethics => 'Research ethics';

  @override
  String get listeningShelfShortC2History => 'Reconciliation';

  @override
  String get listeningShelfShortC2Translation => 'Aesthetics';

  @override
  String get listeningShelfShortC2Limitation => 'Time limits';

  @override
  String get listeningShelfShortC2Jurisdiction => 'Jurisdiction';

  @override
  String get listeningShelfShortC2Representation => 'Representation';

  @override
  String get listeningShelfShortSocialFriends => 'Friends';

  @override
  String get listeningShelfShortSocialDating => 'Dating';

  @override
  String get listeningShelfShortSocialFandom => 'Fandom';

  @override
  String get kkeunmariTitle => 'Word Chain';

  @override
  String get kkeunmariEmptyBody =>
      'No words are ready for this game right now.';

  @override
  String get kkeunmariSubtitle => 'Last syllable → next word';

  @override
  String get kkeunmariYourTurn => 'Your turn';

  @override
  String get kkeunmariTigerTurn => 'Tiger thinking…';

  @override
  String kkeunmariStartHint(Object syl) {
    return 'Start with “$syl”';
  }

  @override
  String get kkeunmariInputHint => 'Type a Korean word…';

  @override
  String get kkeunmariSubmit => 'Send';

  @override
  String get kkeunmariDictionaryChecking => 'Checking the dictionary…';

  @override
  String get kkeunmariNotDictionaryWord =>
      'This is not a dictionary word for the game.';

  @override
  String get kkeunmariDictionaryUnavailable =>
      'The online dictionary is unavailable. Your timer is paused. Try another word or send this one again.';

  @override
  String get kkeunmariNotInPool =>
      'I don\'t know that one yet. Try another word. 🐯';

  @override
  String get kkeunmariNotKorean => 'Hangul only, please';

  @override
  String kkeunmariWrongStart(Object syl) {
    return 'Must start with “$syl”';
  }

  @override
  String get kkeunmariAlreadyUsed => 'Already used';

  @override
  String get kkeunmariTimeUp => 'Time’s up!';

  @override
  String get kkeunmariDeadEnd => '한방단어 (dead end): the chain ends here.';

  @override
  String kkeunmariChainLength(int n) {
    return 'Chain: $n';
  }

  @override
  String kkeunmariFinalScore(int xp) {
    return '+$xp XP';
  }

  @override
  String get kkeunmariPlayAgain => 'Play again';

  @override
  String get kkeunmariBackHome => 'Home';

  @override
  String kkeunmariTimerSeconds(int n) {
    return '${n}s';
  }

  @override
  String get kkeunmariResultTitle => 'Game over';

  @override
  String kkeunmariResultBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n words',
      one: '1 word',
    );
    return 'You chained $_temp0.';
  }

  @override
  String get gameKkeunmariTitle => 'Word Chain';

  @override
  String get gameKkeunmariDesc => 'Last syllable → next word';

  @override
  String get vocabMasteryFresh => 'New';

  @override
  String get vocabMasteryLearning => 'Learning';

  @override
  String get vocabMasteryReviewDue => 'Review due';

  @override
  String get vocabMasteryStrong => 'Strong';

  @override
  String get scenariosPathTitle => 'Your path';

  @override
  String scenariosPathProgress(int done, int total) {
    return '$done/$total available';
  }

  @override
  String get scenariosPathNextLabel => 'Next up';

  @override
  String get scenariosPathStartCta => 'Start';

  @override
  String get scenariosPathAllDone => 'All scenarios completed';

  @override
  String scenariosPathLevelProgress(Object level, int done, int total) {
    return '$level: $done/$total ★';
  }

  @override
  String get shareTooltip => 'Share';

  @override
  String get shareTitle => 'Share pack';

  @override
  String get shareGenerating => 'Creating code…';

  @override
  String get shareCodeLabel => 'Friend code';

  @override
  String get shareCopyCode => 'Copy code';

  @override
  String get shareCodeCopied => 'Code copied';

  @override
  String get shareViaApp => 'Share via app';

  @override
  String get shareExpiryNote => 'Code valid for 30 days.';

  @override
  String get shareError => 'Sharing failed. Are you online?';

  @override
  String get shareEmpty => 'This pack has no words.';

  @override
  String sharePackBody(Object name, int count, Object code) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return 'I’m sharing the vocabulary pack “$name” ($_temp0) from Hangul Sori with you! Enter code $code in the app to import it. hangul-sori.com';
  }

  @override
  String get redeemTooltip => 'Import with code';

  @override
  String get redeemTitle => 'Import pack';

  @override
  String get redeemHint => 'Enter the 6-character code';

  @override
  String get redeemAction => 'Import';

  @override
  String get redeemLoading => 'Importing pack…';

  @override
  String redeemSuccess(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return 'Imported “$name” ($_temp0)';
  }

  @override
  String get redeemNotFound => 'Code not found.';

  @override
  String get redeemExpired => 'This code has expired.';

  @override
  String get redeemError => 'Import failed. Are you online?';

  @override
  String get createWordbookCta => 'My word list';

  @override
  String get createWordbookTitle => 'New word list';

  @override
  String get createWordbookHint => 'Give your word list a name.';

  @override
  String get wbEditTooltip => 'Edit';

  @override
  String get wbEditTitle => 'Edit word list';

  @override
  String get wbAddWord => 'Add word';

  @override
  String get wbEditWordTitle => 'Edit word';

  @override
  String get wbEmptyTitle => 'No words yet';

  @override
  String get wbEmptyBody =>
      'Add your first word or let the app fill in the translation automatically.';

  @override
  String get wbFieldKorean => 'Korean';

  @override
  String get wbFieldMeaning => 'Meaning';

  @override
  String get wbFieldExample => 'Example sentence (optional)';

  @override
  String get wbAutoFill => 'Auto-fill';

  @override
  String get wbAutoFillRunning => 'Looking up translation…';

  @override
  String get wbAutoFillOffline =>
      'Auto-fill isn\'t available right now. Please enter the translation yourself.';

  @override
  String get wbSaveWord => 'Save';

  @override
  String get wbNeedKorean => 'Please enter a Korean word.';

  @override
  String get wbDeleteWordTitle => 'Delete word?';

  @override
  String get wbDeleteWordBody => 'This word will be removed from the list.';

  @override
  String get wbRenameTitle => 'Rename';

  @override
  String get wbRenameLabel => 'Name';

  @override
  String get wbStudyCards => 'Study cards';

  @override
  String get wbQuiz => 'Quiz';

  @override
  String get quizNeedMore => 'You need at least 4 words with a meaning.';

  @override
  String get quizQuestion => 'What does this word mean?';

  @override
  String quizScore(int correct, int total) {
    return '$correct / $total correct';
  }

  @override
  String get quizResultTitle => 'Quiz finished';

  @override
  String get quizResultBody => 'Nice work! Run the list again to improve.';

  @override
  String get quizAgain => 'Again';

  @override
  String get gameNewBest => 'New record!';

  @override
  String gameBestAccuracy(int percent) {
    return 'Best accuracy: $percent%';
  }

  @override
  String gameBestTries(int count) {
    return 'Best: $count tries';
  }

  @override
  String get clozeTitle => 'Fill the gap';

  @override
  String get clozeDesc => 'The missing word in a sentence';

  @override
  String get clozeInstruction =>
      'Complete the sentence you hear. You can also use the translation to choose the missing word.';

  @override
  String get courseClozeMeaningInstruction =>
      'Choose the missing word that matches the translation.';

  @override
  String get courseUnitWordGameScope =>
      'These games use only this unit’s words. In the arcade, word chains and crosswords can also use words from earlier units.';

  @override
  String get clozeEmptyBody =>
      'No sentences for this level yet. Pick another level.';

  @override
  String get clozeLevelLabel => 'Level';

  @override
  String get clozeLevelAll => 'All';

  @override
  String get clozeGroupAll => 'All topics';

  @override
  String get clozeGroupEverydayHome => 'Everyday life & home';

  @override
  String get clozeGroupEverydayHomeDescription =>
      'Daily routines, shopping, food, housing, money, and schedules';

  @override
  String get clozeGroupPeopleRelationships => 'People & relationships';

  @override
  String get clozeGroupPeopleRelationshipsDescription =>
      'Family, relationships, emotions, and polite communication';

  @override
  String get clozeGroupTravelServices => 'Travel & services';

  @override
  String get clozeGroupTravelServicesDescription =>
      'Travel, transport, and common service situations';

  @override
  String get clozeGroupWorkEducation => 'Work & education';

  @override
  String get clozeGroupWorkEducationDescription =>
      'Jobs, school, higher education, and working with others';

  @override
  String get clozeGroupLanguageMedia => 'Language & media';

  @override
  String get clozeGroupLanguageMediaDescription =>
      'Language use, perspectives, reading, and media';

  @override
  String get clozeGroupSocietyInstitutions => 'Society & institutions';

  @override
  String get clozeGroupSocietyInstitutionsDescription =>
      'Social issues, rules, civic participation, and public institutions';

  @override
  String get clozeGroupTechnologyScience => 'Technology & science';

  @override
  String get clozeGroupTechnologyScienceDescription =>
      'Technology, research, evidence, and responsible decisions';

  @override
  String get clozeGroupHealthNatureLeisure => 'Health, nature & leisure';

  @override
  String get clozeGroupHealthNatureLeisureDescription =>
      'The body, health, nature, safety, and leisure';

  @override
  String get clozeGroupFilterLabel => 'Topic group';

  @override
  String get clozeGroupEmptyBody =>
      'There are no sentences for this combination. Choose all topics or another group.';

  @override
  String get clozeGroupChooseAnother => 'Choose another group';

  @override
  String get speedMatchTitle => 'Speed pairs';

  @override
  String get speedMatchDesc => 'Match against the clock';

  @override
  String get speedMatchInstruction => 'Tap a Korean word, then its meaning.';

  @override
  String get speedMatchEmptyBody =>
      'There are not enough word pairs for this learning level yet.';

  @override
  String get speedMatchAllLevels => 'Use all learning levels';

  @override
  String speedMatchScore(int count) {
    return '$count pairs';
  }

  @override
  String speedMatchBest(int count) {
    return 'Best: $count pairs';
  }

  @override
  String get dailyTitle => 'Daily Challenge';

  @override
  String get dailyDesc => 'Daily puzzle · streak';

  @override
  String get dailyAlreadyDone =>
      'Already done today. You\'re in practice mode.';

  @override
  String dailyStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String get satzArcadeTitle => 'Build a Sentence';

  @override
  String get satzArcadeDesc => 'Order words into a sentence';

  @override
  String get homeWordbookCardTitle => 'My word list';

  @override
  String get homeWordbookCardDesc => 'Build and study your own list';

  @override
  String get csvImportTitle => 'Import CSV';

  @override
  String get csvImportHint =>
      'One line per word: Korean, meaning, example (optional). Comma-separated.';

  @override
  String get csvImportButton => 'Import';

  @override
  String get csvImportEmpty => 'No valid rows found.';

  @override
  String csvImportResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words imported',
      one: '1 word imported',
    );
    return '$_temp0';
  }

  @override
  String get wbPhotoCamera => 'Camera';

  @override
  String get wbPhotoGallery => 'Gallery';

  @override
  String get wbPhotoRemove => 'Remove photo';

  @override
  String get hardWordsTitle => 'Tricky words';

  @override
  String hardWordsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words just won’t stick',
      one: '1 word just won’t stick',
    );
    return '$_temp0';
  }

  @override
  String get hardWordsEmptyTitle => 'Nothing tricky';

  @override
  String get hardWordsEmptyBody =>
      'No especially hard words right now. If a word keeps giving you trouble, it will show up here.';

  @override
  String get hardWordsStudyCta => 'Drill these';

  @override
  String get hardWordsHardQuizCta => 'Hard quiz: spelling';

  @override
  String get hardWordsSectionAuto => 'Just won\'t stick';

  @override
  String get hardWordsSectionLiked => 'Liked';

  @override
  String get hardQuizTitle => 'Hard quiz';

  @override
  String get hardQuizHint => 'Pick the correct spelling.';

  @override
  String hardQuizCorrectFeedback(String word) {
    return 'Correct: $word';
  }

  @override
  String hardQuizWrongFeedback(String word) {
    return 'The correct spelling is: $word';
  }

  @override
  String get hardQuizFinish => 'See result';

  @override
  String get hardQuizDoneTitle => 'Round complete!';

  @override
  String hardQuizScore(int correct, int total) {
    return '$correct/$total correct';
  }

  @override
  String get wordWebTitle => 'Nuances & opposites';

  @override
  String get wordWebHubDesc =>
      'Synonyms, opposites and expressions for your words';

  @override
  String wordWebSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words with neighbors',
      one: '1 word with neighbors',
    );
    return '$_temp0';
  }

  @override
  String get wordWebEmptyTitle => 'No web yet';

  @override
  String get wordWebEmptyBody =>
      'Study words in a pack, the learning path, or a practice game. Then neighbors, opposites, and expressions for those exact words show up here.';

  @override
  String get wordWebLoadErrorTitle => 'Web did not load';

  @override
  String get wordWebLoadErrorBody =>
      'The nuances file could not be read. This is not an empty study history. Try again.';

  @override
  String get wordWebBrowseLevelCta => 'Browse all levels';

  @override
  String get wordWebOpenVocabCta => 'Open vocabulary packs';

  @override
  String get wordWebQuizCta => 'Practice these words';

  @override
  String get wordWebLearnedFilter => 'Learned';

  @override
  String get wordWebLevelFilter => 'All levels';

  @override
  String get wordWebSynonymSection => 'Similar words';

  @override
  String get wordWebAntonymSection => 'Opposites';

  @override
  String get wordWebRelatedSection => 'Related words';

  @override
  String get wordWebExpressionSection => 'Expressions';

  @override
  String get wordWebQuizTitle => 'Nuances practice';

  @override
  String get wordWebQuizHintSynonym => 'Which word sits close to it?';

  @override
  String get wordWebQuizHintAntonym => 'What is the opposite?';

  @override
  String get wordWebQuizHintRelated => 'What belongs with it?';

  @override
  String get wordWebQuizHintExpression =>
      'Which expression matches the meaning?';

  @override
  String wordWebQuizCorrectFeedback(String word) {
    return 'Correct: $word';
  }

  @override
  String wordWebQuizWrongFeedback(String word) {
    return 'The matching answer is: $word';
  }

  @override
  String get wordWebQuizFinish => 'See result';

  @override
  String get wordWebQuizDoneTitle => 'Round complete!';

  @override
  String get wordWebQuizEmptyTitle => 'No round yet';

  @override
  String get wordWebQuizEmptyBody =>
      'There are not enough comparison words for this set yet. Study the cards first, or learn a few more words.';

  @override
  String wordWebQuizScore(int correct, int total) {
    return '$correct/$total correct';
  }

  @override
  String wordWebClusterCount(
    int synonyms,
    int antonyms,
    int related,
    int expressions,
  ) {
    return '$synonyms similar · $antonyms opposite · $related related · $expressions expression';
  }

  @override
  String get wordWebExampleLabel => 'In a sentence';

  @override
  String get wordWebCoachTitle => 'Your nuances & opposites';

  @override
  String get wordWebCoachBody =>
      'Tap a word from your study history. The web shows neighbors, opposites, and an expression, separate from Hanja and nuance in the notebook.';

  @override
  String get wbMatching => 'Match pairs';

  @override
  String get wbMatchingHint => 'Tap a Korean word, then its meaning.';

  @override
  String get wbMatchingNeedMore => 'You need at least 2 words with a meaning.';

  @override
  String get wbMatchingDone => 'All pairs matched!';

  @override
  String get wbMatchingDoneBody => 'One more round?';

  @override
  String get wbTyping => 'Spell it';

  @override
  String get wbTypingNeedMore => 'You need at least 1 word with a meaning.';

  @override
  String get wbTypingPrompt => 'Type the Korean word:';

  @override
  String get wbTypingHint => 'In Korean…';

  @override
  String wbTypingAnswer(Object answer) {
    return 'Correct: $answer';
  }

  @override
  String get wbQuickPackName => '⭐ Quick saves';

  @override
  String get wbAddTooltip => 'Add to word list';

  @override
  String get wbCoachTitle => 'Save words here';

  @override
  String get wbCoachBody =>
      'Tap the bookmark to save a word and review it daily. You can also make your own flashcards from your word list.';

  @override
  String wbAdded(Object word) {
    return 'Added $word to your word list';
  }

  @override
  String wbAlreadyAdded(Object word) {
    return '$word is already in your word list';
  }

  @override
  String get wbAddFailed => 'Couldn\'t add it';

  @override
  String get wbViewAction => 'View';

  @override
  String get wbSearchTitle => 'My words';

  @override
  String get myWordsTitle => 'My words';

  @override
  String get myWordsTabSearch => 'Search';

  @override
  String get myWordsTabShelf => 'Shelf';

  @override
  String get myWordsTabDifficult => 'Difficult';

  @override
  String get myWordsPhotoAction => '+ Photo';

  @override
  String get myWordsPhotoSheetTitle => 'Words from a photo';

  @override
  String get myWordsPhotoBookOptionSubtitle =>
      'Scan a textbook page and get a word list';

  @override
  String get myWordsPhotoNotebookOptionSubtitle =>
      'Your own vocab notebook becomes your own word list';

  @override
  String get wbSearchHint => 'Search word or meaning…';

  @override
  String get wbSearchClear => 'Clear search';

  @override
  String get wbSearchEmpty => 'No matches';

  @override
  String get wbSearchNoWords =>
      'No saved words yet. Tap the bookmark icon while learning.';

  @override
  String wbSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String get wbPosAll => 'All';

  @override
  String get wbSearchCta => 'Search my words';

  @override
  String comboPop(int count) {
    return '$count in a row';
  }

  @override
  String get pathTitle => 'Learning path';

  @override
  String pathHanokStage(int n) {
    return 'Hanok · Stage $n/12';
  }

  @override
  String get pathHanokSub => 'Your courtyard grows with every pack you master.';

  @override
  String pathLevelPacks(int done, int total) {
    return '$done/$total packs';
  }

  @override
  String get pathNodeNow => 'Now';

  @override
  String get pathSeeAll => 'Full path';

  @override
  String get pathJumpToNow => 'To the current step';

  @override
  String pathStoryEyebrow(Object level) {
    return '$level · Everyday life in Korea';
  }

  @override
  String get pathStoryTitle => 'You build from greetings to living.';

  @override
  String get pathStoryBody =>
      'Every section ends with a situation you can handle yourself.';

  @override
  String get pathOpenCurrentMission => 'Open current mission';

  @override
  String get pathCourseMissionsTitle => 'Learning path missions';

  @override
  String get pathCourseMissionsBody =>
      'One clear next step connects vocabulary, grammar, games, and scenarios.';

  @override
  String get pathStatusCurrent => 'continue';

  @override
  String get pathStatusCompleted => 'done';

  @override
  String get pathStatusBypassed => 'Start level bypassed';

  @override
  String get pathStatusNext => 'later';

  @override
  String pathCompletedCanDo(Object canDo) {
    return 'I can: $canDo';
  }

  @override
  String pathCurrentCanDo(Object canDo) {
    return 'Now: $canDo';
  }

  @override
  String get pathNextAfterEvidence => 'Next after your evidence';

  @override
  String get pathShowMorePractice => 'Show more practice';

  @override
  String get pathHideMorePractice => 'Hide more practice';

  @override
  String get gyeEmptyHeadline =>
      'Learning alone is complete. Together can feel warmer.';

  @override
  String get gyeFindOrCreate => 'Join or create a group';

  @override
  String get gyeContinueSolo => 'Continue without a group';

  @override
  String get homePathCardTitle => 'Learning path';

  @override
  String get homePathCardSub => 'See where you are';

  @override
  String get homeBrowseTitle => 'Browse all';

  @override
  String get homeBrowseSub => 'Modules & games';

  @override
  String get notifStreakSaverTitle => '🔥 Don\'t lose your streak!';

  @override
  String get notifStreakSaverBody => 'A quick lesson keeps it alive.';

  @override
  String notifDailyStreakBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days in a row',
      one: '1 day in a row',
    );
    return '🔥 $_temp0. Want to keep it going today?';
  }

  @override
  String get ttsListen => 'Pronunciation';

  @override
  String ttsListenTarget(Object target) {
    return 'Pronunciation: $target';
  }

  @override
  String get navProfile => 'Profile';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileMenuGoal => 'Learning goal';

  @override
  String get profileMenuLevel => 'Change starting level';

  @override
  String get profileMenuStats => 'Learning stats';

  @override
  String get profileMenuAccount => 'Account & group';

  @override
  String get profileNavRewards => 'Rewards';

  @override
  String get profileGuestName => 'Guest';

  @override
  String get profileGuestBadge => 'Keep your streak, XP & hanok';

  @override
  String profileJourneyTitle(Object name) {
    return 'Your path, $name';
  }

  @override
  String profileJourneySummary(Object level, Object goal) {
    return '$level · $goal';
  }

  @override
  String get profileGuestDesc =>
      'Right now, your progress is only on this device. Back it up with Google to keep it when you switch phones.';

  @override
  String get profileConnectedBadge => 'Account connected';

  @override
  String profileConnectedProviderBadge(Object provider) {
    return 'Connected with $provider';
  }

  @override
  String get profileConnectedDesc =>
      'Your progress can now be backed up to the cloud.';

  @override
  String get profileStatStreak => 'Day streak';

  @override
  String get profileStatLevel => 'Level';

  @override
  String get profileStatWords => 'Words';

  @override
  String get profileViewStats => 'View all stats';

  @override
  String get profileLearningSection => 'My learning';

  @override
  String get profileEditAction => 'edit';

  @override
  String get profileLearningGoal => 'My goal';

  @override
  String get profileLearningGoalNotSet => 'Choose what brings you to Korean';

  @override
  String get profileLearningStartPoint => 'My starting point';

  @override
  String get profileLearningStartPointConfirmTitle => 'Change starting point?';

  @override
  String get profileLearningStartPointConfirmBody =>
      'Your next lesson will come from the level you choose. You keep your completed lessons, practice results and saved vocabulary.';

  @override
  String get profileLearningStartPointConfirmCancel => 'Cancel';

  @override
  String get profileLearningStartPointConfirmAction =>
      'Change and reset learning path progress';

  @override
  String get profileLearningStartPointChangeFailed =>
      'The starting point could not be changed. Try again.';

  @override
  String get profileLearningCompanion => 'Learning companion';

  @override
  String get profileSpaceSection => 'My space';

  @override
  String get profileGye => 'Group (계)';

  @override
  String get profileGyeDescription => 'Open your optional learning group';

  @override
  String get profileGyeLoading => 'Loading group…';

  @override
  String get profileGyeNone => 'No group selected';

  @override
  String get profilePrivacyAccount => 'Privacy & account';

  @override
  String get profilePrivacyAccountDescription =>
      'Data, backup, and account controls';

  @override
  String get profileLearningData => 'My learning data';

  @override
  String get profileLearningDataDescription =>
      'Export local learning progress as JSON';

  @override
  String get profileLearningDataPreparing => 'Preparing export…';

  @override
  String get profileLearningDataExportReady =>
      'Your learning data is ready to share.';

  @override
  String get profileLearningDataExportFailed =>
      'The export could not be prepared.';

  @override
  String get profileAccountDelete => 'Delete account';

  @override
  String get profileAccountDeleteDescription =>
      'Open the protected deletion flow';

  @override
  String profileSafeSituations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count safe situations',
      one: '1 safe situation',
      zero: 'no safe situations yet',
    );
    return '$_temp0';
  }

  @override
  String get profileProgressSection => 'My progress';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get accountNudgeTitle => 'Save your progress';

  @override
  String get accountNudgeBody =>
      'Connect with Google so your streak and vocabulary survive a phone change.';

  @override
  String get accountNudgeConnect => 'Connect with Google';

  @override
  String get accountNudgeLater => 'Later';

  @override
  String get accountSafeConnectTitle => 'Connect this account safely?';

  @override
  String get errorOffline =>
      'No internet. Your progress is safe on this device.';

  @override
  String get accountSafeConnectExplain =>
      'Your local and cloud data are reviewed before anything is replaced. An existing account is never overwritten automatically.';

  @override
  String get accountSafeConnectConfirm => 'Connect safely';

  @override
  String get accountOperationInProgress =>
      'Checking your account and learning progress safely…';

  @override
  String get accountSwitchTitle => 'Continue with your existing account?';

  @override
  String get accountSwitchBody =>
      'This Google or Apple account is already linked to another Hangul Sori profile. You will be signed in there and the learning progress on this device will be merged into that account.';

  @override
  String get accountSwitchConfirm => 'Switch account';

  @override
  String get accountSwitchDeferredTitle => 'Signed in, merge pending';

  @override
  String get accountSwitchDeferredBody =>
      'You are now signed in to your existing account. The learning progress on this device will be merged on the next start once a connection is available.';

  @override
  String get accountOperationBlockedTitle => 'Your account is protected';

  @override
  String get accountOperationBlockedBody =>
      'The switch was paused. Your existing data is untouched. You can try again later.';

  @override
  String get accountOperationRetryTitle => 'Connection not completed';

  @override
  String get accountOperationRetryBody =>
      'The safe check could not be completed. You can retry the same operation.';

  @override
  String get accountOperationSupportBody =>
      'If the operation stays blocked, contact support. Never share sign-in codes or recovery keys.';

  @override
  String get accountDeletionPendingTitle => 'Deletion will continue';

  @override
  String get accountDeletionPendingBody =>
      'The safe deletion operation is not complete yet. Retry the same operation; your request will not be created twice.';

  @override
  String get accountLockedCloudDeletionTitle => 'Cloud deletion will continue';

  @override
  String get accountLockedCloudDeletionBody =>
      'A saved cloud data deletion is not complete yet. Account actions stay locked until it finishes. You can continue the deletion now; it will not be created twice.';

  @override
  String get accountLockedResumeNow => 'Continue now';

  @override
  String get accountLockedRefresh => 'Refresh status';

  @override
  String get accountFailureReasonAppCheck =>
      'The app integrity check failed. Update the app or try again later.';

  @override
  String get accountFailureReasonOffline =>
      'No internet connection. Check your network and try again.';

  @override
  String get accountFailureReasonAuth =>
      'Your sign-in needs to be confirmed. Sign in again and retry.';

  @override
  String get accountFailureReasonServer =>
      'The server is temporarily unavailable. Try again in a few minutes.';

  @override
  String get settingsCloudResumeDeleteTitle => 'Continue cloud deletion';

  @override
  String get settingsCloudResumeDeleteBody =>
      'The saved deletion request will continue. It will not be created twice.';

  @override
  String settingsCloudLastBackup(String time) {
    return 'Last backup: $time';
  }

  @override
  String get settingsCloudLastBackupNever => 'No backup yet';

  @override
  String get settingsResetDoneJournalKept =>
      'Reset complete. One open account task was kept and will continue automatically.';

  @override
  String get gyeAccountTransitionPaused =>
      'An account change is in progress. Group actions are safely paused and return when it is complete.';

  @override
  String get authAppleSignIn => 'Sign in with Apple';

  @override
  String get authProviderGoogle => 'Google';

  @override
  String get authProviderApple => 'Apple';

  @override
  String get authProviderGoogleAndApple => 'Google & Apple';

  @override
  String get consentTitle => 'Welcome to Hangul Sori';

  @override
  String get consentBody =>
      'Your learning progress stays on your device by default. Optional features such as cloud backup, study groups, photo word capture, and pronunciation audio process specific data on EU servers. See the privacy policy for details.';

  @override
  String get consentEyebrow => 'Before you begin';

  @override
  String get consentCardTitle => 'Privacy & learning account';

  @override
  String get consentCardBody =>
      'Clearly explained · adjustable in your profile at any time. Groups always remain optional.';

  @override
  String get consentDataOptIn =>
      'Optional: share anonymous usage statistics and crash reports so we can improve Hangul Sori. Off by default. Change it here or anytime in Settings.';

  @override
  String get consentContinueCta => 'Continue';

  @override
  String get consentDemoCta => 'View demo';

  @override
  String get consentPrivacyCta => 'Privacy policy';

  @override
  String get consentTermsCta => 'Terms of service';

  @override
  String get consentAgreeCta => 'Agree & start';

  @override
  String get consentFootnote =>
      'By continuing you agree to our Terms of Service and Privacy Policy.';

  @override
  String get consentAnalyticsOptIn =>
      'Share anonymous usage statistics (optional)';

  @override
  String get consentCrashOptIn => 'Share anonymous crash reports (optional)';

  @override
  String get consentOptionalHint =>
      'Both are optional and can be changed anytime in Settings.';

  @override
  String get reviewDemoAppBarTitle => 'Demo';

  @override
  String get reviewDemoEyebrow => 'READ-ONLY TOUR';

  @override
  String get reviewDemoTitle => 'Explore Hangul Sori';

  @override
  String get reviewDemoBody =>
      'Open representative app screens with sample progress. You can try the controls, but this tour never changes your consent, account, or learning progress.';

  @override
  String get reviewDemoSectionStart => 'GETTING STARTED';

  @override
  String get reviewDemoSectionLearn => 'LEARN & SPEAK';

  @override
  String get reviewDemoSectionHanok => 'YOUR HANOK';

  @override
  String get reviewDemoSectionExplore => 'PRACTISE & EXPLORE';

  @override
  String get reviewDemoSectionCommunity => 'COMMUNITY & ACCOUNT';

  @override
  String get reviewDemoSectionJourney => 'FULL LEARNING JOURNEY';

  @override
  String get reviewDemoPanelCompanion => 'Choose a learning companion';

  @override
  String get reviewDemoPanelToday => 'Today\'s learning stage';

  @override
  String get reviewDemoPanelMission => 'Mission briefing';

  @override
  String get reviewDemoPanelListening => 'Listening challenge';

  @override
  String get reviewDemoPanelRoleplay => 'Conversation role-play';

  @override
  String get reviewDemoPanelHanok => 'Personal Hanok map';

  @override
  String get reviewDemoPanelSarangbang => 'Sarangbang study room';

  @override
  String get reviewDemoPanelPractice => 'Practice hub';

  @override
  String get reviewDemoPanelDiscover => 'Discover Korean culture';

  @override
  String get reviewDemoPanelPath => 'Learning path';

  @override
  String get reviewDemoPanelGye => 'Weekly group promise';

  @override
  String get reviewDemoPanelProfile => 'Profile and optional account';

  @override
  String get reviewDemoPanelOffline => 'Offline learning state';

  @override
  String get reviewDemoPanelJourney => 'Complete learning journey';

  @override
  String reviewDemoReadOnlyBoundary(String routeName) {
    return '$routeName is unavailable in the read-only demo. Return to the tour to explore another sample screen.';
  }

  @override
  String get consentInviteTitle => 'Show me where you get stuck';

  @override
  String get consentInviteBody =>
      'I never see what you\'re learning. Anonymous numbers just show me where a lot of learners get stuck at the same spot, and that\'s exactly where I fix things. Your name, email, and learning content stay on your phone.';

  @override
  String get consentInviteYes => 'Allow all';

  @override
  String get consentInviteNo => 'Only essentials';

  @override
  String get consentInviteCustomize => 'Choose individually';

  @override
  String get consentInviteSave => 'Save';

  @override
  String get grammarEasy => 'Got it';

  @override
  String get grammarHard => 'Difficult';

  @override
  String get grammarPreviousCard => 'Previous card';

  @override
  String get grammarChoiceCta => 'Practice with examples';

  @override
  String get grammarPlanLevelLabel => 'Level';

  @override
  String get grammarPlanEditTooltip => 'Change level or pace';

  @override
  String get grammarPlanOnboardingTitle => 'How many patterns per day?';

  @override
  String grammarPlanItemsPerDayOption(int n) {
    return '$n per day';
  }

  @override
  String get grammarPlanStartCta => 'Start';

  @override
  String grammarPlanDayHeader(int day, int total) {
    return 'Day $day of $total';
  }

  @override
  String grammarPlanCardCounter(int n, int m) {
    return 'Card $n of $m';
  }

  @override
  String get grammarPlanCompletionTitle => 'Day done!';

  @override
  String get grammarPlanCompletionBody => 'Practice with examples?';

  @override
  String get grammarPlanCompletionCta => 'Practice';

  @override
  String get grammarPlanCompletionSkip => 'Later';

  @override
  String get grammarPlanFinishedTitle =>
      'You\'ve finished every pattern in this level!';

  @override
  String get grammarPlanFinishedRestartCta => 'Start over';

  @override
  String get grammarBrowseAllCta => 'Browse all grammar';

  @override
  String get grammarChoiceTitle => 'Grammar practice';

  @override
  String get grammarChoiceEyebrow => 'Recognize the sentence';

  @override
  String get grammarChoiceInstruction =>
      'Which Korean grammar pattern matches the highlighted part?';

  @override
  String grammarChoicePromptSemantics(String sentence, String focus) {
    return 'Sentence: $sentence. Highlighted part: $focus.';
  }

  @override
  String get grammarChoiceCorrect => 'Correct.';

  @override
  String grammarChoiceIncorrect(String pattern) {
    return 'The matching pattern is: $pattern';
  }

  @override
  String get grammarChoiceKoreanExampleLabel => 'Example in Korean';

  @override
  String get grammarChoiceExplanationLabel => 'Why this fits';

  @override
  String get grammarChoiceNoteLabel => 'Usage';

  @override
  String get grammarChoiceFinish => 'See result';

  @override
  String get grammarChoiceDoneTitle => 'Round complete';

  @override
  String grammarChoiceScore(int correct, int total) {
    return '$correct of $total correct';
  }

  @override
  String get grammarChoicePracticeOnly =>
      'This practice does not change your learning path progress.';

  @override
  String get grammarChoiceAgain => 'New round';

  @override
  String get grammarChoiceBack => 'Back to grammar';

  @override
  String get grammarChoiceUnavailableTitle => 'No practice available yet';

  @override
  String get grammarChoiceUnavailableBody =>
      'This level does not have enough reviewed examples yet.';

  @override
  String get grammarChoiceSaveError =>
      'We couldn\'t save this difficulty marker. You can still continue.';

  @override
  String get navHome => 'Home';

  @override
  String get navDiscover => 'Explore';

  @override
  String get discoverEyebrow => 'Tools & culture';

  @override
  String get discoverTitle => 'Find exactly what you need.';

  @override
  String get discoverSubtitle =>
      'Scan, look something up, listen, or take a short break.';

  @override
  String get discoverSearchHint => 'Search: e.g. pronunciation, book, OCR…';

  @override
  String get discoverStartHere => 'Go straight to your goal';

  @override
  String get discoverAllTools => 'All features';

  @override
  String get discoverNoResults => 'No matching feature found.';

  @override
  String get discoverNoResultsHint =>
      'Try a need such as pronunciation, book, review, or conversation.';

  @override
  String get discoverCategoryAll => 'All';

  @override
  String get discoverCategoryLearn => 'Learn';

  @override
  String get discoverCategoryPractice => 'Practice';

  @override
  String get discoverCategoryWords => 'Words';

  @override
  String get discoverCategoryProgress => 'Your path';

  @override
  String get discoverCategoryForMe => 'For me';

  @override
  String get discoverCategoryLanguage => 'Language';

  @override
  String get discoverCategoryLeisure => 'Leisure';

  @override
  String get discoverPriorityBookTitle => 'Scan a book';

  @override
  String get discoverPriorityBookBody =>
      'Understand text from your course book';

  @override
  String get discoverPriorityPronunciationTitle => 'Hear pronunciation';

  @override
  String get discoverPriorityPronunciationBody => 'Compare sounds slowly';

  @override
  String get discoverPriorityWordsTitle => 'Dictionary & My words';

  @override
  String get discoverPriorityWordsBody => 'Find saved words again';

  @override
  String get navLearn => 'Learn';

  @override
  String get navPractice => 'Practice';

  @override
  String get navWordbook => 'Words';

  @override
  String get navGye => 'Group';

  @override
  String get gyeTabSubtitle => 'Learn together · 계';

  @override
  String get gyeExplainWhat =>
      'A 계 (gye) is a small group for learning Korean, and joining is up to you. Learning on your own works just as well.';

  @override
  String get gyeExplainWhy =>
      'A shared hanok shows how you cheer each other on. There is no competition here, and you do not need the group to make progress.';

  @override
  String get gyeExplainHow =>
      'Create a group or join with a 6-digit code when you are ready.';

  @override
  String get gyePrivacyTitle => 'What others see';

  @override
  String get gyePrivacyBody =>
      'It only shows that you contributed. Your answers, words, and assessment results stay private.';

  @override
  String get gyeExplainMore => 'Learn more';

  @override
  String get gyeWeeklyEyebrow => 'Together this week';

  @override
  String get gyeWeeklyTitle => 'Keep the courtyard lights on together.';

  @override
  String get gyeWeeklyBody =>
      'This count reflects completed packs in your current Gye. It is not a score, ranking, or record of answers.';

  @override
  String get gyePromisePickerLabel => 'This week\'s shared real-life scene';

  @override
  String get gyePromiseCafeOrder => 'Three people practise ordering politely';

  @override
  String get gyePromiseDirections =>
      'Three people practise asking for directions';

  @override
  String get gyePromiseSelfIntroduction =>
      'Three people practise introducing themselves';

  @override
  String get gyePromiseEyebrow => 'This week, together';

  @override
  String get gyePromiseCafeOrderTitle =>
      'Let three people practise ordering politely.';

  @override
  String get gyePromiseDirectionsTitle =>
      'Let three people practise asking for directions.';

  @override
  String get gyePromiseSelfIntroductionTitle =>
      'Let three people practise introducing themselves.';

  @override
  String get gyePromiseBody =>
      'Each person helps with one completed, matching learning action.';

  @override
  String get gyePromiseEligibility =>
      'This week, only the matching A1 learning-path scene at 70% or higher counts. Three different people can each light one lantern. Free scenes and other Today tasks do not count.';

  @override
  String get gyePromiseSelfIntroductionRoute =>
      'A1 · Unit 2: Introduce yourself → “Introduce yourself” scene';

  @override
  String get gyePromiseCafeOrderRoute =>
      'A1 · Unit 4: Order politely → matching scene';

  @override
  String get gyePromiseDirectionsRoute =>
      'A1 · Unit 6: Ask for directions → matching scene';

  @override
  String get gyePromisePathCta => 'Continue learning';

  @override
  String get gyePromiseFallbackNotCount =>
      'Only the scene above, completed as a learning-path mission, counts for this week\'s goal.';

  @override
  String gyePromiseProgress(int done, int target) {
    return '$done of $target lanterns are lit';
  }

  @override
  String gyePromiseRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'contributions',
      one: 'contribution',
    );
    return '$count more learning path scene $_temp0 this week';
  }

  @override
  String get gyePromiseContributionCompleteTitle => 'Anonymous contribution';

  @override
  String get gyePromiseContributionCompleteBody =>
      'A matching scene was completed. Identity and result stay private.';

  @override
  String get gyePromiseContributionPendingTitle => 'One light is still waiting';

  @override
  String get gyePromiseContributionPendingBody =>
      'Your next contribution can come from Today.';

  @override
  String get gyePromisePrivacyRule =>
      'No ranking. No pressure. Nobody can block another learner’s path.';

  @override
  String get gyePromiseSceneCta => 'Open today’s scene';

  @override
  String get gyeTodayFallbackCta => 'Go to Today';

  @override
  String get gyeTodayUnavailable =>
      'Today is unavailable right now. Please try again shortly.';

  @override
  String get gyePromiseIntentionAction => 'View weekly intention';

  @override
  String get gyeRulesAndMembers => 'Rules & members';

  @override
  String get gyeRulesTitle => 'Rules for a safe courtyard';

  @override
  String get gyeRulesBody =>
      'Encourage without comparing. Answers, results, and individual contributions stay private. Reporting and blocking are always available.';

  @override
  String get gyeOpenToday => 'Open today\'s learning';

  @override
  String get gyeCourtyardEyebrow => 'Your courtyard';

  @override
  String gyeCourtyardLightsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lanterns are lit today.',
      one: 'One lantern is lit today.',
      zero: 'The first lantern is waiting today.',
    );
    return '$_temp0';
  }

  @override
  String get gyeCourtyardLightsThree => 'Three lanterns are lit today.';

  @override
  String get gyeCourtyardTitle =>
      'A shared place for small, safe encouragement.';

  @override
  String get gyeCourtyardBody =>
      'Your courtyard grows with everyone who completes this week\'s mission.';

  @override
  String get gyeSafeMessage => 'Send a safe message';

  @override
  String get coachGyeTabTitle => 'Learn together';

  @override
  String get coachGyeTabBody =>
      'A study group (Gye) is a small, non-competitive group. Your learning progress grows a shared hanok.';

  @override
  String get motivationSheetTitle => 'Why are you learning Korean?';

  @override
  String get motivationSheetSubtitle =>
      'Pick your reason, and we\'ll choose encouragement that fits it.';

  @override
  String get motivationKpop => 'K-Pop';

  @override
  String get motivationKdrama => 'K-Dramas & Movies';

  @override
  String get motivationTravel => 'Travel to Korea';

  @override
  String get motivationCulture => 'Culture & Language';

  @override
  String get motivationLoved => 'Friends & Family';

  @override
  String get motivationCareer => 'Work & Study';

  @override
  String get motivationCurious => 'Just curious';

  @override
  String get motivationLineKpop =>
      'Soon you\'ll understand your favorite songs!';

  @override
  String get motivationLineKdrama => 'Soon you\'ll watch without subtitles!';

  @override
  String get motivationLineTravel =>
      'Soon you\'ll be able to order in Seoul with confidence!';

  @override
  String get motivationLineCulture => 'Every word opens a new world.';

  @override
  String get motivationLineLoved =>
      'Soon you\'ll speak to them from the heart!';

  @override
  String get motivationLineCareer => 'Korean opens new doors.';

  @override
  String get motivationLineCurious => 'Curiosity is the best teacher!';

  @override
  String get motivationChangeLabel => 'Why I\'m learning';

  @override
  String get homeDailyGoalLabel => 'Daily goal';

  @override
  String get homeDailyGoalDone => 'Daily goal reached!';

  @override
  String get cultureNoteTitle => 'K-Culture';

  @override
  String milestoneStreakTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak!',
      one: '1-day streak!',
    );
    return '$_temp0';
  }

  @override
  String milestoneLevelTitle(int count) {
    return 'Level $count reached!';
  }

  @override
  String milestoneVocabTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words learned!',
      one: '1 word learned!',
    );
    return '$_temp0';
  }

  @override
  String get milestoneStreakBody => 'Regular practice pays off. Keep it up!';

  @override
  String get milestoneLevelBody => 'Your Korean grows every single day.';

  @override
  String get milestoneVocabBody => 'Word by word, you\'re getting there!';

  @override
  String get feedbackCompletionContinue => 'Continue';

  @override
  String get practiceEyebrow => 'Without today\'s mission';

  @override
  String get practiceTitle => 'What do you want to strengthen?';

  @override
  String get practiceSubtitle => 'Choose an intention, not a game first.';

  @override
  String get practiceDueTitle => 'Review due words';

  @override
  String get practiceDueEmpty => 'Open a review whenever you want';

  @override
  String practiceDueContext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words are waiting for context',
      one: '1 word is waiting for context',
      zero: 'No words are waiting for context',
    );
    return '$_temp0';
  }

  @override
  String get practiceWordsPurposeTitle => 'Open my words';

  @override
  String get practiceSecLearn => 'Practice something in particular';

  @override
  String get practiceSecGames => 'Play';

  @override
  String get practiceSecWords => 'Your words';

  @override
  String get practiceSecSpace => 'Your learning space';

  @override
  String get practiceFocusedDescription => 'Pronunciation, grammar, or writing';

  @override
  String get practiceFreeDescription => 'Word chains, letters, short games';

  @override
  String get practiceWordsDescription => 'Saved words and books';

  @override
  String get practiceAllActivities => 'Show all activities';

  @override
  String get practiceHideAllActivities => 'Hide all activities';

  @override
  String get pathEvidenceTitle => 'How you recognize progress';

  @override
  String get pathEvidenceBody =>
      'Free browsing counts as history. A section becomes secure only through its matching active assessment and at least 70% in every linked scenario checkpoint.';

  @override
  String get coachBookTitle => 'Snap a page';

  @override
  String get coachBookStep1 => '📸 Take a photo of your textbook or a menu';

  @override
  String get coachBookStep2 => '🔍 Text is detected and analyzed automatically';

  @override
  String get coachBookStep3 => 'New words are saved straight to your word list';

  @override
  String get coachBookLimitNote => 'Daily limit: 20 pages';

  @override
  String get coachVocabPackTitle => 'Learn in 3 steps';

  @override
  String get coachVocabPackStep1 =>
      'Step 1 · Learn: tap or ? to flip, then swipe up. Heart = play later, bookmark = wordbook';

  @override
  String get coachVocabPackStep2 => 'Step 2 · Quiz: pick the right translation';

  @override
  String get coachVocabPackStep3 =>
      'Step 3 · Boss: listen and choose the meaning';

  @override
  String get coachPackStageQuiz => 'Quiz time! Pick the right translation.';

  @override
  String get coachPackStageBoss => 'The boss round is next. Listen closely!';

  @override
  String get coachBtnGotIt => 'Got it!';

  @override
  String get previewSkip => 'Skip';

  @override
  String get previewNext => 'Next';

  @override
  String get previewStart => 'Let\'s go';

  @override
  String get previewPage1Title => 'One photo beats 30 taps';

  @override
  String get previewPage1Body =>
      'Snap a textbook page or a menu. Sori identifies the words, grammar, and sentences, then saves them to your bookshelf. The photo stays on your device.';

  @override
  String get previewPage2Title => 'Your hanok grows';

  @override
  String get previewPage2Body =>
      'Each pack you master helps your hanok grow, from the foundation and pillars to the tiled roof and your own jongga courtyard. There are 12 stages.';

  @override
  String get previewPage3Title => 'Five minutes a day is enough';

  @override
  String get previewPage3Body =>
      'Taego checks in once a day and keeps your streak alive. Miss one? Streak Shield catches it for you.';

  @override
  String hubLearnLevel(int level) {
    return 'Level $level';
  }

  @override
  String hubLearnNextPack(String name) {
    return 'Next up: $name';
  }

  @override
  String get hubLearnAllDone => 'All packs completed!';

  @override
  String hubPracticeStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days in a row',
      one: '1 day in a row',
    );
    return '$_temp0';
  }

  @override
  String get hubPracticeStreakZero => 'Start today!';

  @override
  String hubWordbookSaved(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n words saved',
      one: '1 word saved',
    );
    return '$_temp0';
  }

  @override
  String get hubWordbookEmpty => 'No words saved yet';

  @override
  String get settingsTutorialResetSection => 'Intro';

  @override
  String get settingsTutorialResetTitle => 'Reset intro';

  @override
  String get settingsTutorialResetSubtitle =>
      'Show the carousel & tips again on next launch';

  @override
  String get settingsTutorialResetDone => 'Intro reset';

  @override
  String get settingsResetCulturalHints => 'Reset culture hints';

  @override
  String get settingsResetCulturalHintsSubtitle =>
      'Show interior object hints again on your next visit';

  @override
  String get settingsResetCulturalHintsDone => 'Culture hints reset';

  @override
  String get navTourNext => 'Next';

  @override
  String get navTourSkip => 'Skip';

  @override
  String get navTourDone => 'Done';

  @override
  String get coachHomeMissionTitle => 'Your first mission starts here';

  @override
  String get coachHomeMissionBody =>
      'Tap this card. Hangul Sori picks a task for you each day.';

  @override
  String get coachPracticeHubTitle => 'Practice';

  @override
  String get coachPracticeHubBody =>
      'Find games, words, and grammar here to review what you know.';

  @override
  String get coachHomeTab0Title => 'Home';

  @override
  String get coachHomeTab0Body => 'Your path & today\'s tasks in one place';

  @override
  String get coachHomeTab1Title => 'Practice';

  @override
  String get coachHomeTab1Body => 'Games, words & grammar to review';

  @override
  String get coachHomeTab2Title => 'Gye';

  @override
  String get coachHomeTab2Body => 'Reach your goals together';

  @override
  String get coachHomeTab3Title => 'Profile';

  @override
  String get coachHomeTab3Body => 'Stats, settings & account';

  @override
  String get coachHomePathTitle => 'Learning path';

  @override
  String get coachHomePathBody =>
      'Clear packs in order. Your tiger grows with you.';

  @override
  String get coachHomeBookTitle => 'Book snapshot';

  @override
  String get coachHomeBookBody =>
      'Turn a photo of your textbook into a word list';

  @override
  String get bookCaptureWebNotice =>
      '📱 ‘Snap a page’ only works in the mobile app (camera + on-device OCR).';

  @override
  String get bookshelfCreatePackNameHint => 'e.g. Step 1: Lesson 5';

  @override
  String get settingsMadeWith => 'Made with ❤ in Germany';

  @override
  String get coachChosungStep1Title => 'Guess from the first sounds';

  @override
  String get coachChosungStep1Body =>
      'Fill in the dotted slots to complete the word';

  @override
  String get coachChosungStep2Title => 'Level & difficulty';

  @override
  String get coachChosungStep2Body =>
      'Choose a level from A1 to C2 and decide whether to show vowels';

  @override
  String get coachChosungStep3Title => 'Type your answer';

  @override
  String get coachChosungStep3Body => 'Type the full Korean word and confirm';

  @override
  String get coachSilbenStep1Title => 'Syllable crossword';

  @override
  String get coachSilbenStep1Body =>
      'Fill the grid: each row is a Korean word. Words cross at shared syllables. The red cell is selected.';

  @override
  String get coachSilbenStep2Title => 'Read the clues';

  @override
  String get coachSilbenStep2Body =>
      'The arrow shows the direction in the grid. The meaning and example sentence help. ○○ hides the target word.';

  @override
  String get coachSilbenStep3Title => 'Tap syllables';

  @override
  String get coachSilbenStep3Body =>
      'Tap a syllable below to fill the selected cell. Correct ones lock in green, wrong ones shake';

  @override
  String get coachWordleStep1Title => '6 attempts';

  @override
  String get coachWordleStep1Body =>
      'Guess the hidden word. You have 6 attempts.';

  @override
  String get coachWordleStep2Title => 'Use the clues';

  @override
  String get coachWordleStep2Body =>
      'Syllable count, word class and meaning help you narrow it down';

  @override
  String get coachWordleStep3Title => 'Input & colors';

  @override
  String get coachWordleStep3Body =>
      'Type → Enter · 🟩 correct · 🟨 wrong position · ⬜ not present';

  @override
  String get coachKkeunmariStep1Title => 'Last syllable counts';

  @override
  String get coachKkeunmariStep1Body =>
      'Start your word with the highlighted final syllable';

  @override
  String get coachKkeunmariStep2Title => 'Turn & timer';

  @override
  String get coachKkeunmariStep2Body =>
      'You have 30 seconds per turn. Can you beat the tiger?';

  @override
  String get coachKkeunmariStep3Title => 'Type a word';

  @override
  String get coachKkeunmariStep3Body =>
      'Enter a valid Korean word. The tiger responds automatically.';

  @override
  String get coachListeningStep1Title => 'Choose a situation';

  @override
  String get coachListeningStep1Body =>
      'Tap a card to select the scenario you want to listen to';

  @override
  String get coachListeningStep2Title => 'Speed';

  @override
  String get coachListeningStep2Body =>
      'One speed icon at the top. ? shows the translation on the line, not as a chip row.';

  @override
  String get coachListeningStep3Title => 'Line by line';

  @override
  String get coachListeningStep3Body =>
      'Fling up for the next line. Double-tap likes the line; it does not save to the wordbook.';

  @override
  String get coachHangulTitle => 'Three tabs for learning Hangul';

  @override
  String get coachHangulBody =>
      'Overview shows all characters · Cards help you practice · Write trains your strokes';

  @override
  String get coachGrammarStep1Title => 'Flip the card';

  @override
  String get coachGrammarStep1Body =>
      'Tap the card for its explanation and examples. Swipe left for the next card, or right for the previous one.';

  @override
  String get coachGrammarStep2Title => 'Filter & mark';

  @override
  String get coachGrammarStep2Body =>
      'After flipping, swipe up when you understand the pattern. Some cards also have a short exercise.';

  @override
  String get coachSmalltalkStep1Title => 'Pick a topic';

  @override
  String get coachSmalltalkStep1Body =>
      'Tap the topic field to choose from 18 categories';

  @override
  String get coachSmalltalkStep2Title => 'Pronunciation & wordbook';

  @override
  String get coachSmalltalkStep2Body =>
      'Tap a card to hear it. Use ＋ to save the phrase to your word list.';

  @override
  String get coachScenarioStep1Title => 'How scenarios work';

  @override
  String get coachScenarioStep1Body =>
      'Vocab → Dialogue → Grammar → Quests → Result. Work through them in that order.';

  @override
  String get coachScenarioStep2Title => 'Next & progress';

  @override
  String get coachScenarioStep2Body =>
      'Tap Next to advance · the bar at the top shows your progress';

  @override
  String get coachReviewStep1Title => 'Reveal the card';

  @override
  String get coachReviewStep1Body =>
      'Think of the meaning first. Then tap the card to check your answer.';

  @override
  String get coachReviewStep2Title => 'Got it or not?';

  @override
  String get coachReviewStep2Body =>
      '\"Got it\" extends the interval · \"Didn\'t know\" brings the card back sooner. After flipping you can also swipe: right = got it, left = didn\'t know.';

  @override
  String get coachLegacyVocabTitle => 'Flashcard';

  @override
  String get coachLegacyVocabBody =>
      'Tap to flip · long-press to hear it at slow speed';

  @override
  String get coachLearningPathTitle => 'Your learning path';

  @override
  String get coachLearningPathBody =>
      'Start with the highlighted current step and work forward from there.';

  @override
  String get coachBookshelfStep1Title => 'Create a wordbook';

  @override
  String get coachBookshelfStep1Body =>
      'Tap ＋ in the top right to create your own wordbook';

  @override
  String get coachBookshelfStep2Title => 'Search saved words';

  @override
  String get coachBookshelfStep2Body =>
      'Tap 🔍 to search all saved words and filter by part of speech';

  @override
  String get coachCpEditStep1Title => 'Add words';

  @override
  String get coachCpEditStep1Body =>
      'Tap ＋ Add word · or import via CSV · photo · auto-fill';

  @override
  String get coachCpEditStep2Title => '4 study modes';

  @override
  String get coachCpEditStep2Body =>
      'Cards · Matching · Typing · Quiz. Pick the mode that suits you.';

  @override
  String get coachCpPlayTitle => 'Study with flashcards';

  @override
  String get coachCpPlayBody =>
      'Tap to flip · \"Got it\" adds the word to review';

  @override
  String get coachCpQuizTitle => 'Guess the meaning';

  @override
  String get coachCpQuizBody =>
      'Choose the correct meaning. Your result is saved for review.';

  @override
  String get coachCpMatchingTitle => 'Match pairs';

  @override
  String get coachCpMatchingBody =>
      'Tap a Korean word on the left, then tap its meaning on the right';

  @override
  String get coachCpTypingTitle => 'Type the word';

  @override
  String get coachCpTypingBody =>
      'See the meaning and type the Korean word. This takes more recall than simply recognizing it.';

  @override
  String get coachHardWordsTitle => 'Stubborn words';

  @override
  String get coachHardWordsBody =>
      'Words you keep forgetting appear here, ready for focused practice.';

  @override
  String get coachDojangTitle => 'Collect Dancheong stamps';

  @override
  String get coachDojangBody =>
      'Complete vocabulary packs to unlock all 25 stamps';

  @override
  String get coachGyeStep1Title => 'Weekly goal';

  @override
  String get coachGyeStep1Body =>
      'See your shared progress here. Learning together can help you stay on track.';

  @override
  String get coachGyeStep2Title => 'Send a sticker';

  @override
  String get coachGyeStep2Body =>
      'Tap the smiley button to send an encouraging sticker to your group';

  @override
  String get coachProfileTitle => 'Your account';

  @override
  String get coachProfileBody =>
      'Connect with Google to keep your streak and vocabulary when you switch phones.';

  @override
  String get coachStatsTitle => 'Learning stats';

  @override
  String get coachStatsBody =>
      'Streak, XP and accuracy show how far you\'ve come';

  @override
  String get coachQuestsTitle => 'Quests & rewards';

  @override
  String get coachQuestsBody =>
      'Complete quests to earn decorations for your Hanok rooms';

  @override
  String get coachScenariosTitle => 'Situational dialogues';

  @override
  String get coachScenariosBody =>
      'Tap a scenario to practice real everyday situations. Every level is available right away.';

  @override
  String get questRebuildRecordingInstruction =>
      'Rebuild the sentence you hear. Listen for the word order.';

  @override
  String get questSatzBauenInstruction => 'Tap the words in the correct order';

  @override
  String get questCheckAnswer => 'Check answer';

  @override
  String get questReplayAudio => 'Listen again';

  @override
  String get questListenAudio => 'Listen to audio';

  @override
  String get questBuildAnswerLabel => 'Build your answer';

  @override
  String get questEmptyAnswerSlot => 'Empty answer slot';

  @override
  String get diktatInstruction => 'Listen and type what you hear';

  @override
  String get diktatAnswerLabel => 'Your Korean answer';

  @override
  String get diktatListenSlow => 'Listen to audio slowly';

  @override
  String get diktatSpacingHint => 'Almost! Check the word spacing';

  @override
  String get diktatShowMeaning => 'Show meaning';

  @override
  String get diktatMeaningKo => 'In Korean';

  @override
  String get diktatSpellingHint => 'Almost there. Check your spelling.';

  @override
  String get questDiagOrder => 'The words are right, but the order is not.';

  @override
  String get questDiagParticle => 'Almost! Check the particle (조사)';

  @override
  String get questDiagCount => 'Check how many words you used';

  @override
  String get questDiagWord =>
      'One word does not fit. Check the highlighted word.';

  @override
  String get scenarioRoleplayTitle => 'Role-play';

  @override
  String get scenarioRoleplayHint =>
      'Your turn. Build the reply from the tiles.';

  @override
  String get scenarioRoleplayTurn => 'Your reply';

  @override
  String get scenarioRoleplayDoneTitle => 'Role-play complete!';

  @override
  String get scenarioRoleplayDoneBody =>
      'You carried the conversation yourself.';

  @override
  String get scenarioWriteAfterRoleplayTitle => 'Try it in your own words';

  @override
  String get scenarioWriteAfterRoleplayBody =>
      'Write one short Korean reply for this situation. This optional check does not affect your score.';

  @override
  String get scenarioWriteAfterRoleplayInputLabel => 'Your Korean sentence';

  @override
  String get scenarioWriteAfterRoleplayInputHint =>
      'Write a short reply in Korean';

  @override
  String get scenarioWriteAfterRoleplayCheck => 'Check sentence';

  @override
  String get scenarioWriteAfterRoleplayChecking => 'Checking…';

  @override
  String get scenarioWriteAfterRoleplayDownload => 'Download on-device checker';

  @override
  String get scenarioWriteAfterRoleplayDownloading => 'Downloading checker…';

  @override
  String get scenarioWriteAfterRoleplayOriginalLabel => 'Your original';

  @override
  String get scenarioWriteAfterRoleplaySuggestionLabel => 'Suggestion';

  @override
  String get scenarioWriteAfterRoleplayChangesLabel => 'Checked changes';

  @override
  String get scenarioWriteAfterRoleplayChangeReasonUnavailable =>
      'The on-device checker does not provide a verified reason for each change.';

  @override
  String get scenarioWriteAfterRoleplaySceneGrammarReference =>
      'Reference grammar from this scene';

  @override
  String get scenarioWriteAfterRoleplayWhyLabel => 'Scene grammar';

  @override
  String get scenarioWriteAfterRoleplayNoChanges => 'No changes suggested.';

  @override
  String get scenarioWriteAfterRoleplayFallbackTitle =>
      'Practice with this scene';

  @override
  String get scenarioWriteAfterRoleplayFallbackBody =>
      'Automatic proofreading isn\'t available here. You can still compare your sentence with the verified scene language and grammar.';

  @override
  String get scenarioWriteAfterRoleplayDownloadRequired =>
      'Download the on-device checker before checking your sentence.';

  @override
  String get scenarioWriteAfterRoleplayReady =>
      'Checker ready. Tap Check sentence again.';

  @override
  String get scenarioWriteAfterRoleplayAskCompanion =>
      'Ask about this scene\'s grammar';

  @override
  String get scenarioWriteAfterRoleplayCompanionTitle =>
      'Explanation from this scene';

  @override
  String get testerFeedbackCardTitle => 'Tiger Pulse';

  @override
  String get testerFeedbackCardBody =>
      'Two quick choices help us make Hangul Sori better.';

  @override
  String get testerFeedbackCardCta => 'Give the tiger a clue';

  @override
  String get testerFeedbackCategoryBug => 'Report a problem';

  @override
  String get testerFeedbackCategoryContent => 'Rate the learning content';

  @override
  String get testerFeedbackCategoryOther => 'Something else';

  @override
  String get testerFeedbackIssueAreaLabel => 'What is affected?';

  @override
  String get testerFeedbackIssueAreaUi => 'Display';

  @override
  String get testerFeedbackIssueAreaAnswer => 'Answer';

  @override
  String get testerFeedbackIssueAreaAudio => 'Audio';

  @override
  String get testerFeedbackIssueAreaTranslation => 'Translation';

  @override
  String get testerFeedbackIssueAreaNavigation => 'Navigation';

  @override
  String get testerFeedbackIssueAreaOther => 'Something else';

  @override
  String get testerFeedbackContentSignalLabel => 'How did this activity feel?';

  @override
  String get testerFeedbackContentSignalTooEasy => 'Too easy';

  @override
  String get testerFeedbackContentSignalRight => 'Just right';

  @override
  String get testerFeedbackContentSignalTooHard => 'Too hard';

  @override
  String get testerFeedbackContentSignalUnclear => 'Unclear';

  @override
  String get testerFeedbackContentFocusLabel => 'What made it feel that way?';

  @override
  String get testerFeedbackContentFocusExplanation => 'Explanation';

  @override
  String get testerFeedbackContentFocusExamples => 'Examples';

  @override
  String get testerFeedbackContentFocusQuestions => 'Tasks';

  @override
  String get testerFeedbackContentFocusPace => 'Pace';

  @override
  String get testerFeedbackContentFocusAudio => 'Audio';

  @override
  String get testerFeedbackContentFocusTranslation => 'Translation';

  @override
  String get testerFeedbackContentFocusOther => 'Something else';

  @override
  String get testerFeedbackPulseLearningPrompt => 'How did this activity feel?';

  @override
  String get testerFeedbackPulseBookPrompt =>
      'How reliable did this result feel?';

  @override
  String get testerFeedbackPulseQuestPrompt =>
      'Did this quest feel worth completing?';

  @override
  String get testerFeedbackPulseMilestonePrompt =>
      'Did this celebration motivate you?';

  @override
  String get testerFeedbackPulseReasonPrompt => 'What made it feel that way?';

  @override
  String get testerFeedbackPulsePositiveReasonPrompt => 'What worked well?';

  @override
  String get testerFeedbackExperienceReasonPrompt =>
      'What influenced your answer?';

  @override
  String get testerFeedbackBookSignalPositive => 'Looks right';

  @override
  String get testerFeedbackBookSignalMixed => 'Partly right';

  @override
  String get testerFeedbackBookSignalNegative => 'Doesn\'t look right';

  @override
  String get testerFeedbackBookSignalUnsure => 'Not sure';

  @override
  String get testerFeedbackQuestSignalPositive => 'Very motivating';

  @override
  String get testerFeedbackQuestSignalMixed => 'A nice extra';

  @override
  String get testerFeedbackQuestSignalNegative => 'Not motivating';

  @override
  String get testerFeedbackQuestSignalUnsure => 'I didn\'t understand it';

  @override
  String get testerFeedbackMilestoneSignalPositive => 'Loved it';

  @override
  String get testerFeedbackMilestoneSignalMixed => 'Nice';

  @override
  String get testerFeedbackMilestoneSignalNegative => 'Too much';

  @override
  String get testerFeedbackMilestoneSignalUnsure => 'Not meaningful';

  @override
  String get testerFeedbackExperienceFocusKoreanText => 'Korean text';

  @override
  String get testerFeedbackExperienceFocusWordMeanings => 'Word meanings';

  @override
  String get testerFeedbackExperienceFocusGrammar => 'Grammar';

  @override
  String get testerFeedbackExperienceFocusTranslation => 'Translation';

  @override
  String get testerFeedbackExperienceFocusResultMissing => 'Missing result';

  @override
  String get testerFeedbackExperienceFocusGoal => 'Goal';

  @override
  String get testerFeedbackExperienceFocusDifficulty => 'Difficulty';

  @override
  String get testerFeedbackExperienceFocusReward => 'Reward';

  @override
  String get testerFeedbackExperienceFocusInstructions => 'Instructions';

  @override
  String get testerFeedbackExperienceFocusLength => 'Length';

  @override
  String get testerFeedbackExperienceFocusTiming => 'Timing';

  @override
  String get testerFeedbackExperienceFocusVisuals => 'Visuals';

  @override
  String get testerFeedbackExperienceFocusMessage => 'Message';

  @override
  String get testerFeedbackExperienceFocusFrequency => 'Frequency';

  @override
  String get testerFeedbackExperienceFocusOther => 'Something else';

  @override
  String get testerFeedbackBugExpectedLabel => 'What should have happened?';

  @override
  String get testerFeedbackBugExpectedHint =>
      'Briefly describe the expected behavior.';

  @override
  String get testerFeedbackBugActualLabel => 'What happened instead?';

  @override
  String get testerFeedbackBugActualHint =>
      'Briefly describe the actual behavior.';

  @override
  String get testerFeedbackBugFrequencyLabel => 'How often did this happen?';

  @override
  String get testerFeedbackBugFrequencyEveryTime => 'Every time';

  @override
  String get testerFeedbackBugFrequencySometimes => 'Sometimes';

  @override
  String get testerFeedbackBugFrequencyOnce => 'Once';

  @override
  String get testerFeedbackBugImpactLabel => 'How much did this affect you?';

  @override
  String get testerFeedbackBugImpactCanContinue => 'I could continue';

  @override
  String get testerFeedbackBugImpactSlowsLearning => 'It slowed me down';

  @override
  String get testerFeedbackBugImpactBlocksLearning => 'I couldn\'t continue';

  @override
  String get testerFeedbackBugRequired =>
      'Please complete every required bug report field.';

  @override
  String get testerFeedbackMessageLabel => 'Optional note';

  @override
  String get testerFeedbackMessageHint => 'Would you like to add anything?';

  @override
  String get testerFeedbackOtherMessageLabel => 'Your note';

  @override
  String get testerFeedbackOtherMessageHint =>
      'What else would you like to tell us?';

  @override
  String get testerFeedbackMessageRequired => 'Please write a short message.';

  @override
  String get testerFeedbackContentFeedbackRequired =>
      'Please choose both a signal and a focus.';

  @override
  String get testerFeedbackMessageTooLong =>
      'Your message can be at most 1,000 characters.';

  @override
  String get testerFeedbackSubmit => 'Send pulse';

  @override
  String get testerFeedbackCancel => 'Cancel';

  @override
  String get testerFeedbackBack => 'Back';

  @override
  String get testerFeedbackSubmitting => 'Sending feedback…';

  @override
  String get testerFeedbackSubmitted =>
      'Thanks. Your feedback helps us improve.';

  @override
  String get testerFeedbackStampAccepted => 'Stamp earned!';

  @override
  String get testerFeedbackPending =>
      'Saved on this device. We\'ll send it when you\'re online.';

  @override
  String get testerFeedbackSubmitFailed =>
      'Your feedback could not be sent yet.';

  @override
  String get testerFeedbackRetry => 'Try again';

  @override
  String get testerFeedbackPrivacyReminder =>
      'Do not include contact details, answers, personal data, or screenshots.';

  @override
  String get testerFeedbackMissionScenario => 'Complete a scenario';

  @override
  String get testerFeedbackMissionWordWork => 'Practise with words';

  @override
  String get testerFeedbackMissionListening => 'Complete a listening activity';

  @override
  String get testerFeedbackMissionGames => 'Complete a game round';

  @override
  String get testerFeedbackMissionLanguageForm => 'Practise grammar or Hangul';

  @override
  String get testerFeedbackCompleteGrammar => 'Finish grammar practice';

  @override
  String get testerFeedbackCompleteDailyHangul => 'Finish today\'s character';

  @override
  String get testerFeedbackPromptScenario =>
      'Did any part feel like something you could really say in this situation?';

  @override
  String get testerFeedbackPromptWordWork =>
      'Do these words feel useful and memorable?';

  @override
  String get testerFeedbackPromptGrammar =>
      'Do the explanation and examples make the rule clear?';

  @override
  String get testerFeedbackPromptHangul =>
      'Does the connection between letter shape and sound feel natural?';

  @override
  String get testerFeedbackPromptGame =>
      'Would you play this game again? What would you change?';

  @override
  String get testerFeedbackPromptListening =>
      'Are the pace and voices easy to follow?';

  @override
  String get testerFeedbackPromptGeneric =>
      'What would make this activity better?';

  @override
  String testerFeedbackPassportProgress(int completed, int total) {
    return 'Tester passport $completed / $total';
  }

  @override
  String testerFeedbackNextMission(String mission) {
    return 'Next beta mission: $mission';
  }

  @override
  String get placementTitle => 'Quick placement check';

  @override
  String get placementSkip => 'I don\'t know yet';

  @override
  String get placementScope =>
      '18 questions across A1 to C2. A recommendation needs at least two correct answers in each level up to that point. This checks understanding, not speaking or writing, and is not a language certificate.';

  @override
  String get coursePreviewTitle => 'Explore learning content';

  @override
  String get coursePreviewBody =>
      'Browse A1 to C2 topics, learning goals and activities. Looking around does not change your starting point or progress.';

  @override
  String get hanokHowTitle => 'How does my Hanok grow?';

  @override
  String get hanokHowBody =>
      'Open your learning path and complete a learning unit, including its required practice and checks. Completed units in A1 to B2 advance the Hanok shown here. Choosing a higher starting level or repeating an already completed unit does not add construction progress. You can explore the construction stages separately; browsing them does not build your Hanok.';

  @override
  String get hanokHowAction => 'Open my learning path';

  @override
  String get dictionaryOfflineSourceRole =>
      'Offline noun checks for Word Chain; headwords only, without definitions.';

  @override
  String placementProgress(Object current, Object total) {
    return 'Question $current of $total';
  }

  @override
  String get placementNoRecording =>
      'No recording. Just choose the best answer.';

  @override
  String get placementSeeRecommendation => 'See recommendation';

  @override
  String get placementRecommendedStart => 'Recommended start';

  @override
  String placementScoreSummary(Object correct, Object total) {
    return 'You got $correct of $total right. This is only a recommendation: you can choose any level.';
  }

  @override
  String placementStartAt(Object level) {
    return 'Start at $level';
  }

  @override
  String get placementChooseYourself => 'Or choose yourself';

  @override
  String get courseMissionTitle => 'Your next mission';

  @override
  String get courseMissionTitleShort => 'Learning path mission';

  @override
  String get courseMissionLoadError => 'The learning path could not be loaded.';

  @override
  String get courseMissionCompleteTitle => 'Mission complete';

  @override
  String get courseMissionCompleteBody =>
      'You have completed every learning step in this mission.';

  @override
  String get courseMissionNow => 'now';

  @override
  String get courseMissionPreviewTag => 'preview';

  @override
  String get courseMissionStartPractice => 'Start practice';

  @override
  String courseMissionBriefScene(String scene) {
    return 'Your next scene: $scene';
  }

  @override
  String courseMissionBriefTime(int minutes) {
    return '$minutes min to the scene';
  }

  @override
  String courseMissionBriefStepMeta(int current, int total, int minutes) {
    return 'Step $current of $total · $minutes min';
  }

  @override
  String courseMissionBriefRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more steps stay ready after this brief.',
      one: '1 more step stays ready after this brief.',
    );
    return '$_temp0';
  }

  @override
  String get courseMissionBriefStart => 'Start step 1';

  @override
  String get courseMissionBriefWhy => 'Why this scene?';

  @override
  String get courseMissionBriefStepVocab => 'Hear the key words';

  @override
  String get courseMissionBriefStepGrammar => 'Build the sentence';

  @override
  String get courseMissionBriefStepCloze => 'Choose the missing words';

  @override
  String get courseMissionBriefStepSatz => 'Put the sentence together';

  @override
  String get courseMissionBriefStepScenario => 'Speak in the scene';

  @override
  String get courseMissionBriefStepSmalltalk => 'Answer in the situation';

  @override
  String get courseMissionBriefListenTitle => 'Hear the situation';

  @override
  String get courseMissionBriefListenBody => 'Recognize the polite form';

  @override
  String get courseMissionBriefBuildTitle => 'Build your sentence';

  @override
  String get courseMissionBriefBuildBody => 'Choose the missing words';

  @override
  String get courseMissionBriefCheckpointTitle => 'Complete the final check';

  @override
  String get courseMissionBriefCheckpointBody =>
      'Answer the last task for this mission';

  @override
  String get courseMissionBriefSceneTitle => 'Speak in the scene';

  @override
  String get courseMissionBriefSceneBody => 'One real answer, no guessing';

  @override
  String get courseMissionBriefListenCta => 'Listen now';

  @override
  String get courseMissionBriefBuildCta => 'Build now';

  @override
  String get courseMissionBriefCheckpointCta => 'Start the final check';

  @override
  String get courseMissionBriefSceneCta => 'Start the scene';

  @override
  String courseMissionBriefMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get courseMissionPreviewNotice =>
      'You can preview this mission. Scores and progress count only when it is active.';

  @override
  String get courseReassessmentTitle => 'Prove your ability';

  @override
  String get courseReassessmentEyebrow => 'PRODUCTIVE EVIDENCE';

  @override
  String get courseReassessmentLoading => 'Preparing your task.';

  @override
  String get courseReassessmentLoadError =>
      'This assessment could not be loaded safely.';

  @override
  String get courseReassessmentError =>
      'The evidence could not be saved. Please try again.';

  @override
  String courseReassessmentStep(int current, int total) {
    return 'Evidence $current of $total';
  }

  @override
  String courseReassessmentProjectStep(int current, int total) {
    return 'Project step $current of $total';
  }

  @override
  String get courseReassessmentRole => 'Your role';

  @override
  String get courseReassessmentPrivacy =>
      'Free writing and notes are not sent to Firebase or analytics. Verified speaking is unavailable until its separate consent and privacy-preserving service are ready.';

  @override
  String get courseReassessmentAnswer => 'Your Korean answer';

  @override
  String get courseReassessmentAnswerHint =>
      'Express the meaning in your own words.';

  @override
  String courseReassessmentLength(int minimum, int maximum) {
    return '$minimum to $maximum Korean characters';
  }

  @override
  String courseReassessmentEvidencePoint(int index) {
    return 'Evidence point $index';
  }

  @override
  String get courseReassessmentEvidencePointHint =>
      'Write this point in Korean and include it in your complete answer.';

  @override
  String get courseReassessmentSourceForPoint => 'Source for this point';

  @override
  String get courseReassessmentSources => 'Compare the materials';

  @override
  String courseReassessmentSource(int index) {
    return 'Source $index';
  }

  @override
  String get courseReassessmentProjectReviewTitle =>
      'Review the sources before you respond';

  @override
  String get courseReassessmentProjectReviewBody =>
      'Read every newly introduced source and open its provenance. This receipt records only the source IDs, not your notes.';

  @override
  String get courseReassessmentProjectMarkReviewed =>
      'I read and compared this source';

  @override
  String get courseReassessmentProjectShowProvenance => 'Show provenance';

  @override
  String get courseReassessmentProjectHideProvenance => 'Hide provenance';

  @override
  String get courseReassessmentProjectCompleteReview =>
      'Complete source review';

  @override
  String get courseReassessmentProjectReviewing => 'Checking sources …';

  @override
  String get courseReassessmentProjectReviewIncomplete =>
      'Read every source and open each provenance note before continuing.';

  @override
  String get courseReassessmentConnectSources =>
      'Mark the relationships between sources';

  @override
  String get courseReassessmentRelationship => 'Role of this source';

  @override
  String get courseReassessmentSubmit => 'Check my answer';

  @override
  String get courseReassessmentSubmitEvidence => 'Check source connections';

  @override
  String get courseReassessmentChecking => 'Checking …';

  @override
  String get courseReassessmentOralUnavailableTitle =>
      'Verified speaking is not available yet';

  @override
  String get courseReassessmentOralUnavailableBody =>
      'The current 10-second read-aloud exercise only practices pronunciation, so it cannot issue this ability seal. A separate unscripted assessment lasting 45 to 120 seconds will be enabled only after its consent, privacy, and scoring service passes review.';

  @override
  String get courseReassessmentPrerequisiteTitle =>
      'An earlier piece of evidence is still missing';

  @override
  String get courseReassessmentPrerequisiteBody =>
      'Complete the linked evidence first. Your position in the learning path will not be rewound.';

  @override
  String get courseReassessmentOpenPrerequisite => 'Open missing evidence';

  @override
  String get courseReassessmentPassedTitle => 'Evidence passed';

  @override
  String courseReassessmentPassedBody(int score) {
    return '$score%. Only the result and its exact task provenance were saved.';
  }

  @override
  String get courseReassessmentTryAgainTitle => 'Not secure enough yet';

  @override
  String courseReassessmentTryAgainBody(int score) {
    return '$score%. Your answer was not saved. You can revise it now.';
  }

  @override
  String get courseReassessmentContinue => 'Open the next evidence task';

  @override
  String get courseReassessmentRetry => 'Revise my answer';

  @override
  String get courseReassessmentFinish => 'Done';

  @override
  String get courseReassessmentCompleteTitle => 'Speaking and writing verified';

  @override
  String get courseReassessmentCompleteBody =>
      'All required productive evidence for this ability has been checked. Your learning path position stayed unchanged.';

  @override
  String get courseReassessmentModeGuidedProduction =>
      'Guided original response';

  @override
  String get courseReassessmentModeDictation => 'Dictation';

  @override
  String get courseReassessmentModeConnectedProduction => 'Connected writing';

  @override
  String get courseReassessmentModeOpenWriting => 'Open writing';

  @override
  String get courseReassessmentModeOral => 'Oral delivery';

  @override
  String get courseReassessmentModeConnectedEvidence => 'Connect sources';

  @override
  String get courseReassessmentRoleSupport => 'supports the claim';

  @override
  String get courseReassessmentRoleContrast => 'shows a contrast';

  @override
  String get courseReassessmentRoleLimitation => 'limits the claim';

  @override
  String get courseReassessmentRoleComplement => 'adds complementary evidence';

  @override
  String get courseReassessmentRoleContext => 'provides context';

  @override
  String get courseReassessmentRoleStakeholder =>
      'shows a stakeholder perspective';

  @override
  String get courseReassessmentRoleCounterexample =>
      'provides a counterexample';

  @override
  String get courseSectionToday => 'What counts today';

  @override
  String get courseSectionFamilies => 'Expression families';

  @override
  String get courseSectionSurfaces => 'Real-life cards';

  @override
  String get courseSectionRepair => 'Quick repair';

  @override
  String get courseSectionPractice => 'Mission practice';

  @override
  String get coursePracticeVocab => 'Vocabulary practice';

  @override
  String get coursePracticeGrammar => 'Grammar cards';

  @override
  String get coursePracticeCloze => 'Fill the gap';

  @override
  String get coursePracticeSatz => 'Build a sentence';

  @override
  String get coursePracticeScenario => 'Scenario checkpoint';

  @override
  String get coursePracticeSmalltalk => 'Small talk';

  @override
  String get courseCheckpointCheck => 'Quick check';

  @override
  String get courseCheckpointGrammarPrompt =>
      'Which pattern fits this example?';

  @override
  String get courseCheckpointSmalltalkPrompt =>
      'Which relationship is this line safe for?';

  @override
  String get courseCheckpointCorrect =>
      'Correct. This mission has recorded evidence.';

  @override
  String get courseCheckpointIncorrect =>
      'Review it once more. The safe choice is marked.';

  @override
  String get courseCheckpointSaved => 'Already saved in this session.';

  @override
  String get courseCheckpointSaveError =>
      'Your progress could not be saved. Please try again.';

  @override
  String get courseStatePreview => 'Preview';

  @override
  String get courseStateIntroduced => 'Introduced';

  @override
  String get courseStatePractice => 'Practice';

  @override
  String get courseStateCheckpointPassed => 'Checkpoint passed';

  @override
  String get courseStateReviewDue => 'Quick repair';

  @override
  String get courseStateStable => 'Stable';

  @override
  String get courseAxisBatchim => 'final consonant (받침)';

  @override
  String get courseAxisSentenceRole => 'sentence role';

  @override
  String get courseAxisRelationship => 'relationship and situation';

  @override
  String get courseAxisSetting => 'place and purpose';

  @override
  String get courseUsageOfficial => 'official setting';

  @override
  String get courseUsageEverydayPolite => 'polite everyday speech';

  @override
  String get courseUsageCloseOnly => 'only with a close relationship';

  @override
  String get courseUsageOfficialOrService => 'official or service setting';

  @override
  String get courseUsageFriendlyPolite => 'friendly, polite speech';

  @override
  String get courseUsageServiceRequest => 'service request';

  @override
  String get courseUsagePaymentNotice => 'payment notice';

  @override
  String get moduleBadgeNew => 'NEW';

  @override
  String get moduleBadgeDue => 'DUE';

  @override
  String get homeMadangEyebrow => 'Today in the Sarangbang';

  @override
  String get homeSarangbangCta => 'Study in the Sarangbang';

  @override
  String get homeTodayEyebrow => 'Your real-life action today';

  @override
  String get homeTodayFirst => 'Today first';

  @override
  String get homeTodayMissionStart => 'Start this scene';

  @override
  String get homeTodayCourseAction => 'Practice this action';

  @override
  String get homeTodayPackAction => 'Practice these words';

  @override
  String get homeTodayReviewAction => 'Review';

  @override
  String get homeTodayScenarioAction => 'Practice this scene';

  @override
  String get homeTodayPackDescription => 'Practice the words you need next.';

  @override
  String homeTodayReviewMission(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Review $n words in context',
      one: 'Review 1 word in context',
    );
    return '$_temp0';
  }

  @override
  String get homeTodayReviewDescription => 'Give your safe sentences a voice.';

  @override
  String homeTodayReviewLead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n words are ready before anything new is added.',
      one: '1 word is ready before anything new is added.',
    );
    return '$_temp0';
  }

  @override
  String get homeTodayNextAction => 'Your next action';

  @override
  String get homeTodayReviewReasonTitle => 'Why review today?';

  @override
  String get homeTodayReviewReason =>
      'So greetings, requests, and answers are easier to reach in the next scene.';

  @override
  String get homeTodayReviewTime =>
      'About 3 minutes · then your path continues.';

  @override
  String get homeUnavailableEyebrow => 'Connection paused';

  @override
  String get homeUnavailableTitle => 'Your path is waiting for you.';

  @override
  String get homeUnavailableDescription =>
      'New group and account actions briefly need internet. Your saved reviews are ready.';

  @override
  String get homeUnavailableDescriptionNoReview =>
      'New group and account actions briefly need internet. Try the connection again.';

  @override
  String get homeUnavailableSafeTitle => 'Safe to do now';

  @override
  String get homeUnavailableSafeBody =>
      'Review saved words and view previous content.';

  @override
  String get homeUnavailableCta => 'Review saved words';

  @override
  String get homeUnavailableRetry => 'Try again';

  @override
  String get homeUnavailableRetryGeneric => 'Try again';

  @override
  String get homeRemoteUnavailableEyebrow => 'Service paused';

  @override
  String get homeRemoteUnavailableTitle => 'Your path is still saved.';

  @override
  String get homeRemoteUnavailableDescription =>
      'The online service is not responding right now. Your saved reviews are ready.';

  @override
  String get homeRemoteUnavailableDescriptionNoReview =>
      'The online service is not responding right now. Try again shortly.';

  @override
  String get homeLocalUnavailableEyebrow => 'Today needs another try';

  @override
  String get homeLocalUnavailableTitle => 'Your saved learning is still safe.';

  @override
  String get homeLocalUnavailableDescription =>
      'Today could not be prepared from the local learning data. Your saved reviews are still ready.';

  @override
  String get homeLocalUnavailableDescriptionNoReview =>
      'Today could not be prepared from the local learning data. Try loading it again.';

  @override
  String get homeEmptyCta => 'Review saved words';

  @override
  String get homeTodayScenarioDescription =>
      'Listen, choose, and speak the scene.';

  @override
  String get homeHanokPreviewTitle => 'My Hanok';

  @override
  String get homeHanokPreviewBody => 'Your learning makes your Hanok grow.';

  @override
  String get homeHanokPreviewCta => 'Open my Hanok';

  @override
  String homeFocusDate(String weekday) {
    return 'Today · $weekday';
  }

  @override
  String get homeFocusBuildTitle => 'Your house grows with real ability.';

  @override
  String get homeFocusMore => 'More learning options';

  @override
  String get homeFocusLess => 'Hide learning options';

  @override
  String get homeFocusLaterTitle => 'Later today';

  @override
  String homeFocusLaterBody(int count) {
    return '$count reviews stay ready after your first action.';
  }

  @override
  String get sarangbangTitle => 'Study room';

  @override
  String get sarangbangEmptyTitle => 'Nothing to arrange yet';

  @override
  String get sarangbangEmptyBody =>
      'Finish quests and open your bojagi bundle. Then you can furnish the room.';

  @override
  String get sarangbangPickTitle => 'What goes here?';

  @override
  String get sarangbangClear => 'Leave this spot empty';

  @override
  String get sarangbangHubDesc => 'Continue learning in the Sarangbang.';

  @override
  String get bojagiTitle => 'Bojagi bundle';

  @override
  String get bojagiPickTitle => 'Pick one';

  @override
  String bojagiChooseDecoration(String name) {
    return 'Choose $name';
  }

  @override
  String get bojagiAllOwnedTitle => 'Nothing new inside';

  @override
  String get bojagiRetry => 'Try again';

  @override
  String get bojagiClaimedTitle => 'Got it!';

  @override
  String bojagiClaimedAnnouncement(String name) {
    return 'Got it: $name';
  }

  @override
  String get bojagiGoToRoom => 'Place it in the room';

  @override
  String get bojagiCollectionCompleteTitle => 'Collection complete';

  @override
  String get hanokWorldTitle => 'My Hanok world';

  @override
  String get ilduWorldTitle => 'My Ildu Gotaek';

  @override
  String get ilduWorldPanHint => 'Swipe sideways to see the next courtyard.';

  @override
  String get ilduWorldRotateBuildingHint =>
      'Drag it on the map with one finger; pinch with two fingers to resize it; swipe the preview to rotate it.';

  @override
  String get ilduWorldZoomInBuilding => 'Zoom in on building';

  @override
  String get ilduWorldZoomOutBuilding => 'Zoom out from building';

  @override
  String get ilduWorldResetBuildingZoom => 'Reset building zoom';

  @override
  String get ilduWorldBuildingScale => 'Building size';

  @override
  String get ilduWorldShrinkBuilding => 'Make building smaller';

  @override
  String get ilduWorldEnlargeBuilding => 'Make building larger';

  @override
  String get ilduWorldGateHeritageDetail =>
      'The exterior keeps the 忠孝傳家 couplets; the inner beam carries five jeongnyeo memorial plaques.';

  @override
  String get ilduWorldEvidenceNote =>
      'Only verified learning makes buildings appear.';

  @override
  String ilduWorldBuiltCount(int built, int total) {
    return '$built of $total buildings';
  }

  @override
  String get ilduWorldOpenState => 'Open';

  @override
  String get ilduWorldPlannedState => 'Planned site';

  @override
  String get ilduWorldRecommended => 'Recommended next';

  @override
  String get ilduWorldStartRecommended => 'Start recommended mission';

  @override
  String get ilduWorldExplore => 'Explore place';

  @override
  String get ilduWorldDecorate => 'Decorate courtyard';

  @override
  String get ilduWorldCulture => 'Cultural context';

  @override
  String get ilduWorldLockedEyebrow => 'Choosing a level alone unlocks nothing';

  @override
  String ilduWorldLockedTitle(Object level) {
    return 'Complete verified learning steps at $level.';
  }

  @override
  String get ilduWorldLockedBody =>
      'Verified learning evidence turns this planned site into a complete building. Placement and free browsing do not count.';

  @override
  String get ilduWorldLockedCta => 'See the matching mission';

  @override
  String get ilduWorldDecorBody =>
      'Scale and direction stay fixed. Drag each item freely within its allowed courtyards.';

  @override
  String get ilduWorldDecorDone => 'Done';

  @override
  String get ilduWorldDecorPlace => 'Place';

  @override
  String get ilduWorldDecorAfterEstate => 'After all eleven buildings';

  @override
  String get ilduWorldSaveError =>
      'Your courtyard layout could not be saved locally.';

  @override
  String get hanokWorldIntro =>
      'Continue learning as your Hanok grows. Each completed building leads to an area of Hangul Sori.';

  @override
  String get hanokWorldLegacyTitle => 'Your courtyard is growing';

  @override
  String get hanokWorldLegacyBody =>
      'Finish A1 and A2. Your first B1 progress opens the full Hanok map.';

  @override
  String get hanokWorldOpenSarangbang => 'Study in the Sarangbang';

  @override
  String get hanokWorldProgress => 'Your Hanok construction progress';

  @override
  String hanokWorldOpenPlace(String place) {
    return 'Enter $place';
  }

  @override
  String get sarangbangStudyTitle => 'Sarangbang';

  @override
  String get sarangbangStudyIntroTitle => 'What you learned today';

  @override
  String get sarangbangStudyIntroBody =>
      'Find your learning progress for today here.';

  @override
  String get sarangbangStudySceneLabel => 'Your learning room';

  @override
  String get sarangbangStudyFurnish => 'Furnish the study room';

  @override
  String get sarangbangFurnishTitle => 'Furnish';

  @override
  String get sarangbangFurnishBody =>
      'You receive new objects as clearly marked rewards.';

  @override
  String get sarangbangFurnishLockedTitle =>
      'First the Sarangchae, then the furnishings';

  @override
  String get sarangbangFurnishLockedBody =>
      'Your items are safe. Once the Sarangchae is finished, you can place them here.';

  @override
  String get sarangbangStoredTitle => 'Collected today';

  @override
  String get sarangbangStoredEmpty =>
      'New expressions and mastered scenarios appear here once you unlock them.';

  @override
  String sarangbangStoredBody(Object detail) {
    return '$detail · Your current scene stays selected on Home.';
  }

  @override
  String sarangbangStoredRecord(int expressions, int scenes, int beams) {
    String _temp0 = intl.Intl.pluralLogic(
      expressions,
      locale: localeName,
      other: '$expressions expressions',
      one: '1 expression',
      zero: 'No expressions',
    );
    String _temp1 = intl.Intl.pluralLogic(
      scenes,
      locale: localeName,
      other: '$scenes mastered scenarios',
      one: '1 mastered scenario',
      zero: 'no mastered scenarios',
    );
    String _temp2 = intl.Intl.pluralLogic(
      beams,
      locale: localeName,
      other: '$beams beams in the construction plan',
      one: '1 beam in the construction plan',
      zero: 'no beams in the construction plan',
    );
    return '$_temp0 · $_temp1 · $_temp2';
  }

  @override
  String get sarangbangOpenToday => 'Open today\'s scene';

  @override
  String get sarangbangReturnCourtyard => 'To the courtyard';

  @override
  String get personalRoomAnbangTitle => 'Anbang';

  @override
  String get personalRoomDaecheongTitle => 'Daecheongmaru';

  @override
  String get personalRoomAnbangBody =>
      'A quiet inner room for the words and moments you keep.';

  @override
  String get personalRoomDaecheongBody =>
      'An open hall where your learning path can continue.';

  @override
  String get personalRoomEmptyHint =>
      'Open a Bojagi bundle to add your first room piece.';

  @override
  String get personalRoomAnbangStudy => 'Explore my collection';

  @override
  String get personalRoomDaecheongStudy => 'Continue the learning path';

  @override
  String get personalRoomEditorHint =>
      'Drag a piece anywhere in the room. Use two fingers to rotate and resize it. The toolbar also works without gestures.';

  @override
  String get personalRoomInventoryTitle => 'My decorating chest';

  @override
  String get personalRoomInventoryDecorations => 'Furnishings';

  @override
  String get personalRoomInventoryStickers => 'Stickers';

  @override
  String get personalRoomInventoryStamps => 'Stamps';

  @override
  String get personalRoomNoDecorations =>
      'No furnishings yet. Open a Bojagi bundle to receive one.';

  @override
  String get personalRoomNoStamps =>
      'No Dancheong stamps yet. Complete a word pack to earn one.';

  @override
  String personalRoomSelectedItem(String item) {
    return 'Selected: $item';
  }

  @override
  String get personalRoomMoveLeft => 'Move left';

  @override
  String get personalRoomMoveRight => 'Move right';

  @override
  String get personalRoomMoveUp => 'Move up';

  @override
  String get personalRoomMoveDown => 'Move down';

  @override
  String get personalRoomMakeSmaller => 'Make smaller';

  @override
  String get personalRoomMakeLarger => 'Make larger';

  @override
  String get personalRoomRotateLeft => 'Rotate left';

  @override
  String get personalRoomRotateRight => 'Rotate right';

  @override
  String get personalRoomSendBackward => 'Send one layer backward';

  @override
  String get personalRoomBringForward => 'Bring one layer forward';

  @override
  String get personalRoomRemoveItem => 'Return to the chest';

  @override
  String personalRoomAddItem(String item) {
    return 'Place $item in the room';
  }

  @override
  String get personalRoomItemInUse => 'Already used in a room';

  @override
  String get personalRoomStickerLimit =>
      'Another copy cannot be placed here. Put something away first.';

  @override
  String get personalRoomSaveFailed =>
      'The arrangement could not be saved. Try again.';

  @override
  String get personalRoomFutureLayout =>
      'This arrangement comes from a newer app version and remains read-only.';

  @override
  String get personalRoomSelectItemHint => 'Select to arrange';

  @override
  String get personalRoomStickerFallback => 'Sticker';

  @override
  String get personalRoomStampFallback => 'Dancheong stamp';

  @override
  String get decorNameMunbangsau => 'Scholar\'s writing set';

  @override
  String get decorNameSeoan => 'Writing desk';

  @override
  String get decorNameChaekgado => 'Bookshelf screen';

  @override
  String get decorNameGatBuchae => 'Hat and fan';

  @override
  String get decorNameJagaeMungap => 'Mother-of-pearl chest';

  @override
  String get decorNameSoban => 'Tray table';

  @override
  String get decorNameSagunjaMaehwa => 'Plum blossom scroll';

  @override
  String get decorNameSagunjaNan => 'Orchid scroll';

  @override
  String get decorNameSagunjaGuk => 'Chrysanthemum scroll';

  @override
  String get decorNameSagunjaJuk => 'Bamboo scroll';

  @override
  String get decorNamePyeonaek => 'Name plaque';

  @override
  String get decorNameJangdokdae => 'Jar terrace';

  @override
  String get decorNameMaehwa => 'Plum tree';

  @override
  String get decorNameSonamu => 'Old pine';

  @override
  String get decorNamePond => 'Pond & carp';

  @override
  String get decorNameSeokdeung => 'Stone lantern';

  @override
  String get decorNamePunggyeong => 'Wind chime';

  @override
  String get decorNameDoldam => 'Stone wall';

  @override
  String get decorNameKkachiNest => 'Magpie nest';

  @override
  String get decorNameDokkaebiFire => 'Goblin fire';

  @override
  String get decorNameSeollalFlag => 'Lunar New Year Yutnori';

  @override
  String get decorNameChuseokMoon => 'Chuseok full moon';

  @override
  String get decorNameHangeuldayPlaque => 'Hangul Day Sejong plaque';

  @override
  String get decorNameKite => 'Children\'s Day kite';

  @override
  String get decorNameSabangtakja => 'Open shelf stand';

  @override
  String get decorNameBoryoSet => 'Master\'s floor seat';

  @override
  String get decorNameBangseokPair => 'Floor cushions';

  @override
  String get decorNameBandaji => 'Front-opening chest';

  @override
  String get decorNameHwaro => 'Charcoal brazier';

  @override
  String get decorNameDeungjan => 'Oil lamp stand';

  @override
  String get decorNameGeomungo => 'Geomungo zither';

  @override
  String get decorNameBaduk => 'Baduk board';

  @override
  String get decorNameMokchim => 'Wooden pillow';

  @override
  String get decorNameByeongpungSmall => 'Two-panel screen';

  @override
  String get decorNameGobi => 'Letter rack';

  @override
  String get decorNameHyangno => 'Incense burner';

  @override
  String get decorNameFallback => 'Decoration';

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
  String get stickerNameTigerCheer => 'Cheering tiger';

  @override
  String get stickerNameTigerClap => 'Clapping tiger';

  @override
  String get stickerNameTigerSurprised => 'Surprised tiger';

  @override
  String get stickerNameTigerSad => 'Sad tiger';

  @override
  String get stickerNameTigerLove => 'Loving tiger';

  @override
  String get stickerNameMagpieDance => 'Dancing magpie';

  @override
  String get stickerNameMagpieWave => 'Waving magpie';

  @override
  String get stickerNameMagpieSleep => 'Sleeping magpie';

  @override
  String get stickerNameMagpieSing => 'Singing magpie';

  @override
  String get stickerNameMagpieEncourage => 'Encouraging magpie';

  @override
  String get stickerNameDancheongFlower => 'Dancheong flower';

  @override
  String get stickerNameDancheongStar => 'Dancheong star';

  @override
  String get stickerNameDancheongCloud => 'Dancheong cloud';

  @override
  String get stickerNameDancheongLantern => 'Dancheong lantern';

  @override
  String get stickerNameDancheongHanji => 'Hanji paper';

  @override
  String get stickerNameHangulKk => 'ㅋㅋ · Laughing';

  @override
  String get stickerNameHangulHh => 'ㅎㅎ · Chuckling';

  @override
  String get stickerNameHangulFighting => '화이팅! · You can do it';

  @override
  String get stickerNameHangulBest => '최고! · The best';

  @override
  String get stickerNameHangulGood => '굿 · Good job';

  @override
  String get stickerNameFoodTteok => 'Tteok rice cakes';

  @override
  String get stickerNameFoodTea => 'Korean tea';

  @override
  String get stickerNameFoodKimbap => 'Gimbap';

  @override
  String get stickerNameFoodHotteok => 'Hotteok';

  @override
  String get stickerNameFoodSikhye => 'Sikhye rice drink';

  @override
  String get stickerNameStampWellDone => 'Stamp · Well done';

  @override
  String get stickerNameStampFighting => 'Stamp · You can do it';

  @override
  String get stickerNameStampLove => 'Stamp · With love';

  @override
  String get stickerNameStampCheer => 'Stamp · Cheers';

  @override
  String get stickerNameStampHappy => 'Stamp · Happy';

  @override
  String get stampMotifLotus => 'Lotus dancheong';

  @override
  String get stampMotifChrysanthemum => 'Chrysanthemum dancheong';

  @override
  String get stampMotifPlum => 'Plum dancheong';

  @override
  String get stampMotifBamboo => 'Bamboo dancheong';

  @override
  String get stampMotifCloud => 'Cloud dancheong';

  @override
  String get stampMotifOctagon => 'Octagon dancheong';

  @override
  String get stampMotifMountain => 'Mountain dancheong';

  @override
  String get stampMotifManja => 'Manja dancheong';

  @override
  String get stampMotifVine => 'Vine dancheong';

  @override
  String get stampMotifChilbo => 'Chilbo dancheong';

  @override
  String get stampMotifGwigap => 'Gwigap dancheong';

  @override
  String get stampMotifWave => 'Wave dancheong';

  @override
  String get stampMotifTaegeuk => 'Taegeuk dancheong';

  @override
  String get stampMotifPeony => 'Peony dancheong';

  @override
  String get stampMotifChangsal => 'Lattice dancheong';

  @override
  String get stampMotifSuryeon => 'Water lily dancheong';

  @override
  String get stampMotifNoemun => 'Noemun dancheong';

  @override
  String get stampMotifMugunghwa => 'Mugunghwa dancheong';

  @override
  String get stampMotifMoran => 'Moran dancheong';

  @override
  String get stampMotifMunbangsau => 'Four Treasures of the Study';

  @override
  String get stampMotifBok => 'Bok fortune character (福)';

  @override
  String get stampMotifCrane => 'Flying crane';

  @override
  String get stampMotifWadang => 'Smiling roof tile';

  @override
  String get stampMotifYeopjeon => 'Three yeopjeon coins';

  @override
  String get stampMotifSoban => 'Soban table';

  @override
  String get gyeDedicationTitle => 'Shared exhibition';

  @override
  String get gyeDedicationAction => 'Exhibit';

  @override
  String get gyeDedicationPickerBody =>
      'Choose a room decoration to show in the shared courtyard. It stays in your private collection.';

  @override
  String get gyeDedicationEmpty =>
      'Open a Bojagi bundle to add a room decoration before showing one here.';

  @override
  String get gyeDedicationWithdraw => 'Remove from exhibition';

  @override
  String get gyeDedicationKeepOwned =>
      'Your decoration stays in your private room.';

  @override
  String get gyeDedicationConfirmTitle => 'Show this in the courtyard?';

  @override
  String gyeDedicationConfirmBody(String decoration) {
    return 'Everyone in this Gye can see $decoration. Your private collection and room stay unchanged.';
  }

  @override
  String get gyeDedicationWithdrawConfirmBody =>
      'Remove this exhibit from the shared courtyard? Your private decoration stays yours.';

  @override
  String get gyeDedicationConfirm => 'Show in courtyard';

  @override
  String get gyeDedicationUpdateFailed =>
      'The exhibition could not be updated. Try again.';

  @override
  String get gyeDedicationConflict =>
      'The exhibition changed elsewhere. The latest view is shown.';

  @override
  String get gyeDedicationRetry => 'Try again';

  @override
  String get accountLinkUnavailableTitle =>
      'Connecting is not possible right now';

  @override
  String get accountLinkUnavailableBody =>
      'Cloud services are unavailable on this device, so sign-in could not be started. Your learning progress stays saved locally. Check your internet connection and restart the app.';

  @override
  String get accountLinkOfflineTitle => 'No internet connection';

  @override
  String get accountLinkOfflineBody =>
      'Connecting an account needs internet. Your progress stays saved on this device.';

  @override
  String get accountLinkFailedTitle => 'Connecting failed';

  @override
  String get accountLinkFailedBody =>
      'The operation could not be completed. Please try again in a moment.';

  @override
  String get soriStageNavToday => 'Today';

  @override
  String get soriStageNavLearn => 'Learn';

  @override
  String get soriStageNavGames => 'Games';

  @override
  String get soriStageNavHanok => 'Hanok';

  @override
  String get soriStageNavGye => 'Gye';

  @override
  String get soriStageNavRewards => 'Rewards';

  @override
  String get fiveTabsPrevious => 'Previously learned';

  @override
  String get fiveTabsPreviousEmpty =>
      'Your first practiced expression will appear here.';

  @override
  String get fiveTabsDailyTasks => 'Learning tasks';

  @override
  String get fiveTabsHanokTasks => 'Hanok tasks';

  @override
  String get fiveTabsOwned => 'In your collection';

  @override
  String get fiveTabsExample => 'Practice example';

  @override
  String get fiveTabsHearingQuestion => 'What do you hear?';

  @override
  String get fiveTabsAllScenarios => 'Browse scenarios';

  @override
  String get fiveTabsAllListening => 'Browse listening activities';

  @override
  String get fiveTabsFirstUnit => 'First new lesson';

  @override
  String get fiveTabsSecondUnit => 'Second new lesson';

  @override
  String get fiveTabsCredited => 'Credited';

  @override
  String get fiveTabsPending => 'Pending';

  @override
  String get fiveTabsChoosePack => 'Choose a word pack';

  @override
  String fiveTabsNeedWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'at least $count words',
      one: 'at least one word',
    );
    return 'For this activity, choose a pack with $_temp0.';
  }

  @override
  String get soriStageProfileTooltip => 'Profile';

  @override
  String get soriStageTodayEyebrow => 'TODAY';

  @override
  String get soriStageTodayTitle => 'One phrase. One building piece.';

  @override
  String get soriStageTodayEmpty =>
      'Choose a short activity and keep your Hanok moving.';

  @override
  String get soriStageMissionAction => 'Start today\'s mission';

  @override
  String get soriStageTodayMissionEyebrow => 'TODAY\'S MISSION';

  @override
  String get soriStageMissionStart => 'Start';

  @override
  String get hanokStageNameEmpty => 'Building site';

  @override
  String get hanokStageNameFoundation => 'Foundation';

  @override
  String get hanokStageNamePillars => 'Pillars';

  @override
  String get hanokStageNameBeams => 'Beams';

  @override
  String get hanokStageNameThatchRoof => 'Thatched roof';

  @override
  String get hanokStageNameTileRoofPartial => 'First roof tiles';

  @override
  String get hanokStageNameTileRoofComplete => 'Tiled roof';

  @override
  String get hanokStageNameDancheong => 'Dancheong';

  @override
  String get hanokStageNameGate => 'Gate';

  @override
  String get hanokStageNameWindows => 'Windows';

  @override
  String get hanokStageNameSideBuilding => 'Sarangchae annex';

  @override
  String get hanokStageNameJongga => 'Jongga estate';

  @override
  String get hanokStageTermEmpty => 'Building site';

  @override
  String get hanokStageTermFoundation => 'Foundation';

  @override
  String get hanokStageTermPillars => 'Pillars';

  @override
  String get hanokStageTermBeams => 'Beams';

  @override
  String get hanokStageTermThatchRoof => 'Thatched roof';

  @override
  String get hanokStageTermTileRoofPartial => 'First roof tiles';

  @override
  String get hanokStageTermTileRoofComplete => 'Tiled roof';

  @override
  String get hanokStageTermDancheong => 'Dancheong · 단청';

  @override
  String get hanokStageTermGate => 'Gate';

  @override
  String get hanokStageTermWindows => 'Windows';

  @override
  String get hanokStageTermSideBuilding => 'Sarangchae · 사랑채';

  @override
  String get hanokStageTermJongga => 'Jongga · 종가';

  @override
  String get soriStageBojagiTitle => 'A Bojagi is waiting';

  @override
  String get soriStageBojagiBody => 'Choose one of three pieces for your room.';

  @override
  String get soriStageOpenBojagi => 'Open Bojagi';

  @override
  String get soriStageHanokNow => 'Your Hanok now';

  @override
  String get soriStageClosestQuests => 'Nearly complete';

  @override
  String get soriStageNextQuests => 'Up next';

  @override
  String soriStageMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get soriStagePossibleReward => 'Possible reward';

  @override
  String soriStageOpenActivity(String activity) {
    return 'Open $activity';
  }

  @override
  String soriStageActivityDetails(String activity) {
    return 'Details for $activity';
  }

  @override
  String get soriStageHanokUpdating =>
      'Hanok preview · the new view is in progress.';

  @override
  String sarangchaeConstructionProgress(int earned, int total) {
    return '$earned of $total construction stages';
  }

  @override
  String get sarangchaeConstructionStages => 'Construction stages';

  @override
  String get sarangchaeLessonLanguage => 'Lesson language';

  @override
  String sarangchaeStageTransition(int before, int after) {
    return 'Stage $before → stage $after';
  }

  @override
  String sarangchaeStageUnlocked(int stage) {
    return 'Stage $stage unlocked';
  }

  @override
  String sarangchaeStageLocked(int stage) {
    return 'Stage $stage is still locked';
  }

  @override
  String get sarangchaeStartMission =>
      'Complete a learning mission to begin your sarangchae.';

  @override
  String sarangchaeNewStages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new construction stages',
      one: '1 new construction stage',
    );
    return '$_temp0';
  }

  @override
  String get soriStageOpenMap => 'Open Hanok map';

  @override
  String get soriStageRooms => 'Rooms and furnishing';

  @override
  String get soriStageGyeFlow =>
      'Mission complete → lantern → shared Hanok progress';

  @override
  String get soriStageGyeUpdating => 'The shared courtyard is being rebuilt.';

  @override
  String get pronunciationTitle => 'Pronunciation studio';

  @override
  String get pronunciationPhrasesLoading => 'Loading pronunciation practice …';

  @override
  String get pronunciationPhrasesUnavailableTitle =>
      'Pronunciation practice unavailable';

  @override
  String get pronunciationPhrasesUnavailableBody =>
      'The pronunciation practice could not be loaded. Please try again.';

  @override
  String get pronunciationPhrasesEmptyTitle => 'No pronunciation practice yet';

  @override
  String get pronunciationPhrasesEmptyBody =>
      'There are no reviewed sentences available for your learning level yet.';

  @override
  String get pronunciationListen => 'Listen';

  @override
  String get pronunciationRecord => 'Record my voice';

  @override
  String get pronunciationRecording => 'Recording…';

  @override
  String get pronunciationAssessing => 'Preparing your score…';

  @override
  String get pronunciationStop => 'Stop recording';

  @override
  String get pronunciationNextPhrase => 'Next phrase';

  @override
  String get pronunciationConsentTitle => 'Use your voice for an assessment?';

  @override
  String get pronunciationConsentBody =>
      'With your separate consent, a recording of up to 10 seconds and the shown Korean phrase are sent securely to Microsoft Azure Speech in Germany West Central. Hangul Sori does not store the recording or phrase on its server. Only the scores and a duplicate-prevention ID are saved on this device. You can practise without assessment and withdraw consent in Settings.';

  @override
  String get pronunciationConsentAccept => 'I agree and want a score';

  @override
  String get pronunciationConsentDecline => 'Practise without a score';

  @override
  String get pronunciationPermissionDenied =>
      'Microphone access was not granted. Listening and repeat-after-me practice are still available.';

  @override
  String get pronunciationAssessmentUnavailable =>
      'The score is unavailable right now. Your basic practice still counts.';

  @override
  String get pronunciationRateLimited =>
      'You have reached the assessment limit. Continue practising and try again later.';

  @override
  String get pronunciationRecordAgain => 'Record again';

  @override
  String get pronunciationRetrySameRecording => 'Retry same recording';

  @override
  String get pronunciationRecorderFailureTitle => 'Recording could not start';

  @override
  String get pronunciationRecorderFailureBody =>
      'The recorder could not start. Check your microphone and try again.';

  @override
  String get pronunciationInvalidRequestTitle => 'New recording needed';

  @override
  String get pronunciationInvalidRequestBody =>
      'This recording could not be assessed safely. Record the phrase again.';

  @override
  String get pronunciationAuthenticationRequiredTitle =>
      'Secure sign-in is not ready';

  @override
  String get pronunciationAuthenticationRequiredBody =>
      'The assessment needs the app’s anonymous sign-in. Your recording stays ready here; retry when the connection is ready.';

  @override
  String get pronunciationUnavailableTitle =>
      'Assessment service is unavailable';

  @override
  String get pronunciationUnavailableBody =>
      'Your recording is still ready. Send the same recording again when the service is available.';

  @override
  String get pronunciationRateLimitedTitle => 'Assessment limit reached';

  @override
  String get pronunciationRateLimitedBody =>
      'Your recording stays ready on this screen. Retry later or continue without a score.';

  @override
  String get pronunciationUnknownTitle => 'Assessment could not be completed';

  @override
  String get pronunciationUnknownBody =>
      'No score was saved. Try the same recording again.';

  @override
  String get pronunciationScore => 'Pronunciation score';

  @override
  String get pronunciationScorePassed =>
      'Passed. This assessment counts once toward your pronunciation quest.';

  @override
  String get pronunciationScoreTryAgain =>
      'Good practice. Try again for 80 or more to advance the quest.';

  @override
  String get pronunciationAccuracy => 'Accuracy';

  @override
  String get pronunciationFluency => 'Fluency';

  @override
  String get pronunciationCompleteness => 'Completeness';

  @override
  String get settingsPronunciationConsentTitle => 'Voice assessment consent';

  @override
  String get settingsPronunciationConsentDesc =>
      'Allow optional recordings of up to 10 seconds to be assessed by Azure Speech in Germany West Central. Turning this off stops future assessments.';

  @override
  String get settingsPronunciationConsentOff =>
      'Voice assessment is off. Listen-and-repeat practice remains available.';

  @override
  String get soriStageReceiptEyebrow => 'JUST CHANGED';

  @override
  String get soriStageReceiptTitle =>
      'Your learning moved the journey forward.';

  @override
  String get soriStageReceiptSemantics => 'Earned rewards';

  @override
  String get soriStageReceiptContinue => 'Continue';

  @override
  String get soriStageBrandLabel => 'SORI STAGE';

  @override
  String get soriStageActivityInProgress => 'In progress';

  @override
  String get soriStageActivityCompleted => 'Completed';

  @override
  String soriStageActivityTitle(String activityId) {
    String _temp0 = intl.Intl.selectLogic(activityId, {
      'course': 'Learning path',
      'hangul': 'Hangul',
      'calligraphy': 'Character of the day',
      'pronunciation': 'Pronunciation',
      'vocab_packs': 'Vocabulary packs',
      'srs': 'Review',
      'hard_words': 'Hard words',
      'word_web': 'Nuances & opposites',
      'grammar': 'Grammar',
      'listening': 'Listening',
      'scenarios': 'Real-life scenarios',
      'smalltalk': 'Small Talk',
      'book_capture': 'Scan a book',
      'vocab_notebook': 'Vocab notebook',
      'bookshelf': 'Bookshelf',
      'word_search': 'Word search',
      'my_words': 'My words',
      'daily_game': 'Daily challenge',
      'chosung': 'First-sound quiz',
      'syllable_cross': 'Syllable puzzle',
      'cloze': 'Fill the gap',
      'speed_match': 'Speed pairs',
      'sentence_arcade': 'Sentence arcade',
      'kkeunmari': 'Kkeunmari',
      'custom_practice': 'Practice my words',
      'other': 'Learning activity',
    });
    return '$_temp0';
  }

  @override
  String soriStageActivityDescription(String activityId) {
    String _temp0 = intl.Intl.selectLogic(activityId, {
      'course': 'Your guided path through real situations.',
      'hangul': 'Build syllables and read with confidence.',
      'calligraphy': 'Discover one character every day.',
      'pronunciation': 'Listen, record, and compare.',
      'vocab_packs': 'Learn words by everyday topic.',
      'srs': 'Refresh words at just the right moment.',
      'hard_words': 'Focus on the words that trip you up.',
      'word_web': 'Synonyms, opposites and expressions for your words.',
      'grammar': 'Understand patterns and use them right away.',
      'listening': 'Recognize short natural phrases.',
      'scenarios': 'Practice cafés, transport, and conversations.',
      'smalltalk': 'Connect short conversations naturally.',
      'book_capture': 'Bring words in from your own material.',
      'vocab_notebook':
          'Photograph your notebook and practice those exact words.',
      'bookshelf': 'Manage your pages and word lists.',
      'word_search': 'Find a word and its learning paths.',
      'my_words': 'Search, shelf, and difficult words in one place.',
      'daily_game': 'A short mix for today.',
      'chosung': 'Recognize words from their first sounds.',
      'syllable_cross': 'Combine syllables and find words.',
      'cloze': 'Recall the right word in a sentence.',
      'speed_match': 'Match meanings quickly and accurately.',
      'sentence_arcade': 'Build sentences under time pressure.',
      'kkeunmari': 'Play a word chain against the tiger.',
      'custom_practice': 'Quiz, matching and typing with your saved words.',
      'other': 'Continue learning.',
    });
    return '$_temp0';
  }

  @override
  String soriStageCatalogCopy(String copyKey) {
    String _temp0 = intl.Intl.selectLogic(copyKey, {
      'firstCompletion': 'On first completion',
      'finishSession': 'When you finish the session',
      'verifiedLearning': 'After verified learning',
      'rewardXp': 'XP',
      'rewardQuest': 'Quest',
      'rewardHanok': 'Hanok piece',
      'rewardStamp': 'Dojang stamp',
      'rewardBest': 'Personal best',
      'rewardNone': 'No direct reward',
      'rewardQuestProgress': 'Quest progress',
      'rewardHanokPiece': 'New Hanok building piece',
      'rewardBojagi': 'Bojagi',
      'rewardGyeLantern': 'Gye lantern',
      'rewardYeopjeon': 'Yeopjeon',
      'other': 'Reward',
    });
    return '$_temp0';
  }

  @override
  String questActionLabel(String actionKey) {
    String _temp0 = intl.Intl.selectLogic(actionKey, {
      'openQuests': 'Open quests',
      'openVocabulary': 'Open vocabulary packs',
      'openScenarios': 'Open real-life scenarios',
      'practicePronunciation': 'Practice pronunciation',
      'playKkeunmari': 'Play Kkeunmari',
      'openHangul': 'Open Hangul',
      'openCalligraphy': 'Open Character of the day',
      'openToday': 'Open today\'s mission',
      'openGye': 'Open Gye',
      'playChosung': 'Play First-sound quiz',
      'other': 'Open',
    });
    return '$_temp0';
  }

  @override
  String questSeasonOpens(String date) {
    return 'Opens $date';
  }

  @override
  String soriStagePreviewCopy(String copyKey) {
    String _temp0 = intl.Intl.selectLogic(copyKey, {
      'todayEyebrow': 'TODAY',
      'todayTitle': 'One phrase. One building piece.',
      'nearComplete': 'Nearly complete',
      'cafeOrder': 'Order at a café',
      'strongWords': 'Strong everyday words',
      'sevenDayStreak': 'Keep going for seven days',
      'lessonEyebrow': 'LESSON 2 OF 4',
      'lessonPhrase': '덜 맵게 해 주세요',
      'listen': 'Listen',
      'naturalTempo': 'Natural tempo',
      'speak': 'Speak',
      'rhythmMouth': 'Rhythm and mouth cues',
      'remember': 'Remember',
      'withoutHelp': 'Recall without help',
      'beginListening': 'Start with listening',
      'receiptEyebrow': 'JUST CHANGED',
      'receiptTitle': 'Your phrase now supports the roof.',
      'beamStage': 'DAECHEONG · BEAM 3',
      'newBeam': '1 new beam in the construction plan',
      'xpEarned': 'Learning XP +12',
      'completedMission': 'for the completed mission',
      'questEarned': 'Quest progress +1',
      'scenarioProgress': 'Real-life scenarios · 4 of 10',
      'hanokEarned': 'Hanok building piece +1',
      'verifiedSpeaking': 'from verified speaking',
      'continueToday': 'Continue to Today',
      'journeyEyebrow': 'YOUR JOURNEY',
      'journeyTitle': 'Every kind of learning builds in the same place.',
      'missionEyebrow': 'ORDER LESS SPICY',
      'missionTitle': 'Listen. Speak. Use it in real life.',
      'missionReward': 'Complete → learning XP + verified progress',
      'missionStart': 'Start mission',
      'bojagiWaiting': '1 Bojagi is waiting',
      'bojagiBody': 'Choose one of three pieces for your room.',
      'other': 'Sori Stage preview',
    });
    return '$_temp0';
  }

  @override
  String soriStagePreviewProgress(int current, int target) {
    return '$current of $target';
  }

  @override
  String get soriStageActivityStart => 'Start';

  @override
  String get soriStageActivityLocked => 'Locked';

  @override
  String culturalHelpSemantics(String term) {
    return 'Learn more about $term';
  }

  @override
  String get culturalMeaningLabel => 'What is it?';

  @override
  String get culturalStoryLabel => 'Why did it matter?';

  @override
  String get culturalClose => 'Close cultural story';

  @override
  String get culturalObjectHint => 'Curious? Tap an object to learn more.';

  @override
  String get culturalObjectHintDismiss => 'Dismiss hint';

  @override
  String get vocabNotebookTitle => 'Vocab notebook';

  @override
  String get vocabNotebookDesc =>
      'Photograph your notebook and practice those exact words.';

  @override
  String get vocabNotebookPreviewCta => 'Keep these words';

  @override
  String vocabNotebookResultHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count words from your notebook. You will practice exactly these words next.',
      one: '1 word from your notebook. You will practice exactly this word next.',
    );
    return '$_temp0';
  }

  @override
  String get vocabNotebookDefaultName => 'My vocab notebook';

  @override
  String get vocabNotebookEmptyTitle => 'No word pairs found';

  @override
  String get vocabNotebookEmptyBody =>
      'Write Korean and the meaning on one line, for example: 학교 - Schule. Then keep exactly those words.';

  @override
  String get vocabNotebookPracticeCta => 'Practice these exact words';

  @override
  String vocabNotebookPracticeHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count words from your notebook. Play with them instead of getting new vocabulary.',
      one: '1 word from your notebook. Play with it instead of getting new vocabulary.',
    );
    return '$_temp0';
  }

  @override
  String get vocabNotebookAddPhoto => 'Photograph another page';

  @override
  String get vocabNotebookDropWord => 'Leave this word out';

  @override
  String get vocabNotebookKeepWord => 'Keep this word';

  @override
  String get vocabNotebookNuanceCta => 'Hanja and nuance';

  @override
  String get vocabNotebookNuanceTitle => 'Close, but not the same';

  @override
  String get vocabNotebookNuanceEmptyTitle => 'No comparison yet';

  @override
  String get vocabNotebookNuanceEmptyBody =>
      'Photograph or import words that sit close together. Hanja then shows the other nuance or the more formal level.';

  @override
  String get vocabNotebookSaveFailed =>
      'The words could not be saved. Try again.';

  @override
  String get vocabNotebookNoHanja => 'no Hanja';

  @override
  String get vocabNotebookStudioCta => 'Build a game from these words';

  @override
  String get vocabNotebookStudioTitle => 'My word game';

  @override
  String get vocabNotebookStudioHint =>
      'Pick the words from your notebook. You then play only those, plus sentences, dialogues and nuance exercises we already have for them.';

  @override
  String get vocabNotebookStudioSelectAll => 'Take all';

  @override
  String get vocabNotebookStudioSelectNone => 'None';

  @override
  String get vocabNotebookStudioOwnGames => 'With your meanings';

  @override
  String get vocabNotebookStudioCorpusGames => 'With our sentences';

  @override
  String get vocabNotebookStudioCorpusHint =>
      'Only sentences, dialogues and nuance exercises we already have. No new vocabulary is added.';

  @override
  String get vocabNotebookStudioLoading => 'Loading available games…';

  @override
  String vocabNotebookStudioCloze(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fill the gap · $count sentences',
      one: 'Fill the gap · 1 sentence',
    );
    return '$_temp0';
  }

  @override
  String vocabNotebookStudioSatz(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Build a sentence · $count sentences',
      one: 'Build a sentence · 1 sentence',
    );
    return '$_temp0';
  }

  @override
  String vocabNotebookStudioSpeed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Speed pairs · $count words',
      one: 'Speed pairs · 1 word',
    );
    return '$_temp0';
  }

  @override
  String vocabNotebookStudioChosung(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'First-sound quiz · $count words',
      one: 'First-sound quiz · 1 word',
    );
    return '$_temp0';
  }

  @override
  String get vocabNotebookStudioNoCorpus =>
      'We do not have a ready sentence for these words yet. Use your own meanings above.';

  @override
  String get vocabNotebookStudioLoadFailed =>
      'Some of our sentences could not load. Check the connection and try again.';

  @override
  String vocabNotebookStudioSmalltalk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Small talk · $count lines',
      one: 'Small talk · 1 line',
    );
    return '$_temp0';
  }

  @override
  String vocabNotebookStudioPronunciation(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pronunciation · $count sentences',
      one: 'Pronunciation · 1 sentence',
    );
    return '$_temp0';
  }

  @override
  String vocabNotebookStudioScenarios(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Scenario · $count scenes',
      one: 'Scenario · 1 scene',
    );
    return '$_temp0';
  }

  @override
  String vocabNotebookStudioWordWeb(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nuances & opposites · $count words',
      one: 'Nuances & opposites · 1 word',
    );
    return '$_temp0';
  }

  @override
  String get ttsUnavailableChannelOff =>
      'Pronunciation is muted. Settings → Sound';

  @override
  String get ttsUnavailableQuota =>
      'Daily voice limit reached. It resets tomorrow.';

  @override
  String get ttsUnavailableSession =>
      'Your session couldn\'t be verified. Reopen the app and try again.';

  @override
  String get ttsUnavailablePolicy =>
      'New audio generation is temporarily paused. Existing recordings are still available.';

  @override
  String get ttsUnavailableHourlyQuota =>
      'Hourly voice limit reached. Try again later.';

  @override
  String get ttsUnavailablePending =>
      'The voice is being generated. Tap again in a moment.';

  @override
  String get ttsUnavailableOffline =>
      'Pronunciation unavailable. Are you online?';

  @override
  String get ttsUnavailableAudio =>
      'Audio isn’t available right now. Please try again.';

  @override
  String get mediaPhraseTitle => 'Media lines';

  @override
  String get mediaPhraseDesc =>
      'Practice original interview, podcast, documentary, and debate lines across all levels.';

  @override
  String get mediaPhraseContext => 'Situation';

  @override
  String get mediaPhraseLoading => 'Loading media lines…';

  @override
  String get mediaPhraseUnavailable =>
      'The media lines could not be loaded. Please try again.';

  @override
  String get mediaPhraseEmptyTitle => 'No media line available yet';

  @override
  String get mediaPhraseEmpty =>
      'There are no media lines available right now.';

  @override
  String mediaPhraseProgress(int current, int total) {
    return '$current of $total';
  }

  @override
  String mediaPhraseListenTarget(String phrase) {
    return 'Listen to $phrase';
  }

  @override
  String get mediaPhrasePrevious => 'Previous';

  @override
  String get mediaPhraseNext => 'Next';

  @override
  String get onboardingV2BrandLatin => 'Hangeul Sori';

  @override
  String get onboardingV2BrandKorean => '한글소리';

  @override
  String get onboardingV2SyllableGa => '가';

  @override
  String get onboardingV2Back => 'Back';

  @override
  String get onboardingV2Next => 'Next';

  @override
  String get onboardingV2Loading => 'Preparing your guide…';

  @override
  String get onboardingV2Saving => 'Saving your choices…';

  @override
  String get onboardingV2CourseHistoryConflict =>
      'This learning path start already has learning history. Keep its current level to finish setup; you can restart the learning path later in Settings.';

  @override
  String get onboardingV2StoryFinish => 'Choose my starting point';

  @override
  String onboardingV2StoryProgress(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get onboardingV2Story1Eyebrow => 'Your growing Hanok';

  @override
  String get onboardingV2Story1Title => 'Your Hanok grows with your Korean.';

  @override
  String get onboardingV2Story1Body => 'Learn one word and see what changes.';

  @override
  String get onboardingV2Story1Status =>
      'Preview only. Real building pieces come from verified learning.';

  @override
  String get onboardingV2Story1HeroSemantics =>
      'Preview of a Hanok that grows through verified learning.';

  @override
  String get onboardingV2Story1Item1Title => 'A1 to C2 learning path';

  @override
  String get onboardingV2Story1Item1Body =>
      'Learning goals and everyday scenarios build on one another.';

  @override
  String get onboardingV2Story1Item2Title => 'Photograph your book';

  @override
  String get onboardingV2Story1Item2Body =>
      'Nothing is captured until you open the camera.';

  @override
  String get onboardingV2Story1Item3Title => 'Recognize text on device';

  @override
  String get onboardingV2Story1Item3Body =>
      'Text recognition runs on your device; this guide does not request camera access.';

  @override
  String get onboardingV2Story1Item4Title => 'Results by type';

  @override
  String get onboardingV2Story1Item4Body =>
      'With Analyze, text goes to an EU analysis service and is sorted into words, expressions, grammar, and sentences.';

  @override
  String get onboardingV2Story1CurriculumClaim =>
      'A curriculum based on CEFR performance goals and the National Institute of Korean Language\'s Korean Standard Curriculum.';

  @override
  String get onboardingV2Story1CurriculumSourcesAction => 'See the sources';

  @override
  String get onboardingV2Story1CurriculumSourcesTitle =>
      'Basis for the staged curriculum';

  @override
  String get onboardingV2Story1CurriculumSourcesBody =>
      'The mapping is partial; these references guide the learning path, not a certification or full exam coverage.';

  @override
  String get onboardingV2Story1CurriculumCefrAuthority =>
      'Council of Europe · CEFR';

  @override
  String get onboardingV2Story1CurriculumNiklAuthority =>
      'National Institute of Korean Language';

  @override
  String get onboardingV2Story1CurriculumDocument => 'Official document';

  @override
  String get onboardingV2Story1CurriculumVersion => 'Version';

  @override
  String get onboardingV2Story1CurriculumCheckedAt => 'Source checked';

  @override
  String get onboardingV2Story1CurriculumUrl => 'URL';

  @override
  String onboardingV2Story1CurriculumOpenSource(String sourceTitle) {
    return 'Open source: $sourceTitle';
  }

  @override
  String get onboardingV2Story1CurriculumSourcesClose => 'Close sources';

  @override
  String get onboardingV2Story2Eyebrow => 'Sound and writing';

  @override
  String get onboardingV2Story2Title => 'Build your first word: 문.';

  @override
  String get onboardingV2Story2Body =>
      'Combine ㅁ, ㅜ, and ㄴ into 문, then listen to the word.';

  @override
  String get onboardingV2Story2HeroSemantics =>
      'Interactive preview: Mieum, U, and Nieun combine into the word 문.';

  @override
  String get onboardingV2Story2Item1Title => 'Hangeul';

  @override
  String get onboardingV2Story2Item1Body =>
      'Recognize consonants and vowels and combine them.';

  @override
  String get onboardingV2Story2Item2Title => 'Writing';

  @override
  String get onboardingV2Story2Item2Body =>
      'Trace letters, then write them on your own.';

  @override
  String get onboardingV2Story2Item3Title => 'Listening & pronunciation';

  @override
  String get onboardingV2Story2Item3Body =>
      'Listen to examples and compare your own recording.';

  @override
  String get onboardingV2Story2Item4Title => 'Scenarios by level';

  @override
  String get onboardingV2Story2Item4Body =>
      'Open everyday situations and categories for the level you chose.';

  @override
  String get onboardingV2Story3Eyebrow => 'Review';

  @override
  String get onboardingV2Story3Title => 'What does 문 mean?';

  @override
  String get onboardingV2Story3Body => 'Flip the card: 문 means door.';

  @override
  String get onboardingV2Story3HeroSemantics =>
      'Word card for 문. Tap to reveal the English meaning, door.';

  @override
  String get onboardingV2Story3Item1Title => 'Turn a card over';

  @override
  String get onboardingV2Story3Item1Body =>
      'A tap shows the other side of the card.';

  @override
  String get onboardingV2Story3Item2Title => 'Swipe onward';

  @override
  String get onboardingV2Story3Item2Body => 'Swipe to move through the deck.';

  @override
  String get onboardingV2Story3Item3Title => 'Heart = favorite';

  @override
  String get onboardingV2Story3Item3Body =>
      'Keep something you like without adding a review task.';

  @override
  String get onboardingV2Story3Item4Title => 'Bookmark = save for learning';

  @override
  String get onboardingV2Story3Item4Body =>
      'On word cards, the bookmark saves the word to a word pack; other saved material keeps its real type.';

  @override
  String get onboardingV2Story3Status =>
      'Available now: favorites, saved items, and words due today are separate views in the study library. The current review engine supports words only; other saved content stays without a fake review action.';

  @override
  String get onboardingV2Story4Eyebrow => 'Demo';

  @override
  String get onboardingV2Story4Title => 'Demo: Recognize 문. Grow your Hanok.';

  @override
  String get onboardingV2Story4Body =>
      'Choose 문, see the new door, then unwrap the Bojagi.';

  @override
  String get onboardingV2Story4HeroSemantics =>
      'Learning demo: recognize 문, see the Hanok grow, then unwrap a Bojagi.';

  @override
  String get onboardingV2Story4Status =>
      'Demo only. No progress or rewards are granted here.';

  @override
  String get onboardingV2Story4CatalogTitle =>
      'Possible rewards in current activities';

  @override
  String onboardingV2Story4CatalogBody(int count) {
    return 'Examples from $count current activities. Viewing changes nothing.';
  }

  @override
  String onboardingV2Story4PossibleReward(String reward) {
    return 'Possible reward: $reward';
  }

  @override
  String get onboardingV2Story4Item1Title => 'Recognize 문';

  @override
  String get onboardingV2Story4Item1Body => 'Choose the word 문.';

  @override
  String get onboardingV2Story4Item2Title => 'XP & personal bests';

  @override
  String get onboardingV2Story4Item2Body =>
      'They record your activity and your own development.';

  @override
  String get onboardingV2Story4Item3Title => 'Quests & stamps';

  @override
  String get onboardingV2Story4Item3Body =>
      'Only activities that say so can include these rewards.';

  @override
  String get onboardingV2Story4Item4Title => 'Bojagi & accessories';

  @override
  String get onboardingV2Story4Item4Body =>
      'Collected items are used for decorating later.';

  @override
  String get onboardingV2Story5Eyebrow => 'Heritage journey';

  @override
  String get onboardingV2Story5Title => '문 leads you to the great gate.';

  @override
  String get onboardingV2Story5Body => 'Discover Ildu Gotaek\'s 솟을대문.';

  @override
  String get onboardingV2Story5HeroSemantics =>
      'Preview of Ildu Gotaek\'s 솟을대문, connected to the word 문.';

  @override
  String get onboardingV2Story5Status =>
      'First journey · Ildu Gotaek · In preparation';

  @override
  String get onboardingV2Story5Item1Title => 'Arrival';

  @override
  String get onboardingV2Story5Item1Body => 'Collected stamps and open stops.';

  @override
  String get onboardingV2Story5Item2Title => 'Learning';

  @override
  String get onboardingV2Story5Item2Body =>
      'Rewards that say so may contain accessories.';

  @override
  String get onboardingV2Story5Item3Title => 'Deepening';

  @override
  String get onboardingV2Story5Item3Body =>
      'Use accessories in their designed places.';

  @override
  String get onboardingV2Story5Item4Title => 'More chapters';

  @override
  String get onboardingV2Story5Item4Body =>
      'Number and order are not decided yet.';

  @override
  String get onboardingV2Story5PreviewLabel => 'See the gate with 문';

  @override
  String get onboardingV2Story5InPreparationLabel => 'In preparation';

  @override
  String get onboardingV2Story5AssetReviewNote =>
      'Only artwork already approved for the app; historical names and sources are attributed.';

  @override
  String get onboardingV2Story5SourcesAction => 'Sources and attribution';

  @override
  String onboardingV2Story5SourcesTitle(String estateName) {
    return 'Sources for $estateName';
  }

  @override
  String get onboardingV2Story5SourcesBody =>
      'They support the name and context, including its link to scholar Jeong Yeo-chang and its use as a filming location. The registry status permits citation only; further rights are not asserted.';

  @override
  String get onboardingV2Story5SourceInstitution => 'Institution';

  @override
  String get onboardingV2Story5SourceYear => 'Year';

  @override
  String onboardingV2Story5SourceYearValue(int year, String basis) {
    return '$year ($basis)';
  }

  @override
  String get onboardingV2Story5SourceYearPublished => 'published';

  @override
  String get onboardingV2Story5SourceYearUpdated => 'updated';

  @override
  String get onboardingV2Story5SourceYearAccessed => 'accessed';

  @override
  String get onboardingV2Story5SourceTitle => 'Source title';

  @override
  String get onboardingV2Story5SourceAuthor => 'Author';

  @override
  String get onboardingV2Story5SourceLicense => 'License status';

  @override
  String get onboardingV2Story5SourceLicenseKoglType1 => 'KOGL Type 1';

  @override
  String get onboardingV2Story5SourceLicenseCitationOnly =>
      'Citation only; reuse rights not asserted';

  @override
  String get onboardingV2Story5SourceLicenseSeparatelyApproved =>
      'Reuse separately approved';

  @override
  String get onboardingV2Story5SourceUrl => 'URL';

  @override
  String onboardingV2Story5OpenSource(String sourceTitle) {
    return 'Open source: $sourceTitle';
  }

  @override
  String get onboardingV2Story5SourcesClose => 'Close sources';

  @override
  String get onboardingV2SetupEyebrow => 'Your personal start';

  @override
  String get onboardingV2SetupTitle => 'Your goal and starting point';

  @override
  String get onboardingV2SetupBody =>
      'Your goal only reorders tips and recommendations; everything else stays the same.';

  @override
  String get onboardingV2SetupPurposeHeading => 'Why are you learning?';

  @override
  String get onboardingV2SetupLevelHeading => 'Where will you start?';

  @override
  String get onboardingV2SetupLevelHelp =>
      'Choose what fits what you can already do. You can change it later in Settings.';

  @override
  String get onboardingV2SetupSelectLevelPrompt =>
      'Choose a level for an example and its learning goals.';

  @override
  String get onboardingV2SetupExampleLabel => 'Example at this level';

  @override
  String get onboardingV2SetupCanDoLabel => 'What you can probably do already';

  @override
  String get onboardingV2SetupLearnHereLabel => 'What you start with here';

  @override
  String get onboardingV2SetupCompareAction => 'Compare levels';

  @override
  String get onboardingV2SetupCompareTitle => 'Which starting point fits?';

  @override
  String get onboardingV2SetupCompareBody =>
      'Your choice is your learning start, not proof of mastery; learning path start and browsing level stay separately changeable later.';

  @override
  String get onboardingV2SetupCompareClose => 'Close comparison';

  @override
  String get onboardingV2SetupContinue => 'Use these choices';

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
  String get onboardingV2PurposeLifeTravelTitle => 'Everyday life & travel';

  @override
  String get onboardingV2PurposeLifeTravelBody =>
      'Order, find your way, and handle daily situations';

  @override
  String get onboardingV2PurposePeopleCultureTitle => 'People & culture';

  @override
  String get onboardingV2PurposePeopleCultureBody =>
      'Conversations, relationships, and cultural context';

  @override
  String get onboardingV2PurposeStudyWorkTitle => 'Study & work';

  @override
  String get onboardingV2PurposeStudyWorkBody =>
      'Confident in class, university, and work';

  @override
  String get onboardingV2PurposeKContentTitle => 'K-content';

  @override
  String get onboardingV2PurposeKContentBody =>
      'Understand music, series, films, podcasts, and interviews';

  @override
  String get onboardingV2CompanionEyebrow => 'Your study buddy';

  @override
  String get onboardingV2CompanionTitle => 'Who will learn with you?';

  @override
  String get onboardingV2CompanionBody =>
      'Choose the learning companion whose rhythm suits you.';

  @override
  String get onboardingV2CompanionEqualNote =>
      'Both follow the same learning path, with the same content and rewards. You can switch later.';

  @override
  String get onboardingV2CompanionContinue => 'Confirm my choice';

  @override
  String get onboardingV2CompanionTaegoRhythm => 'Calm and step by step';

  @override
  String get onboardingV2CompanionTaegoBody =>
      'Clear guidance, one step at a time.';

  @override
  String get onboardingV2CompanionTaegoSelected => 'Taego has been selected.';

  @override
  String get onboardingV2CompanionJoyRhythm =>
      'Short cues, straight into practice';

  @override
  String get onboardingV2CompanionJoyBody =>
      'Quick prompts to get you trying things out.';

  @override
  String get onboardingV2CompanionJoySelected => 'Joy has been selected.';

  @override
  String get onboardingV2ConfirmationEyebrow => 'Ready to begin';

  @override
  String get onboardingV2ConfirmationBody =>
      'Your companion is ready. Let’s start your first learning moment.';

  @override
  String get onboardingV2ConfirmationStart => 'Start together';

  @override
  String get onboardingV2ConfirmationChange => 'Choose another study buddy';

  @override
  String get settingsLearningLevelsSection => 'Learning levels';

  @override
  String get settingsCourseStartTitle => 'Learning path starting point';

  @override
  String get settingsCourseStartDescription =>
      'Choose the level where you want to continue learning. Your completed lessons and practice results stay in your record.';

  @override
  String get settingsBrowseLevelTitle => 'Browse content level';

  @override
  String get settingsBrowseLevelDescription =>
      'Filters libraries and scenarios only. It does not move your learning path progress.';

  @override
  String get settingsRecheckLevelTitle => 'Recheck my level';

  @override
  String get settingsRecheckLevelDescription =>
      'Try 18 questions across A1 to C2. The result suggests a learning starting point; you can choose another level.';

  @override
  String get settingsCompanionVisibleTitle => 'Show study buddy';

  @override
  String get settingsCompanionVisibleDescription =>
      'Hide or show your study buddy without changing the selected character.';

  @override
  String get settingsGuideSection => 'App guide';

  @override
  String get settingsGuideTitle => 'Open the Hangul Sori guide';

  @override
  String get settingsGuideDescription =>
      'Review learning, games, saved items, rewards, your book, and important settings at any time.';

  @override
  String get settingsCourseStartConfirmTitle =>
      'Change learning path starting point?';

  @override
  String settingsCourseStartConfirmDescription(String level) {
    return 'Continue your learning path at $level? Your completed lessons, practice results and rewards carry over.';
  }

  @override
  String get settingsCourseStartConfirmAction => 'Change starting point';

  @override
  String get guideHubAppBarTitle => 'App guide';

  @override
  String get guideHubEyebrow => 'Start with confidence';

  @override
  String get guideHubTitle => 'Know where everything lives';

  @override
  String get guideHubDescription =>
      'Open a topic when you need it. A topic marked Preview or Coming soon is explained honestly and never behaves like a finished feature.';

  @override
  String get guideCompletedLabel => 'Completed';

  @override
  String get guideRestoreTodayCard => 'Show the start guide on Today again';

  @override
  String get guideTodayCardRestoredStatus => 'Start guide restored on Today.';

  @override
  String get guidePreferenceWriteFailed =>
      'The guide setting could not be saved. Nothing changed; please try again.';

  @override
  String get guideFeatureNotAvailable =>
      'This topic is marked as a preview or coming soon and cannot be opened as a live feature yet.';

  @override
  String get guideAvailabilityLive => 'Available now';

  @override
  String get guideAvailabilityPreview => 'Preview';

  @override
  String get guideAvailabilityComingSoon => 'Coming soon';

  @override
  String get guideAvailabilityUnavailable => 'Unavailable';

  @override
  String get guideOpenAction => 'View guide';

  @override
  String get guidePreviewAction => 'View preview';

  @override
  String get guideDetailsAction => 'View status';

  @override
  String get guideModuleEyebrow => 'Topic guide';

  @override
  String get guideModuleStepsTitle => 'What to know first';

  @override
  String get guideModuleActionsTitle => 'Open one area';

  @override
  String get guideModulePassiveNotice =>
      'This explanation does not request camera or microphone access, play audio, change learning progress, or grant rewards.';

  @override
  String guideScenarioCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenarios',
      one: '1 scenario',
    );
    return '$_temp0';
  }

  @override
  String get guideModulePersonalizedStartStep1 =>
      'Your learning goal changes the order of recommendations and this checklist. It does not change difficulty, XP, or rewards.';

  @override
  String get guideModulePersonalizedStartStep2 =>
      'Learning path starting point resets where your learning path begins after you confirm it. Browse level only filters libraries and scenarios.';

  @override
  String get guideModuleLearnStep1 =>
      'Hangeul overview, cards, and writing are separate tabs. Open only the practice you want.';

  @override
  String get guideModuleLearnStep2 =>
      'Learn also brings together listening, pronunciation, and level-based scenarios. Categories come from the current catalog; this guide never guesses one.';

  @override
  String get guideModuleLearnStep3 =>
      'A destination may show its own contextual tip. The guide never sends you through several routes in sequence or resets tips you already completed.';

  @override
  String get guideModuleMyBookStep1 =>
      'Choose camera or gallery only after you open capture. Text recognition runs on your device, and you check the extracted Korean before analysis.';

  @override
  String get guideModuleMyBookStep2 =>
      'If you choose Analyze, extracted text may be sent to an analysis service in the EU. The photographed image stays on your device.';

  @override
  String get guideModuleMyBookStep3 =>
      'Supported page results, words, expressions, grammar, and sentences can be saved with today’s tools. This guide does not promise or generate new AI exercises.';

  @override
  String get guideModuleCardsStep1 =>
      'Tap a learning card to turn it over. Swipe to move to the next card.';

  @override
  String get guideModuleCardsStep2 =>
      'A heart is a no-pressure favorite and never enters spaced review. A bookmark saves supported material to your learning collection.';

  @override
  String get guideModuleCardsStep3 =>
      'The study library separates favorites, saved items, and items due today. Today’s direct review route supports due words; other saved types stay visible without pretending to be word review.';

  @override
  String get guideModuleGamesStep1 =>
      'Hints help during a game, but using a hint is not recorded as independent recall or mastery.';

  @override
  String get guideModuleGamesStep2 =>
      'XP, personal records, and quest progress come only from supported completed activities. Looking at this guide grants nothing.';

  @override
  String get guideModuleGamesStep3 =>
      'Stamps can connect to bojagi and decorating items. Open the Hanok area to see the stamp book, inventory, and room tools that are currently available.';

  @override
  String get guideModuleSettingsStep1 =>
      'Learning path starting point and browse level are separate controls: one changes the learning path after confirmation, while the other changes content filters.';

  @override
  String get guideModuleSettingsStep2 =>
      'Companion identity and companion visibility are separate. You can keep Taego or Joy selected and hide the on-screen companion.';

  @override
  String get guideModuleSettingsStep3 =>
      'Set the default voice speed in Settings. Supported audio screens also offer a speed chip, and the App guide can be reopened from Settings at any time.';

  @override
  String get guideModuleActionCourseStart => 'Learning path starting point';

  @override
  String get guideModuleActionBrowseLevel => 'Browse level';

  @override
  String get guideModuleActionHangulOverview => 'Hangeul overview';

  @override
  String get guideModuleActionHangulCards => 'Hangeul cards';

  @override
  String get guideModuleActionHangulWrite => 'Practise writing Hangeul';

  @override
  String get guideModuleActionLearnStage => 'Open Learn';

  @override
  String get guideModuleActionCaptureTextbook => 'Capture a textbook page';

  @override
  String get guideModuleActionStudyLibrary => 'Open the study library';

  @override
  String get guideModuleActionGamesStage => 'Open Games';

  @override
  String get guideModuleActionHanokStage => 'Open stamps and decorating';

  @override
  String get guideModuleActionCompanion => 'Companion and visibility';

  @override
  String get guideModuleActionVoiceSpeed => 'Voice speed';

  @override
  String get guideModuleActionGuideSettings => 'App guide in Settings';

  @override
  String get guideTopicPersonalizedStartTitle => 'A start that fits me';

  @override
  String get guideTopicPersonalizedStartDescription =>
      'See how your goal orders the starting checklist and recommendations, and how learning path starting point differs from browse level.';

  @override
  String get guideTopicLearnTitle => 'Learn';

  @override
  String get guideTopicLearnDescription =>
      'Find Hangeul letters, writing, listening, pronunciation, and level-based scenarios and categories.';

  @override
  String get guideTopicMyBookTitle => 'My book';

  @override
  String get guideTopicMyBookDescription =>
      'Photograph a page when you choose. Text recognition runs on your device. If you choose Analyze, extracted text may be sent to an EU analysis service. You can then save supported results. This guide does not request camera access.';

  @override
  String get guideTopicCardsAndMemoryTitle => 'Cards and memory';

  @override
  String get guideTopicCardsAndMemoryDescription =>
      'Tap to turn a card and swipe onward. A heart is a no-pressure favorite and never starts review. A bookmark keeps supported material in your saved collection. Open the study library to find favorites, saved words, grammar, sentences, expressions, Hangeul, and supported words due for review.';

  @override
  String get guideTopicGamesAndRewardsTitle => 'Play and rewards';

  @override
  String get guideTopicGamesAndRewardsDescription =>
      'See how hints, XP, personal records, quests, stamps, bojagi, accessories, and room decorating connect to real learning activity.';

  @override
  String get guideTopicSettingsTitle => 'My settings';

  @override
  String get guideTopicSettingsDescription =>
      'Change learning path start, browse level, character, character visibility, and voice speed in Settings. You can also adjust speed with the speed chip on supported audio screens or reopen this guide.';

  @override
  String get studyLibraryAppBarTitle => 'Study library';

  @override
  String get studyLibraryEyebrow => 'FAVORITES & SAVED';

  @override
  String get studyLibraryTitle => 'Everything you want to keep';

  @override
  String get studyLibraryDescription =>
      'Favorites and saved study material stay separate, so you decide what is only interesting and what belongs in your learning collection.';

  @override
  String get studyLibraryRefresh => 'Refresh study library';

  @override
  String get studyLibraryHeartMeaningTitle => 'Heart = favorite';

  @override
  String get studyLibraryHeartMeaningBody =>
      'A heart keeps something easy to find. It never adds the item to your review queue.';

  @override
  String get studyLibraryBookmarkMeaningTitle =>
      'Bookmark = saved for learning';

  @override
  String get studyLibraryBookmarkMeaningBody =>
      'Saved material keeps its real type: word, grammar, sentence, expression, or Hangeul.';

  @override
  String get studyLibraryFavoritesTab => 'Favorites';

  @override
  String get studyLibrarySavedTab => 'Saved';

  @override
  String get studyLibraryDueTab => 'Due today';

  @override
  String get studyLibraryViewSelectorLabel => 'Choose a study library view';

  @override
  String studyLibraryViewChoice(String view, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$view, $_temp0';
  }

  @override
  String studyLibraryViewSelected(String view, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items shown',
      one: '1 item shown',
    );
    return '$view. $_temp0';
  }

  @override
  String get studyLibraryFavoritesDescription =>
      'A heart is a no-pressure favorite. Favorites do not enter review by themselves.';

  @override
  String get studyLibrarySavedDescription =>
      'Saved words, grammar, sentences, expressions, and Hangeul keep their own content type.';

  @override
  String get studyLibraryDueDescription =>
      'Only saved words supported by the current word-review engine appear here. Other content stays saved until a fitting review format exists.';

  @override
  String get studyLibraryFavoriteStatus => 'Favorite';

  @override
  String get studyLibrarySavedStatus => 'Saved';

  @override
  String get studyLibraryDueStatus => 'Due';

  @override
  String get studyLibraryTypeWord => 'Word';

  @override
  String get studyLibraryTypeGrammar => 'Grammar';

  @override
  String get studyLibraryTypeSentence => 'Sentence';

  @override
  String get studyLibraryTypeExpression => 'Expression';

  @override
  String get studyLibraryTypeHangul => 'Hangeul';

  @override
  String get studyLibraryLoading => 'Loading your study library…';

  @override
  String get studyLibraryLoadErrorTitle =>
      'The study library could not be loaded';

  @override
  String get studyLibraryLoadErrorBody =>
      'Nothing was changed. Try loading your local favorites and saved material again.';

  @override
  String get studyLibraryFavoritesEmptyTitle => 'No favorites yet';

  @override
  String get studyLibraryFavoritesEmptyBody =>
      'Tap a heart on supported content to keep it here without adding review work.';

  @override
  String get studyLibrarySavedEmptyTitle => 'Nothing saved yet';

  @override
  String get studyLibrarySavedEmptyBody =>
      'Bookmarks, your word packs, and supported material from your book will appear here with their real content type.';

  @override
  String get studyLibraryDueEmptyTitle => 'All caught up for today';

  @override
  String get studyLibraryDueEmptyBody =>
      'No supported saved words are due. Grammar, sentences, expressions, and Hangeul remain safely saved without being disguised as words.';

  @override
  String get studyLibraryUnresolvedTitle => 'Source content unavailable';

  @override
  String studyLibraryUnresolvedBody(String id) {
    return 'This favorite is still kept, but its original content ($id) cannot be displayed right now.';
  }

  @override
  String get studyLibraryBookmarkUnavailableTitle =>
      'Some saved bookmarks are unavailable';

  @override
  String get studyLibraryBookmarkCorruptBody =>
      'The saved-bookmark data could not be read and was left unchanged. Bookmark changes are blocked; favorites and other local sources are still shown.';

  @override
  String get studyLibraryBookmarkFutureBody =>
      'These bookmarks were written by a newer app version and were left unchanged. Bookmark changes are blocked; favorites and other local sources are still shown.';

  @override
  String get studyLibrarySaveBookmark => 'Save bookmark';

  @override
  String get studyLibraryRemoveBookmark => 'Remove bookmark';

  @override
  String studyLibrarySaveBookmarkFor(String title) {
    return 'Save bookmark for $title';
  }

  @override
  String studyLibraryRemoveBookmarkFor(String title) {
    return 'Remove only the bookmark for $title';
  }

  @override
  String get studyLibraryBookmarkSavedStatus =>
      'Bookmark saved. Your heart and all source collections are unchanged.';

  @override
  String get studyLibraryBookmarkRemovedStatus =>
      'Bookmark removed. Your heart, bookshelf, word packs, and review history are unchanged.';

  @override
  String get studyLibraryBookmarkWriteBlocked =>
      'Bookmarks cannot be changed while the saved-bookmark data is unavailable. Nothing was overwritten.';

  @override
  String get studyLibraryBookmarkWriteError =>
      'The bookmark could not be changed. Your existing study data was not altered.';

  @override
  String get studyLibraryStartWordReview => 'Open today\'s word review';

  @override
  String get studyLibraryReviewScopeNote =>
      'This opens the existing word-review deck. Saved grammar, sentences, expressions, and Hangeul are not presented as words.';

  @override
  String get todayGuideTitle => 'Get to know the app';

  @override
  String get todayGuideDescription =>
      'Guide topics are ordered for your learning goal, so you can start with what matters most.';

  @override
  String todayGuideProgress(int completed, int total) {
    return '$completed of $total topics completed';
  }

  @override
  String get todayGuideOpenHub => 'Open the full app guide';

  @override
  String get todayGuideDismiss => 'Close the start guide';

  @override
  String get todayGuideDismissedStatus =>
      'Start guide closed. Your Today learning is next.';

  @override
  String get homeActionLabel => 'Go to home';

  @override
  String get homeActionConfirmTitle => 'Leave this round?';

  @override
  String get homeActionConfirmBody =>
      'Your progress in this round will be lost if you go to the home screen now.';

  @override
  String get homeActionConfirmLeave => 'Go home';

  @override
  String get homeActionConfirmStay => 'Keep playing';

  @override
  String get closeActionLabel => 'Close';

  @override
  String get savedAddTranslation => 'Add a translation';

  @override
  String get booksSavedOtherLanguage =>
      'This page was saved in another language. Korean text and available English translations are shown.';

  @override
  String get savedOriginalMeaning => 'Original saved meaning';

  @override
  String get pronunciationRequestScore => 'Get a score';

  @override
  String get savedTranslationUnavailable =>
      'No English translation is saved yet.';

  @override
  String get flashcardRomanizationFront => 'Show on the front';

  @override
  String get pronunciationFinishingRecording => 'Finishing recording…';

  @override
  String get pronunciationReplayUnavailable =>
      'Your recording could not play. Try again or make a new recording.';

  @override
  String get flashcardRomanizationBack => 'Show on the back';

  @override
  String get ttsUnavailablePlayback =>
      'Audio could not play on this device. Check the volume or connected headphones, then try again.';

  @override
  String get pronunciationReplayStop => 'Stop my recording';

  @override
  String get flashcardRomanization => 'Romanization';

  @override
  String get onboardingV2ComposeGa => 'Combine';

  @override
  String get onboardingV2PlayGa => 'Listen to 문';

  @override
  String get onboardingV2AudioPlaying => 'Playing …';

  @override
  String get onboardingV2AudioUnavailable =>
      'Audio is unavailable. Try again or continue.';

  @override
  String get onboardingV2RecognitionPrompt => 'Which word means “door”?';

  @override
  String get onboardingV2RecognitionRetry =>
      'Almost! Find ㅁ + ㅜ + ㄴ. Try again.';

  @override
  String get onboardingV2RecognitionCorrect =>
      'Correct! Watch your Hanok grow.';

  @override
  String get onboardingV2UnwrapGift => 'Unwrap the bojagi';

  @override
  String get onboardingV2GiftOpened => 'Bojagi unwrapped';

  @override
  String get onboardingV2RewardDemoNote =>
      'Preview only. No XP, items, or Hanok pieces are awarded.';

  @override
  String get onboardingV2DetailsAction => 'Details';

  @override
  String get onboardingV2GiftOpening => 'Unwrapping …';

  @override
  String get onboardingV2DiscoverGift => 'Discover your gift';

  @override
  String get onboardingV2ReplayDemo => 'Replay demo';

  @override
  String get privacyChoicePending => 'Your choice is being saved.';

  @override
  String get privacyChoiceUnconfirmed =>
      'Your choice could not be fully applied. Please retry. Collection remains off.';

  @override
  String get privacyWithdrawalUnconfirmed =>
      'Collection is off for this session. Saving your withdrawal could not be confirmed. Please retry before closing the app.';

  @override
  String get privacyApplicationUnconfirmed =>
      'Your choice is saved. Collection is blocked in this app, but applying the setting could not be confirmed. Please retry.';

  @override
  String get phaseTasksTitle => 'Phase tasks';

  @override
  String get phaseTasksScope =>
      'Practice and structured assessments. Free responses do not automatically count as mastery.';

  @override
  String get phaseTaskPractice => 'Practice';

  @override
  String get phaseTaskAssessment => 'Assess';

  @override
  String get phaseTaskSubmit => 'Check and save answers';

  @override
  String get phaseTaskRetry => 'Try again';

  @override
  String get phaseTaskPassed => 'Assessed criteria met';

  @override
  String get phaseTaskNeedsPractice =>
      'Keep practicing: review the explanations.';

  @override
  String get phaseTaskUnscored =>
      'Attempt saved · meaning not automatically scored';

  @override
  String get phaseTaskPlay => 'Listen';

  @override
  String get phaseTaskRomanizationToggle => 'Romanization';

  @override
  String phaseTaskExampleListen(String text) {
    return 'Listen to example: $text';
  }

  @override
  String get phaseTaskRecord => 'Record';

  @override
  String get phaseTaskStop => 'Stop recording';

  @override
  String get phaseTaskReplay => 'Listen to recording';

  @override
  String get phaseTaskError =>
      'That did not work. Check audio, microphone and connection, then try again.';

  @override
  String get phaseTaskAccountChanged =>
      'Your account changed. Reopen this task.';

  @override
  String get phaseTaskRecordingNotice =>
      'Your recording stays on your device. The app may create a temporary file to play it back.';

  @override
  String get phaseStepDone => 'Step completed';

  @override
  String phaseStepNext(String title) {
    return 'Next step: $title';
  }

  @override
  String get phaseTaskHistory => 'Assessed criteria already met';

  @override
  String get phaseTaskAudioRequired => 'Listen to the audio first.';

  @override
  String get phaseTaskPracticeComplete =>
      'Practice saved. The score applies to this practice attempt.';

  @override
  String get phaseTaskCriterionPassed => 'Criterion met';

  @override
  String get phaseTaskCriterionRequired => 'Required criterion';

  @override
  String get phaseTaskCriterionUnscored =>
      'This wording cannot be scored automatically.';

  @override
  String get phaseTaskEarlierRevision =>
      'Earlier attempt saved · task has since been revised';

  @override
  String get sarangchaeLanguageKorean => '한국어';

  @override
  String get sarangchaeLanguageGerman => 'Deutsch';

  @override
  String get sarangchaeLanguageEnglish => 'English';

  @override
  String get ilduConstructionTitle => 'How a hanok is built';

  @override
  String get ilduConstructionIntro =>
      'Explore how hanok buildings take shape. Look inside their living, work, storage, and ritual spaces, and practise Korean along the way.';

  @override
  String ilduConstructionStep(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get ilduConstructionPrevious => 'Previous step';

  @override
  String get ilduConstructionNext => 'Next step';

  @override
  String get ilduConstructionCorrect =>
      'That\'s right. Find that part in the picture.';

  @override
  String get ilduConstructionTryAgain => 'Look at the picture and try again.';

  @override
  String get ilduConstructionScene => 'The situation';

  @override
  String get ilduConstructionTerms => 'Construction terms';

  @override
  String get ilduConstructionCulture => 'The space and its role';

  @override
  String get ilduConstructionEmptyTitle => 'An empty site';

  @override
  String get ilduConstructionEmptyBody =>
      'Before construction begins, there is an open space. Watch a building take shape here.';

  @override
  String get ilduConstructionStart => 'Start building';

  @override
  String get phaseTaskLeaveTitle => 'Leave this task?';

  @override
  String get phaseTaskLeaveBody =>
      'Unsubmitted recordings and answers that have not been saved may be lost. Leave anyway?';

  @override
  String get learningFocusDestinationUnavailable =>
      'This activity could not be opened. Please try again.';

  @override
  String learningFocusMinutes(int minutes) {
    return 'About $minutes min.';
  }

  @override
  String get catalogDetails => 'Details';

  @override
  String get catalogHowItWorks => 'How it works';

  @override
  String get catalogStartSession => 'Start session';

  @override
  String get catalogRecentlyOpened => 'Recently opened';

  @override
  String get catalogChoosePractice => 'Choose your practice';

  @override
  String get catalogWords => 'Words';

  @override
  String get catalogListen => 'Listen';

  @override
  String get catalogHangul => 'Hangul';

  @override
  String get catalogReview => 'Review';

  @override
  String get catalogWordsSection => 'Words & sentences';

  @override
  String get catalogListenSection => 'Listen & speak';

  @override
  String get catalogHangulSection => 'Hangul & writing';

  @override
  String get catalogReviewSection => 'Review & my words';

  @override
  String get catalogAnotherRound => 'Another round?';

  @override
  String get catalogProgressUnavailable =>
      'Your progress could not be loaded. You can still practice.';

  @override
  String catalogBestScore(int count) {
    return 'Best score: $count';
  }

  @override
  String catalogPacksCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count packs completed',
      one: '1 pack completed',
    );
    return '$_temp0';
  }

  @override
  String catalogScenesCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scenes completed',
      one: '1 scene completed',
    );
    return '$_temp0';
  }

  @override
  String catalogPronunciationPassed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pronunciation checks passed',
      one: '1 pronunciation check passed',
    );
    return '$_temp0';
  }

  @override
  String catalogDaysPracticed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Practiced on $count days',
      one: 'Practiced on 1 day',
    );
    return '$_temp0';
  }

  @override
  String get learningFocusStart => 'Start learning';

  @override
  String get learningFocusViewCourse => 'View learning path';

  @override
  String learningFocusCoursePosition(String level, int number) {
    return '$level · Unit $number';
  }

  @override
  String get catalogImageUnavailable => 'No image';

  @override
  String get todayGuideExpand => 'Show all guide topics';

  @override
  String get todayGuideCollapse => 'Show next topic only';

  @override
  String soriStageConfirmedUnits(int built, int total) {
    return '$built / $total learning path units confirmed';
  }

  @override
  String get soriStageOpenHanok => 'View Hanok';

  @override
  String get soriStageHanokLearningSummary => 'What you have learned';

  @override
  String get soriStageHanokProgressUnavailable =>
      'Your learning progress could not be loaded.';

  @override
  String get soriStageHanokNoUnits => 'No learning path units available yet.';

  @override
  String get soriStageNoQuests => 'None yet';

  @override
  String get gyeRootPurpose => 'Work towards a weekly goal together.';

  @override
  String get gyeRootPrivacy => 'Your answers and results stay private.';

  @override
  String get soriStageHanokTasks => 'Tasks';

  @override
  String get soriStageHanokStamps => 'Stamps';

  @override
  String get soriStageHanokGifts => 'Gifts';

  @override
  String get onboardingDemoUnavailable => 'This example is unavailable.';

  @override
  String get onboardingDemoPrevious => 'Previous';

  @override
  String get onboardingDemoNext => 'Next';

  @override
  String get onboardingDemoReset => 'Reset';

  @override
  String get onboardingDemoWords => 'Words';

  @override
  String get onboardingDemoCourse => 'Learning path';

  @override
  String get onboardingDemoSmalltalk => 'Smalltalk';

  @override
  String get onboardingDemoScenario => 'Scenario';

  @override
  String get onboardingDemoListen => 'Listen';

  @override
  String get onboardingDemoSpeak => 'Speak';

  @override
  String get onboardingDemoRead => 'Read';

  @override
  String get onboardingDemoWrite => 'Write';

  @override
  String get onboardingDemoAudioUnavailable =>
      'Audio is unavailable right now.';

  @override
  String get onboardingDemoYourTurn => 'My turn';

  @override
  String get onboardingDemoListenThenSpeak =>
      'Listen first. Then say it yourself.';

  @override
  String get onboardingDemoModel => 'Show model';

  @override
  String get onboardingDemoNoRecording => 'Speak for yourself · no recording';

  @override
  String get onboardingDemoStop => 'Stop';

  @override
  String get onboardingDemoAgain => 'Again';

  @override
  String get onboardingDemoKorean => 'Korean';

  @override
  String get onboardingDemoMeaning => 'Meaning';

  @override
  String get onboardingDemoYourReply => 'Your reply';

  @override
  String get onboardingDemoPartner => 'Your conversation partner';

  @override
  String get onboardingDemoTrace => 'Trace with your finger';

  @override
  String get onboardingDemoShowMe => 'Show stroke order';

  @override
  String get onboardingDemoBag => 'bag';

  @override
  String get onboardingDemoTree => 'tree';

  @override
  String get onboardingDemoDad => 'dad';

  @override
  String get onboardingDemoDuck => 'duck';

  @override
  String get onboardingDemoSound => 'Sound';

  @override
  String get onboardingDemoWord => 'Word';

  @override
  String get onboardingJourneyStartTitle => 'Your Korean.\nYour rhythm.';

  @override
  String get onboardingJourneyReturningHint => 'Start from what you know.';

  @override
  String onboardingJourneyStartWith(String name) {
    return 'Begin with $name';
  }

  @override
  String get onboardingJourneyMethod => 'The structure';

  @override
  String get onboardingJourneyMethodBody =>
      'Learning goals, vocabulary and grammar build on one another. Korean curricula and the European reference framework inform the structure. A1 to C2 identify the learning stages in this app.';

  @override
  String get onboardingJourneyFromBook => 'From your book';

  @override
  String get onboardingJourneyPhotoAgain => 'View the photo again';

  @override
  String get onboardingJourneyListen => 'Listen';

  @override
  String get onboardingJourneyMeaning => 'Meaning';

  @override
  String get onboardingJourneySamplePage => 'Sample page';

  @override
  String get onboardingJourneyTakePhoto => 'Take a sample photo';

  @override
  String get onboardingJourneySave => 'Save as a learning card';

  @override
  String get onboardingJourneySaved => 'Saved in this preview';

  @override
  String get onboardingJourneySampleOnly =>
      'Sample · Photograph it. Listen. Learn.';

  @override
  String get onboardingJourneyDoor => 'The door';

  @override
  String get onboardingJourneyVeranda => 'Raised veranda';

  @override
  String get onboardingJourneyBookCaptureShort => 'Take photo';

  @override
  String get onboardingJourneyBookCardShort => 'Make a card';

  @override
  String get onboardingJourneyBookSavedShort => 'Preview card';

  @override
  String get onboardingJourneyHanokPlacesShort => 'Spaces';

  @override
  String get onboardingJourneyHanokGrowthShort => 'Growth';

  @override
  String get onboardingJourneyHanokHouseShort => 'House · 16';

  @override
  String get onboardingJourneyHanokGateShort => 'Gate · 12';

  @override
  String get onboardingJourneyHanokPickPlace => 'Tap a space';

  @override
  String get onboardingJourneyRoom => 'The room';

  @override
  String get onboardingJourneyPlace => 'Your place';

  @override
  String get onboardingJourneyGrowth => 'How it grows';

  @override
  String get onboardingJourneyFutureStages =>
      'The later building stages remain a surprise.';

  @override
  String get onboardingJourneyPeek =>
      'A glimpse of your traditional Korean house.';

  @override
  String get onboardingJourneyGrowthLink =>
      'As you reach learning goals, your hanok grows.';

  @override
  String get questUnavailableTitle => 'This exercise is unavailable';

  @override
  String get questUnavailableBody => 'Go back and choose another exercise.';

  @override
  String get contentLearningGoals => 'Topic learning goals';

  @override
  String get contentLearningGoalIntro =>
      'How many lessons would you like to study each day? Each level has its own goal.';

  @override
  String contentLearningGoal(String level) {
    return '$level · daily goal';
  }

  @override
  String contentLearningGoalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
    );
    return '$_temp0';
  }

  @override
  String get contentLearningFree => 'Free browse';

  @override
  String get contentLearningEditGoal => 'Edit goal';

  @override
  String contentLearningToday(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total lessons',
      one: '1 lesson',
    );
    return 'Today: $done of $_temp0';
  }

  @override
  String contentLearningPackProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total lessons',
      one: '1 lesson',
    );
    return '$done of $_temp0 completed';
  }

  @override
  String get contentLearningResume => 'Resume';

  @override
  String get contentLearningStart => 'Start lesson';

  @override
  String get contentLearningLearn => 'Learn';

  @override
  String get contentLearningPractice => 'Practise';

  @override
  String get contentLearningYourTurn => 'Your turn';

  @override
  String get contentLearningNext => 'Continue';

  @override
  String get contentLearningPrevious => 'Previous';

  @override
  String get contentLearningCheck => 'Check';

  @override
  String get contentLearningFinish => 'Finish lesson';

  @override
  String get contentLearningDone => 'Lesson complete';

  @override
  String get contentLearningTodayDone => 'Your daily goal is complete';

  @override
  String contentLearningResult(int correct, int total) {
    return '$correct of $total answers correct. The lesson counts regardless of your score.';
  }

  @override
  String get contentLearningExit => 'Back to topics';

  @override
  String get contentLearningEndToday => 'Finish for today';

  @override
  String get contentLearningPracticePending =>
      'Expressions studied · practice still to do';

  @override
  String get contentLearningListeningPending =>
      'Listening complete · practice still to do';

  @override
  String get contentLearningNeedsReview => 'Completed · review needed';

  @override
  String get contentLearningReviewMistakes => 'Review mistakes';

  @override
  String get contentLearningReviewTopic =>
      'Review what you studied in this topic';

  @override
  String get contentLearningNextTopicLesson => 'Next lesson in this topic';

  @override
  String get contentLearningEnd =>
      'You have completed every lesson in this topic. You can review what you studied at any time.';

  @override
  String get contentLearningEmpty =>
      'No lessons are available for this level yet.';

  @override
  String get contentLearningError =>
      'That did not work. Your last saved progress is safe. Please try again.';

  @override
  String get contentLearningRetry => 'Try again';

  @override
  String get contentLearningAudio => 'Listen';

  @override
  String get contentLearningAudioError =>
      'The audio could not be played. Tap Listen to try again.';

  @override
  String get contentLearningTranslation => 'Show translation';

  @override
  String get contentLearningUsage => 'Usage and alternatives';

  @override
  String get contentLearningEvidence => 'Source passage';

  @override
  String get contentLearningCorrect => 'Correct';

  @override
  String get contentLearningIncorrect => 'Check the explanation';

  @override
  String get contentLearningOrder =>
      'Put the words in order. Tap a selected word to return it.';

  @override
  String contentLearningPosition(int current, int total) {
    return '$current of $total';
  }

  @override
  String get contentLearningReviewEmpty =>
      'There are no studied questions to review here yet.';

  @override
  String get contentLearningYou => 'You';

  @override
  String get contentLearningNarrator => 'Narrator';

  @override
  String get contentLearningReviewNext => 'Next review';

  @override
  String get contentLearningReviewDone => 'Review complete';

  @override
  String get contentLearningPlayAll => 'Play from here';

  @override
  String get contentLearningPause => 'Pause';

  @override
  String get contentLearningExpressions => 'Key expressions';

  @override
  String get contentLearningRoleplay => 'Optional: practise the conversation';

  @override
  String get contentLearningGrammar => 'Optional: explore the grammar';

  @override
  String get contentLearningRoleplayHint =>
      'Reply aloud to the previous line. You can reveal the original response afterwards.';

  @override
  String get contentLearningReveal => 'Reveal response';

  @override
  String get contentLearningBackResult => 'Back to the result';

  @override
  String contentLearningReviewResult(int correct, int total) {
    return '$correct of $total answers correct. Reviewing does not change your daily goal.';
  }

  @override
  String contentLearningExpressionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expressions',
      one: '1 expression',
    );
    return '$_temp0';
  }

  @override
  String contentLearningScenarioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conversations',
      one: '1 conversation',
    );
    return '$_temp0';
  }

  @override
  String contentLearningShortLesson(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expressions',
      one: '1 expression',
    );
    return 'Short lesson · $_temp0';
  }

  @override
  String get contentLearningLearnAgain => 'Learn again';

  @override
  String get contentLearningListenAgain => 'Listen again';

  @override
  String get kkeunmariSelectionHint =>
      'Play with your selected words that are in the verified game dictionary. At least two must connect.';

  @override
  String get kkeunmariSelectionEmpty =>
      'Your selection has no word chain yet. Choose at least two words from the game dictionary where the last syllable of one is the first of another.';

  @override
  String get kkeunmariNotInSelection =>
      'This word is not in your selection for this round.';

  @override
  String get hanokAssetsImageLoading => 'Preparing the Hanok artwork…';

  @override
  String get hanokAssetsCellularNeeded =>
      'Start this download explicitly when using mobile data or an unknown connection.';

  @override
  String get hanokAssetsDownloadNow => 'Download';

  @override
  String get hanokAssetsRetry => 'Try again';

  @override
  String get hanokAssetsImageFailed =>
      'This Hanok artwork is unavailable right now.';

  @override
  String get hanokAssetsStorageFull =>
      'There is not enough space for this Hanok artwork.';

  @override
  String get hanokAssetsNetworkFailed =>
      'The Hanok artwork could not be downloaded. Check your connection and try again.';

  @override
  String get hanokDownloadsTitle => 'Hanok artwork';

  @override
  String get hanokDownloadsIntro =>
      'Download large Hanok artwork by building so it remains available without a connection.';

  @override
  String get hanokDownloadsWebSessionNotice =>
      'In the browser, downloaded artwork is available only for this session. The browser may clear it when the session ends.';

  @override
  String get hanokDownloadsRemovalNotice =>
      'Removing downloaded artwork means it must be downloaded again. Your learning progress does not change.';

  @override
  String get hanokDownloadsLoading => 'Checking Hanok artwork…';

  @override
  String get hanokDownloadsLoadFailed =>
      'The Hanok download list could not be loaded.';

  @override
  String hanokDownloadsSize(String size) {
    return 'Size: $size';
  }

  @override
  String get hanokDownloadsIncluded => 'Included in the app';

  @override
  String get hanokDownloadsAllIncluded =>
      'All Hanok images are already included in the app. No additional download is needed.';

  @override
  String hanokDownloadsDownloading(String available, String total) {
    return 'Preparing $available of $total';
  }

  @override
  String get hanokDownloadsAvailableOffline =>
      'Downloaded and available offline';

  @override
  String get hanokDownloadsAvailableThisSession =>
      'Available for this browser session';

  @override
  String hanokDownloadsPartial(String available, String total) {
    return '$available of $total is ready';
  }

  @override
  String get hanokDownloadsNotDownloaded => 'Not downloaded';

  @override
  String get hanokDownloadsRemove => 'Remove downloaded data';

  @override
  String get hanokDownloadsRemoveFailed =>
      'Downloaded data could not be removed. Try again.';

  @override
  String get hanokDownloadsSettingsSection => 'Offline artwork';

  @override
  String get hanokDownloadsSettingsTitle => 'Hanok downloads';

  @override
  String get hanokDownloadsSettingsSubtitle =>
      'Manage artwork included in the app and downloaded by building';

  @override
  String get yeopjeonConstructionComplete => 'This building is complete!';

  @override
  String get practiceToneTitle => 'Tone and context';

  @override
  String get practiceSituation => 'The situation';

  @override
  String get practiceIntent => 'What do you want to do?';

  @override
  String get practiceExpression => 'Choose your wording';

  @override
  String get practiceEffect => 'How it may come across';

  @override
  String get practiceGrammarCorrect => 'Grammatically correct.';

  @override
  String get practiceAssemble => 'Build your next reply';

  @override
  String get practiceShowEffect => 'See how your answer comes across';

  @override
  String get practiceReset => 'Put the words back';

  @override
  String get practiceCheck => 'Check and save your reply';

  @override
  String get practiceOrderRetry =>
      'The word order does not fit yet. Put the words back and try again.';

  @override
  String get practiceIntentRetry =>
      'The wording is possible, but does not meet this situation’s goal yet. Choose your intention again.';

  @override
  String get practiceSaved => 'Practice saved';

  @override
  String get practiceSaveFailed =>
      'Your practice could not be saved. Your reply is kept here so you can retry.';

  @override
  String get practiceRetrySave => 'Retry saving';

  @override
  String get practiceToSarangbang => 'Practise again in the Sarangbang';

  @override
  String get practiceTransfer => 'Reply in a different situation';

  @override
  String get practiceAssisted => 'Completed with help';

  @override
  String get practiceIndependent => 'Completed independently';

  @override
  String get practiceViewed => 'Viewed';

  @override
  String get practiceHistoryTitle => 'Your practice in this room';

  @override
  String get practiceHistoryOpen => 'Return to your practice';

  @override
  String get practiceHistoryEmpty =>
      'Your Smalltalk practice and assisted syllable puzzles will appear here.';

  @override
  String get practicePuzzleReplay => 'Solve this puzzle independently';

  @override
  String get practiceUnavailable =>
      'This practice is unavailable in this content version.';

  @override
  String get practiceBackCases => 'More situations';

  @override
  String get practiceChooseAgain => 'Choose your intention again';

  @override
  String get practiceHintMeaning => 'See a sentence clue';

  @override
  String get practiceHintCrossing => 'View crossing cells';

  @override
  String get practiceHintReveal => 'Reveal a syllable · direct help';

  @override
  String get practiceHintPlace =>
      'Place the matching syllable in the marked cell yourself.';

  @override
  String get practiceHintNoCrossing => 'This word has no crossing cell.';

  @override
  String get practiceReplaySaved => 'Your result has been saved.';

  @override
  String get practiceSilbenLabel => 'Syllable puzzle';

  @override
  String get practiceReadError => 'Your practice data could not be read.';

  @override
  String get practiceHistoryStart => 'Practise Smalltalk with the Hahoe mask';

  @override
  String get personaMeetPeopleTitle => 'Meet people';

  @override
  String get personaMeetPeopleSubtitle =>
      'Get to know eleven people and find a conversation with them.';

  @override
  String personaOpenProfile(String name) {
    return 'Meet $name';
  }

  @override
  String get personaInterests => 'Interests';

  @override
  String get personaConnections => 'People in their life';

  @override
  String personaTalkWith(String name) {
    return 'Talk with $name';
  }

  @override
  String personaPlayRole(String name) {
    return 'Play $name’s role';
  }

  @override
  String get personaListen => 'Listen to the conversation';

  @override
  String personaYourRole(String name) {
    return 'Your role in this scene: $name';
  }

  @override
  String personaConversationsWith(String name) {
    return 'Conversations with $name';
  }

  @override
  String personaLearnerRoles(String name) {
    return 'Scenes where you play $name';
  }

  @override
  String get personaLearnerRolesHint =>
      'Here you take this role and speak with someone else.';

  @override
  String get personaNoConversations =>
      'A conversation with this person is being prepared.';

  @override
  String get personaListeningUnavailable =>
      'The listening lesson for this scene is being prepared.';

  @override
  String get scenariosLevelFilter => 'Language level';

  @override
  String get scenariosChooseTopic => 'Choose a topic';

  @override
  String get scenariosChangeTopic => 'Choose another topic';

  @override
  String scenariosConversationCount(int count) {
    return '$count conversations';
  }

  @override
  String get scenariosOneConversation => '1 conversation';

  @override
  String get personaMeetPeopleCompactSubtitle => '11 profiles · Talk & listen';

  @override
  String get dancheongTitle => 'Dancheong Studio';

  @override
  String get dancheongPatterns => 'Patterns';

  @override
  String get dancheongArtwork => 'Artwork';

  @override
  String get dancheongPreview => 'Your artwork preview';

  @override
  String get dancheongIntro =>
      'Your Ildu Hanok grows with every learning step. Turn your collected patterns into your own artwork here.';

  @override
  String get dancheongCreate => 'Create artwork';

  @override
  String get dancheongFirstMaterial =>
      'Keep learning to collect your first pattern. Then use it in all three templates.';

  @override
  String get dancheongLearn => 'Open learning path';

  @override
  String get dancheongExamples => 'Inspiration · examples';

  @override
  String get dancheongExampleNote =>
      'These finished example images show the direction. Their motifs and fixed Korean lettering are not individually unlocked materials.';

  @override
  String get dancheongEmptyArtwork =>
      'Your artwork and drafts will appear here.';

  @override
  String get dancheongDraft => 'Continue draft';

  @override
  String get dancheongEditor => 'Your artwork';

  @override
  String get dancheongTemplate => 'Composition';

  @override
  String get dancheongFlower => 'Flower wreath';

  @override
  String get dancheongBrocade => 'Brocade pattern';

  @override
  String get dancheongLetter => 'Motif & Hangul';

  @override
  String get dancheongFormat => 'Image format';

  @override
  String get dancheongPortrait => 'Post · 4:5';

  @override
  String get dancheongStory => 'Story · 9:16';

  @override
  String get dancheongMaterials => 'Your materials · up to 4 patterns';

  @override
  String get dancheongKoreanText => 'Korean text · optional';

  @override
  String get dancheongTranslation => 'Translation · optional';

  @override
  String get dancheongTranslationLanguage => 'Translation language';

  @override
  String get dancheongSignature => 'Your name · optional';

  @override
  String get dancheongSaveDraft => 'Save draft';

  @override
  String get dancheongFinish => 'Finish artwork';

  @override
  String get dancheongSaved => 'Draft saved';

  @override
  String get dancheongSaving => 'Saving draft …';

  @override
  String get dancheongError =>
      'That did not work. Your previously saved draft is preserved. Please try again.';

  @override
  String get dancheongBlocked =>
      'Your artwork is unavailable during an account change. Open the studio again afterwards.';

  @override
  String get dancheongDamaged =>
      'Saved studio data cannot be read. The data is preserved.';

  @override
  String get dancheongMissing => 'This artwork is no longer available.';

  @override
  String get dancheongEdit => 'Edit';

  @override
  String get dancheongDelete => 'Delete';

  @override
  String get dancheongShare => 'Prepare to share';

  @override
  String get dancheongShareTitle => 'Share your artwork';

  @override
  String get dancheongShareImage => 'Share / save image';

  @override
  String get dancheongCaption => 'Caption · copy separately';

  @override
  String get dancheongCaptionLanguage => 'Caption language';

  @override
  String get dancheongCopyCaption => 'Copy caption';

  @override
  String get dancheongCopied => 'Caption copied';

  @override
  String get dancheongHandedOff =>
      'Image handed to the share sheet. Choose your app or Save there.';

  @override
  String get dancheongDismissed =>
      'Share sheet closed. Your artwork is still saved.';

  @override
  String get dancheongUnavailable =>
      'Sharing is unavailable here. You can download the image and copy the caption.';

  @override
  String get dancheongDownload => 'Download PNG';

  @override
  String get dancheongShareNote =>
      'The PNG contains only your artwork. Copy the caption, hashtags and links separately.';

  @override
  String get dancheongEntry => 'Turn patterns into art';

  @override
  String get dancheongEntryAction => 'Open studio';

  @override
  String get dancheongReceipt => 'Create with your pattern';

  @override
  String get dancheongLimit => 'Choose up to four patterns.';

  @override
  String get dancheongExportData => 'Copy studio data';

  @override
  String get dancheongPublicTitle => 'Share this artwork publicly?';

  @override
  String get dancheongPublicBody =>
      'Anyone with the link can see this image and its text. You can disable the link later. Previously saved copies will remain.';

  @override
  String get dancheongPublicConfirm => 'Publish link';

  @override
  String get dancheongPublicCancel => 'Cancel';

  @override
  String get dancheongPublicAction => 'Create public link';

  @override
  String get dancheongPublicCopy => 'Copy public link';

  @override
  String get dancheongPublicRevoke => 'Disable public link';

  @override
  String get dancheongPublicRevoked =>
      'The public link is disabled. Your private artwork is still saved.';

  @override
  String get dancheongPublicTooLarge =>
      'This original exceeds the 4 MB limit for public links. You can still share or save the unchanged PNG.';

  @override
  String get dancheongDefaultCaption =>
      'My Dancheong artwork, made with patterns collected along my Korean learning journey.\n#Dancheong #HangulSori #KoreanArt';

  @override
  String get dancheongBorder => 'Frame';

  @override
  String get dancheongBorderFlow => 'Flowing brocade';

  @override
  String get dancheongBorderRibbon => 'Color bands & geometry';

  @override
  String get dancheongBorderLotus => 'Lotus & scrolls';

  @override
  String get dancheongBorderNone => 'No frame';

  @override
  String get dancheongFrameNote =>
      'The frame and large ornamental flower are part of the design. The small medallions show your collected patterns.';

  @override
  String get dancheongPublicReady => 'Your public link is ready.';

  @override
  String get dancheongTextFit =>
      'This text does not fit the image yet. Shorten it or use fewer line breaks. Your draft is preserved.';

  @override
  String get dancheongCapacity =>
      'Your studio is full (30 drafts or 100 finished versions). Delete a saved item in Artwork to make space.';

  @override
  String get dancheongManage => 'Manage saved artwork';

  @override
  String get dancheongLeaveTitle => 'Leave without saving?';

  @override
  String get dancheongLeaveNote =>
      'These unsaved changes will be lost. Previously saved drafts remain available.';

  @override
  String get dancheongLeave => 'Leave without saving';

  @override
  String get dancheongDeleteDraftNote =>
      'Delete this saved draft? This cannot be undone.';

  @override
  String get dancheongDeleteArtworkNote =>
      'Delete this finished version and its saved captions? Its public links will also be disabled. Copies already saved by others remain.';

  @override
  String get cultureHaechiName => 'Haechi';

  @override
  String get cultureHahoeMaskName => 'Hahoe mask';

  @override
  String get cultureDokkaebiName => 'Dokkaebi';

  @override
  String get cultureHaechiLineKo => '차근차근 쌓아 가자.';

  @override
  String get cultureHaechiLine => 'One step at a time.';

  @override
  String get cultureHahoeMaskHintKo => '상대와 상황에 맞는 말투를 골라 보세요.';

  @override
  String get cultureHahoeMaskHint =>
      'Choose a tone that suits the person and the situation.';

  @override
  String get cultureDokkaebiLineKo => '한 문제씩 풀어 볼까?';

  @override
  String get cultureDokkaebiLine => 'Shall we try one question at a time?';

  @override
  String get catalogQuickStart => 'Start here';

  @override
  String get catalogDiscover => 'Something new to try';

  @override
  String get catalogNotNow => 'Not now';

  @override
  String get settingsGroupAccount => 'Profile & account';

  @override
  String get settingsGroupLearning => 'Learning';

  @override
  String get settingsGroupControls => 'Language, sound & controls';

  @override
  String get settingsGroupPrivacy => 'Storage & privacy';

  @override
  String get settingsGroupHelp => 'Help & app information';

  @override
  String get practiceReplayGesture => 'Replay the fan gesture';

  @override
  String get practiceDokkaebiMeet => 'Meet the Dokkaebi';

  @override
  String get practiceDokkaebiAbout => 'Your puzzle companion';

  @override
  String get practiceDokkaebiGesture => 'See the swing';

  @override
  String get practiceDokkaebiReturn => 'Back to the puzzle';

  @override
  String get practiceDokkaebiTopicTales => 'Tales';

  @override
  String get practiceDokkaebiTopicHome => 'Home & luck';

  @override
  String get practiceDokkaebiTopicLearning => 'Learning pal';

  @override
  String get practiceDokkaebiTalesTitle => 'Magic, mischief and a bridge';

  @override
  String get practiceDokkaebiTalesBody =>
      'In Korean tales, the Dokkaebi brings wealth, challenges people to wrestle, or repairs a bridge at night. Helpful, playful, and sometimes easily outwitted.';

  @override
  String get practiceDokkaebiHomeTitle => 'A guardian? Sometimes, yes.';

  @override
  String get practiceDokkaebiHomeBody =>
      'In some traditions on Jeju, the Dokkaebi was also worshipped as a household guardian. Its role varies by region and story.';

  @override
  String get practiceDokkaebiLearningTitle => 'Let’s puzzle it out together';

  @override
  String get practiceDokkaebiLearningBody =>
      'Sentence clue → crossing cells → one syllable. You place the tiles yourself. Hints are free.';

  @override
  String get practiceDokkaebiLearningNote =>
      'Practise on your own later in the Sarangbang. We celebrate your saved achievements together.';

  @override
  String get practiceDokkaebiAppStory => 'A new role in Hangul Sori.';

  @override
  String get practiceDokkaebiFireAction => 'Discover 도깨비불';

  @override
  String get practiceDokkaebiFireWord => '도깨비불 · Dokkaebi fire';

  @override
  String get practiceDokkaebiRoofAction => 'What about the roof tiles?';

  @override
  String get practiceDokkaebiRoofBody =>
      'These roof tiles bear an expressive face. The motif represents warding off harmful influences. It is not necessarily a depiction of a Dokkaebi.';

  @override
  String get practiceDokkaebiFolkloreSource => 'Source: 한국민족문화대백과사전';

  @override
  String get practiceDokkaebiMuseumSource => 'Source: 국립중앙박물관';

  @override
  String get practiceDokkaebiFormAction => 'See another form';

  @override
  String get practiceDokkaebiFormReturn => 'Back to the friendly form';

  @override
  String get practiceDokkaebiFormNote =>
      'A fantasy form created for Hangul Sori.';

  @override
  String practiceHintWordPath(int count, int row, int column) {
    return '$count syllables · Start: row $row, column $column';
  }

  @override
  String get welcomeTitle => 'Welcome to\nHangul Sori.';

  @override
  String get welcomeBody =>
      'Discover Korean, culture and your growing Hanok adventure.';

  @override
  String get welcomeStart => 'Let’s begin';

  @override
  String get welcomeLater => 'Later';

  @override
  String get welcomeLaterHint => 'Try a preview, then set things up.';

  @override
  String get welcomeCharacters =>
      'Baekho and the new magpie welcome you to the Hanok.';

  @override
  String get onboardingCBookBody =>
      'Take a photo. TalSunbi explains every word.';

  @override
  String get onboardingCBookSummary => 'Learn from your books.';

  @override
  String get onboardingCChange => 'Change';

  @override
  String get onboardingCGamesBody => 'Your words become a game.';

  @override
  String get onboardingCGamesSummary => '8 games. Plenty of aha moments!';

  @override
  String get onboardingCGyeBody =>
      'Find your learning group later. You can start on your own.';

  @override
  String get onboardingCGyeTitle => 'Learn together: Gye';

  @override
  String get onboardingCHanokBody => 'Learn, collect and design your home.';

  @override
  String get onboardingCHanokSummary => 'Your Hanok grows with Yeopjeon.';

  @override
  String get onboardingCInterest => 'What matters to you?';

  @override
  String get onboardingCJoyRole => 'Your curious companion';

  @override
  String get onboardingCLater => 'You can change this later.';

  @override
  String get introLevelLater => 'You can change this later.';

  @override
  String get onboardingJourneyBeginnerHint => 'I\'m starting from scratch';

  @override
  String get onboardingCPathBody =>
      'From your first sounds to a real conversation.';

  @override
  String get onboardingCPathSummary => 'A clear learning path.';

  @override
  String get onboardingCSoundBody => 'Listen and repeat.';

  @override
  String get onboardingCSoundSummary => 'Two letters. One sound.';

  @override
  String get onboardingCStartLevel => 'Your starting level';

  @override
  String get onboardingCTaegoRole => 'Your calm companion';

  @override
  String get onboardingCtaGames => 'Explore the games';

  @override
  String get onboardingCtaTry => 'Try a short lesson';

  @override
  String get onboardingCBrand => 'INTRODUCTION';

  @override
  String get onboardingCPathTitle => 'A path that fits you.';

  @override
  String get onboardingCSoundTitle => 'Your first sound.';

  @override
  String get onboardingCGamesTitle => 'Remember more through play.';

  @override
  String get onboardingCBookTitle => 'Your book joins in.';

  @override
  String get onboardingCHanokTitle => 'See your learning grow.';

  @override
  String get onboardingCCompanionTitle => 'A friend by your side.';

  @override
  String get introNew => 'Completely new';

  @override
  String get introNewHint => 'Start with Hangul';

  @override
  String get introA2Hint => 'You know the basics.';

  @override
  String get introChooseLevel => 'Choose your starting level';

  @override
  String get introApplyLevel => 'Use this level';

  @override
  String get introGreetingTranslation => 'Hello';

  @override
  String get onboardingCDiscover => 'Discover';

  @override
  String get onboardingCPractice => 'Practise';

  @override
  String get onboardingCRetain => 'Remember';

  @override
  String get onboardingCPhoto => 'Photo';

  @override
  String get onboardingCUnderstand => 'Understand';

  @override
  String get onboardingCRemember => 'Remember';

  @override
  String get onboardingCBuild => 'Build';

  @override
  String get onboardingCCollect => 'Collect';

  @override
  String get onboardingCCreate => 'Create';

  @override
  String get grammarBookExample => 'Example';

  @override
  String get atelierAutoOff => 'Auto advance: Off';

  @override
  String get atelierAutoOn => 'Auto advance: On';

  @override
  String get atelierDemoShort => 'Show me';

  @override
  String get atelierDemoEnd => 'Finish demonstration';

  @override
  String get atelierDemoNext => 'Next stroke';

  @override
  String get atelierDemoRestart => 'Show again';

  @override
  String get atelierDifficult => 'Difficult';

  @override
  String get atelierDiscover => 'Discover syllables';

  @override
  String get atelierFlipHint => 'Tap to flip';

  @override
  String get atelierKnown => 'Known';

  @override
  String get atelierMore => 'More';

  @override
  String get atelierNotYet => 'Not yet';

  @override
  String get atelierRandom => 'Random card';

  @override
  String get atelierRemember => 'Like';

  @override
  String get atelierSaveFailed => 'Not saved yet. Please try again.';

  @override
  String get atelierShare => 'Share';

  @override
  String get atelierSkip => 'Skip';

  @override
  String get atelierStructure => 'Syllable building';

  @override
  String get atelierUseInChart => 'Select in the syllable chart';

  @override
  String get atelierWatchBrush => 'Watch the brush first.';

  @override
  String cHangulCardsReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count card actions in this practice',
      one: '1 card action in this practice',
    );
    return '$_temp0';
  }

  @override
  String get cHangulCompleted => 'Hangul practice complete';

  @override
  String get cHangulHardCharacters => 'Difficult letters only';

  @override
  String get cHangulKeepPractising => 'You can keep practising any time.';

  @override
  String get cHangulListen => 'Listen';

  @override
  String get cHangulListenWord => 'Hear word';

  @override
  String get cHangulSelectionTitle => 'Card selection';

  @override
  String cHangulWritingLettersReceipt(int letters) {
    String _temp0 = intl.Intl.pluralLogic(
      letters,
      locale: localeName,
      other: '$letters letters practised',
      one: '1 letter practised',
    );
    return '$_temp0';
  }

  @override
  String cHangulWritingReceipt(int letters, int strokes, String mode) {
    String _temp0 = intl.Intl.pluralLogic(
      letters,
      locale: localeName,
      other: '$letters letters practised',
      one: '1 letter practised',
    );
    String _temp1 = intl.Intl.pluralLogic(
      strokes,
      locale: localeName,
      other: '$strokes stroke attempts',
      one: '1 stroke attempt',
    );
    return '$_temp0 · $_temp1 · $mode';
  }

  @override
  String cHangulWritingStrokesReceipt(int strokes, String mode) {
    String _temp0 = intl.Intl.pluralLogic(
      strokes,
      locale: localeName,
      other: '$strokes stroke attempts',
      one: '1 stroke attempt',
    );
    return '$_temp0 · $mode';
  }

  @override
  String get c5AllLearningActivities => 'All learning activities';

  @override
  String get c5AllGames => 'All games';

  @override
  String onboardingHangulEquationSemantics(String title, String previewLabel) {
    return '$title. ㄱ + ㅏ = 가. 가 · ga. $previewLabel';
  }

  @override
  String get ilduR16Title => 'Ildu Hanok';

  @override
  String get ilduR16Explore => 'Discover Ildu Hanok';

  @override
  String get ilduR16Reference => 'Completed estate · architecture reference';

  @override
  String get ilduR16ReferenceBody =>
      'Explore the buildings and their cultural context. This reference view is separate from your construction progress.';

  @override
  String get ilduR16Enlarge => 'Enlarge the estate';

  @override
  String get ilduR16Building => 'Choose a building';

  @override
  String get ilduR16AboutSpace => 'The space and its story';

  @override
  String get ilduR16Practice => 'Review what you learned';

  @override
  String get ilduR16Sarangchae => 'Sarangchae · Guest quarters';

  @override
  String get ilduR16Changgo => 'Changgo · Storehouse';

  @override
  String get ilduR16Jungmunganchae => 'Jungmunganchae · Inner gate';

  @override
  String get ilduR16Araechae => 'Araechae · Lower quarters';

  @override
  String get ilduR16SouthToilet => 'South toilet';

  @override
  String get ilduR16Anchae => 'Anchae · Inner quarters';

  @override
  String get ilduR16AnchaeStore => 'Anchae storeroom';

  @override
  String get ilduR16NorthToilet => 'North toilet';

  @override
  String get ilduR16Gokgan => 'Gokgan · Grain store';

  @override
  String get ilduR16Ansarang => 'Ansarangchae · Inner guest quarters';

  @override
  String get ilduR16Sadang => 'Sadang · Ancestral shrine';

  @override
  String get accountRecoveryTitle => 'Where would you like to continue?';

  @override
  String get accountRecoveryBody =>
      'Saved practice from both sets of progress will be kept. You choose the starting point for your learning path.';

  @override
  String get accountRecoveryDevice => 'This device';

  @override
  String get accountRecoveryCloud => 'Cloud';

  @override
  String accountRecoveryCompletedUnits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count completed units',
      one: '1 completed unit',
      zero: 'No completed units yet',
    );
    return '$_temp0';
  }

  @override
  String get accountRecoveryUnavailableChoice =>
      'This starting point does not fit your saved completions.';

  @override
  String get accountRecoveryUnknownLevel => 'Starting point unavailable';

  @override
  String get accountRecoveryCountUnavailable => 'Saved unit count unavailable';

  @override
  String get accountRecoveryConfirm => 'Use selection';

  @override
  String get accountRecoveryReview => 'Review progress';

  @override
  String get accountRecoveryPendingTitle => 'Your backup needs attention';

  @override
  String get accountRecoveryPendingBody =>
      'Your latest progress could not be connected safely yet. Review the saved starting points.';

  @override
  String get accountRecoveryWorking => 'Checking progress …';

  @override
  String get accountRecoveryUnavailable =>
      'Your progress cannot be reviewed right now. Try again.';

  @override
  String get accountRecoveryBlocked =>
      'Your saved progress needs another review. It remains preserved.';

  @override
  String get accountRecoveryStale =>
      'Your progress has changed. Review it again before continuing.';

  @override
  String get accountRecoveryReady =>
      'Your progress is connected. You can back it up now.';

  @override
  String get accountRecoveryBackupWaiting =>
      'Connected; backup awaiting review';

  @override
  String get accountRecoveryResumeTitle => 'Continue your confirmed choice?';

  @override
  String get accountRecoveryResumeBody =>
      'Your choice is already saved. You can continue the same operation without choosing a new starting point.';

  @override
  String get accountRecoveryResumeConfirm => 'Continue confirmed choice';

  @override
  String get todayFirstSyllable => 'Your first syllable';

  @override
  String get todayFirstSyllableBody => 'Listen and combine two letters.';

  @override
  String get todayStartHangul => 'Start Hangul';

  @override
  String get todayStartReview => 'Start review';

  @override
  String get todayYourHanok => 'Your Hanok';

  @override
  String get todayDetails => 'Your day at a glance';

  @override
  String get todayProgress => 'Learning progress';

  @override
  String get najeonChestTitle => 'Treasure chest';

  @override
  String get najeonChestLoading => 'Preparing your treasure chest…';

  @override
  String get najeonChestOpenHint => 'Tap the chest to open it.';

  @override
  String get najeonChestOpen => 'Open chest';

  @override
  String get najeonChestPickBody =>
      'Choose one piece for your room. The other pieces can appear in a later treasure chest.';

  @override
  String get rewardChestCoinsSaved =>
      'These yeopjeon are already saved in your balance.';

  @override
  String get najeonChestEmptyTitle => 'No treasure chest waiting';

  @override
  String get najeonChestEmptyBody =>
      'Finish a quest to receive a treasure chest.';

  @override
  String get najeonChestAllOwnedBody =>
      'You already own all three pieces from this treasure chest.';

  @override
  String get najeonChestProblemTitle =>
      'This treasure chest will not open right now';

  @override
  String get najeonChestProblemBody =>
      'Try again in a moment. Your treasure chest is not lost.';

  @override
  String get najeonChestNext => 'Open the next chest';

  @override
  String get najeonChestCollectionCompleteBody =>
      'You already own every room piece. Archive this treasure chest to continue.';

  @override
  String get najeonChestArchive => 'Archive chest';

  @override
  String get najeonChestHelpTitle => 'Najeon · 나전';

  @override
  String get najeonChestHelpBody =>
      'Najeon uses thin pieces of shell cut into patterns and inlaid into a lacquered surface. The shimmering shell material is called mother-of-pearl.';

  @override
  String get todayCompanionSubtitle => 'Your Korean is growing.';

  @override
  String get todayNextStage => 'Your next step';

  @override
  String get todayTreasureTitle => 'Your treasure chest';

  @override
  String todayTreasureReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ready to open',
      one: '1 ready to open',
    );
    return '$_temp0';
  }

  @override
  String get todayTreasureCollection => 'My collection';

  @override
  String get todayExploreGames => 'Explore games';

  @override
  String get todayMissionGreetingTitle => 'Your first hello';

  @override
  String get todayMissionGreetingBody =>
      'Greet someone and ask a short question.';

  @override
  String get todayMissionPlansTitle => 'Make a plan together';

  @override
  String get todayMissionPlansBody => 'Suggest a meeting and change the time.';

  @override
  String get todayMissionRequestsTitle => 'Make the terms clear';

  @override
  String get todayMissionRequestsBody =>
      'Make a request and negotiate a solution.';

  @override
  String get todayMissionPolicyTitle => 'Shape the rules together';

  @override
  String get todayMissionPolicyBody =>
      'Weigh different views and support a proposal.';

  @override
  String get todayMissionAuthorityTitle => 'Where authority ends';

  @override
  String get todayMissionAuthorityBody =>
      'Examine mandates and distinguish their limits.';

  @override
  String get todayMissionReviewTitle => 'Keep it with you';

  @override
  String get todayResumeStage => 'Continue';

  @override
  String get todayTreasureOpen => 'Open';

  @override
  String get todayBeginStage => 'Let’s begin';

  @override
  String get listeningShelfPhone => 'Calls';

  @override
  String get listeningFlowFollow => 'Back to the current message';

  @override
  String get listeningShelfShopping => 'Shopping';

  @override
  String get listeningFlowResult => 'Result';

  @override
  String get listeningShelfFamily => 'First visit';

  @override
  String get listeningShelfArrival => 'Arrival';

  @override
  String get listeningShelfEthics => 'Research ethics';

  @override
  String get listeningShelfExplore => 'Explore';

  @override
  String get listeningShelfUncertainty => 'Uncertainty';

  @override
  String get listeningShelfRestaurant => 'Restaurant';

  @override
  String get listeningShelfPrompt => 'Choose your next conversation.';

  @override
  String get listeningShelfDiscourse => 'Assumptions';

  @override
  String get listeningShelfSources => 'Quotes & sources';

  @override
  String get listeningShelfMemory => 'Memory';

  @override
  String get listeningShelfFocus => 'IN FOCUS';

  @override
  String get listeningShelfGreeting => 'Greetings';

  @override
  String get listeningFlowChoose => 'YOUR LESSON';

  @override
  String get listeningShelfHealth => 'Health & sport';

  @override
  String get listeningShelfCritique => 'Art criticism';

  @override
  String get listeningShelfRecord => 'Missing records';

  @override
  String get listeningShelfWork => 'At work';

  @override
  String get listeningShelfMethod => 'Methods';

  @override
  String get listeningFlowUnderstand => 'Understand';

  @override
  String get listeningRecoverySaving => 'Saving …';

  @override
  String get listeningRecoverySaveFailed => 'Not saved yet.';

  @override
  String get listeningServiceRole => 'Staff';

  @override
  String get listeningRecoveryDone => 'Lesson complete';

  @override
  String get listeningRecoverySavingBody =>
      'Your answers stay unchanged. Please wait.';

  @override
  String get listeningRecoverySaveBody =>
      'Your answers are still here. Please try again.';

  @override
  String get listeningRecoverySaved => 'Answers saved.';

  @override
  String get listeningRecoveryAnswers => 'Your answers';

  @override
  String listeningRecoveryScore(int correct, int total) {
    return '$correct of $total correct';
  }

  @override
  String get listeningRecoverySaveRetry => 'Save again';

  @override
  String get listeningRecoveryWait => 'Please wait';

  @override
  String get listeningRecoveryStay => 'Stay here';

  @override
  String get listeningRecoveryAudioFailed => 'Audio is unavailable right now.';

  @override
  String get listeningRecoveryAudioBody => 'Try again or keep reading.';

  @override
  String get listeningRecoveryAudioRetry => 'Retry audio';

  @override
  String get listeningRecoveryRead => 'Keep reading';

  @override
  String get listeningRecoveryPractice => 'Practise again';

  @override
  String get listeningRecoveryTopics => 'Back to topics';

  @override
  String get listeningRecoveryMore => 'Explore further';

  @override
  String listeningRecoveryRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count answers still need practice.',
      one: 'One answer still needs practice.',
    );
    return '$_temp0';
  }

  @override
  String get grammarPlanTitle => 'Your\ngrammar plan';

  @override
  String get grammarPlanSetupHint => 'Choose your level and daily pace.';

  @override
  String get grammarPlanPatternsPerDayLabel => 'Patterns per day';

  @override
  String grammarPlanDailyPreview(int n) {
    return '$n patterns per day';
  }

  @override
  String get grammarPlanPaceChangeHint =>
      'You can change your pace at any time.';

  @override
  String grammarPlanLevelCount(String level, int count) {
    return '$level · $count patterns';
  }

  @override
  String get grammarPlanSaveErrorTitle => 'Progress not saved';

  @override
  String get grammarPlanSelectionRetained => 'Your selection is kept.';

  @override
  String get wordWebCloseConfirmBody =>
      'Your progress in this round will be lost if you return to the word list.';

  @override
  String get wordWebCloseConfirmLeave => 'Back to word list';

  @override
  String get wortpaketeOverview => 'Your vocabulary';

  @override
  String get wortpaketeChooseLevel => 'Choose a level';

  @override
  String get wortpaketeSearchAll => 'Search for a topic or word';

  @override
  String wortpaketeSearchLevel(String level) {
    return 'Search $level';
  }

  @override
  String get wortpaketeTopics => 'Topics';

  @override
  String get wortpaketeGreetingPackGoal => 'Greet, thank and say goodbye';

  @override
  String get wortpaketeLearnProgressHint => 'Look at and listen to the word';

  @override
  String get wortpaketeRevealFirst => 'Reveal first, then rate your recall.';

  @override
  String wortpaketeOpenNumberedPack(int number) {
    return 'Open pack $number';
  }

  @override
  String wortpaketeTopicsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count topics',
      one: '1 topic',
    );
    return '$_temp0';
  }

  @override
  String wortpaketeAllTopicsCount(int count) {
    return 'See all $count';
  }

  @override
  String get wortpaketeNoResults => 'No matching topics or words';

  @override
  String wortpaketePacks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count packs',
      one: '1 pack',
    );
    return '$_temp0';
  }

  @override
  String wortpaketeWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String get wortpaketeSearchClear => 'Clear search';

  @override
  String wortpaketePackNumber(int number) {
    return 'Pack $number';
  }

  @override
  String get wortpaketeLevelGoalA1 => 'First conversations';

  @override
  String get wortpaketeLevelGoalA2 => 'Handle daily life';

  @override
  String get wortpaketeLevelGoalB1 => 'Share experiences';

  @override
  String get wortpaketeLevelGoalB2 => 'Explain and discuss';

  @override
  String get wortpaketeLevelGoalC1 => 'Argue precisely';

  @override
  String get wortpaketeLevelGoalC2 => 'Distinguish meanings';

  @override
  String get wortpaketeLevelHintA1 => 'Greetings · Food · Daily life';

  @override
  String get wortpaketeLevelHintA2 => 'Home · Clothing · Work';

  @override
  String get wortpaketeLevelHintB1 => 'Work · Media · Society';

  @override
  String get wortpaketeLevelHintB2 => 'Society · Environment · Ideas';

  @override
  String get wortpaketeLevelHintC1 => 'Research · Risk · Participation';

  @override
  String get wortpaketeLevelHintC2 => 'Interpretation · Memory · Ethics';

  @override
  String wortpaketeTopicName(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'a1_greetings': 'Greetings & politeness',
      'a1_food': 'Food & drink',
      'a1_home_daily': 'Home & daily life',
      'a1_transport': 'Transport',
      'a2_home': 'Home',
      'a2_clothing': 'Clothing',
      'a2_restaurant': 'At the restaurant',
      'a2_work': 'Work',
      'b1_work_career': 'Career & office',
      'b1_media_culture': 'Media & culture',
      'b1_tech_society': 'Technology & society',
      'b1_city_places': 'City & places',
      'b2_society': 'Society',
      'b2_thinking': 'Reasoning',
      'b2_environment': 'Environment',
      'b2_work': 'Work',
      'c1_evidence_reasoning': 'Research & evidence',
      'c1_accessible_participation': 'Participation',
      'c1_risk_communication': 'Risk communication',
      'c1_sustainable_tradeoffs': 'Sustainability',
      'c2_language_framing': 'Language & framing',
      'c2_narrative_perspective': 'Narrative perspective',
      'c2_institutional_mediation': 'Mediation',
      'c2_technology_ethics': 'Technology ethics',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String wortpaketeTopicGoal(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'a1_greetings': 'Greet and thank',
      'a1_food': 'Name food and drinks',
      'a1_home_daily': 'Talk about daily life',
      'a1_transport': 'Name means of transport',
      'a2_home': 'Describe rooms',
      'a2_clothing': 'Name clothing',
      'a2_restaurant': 'Talk about ingredients',
      'a2_work': 'Discuss work schedules',
      'b1_work_career': 'Describe work experience',
      'b1_media_culture': 'Describe media content',
      'b1_tech_society': 'Talk about posts',
      'b1_city_places': 'Describe places',
      'b2_society': 'Put conflicts in context',
      'b2_thinking': 'Justify viewpoints',
      'b2_environment': 'Discuss environmental impacts',
      'b2_work': 'Discuss contracts',
      'c1_evidence_reasoning': 'Evaluate studies',
      'c1_accessible_participation': 'Identify barriers to access',
      'c1_risk_communication': 'Express uncertainty',
      'c1_sustainable_tradeoffs': 'Weigh downstream costs',
      'c2_language_framing': 'Recognize framing',
      'c2_narrative_perspective': 'Reflect on memory',
      'c2_institutional_mediation': 'Negotiate interests',
      'c2_technology_ethics': 'Assess decisions',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get approvedQuizTitle => 'Word Quiz';

  @override
  String approvedQuizCorrect(int count) {
    return '$count correct';
  }

  @override
  String get approvedQuizChooseMeaning => 'Choose the meaning.';

  @override
  String get approvedGameListen => 'Listen';

  @override
  String get approvedMatchingTitle => 'Find pairs';

  @override
  String get approvedMatchingInstruction => 'First Korean, then the meaning.';

  @override
  String approvedMatchingCounter(int count, int total) {
    return '$count of $total pairs';
  }

  @override
  String get approvedMatchingPickKorean => 'Tap a Korean word.';

  @override
  String get approvedMatchingPickMeaning => 'Now choose the matching meaning.';

  @override
  String get approvedMatchingRetry => 'Tap the matching meaning.';

  @override
  String get approvedMatchingFound => 'Pair found.';

  @override
  String get pronunciationPracticeRhythm => 'Practice sentence rhythm';

  @override
  String get pronunciationCompareVoices => 'Compare voices';

  @override
  String get pronunciationModelListen => 'Listen to sentence';

  @override
  String get pronunciationOriginalListen => 'Listen to original';

  @override
  String get pronunciationOwnListen => 'Listen to my recording';

  @override
  String get pronunciationRecordingReady => 'Recording ready';

  @override
  String get pronunciationNoScoring => 'Without automatic scoring.';

  @override
  String get pronunciationMaxDuration =>
      'Max. 10 sec. · Then compare your recording.';

  @override
  String get pronunciationNextSentence => 'Next sentence';

  @override
  String get pronunciationFocusConditional =>
      'Pause briefly after the conditional clause.';

  @override
  String get pronunciationFocusH => 'Pronunciation of ㅎ';

  @override
  String get pronunciationFocusNasal => 'Nasalization';

  @override
  String get pronunciationFocusTense => 'Tense consonants';

  @override
  String get pronunciationFocusLink => 'Sound linking';

  @override
  String get pronunciationHeader => 'Pronunciation';

  @override
  String get pronunciationRecordShort => 'Record';

  @override
  String get pronunciationRecordAgainShort => 'Record again';

  @override
  String get hangulStartTitle => 'Hangul Start';

  @override
  String get hangulStartOverviewLabel => 'Hangul Start · 14 short lessons';

  @override
  String get hangulStartResume => 'Keep learning';

  @override
  String get hangulStartAlreadyRead =>
      'I can already read Hangul → Quick check';

  @override
  String get hangulStartNextLetters => 'Up next:';

  @override
  String get hangulStartDurationWithAudio => 'about 6 minutes · with audio';

  @override
  String get hangulStartTodayAtelier => 'Hangul Studio';

  @override
  String get hangulStartTodayAtelierDetail => 'Listen & write';

  @override
  String get hangulStartTodayDirectA11 => 'Go to A1.1';

  @override
  String get hangulStartA11CardTitle => 'Introduce yourself';

  @override
  String get hangulStartA11Steps => '4 steps';

  @override
  String get hangulStartTodayHanok => 'Your Hanok';

  @override
  String get hangulStartMapSummary => '14 lessons · suggested order';

  @override
  String hangulStartBandTitle(int number, String title) {
    return 'Part $number · $title';
  }

  @override
  String get hangulStartFirstSyllableExplanation =>
      'ㅏ is a vowel. ㅇ is silent at the start of a syllable.';

  @override
  String get hangulStartContextWords => 'Read words and expressions';

  @override
  String get hangulOriginsLabel => 'Discover Hangul';

  @override
  String get hangulOriginsLetterTitle => 'A message for you';

  @override
  String get hangulOriginsLetterBody =>
      '안녕 is a casual hello. Korean is the language. Hangul is the writing system.';

  @override
  String get hangulOriginsHistoryTitle => 'Why was Hangul created?';

  @override
  String get hangulOriginsHistoryBody =>
      'Chinese characters were hard for many people to learn. King Sejong created Hangul so more people could put their own words in writing.';

  @override
  String get hangulOriginsHistoryDates =>
      'Completed in 1443 and published in 1446 as Hunminjeongeum.';

  @override
  String get hangulOriginsSoundTitle => 'From sound to shape';

  @override
  String get hangulOriginsSoundBody =>
      'Say mmm. Your lips close. The shape of ㅁ was based on the shape of the mouth.';

  @override
  String get hangulOriginsVowelTitle => 'How ㅏ took shape';

  @override
  String get hangulOriginsVowelBody =>
      'In the older form a dot sat to the right of the vertical line. Today it is a short stroke. ㅏ sounds like the a in father.';

  @override
  String get hangulOriginsBuildTitle => 'Build a syllable';

  @override
  String get hangulOriginsBuildBody =>
      'Read ㅁ on the left, then ㅏ on the right. How does it sound?';

  @override
  String get hangulOriginsTryAgain =>
      'Start on the left with m, then read a on the right. Try again.';

  @override
  String get hangulOriginsResultTitle => 'Your first syllable!';

  @override
  String get hangulOriginsResultBody =>
      'You read 마! The consonant ㅁ and the vowel ㅏ form one syllable block.';

  @override
  String get hangulStartLessonNoun => 'Lesson';

  @override
  String get hangulStartGoal => 'What you’ll learn';

  @override
  String get hangulStartBeginLesson => 'Start lesson';

  @override
  String get hangulStartNext => 'Continue';

  @override
  String get hangulStartLessonDone => 'Lesson complete';

  @override
  String get hangulStartAllDone => 'Hangul Start complete';

  @override
  String get hangulStartAssemblyTitle => 'Build the syllable';

  @override
  String get hangulStartAssemblyBody =>
      'Tap the letters to place them in the slots.';

  @override
  String get hangulStartAssemblyReset => 'Reset pieces';

  @override
  String get hangulStartAssemblyHint => 'Show me a hint';

  @override
  String get hangulStartListenSound => 'Listen to the sound';

  @override
  String get hangulStartListenWord => 'Listen to the word';

  @override
  String get hangulStartContrastTitle => 'Which syllable do you hear?';

  @override
  String get hangulStartReplaySlow => 'Listen again · 0.75×';

  @override
  String get hangulStartCorrect => 'Correct:';

  @override
  String get hangulStartIncorrect => 'Not quite';

  @override
  String get hangulStartReplayHeard => 'You heard:';

  @override
  String get hangulStartReplaySelected => 'You chose:';

  @override
  String get hangulStartAspiratedFeedback =>
      'With ㅋ, there is a puff of air. Hold your hand in front of your mouth.';

  @override
  String get hangulStartSoundPlain => 'plain';

  @override
  String get hangulStartSoundAspirated => 'aspirated';

  @override
  String get hangulStartSoundTense => 'tense';

  @override
  String get hangulStartFinalTitle => 'How the final sound is pronounced';

  @override
  String get hangulStartCheckAnswer => 'Check answer';

  @override
  String get hangulStartTestTitle => 'Hangul check';

  @override
  String get hangulStartTestLead => 'Can you already read Hangul?';

  @override
  String get hangulStartTestCount => '10 questions';

  @override
  String get hangulStartTestNoRomanization => 'Without romanization';

  @override
  String get hangulStartTestPassing => 'Get 8 right to continue to A1.1.';

  @override
  String get hangulStartTestAction => 'Start check';

  @override
  String get hangulStartPreferLessons => 'I’d rather do Hangul Start first';

  @override
  String get hangulStartTestPrompt => 'Listen and choose the word.';

  @override
  String get hangulStartTestListen => 'Listen';

  @override
  String get hangulStartTestPassed => 'Hangul check passed';

  @override
  String get hangulStartTestPractice => 'Keep practicing';

  @override
  String get hangulStartReviewTopic => 'To review';

  @override
  String get hangulStartContinueA11 => 'Continue to A1.1';

  @override
  String get hangulStartSkipToA11 => 'Start A1.1 anyway';

  @override
  String get hangulStartGoMap => 'Back to the lesson map';

  @override
  String get hangulStartRetry => 'Try again';

  @override
  String get hangulStartLoadError => 'Couldn’t load Hangul Start.';

  @override
  String get hangulStartAudioError => 'The audio couldn’t play. Try again.';

  @override
  String get hangulStartSaveError => 'Couldn’t save your progress. Try again.';

  @override
  String hangulStartPlaysLeft(int remaining, int maximum) {
    return '$remaining of $maximum plays left';
  }

  @override
  String hangulStartDoneCount(int done, int total) {
    return '$done of $total completed';
  }

  @override
  String get hangulStartChooseLesson => 'Choose a lesson';

  @override
  String get hangulStartTryParts => 'Check the order of the letters.';

  @override
  String get hangulStartAudioBusy => 'Loading audio…';

  @override
  String get hangulStartReplayLesson => 'Repeat lesson';

  @override
  String get courseStudyTitle => 'Korean learning path';

  @override
  String get courseScenarioToday => 'Today’s scenario';

  @override
  String get courseActivityFree => 'Free practice';

  @override
  String get courseActivityEmpty =>
      'This activity needs more material from the lessons you’ve studied.';

  @override
  String get courseObjectivePractice => 'Practise the learning goal';

  @override
  String get courseCoreWords => 'Core vocabulary';

  @override
  String get courseAdditionalWords => 'Additional vocabulary';

  @override
  String get courseStudyBrowse => 'Explore all levels';

  @override
  String get courseStudyFreeNote =>
      'Try any unit here. We’ll save your place on the learning path.';

  @override
  String get courseStudyGames => 'Practise what you’ve learned';

  @override
  String get courseStudyGamesEmpty =>
      'Read the lesson in your current unit first. Then you can practise it here.';

  @override
  String get courseStudyLegacy => 'Original learning path';

  @override
  String get courseStudyStory => 'How Hangeul began';

  @override
  String get courseStudyAssemble => 'Your first syllable';

  @override
  String get courseStudyRecall => 'From memory';

  @override
  String get courseStudyTransfer => 'Try it in a new situation';

  @override
  String get courseStudyGate => 'Level checkpoint';

  @override
  String get courseStudyGateDone => 'Level checkpoint complete';

  @override
  String get courseStudyCompare => 'Compare with the example';

  @override
  String get courseStudySpoken => 'I’ve answered aloud';

  @override
  String get courseStudySelfChecked => 'I’ve compared my answer';

  @override
  String get courseStudySelfNote =>
      'Compare your response with the example and the criteria. You judge how closely your answer fits.';

  @override
  String get courseStudyModel => 'Model answer';

  @override
  String get courseStudyAnswer => 'Your answer';

  @override
  String get courseStudyReview => 'Review the explanation';

  @override
  String get courseStudyReturn => 'Back to the exercise';

  @override
  String get courseStudyReviewTitle => 'Take another look';

  @override
  String get courseStudyStartExercise => 'Start the exercises';

  @override
  String get courseStudyStartNext => 'Continue your learning path';

  @override
  String get courseStudyFinished => 'You’ve worked through every level.';

  @override
  String get courseStudyTranscript => 'Transcript';

  @override
  String get courseStudyListenFirst =>
      'Listen to the recording before answering.';

  @override
  String get courseStudySpeaker => 'Speaker';

  @override
  String get courseStudyLegacyPractice =>
      'Practised on your previous learning path';

  @override
  String get courseStudyAssembleHint => 'Tap the two letters in order.';

  @override
  String get courseStudyCheckpointRetry => 'Retry the remaining exercises';

  @override
  String courseStudyCount(int current, int total) {
    return 'Exercise $current of $total';
  }

  @override
  String get courseStudySource => 'Korean text';

  @override
  String get courseStudySilentPlay => 'Watch silent scenes';

  @override
  String get courseStudySceneDescription => 'Read the scene descriptions';

  @override
  String get courseStudyMotionPause => 'Pause';

  @override
  String get courseStudyMotionResume => 'Resume';

  @override
  String get courseStudyMotionUnavailable =>
      'The scenes could not play. You can read their descriptions in the exercise.';

  @override
  String get courseStudyExamples => 'Examples';

  @override
  String get courseStudySavedReview => 'Unit complete';

  @override
  String get courseStudyRetrySound => 'Retry the recording';

  @override
  String get courseStudyCompletedPractice => 'Practice complete';

  @override
  String get courseStudyCheckpointsScope =>
      'Compare your own open responses with a model. These responses are self-assessed.';

  @override
  String get courseStudyStopAudio => 'Stop playback';

  @override
  String get courseStudyBuildSentence => 'Build sentences from this lesson';

  @override
  String get courseReadFirst => 'Read the word aloud on your own first.';

  @override
  String get courseReadModelFirst => 'Listen first, then say the word aloud.';

  @override
  String get courseCheckReading => 'Check the pronunciation';

  @override
  String get fiveTabsCollected => 'Collected';

  @override
  String get fiveTabsBojagiReady => 'Bojagi ready';

  @override
  String get fiveTabsPreview => 'Preview';

  @override
  String get fiveTabsStillOpen => 'Still open';

  @override
  String get fiveTabsCollectionChest => 'Collection chest · Unwrap gift';

  @override
  String get fiveTabsOpenGroup => 'Open group';

  @override
  String fiveTabsConstructionStage(int stage) {
    return 'Construction stage $stage';
  }

  @override
  String get hanokRuinGateTitle => 'The gate stands again';

  @override
  String get hanokRuinGateBody =>
      'Dokkaebi rebuilt it. Only the bolt is still crooked.';

  @override
  String get hanokRuinGateNote =>
      'This house is a memory. The real Ildu Gotaek still stands in Hamyang.';

  @override
  String get hanokRuinGateAction => 'Open the gate';

  @override
  String get hanokRuinDeskTitle => 'The old book';

  @override
  String get hanokRuinDeskBody =>
      'There\'s a book on the desk. Its writing is gone.';

  @override
  String get hanokRuinDeskAction => 'Open the book';

  @override
  String get hanokRuinBookScene => 'An old, empty book';

  @override
  String get hanokRuinLettersTitle => 'Put the first letter together';

  @override
  String get hanokRuinLetterCircle => 'Circle, silent at the start';

  @override
  String get hanokRuinLetterVowel => 'Vowel a';

  @override
  String get hanokRuinSyllableTitle => '“아!”';

  @override
  String get hanokRuinSyllableBody =>
      'This is how the first letter sounds: a, as in “father”. The book is remembering again.';

  @override
  String get hanokRuinSyllableAction => 'Continue';

  @override
  String get hanokRuinStonesTitle => 'First, we clear up';

  @override
  String get hanokRuinStonesBody =>
      'Dokkaebi lends a hand. Anything still useful gets saved.';

  @override
  String get hanokRuinStonesAction => 'Pick out stones';

  @override
  String get hanokRuinWeedsTitle => 'Sorted and stacked';

  @override
  String get hanokRuinWeedsTerm => 'stone';

  @override
  String get hanokRuinWeedsBody =>
      'Stones, tiles and timber stay in the courtyard. You\'ll need them again.';

  @override
  String get hanokRuinWeedsAction => 'Cut the grass';

  @override
  String get hanokRuinSweepTitle => 'There\'s the building site';

  @override
  String get hanokRuinSweepTerm => 'grass, weeds';

  @override
  String get hanokRuinSweepBody =>
      'A place for a whole house was hiding under the grass.';

  @override
  String get hanokRuinSweepAction => 'Sweep up';

  @override
  String get hanokRuinCleanTitle => 'The courtyard is clean';

  @override
  String get hanokRuinCleanTerm => 'courtyard';

  @override
  String get hanokRuinCleanBody => 'Now something new can stand here.';

  @override
  String get hanokRuinCleanAction => 'To the first lesson';

  @override
  String get hanokRuinMaterial1Title => 'Pegs and straw rope';

  @override
  String get hanokRuinMaterial1Body =>
      'Use them to mark out where the rooms will be.';

  @override
  String get hanokRuinMaterial2Title => 'Stones for the base';

  @override
  String get hanokRuinMaterial2Body =>
      'They raise the house above the courtyard.';

  @override
  String get hanokRuinMaterial3Title => 'Stones for the posts';

  @override
  String get hanokRuinMaterial3Body =>
      'Later, one of them will lie under each timber post.';

  @override
  String get hanokRuinMaterial4Title => 'A trunk on trestles';

  @override
  String get hanokRuinMaterial4Body =>
      'Its foot is shaped bit by bit to fit the stone.';

  @override
  String get hanokRuinMaterial5Title => 'Trunks for the posts';

  @override
  String get hanokRuinMaterial5Body => 'They are peeled and kept dry on beams.';

  @override
  String get hanokRuinMaterial6Title => 'Beams with tenons';

  @override
  String get hanokRuinMaterial6Body =>
      'They slot into the posts and hold them together.';

  @override
  String get hanokRuinMaterial7Title => 'The ridge beam';

  @override
  String get hanokRuinMaterial7Body =>
      'Wrapped in white cloth, it waits for its place at the very top.';

  @override
  String get hanokRuinMaterial8Title => 'Slim trunks for the roof';

  @override
  String get hanokRuinMaterial8Body => 'They will become rafters.';

  @override
  String get hanokRuinMaterial9Title => 'Boards and mats';

  @override
  String get hanokRuinMaterial9Body => 'They close the roof from above.';

  @override
  String get hanokRuinMaterial10Title => 'Earth for the roof';

  @override
  String get hanokRuinMaterial10Body => 'It goes under the tiles.';

  @override
  String get hanokRuinMaterial11Title => 'New roof tiles';

  @override
  String get hanokRuinMaterial11Body => 'Now the roof will keep the rain out.';

  @override
  String get hanokRuinMaterial12Title => 'Clay with straw';

  @override
  String get hanokRuinMaterial12Body => 'This will become the walls.';

  @override
  String get hanokRuinMaterial13Title => 'Flat stones';

  @override
  String get hanokRuinMaterial13Body =>
      'They go under the floors of the rooms.';

  @override
  String get hanokRuinMaterial14Title => 'Wooden floorboards';

  @override
  String get hanokRuinMaterial14Body =>
      'They become the open floor where people sit.';

  @override
  String get hanokRuinMaterial15Title => 'Doors with paper';

  @override
  String get hanokRuinMaterial15Body =>
      'Soft light comes into the room through the paper.';

  @override
  String get hanokRuinMaterial16Title => 'The name board';

  @override
  String get hanokRuinMaterial16Body =>
      'It is the last thing to go on the house.';

  @override
  String hanokRuinPay(int cost, String coin) {
    return 'Get it for $cost $coin';
  }

  @override
  String get hanokRuinCoinName => 'yeopjeon';

  @override
  String get hanokRuinNextMaterial => 'Next material';

  @override
  String get hanokRuinStudy => 'Next lesson';

  @override
  String get hanokRuinStudyHint =>
      'The next building stage is waiting in your study book.';

  @override
  String get hanokRuinWallGo => 'To the wall';

  @override
  String get hanokRuinWall1Title => 'A gap in the wall';

  @override
  String get hanokRuinWall1Body =>
      'The house is up. The wall beside it is still down.';

  @override
  String get hanokRuinWall1Action => 'Bring the stones';

  @override
  String get hanokRuinWall2Title => 'Stone on stone';

  @override
  String get hanokRuinWall2Body =>
      'These are the stones from day one. You picked them out yourself.';

  @override
  String get hanokRuinWall2Action => 'Keep building';

  @override
  String get hanokRuinWall3Title => 'It feels like a courtyard again';

  @override
  String get hanokRuinWall3Term => 'stone wall';

  @override
  String get hanokRuinWall3Body =>
      'Next up: 창고, the storehouse. That plot gets cleared first, too.';

  @override
  String get hanokRuinEstate => 'Whole estate';

  @override
  String get hanokRuinEstateBack => 'Back to the courtyard';

  @override
  String get hanokRuinValleyScene =>
      'The valley: rice fields, thatched houses and mountains around the ruined estate';

  @override
  String get hanokRuinPlotScene =>
      'The estate from above: eleven plots, only the gate stands from the start';

  @override
  String get hanokRuinPlotGate =>
      'Standing again. Only the bolt is still crooked.';

  @override
  String get hanokRuinPlotStart => 'This is where you begin.';

  @override
  String get hanokRuinPlotBuilding => 'You are building here.';

  @override
  String get hanokRuinPlotDone => 'Your first house stands.';

  @override
  String hanokRuinPlotStages(int count, int total) {
    return '$count of $total building stages';
  }

  @override
  String hanokRuinPlotEmpty(int number, int total) {
    return 'Plot $number of $total. Only stones are left here.';
  }

  @override
  String get hanokRuinRoom => 'To the study room';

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
  String get hanokRuinNameSouthPrivy => 'South privy';

  @override
  String get hanokRuinNameAnchae => 'Anchae';

  @override
  String get hanokRuinNameAnchaeStore => 'Anchae storehouse';

  @override
  String get hanokRuinNameNorthPrivy => 'North privy';

  @override
  String get hanokRuinNameGotganchae => 'Gotganchae';

  @override
  String get hanokRuinNameAnsarangchae => 'Ansarangchae';

  @override
  String get hanokRuinNameSadang => 'Sadang';

  @override
  String get hanokBuildLine01 =>
      'After this unit, you’ll mark out the rooms of your house.';

  @override
  String get hanokBuildLine02 =>
      'After this unit, you’ll build the raised stone base.';

  @override
  String get hanokBuildLine03 =>
      'After this unit, you’ll lay the foundation stones.';

  @override
  String get hanokBuildLine04 =>
      'After this unit, you’ll fit the timber posts to the stones.';

  @override
  String get hanokBuildLine05 =>
      'After this unit, you’ll put up the timber posts.';

  @override
  String get hanokBuildLine06 =>
      'After this unit, you’ll join the posts with beams.';

  @override
  String get hanokBuildLine07 =>
      'After this unit, you’ll raise the ridge beam.';

  @override
  String get hanokBuildLine08 =>
      'After this unit, you’ll set the rafters in place.';

  @override
  String get hanokBuildLine09 =>
      'After this unit, you’ll lay the base for the roof tiles.';

  @override
  String get hanokBuildLine10 =>
      'After this unit, the earth layer goes on the roof.';

  @override
  String get hanokBuildLine11 => 'After this unit, you’ll tile the roof.';

  @override
  String get hanokBuildLine12 =>
      'After this unit, you’ll build the earthen walls.';

  @override
  String get hanokBuildLine13 =>
      'After this unit, your house gets underfloor heating.';

  @override
  String get hanokBuildLine14 =>
      'After this unit, your house gets a raised place to rest.';

  @override
  String get hanokBuildLine15 =>
      'After this unit, you’ll fit the doors and windows.';

  @override
  String get hanokBuildLine16 =>
      'After this unit, you’ll finish your sarangchae.';

  @override
  String get hanokMomentTitle => 'This is waiting for you now';

  @override
  String get hanokMomentBody =>
      'The material is ready in the courtyard. Use it to keep building your Hanok.';

  @override
  String get hanokVoicePrompt => 'Say the word or just listen. Both count.';

  @override
  String get hanokVoiceSaid => 'I said it';

  @override
  String get hanokVoiceListenOnly => 'Just listen';

  @override
  String get hanokVoiceNoSound =>
      'Audio isn’t available right now. You can still continue.';

  @override
  String get hanokRuinStudyFirst => 'Keep learning';

  @override
  String hanokRuinPayThem(int cost, String coin) {
    return 'Get them for $cost $coin';
  }

  @override
  String get hanokRuinWakeTitle => 'TalSunbi is awake';

  @override
  String get hanokRuinWakeBody =>
      'Dokkaebi\'s old friend had been asleep in this book for a very long time.';

  @override
  String get hanokRuinWakeAction => 'To the courtyard';

  @override
  String get travelerTitle => 'Choose your traveler';

  @override
  String get travelerWomen => 'Women';

  @override
  String get travelerMen => 'Men';

  @override
  String get travelerHint => 'Who travels for you? Tap a picture.';

  @override
  String get travelerStart => 'Start journey';

  @override
  String get travelerProfileEntry => 'Traveler';

  @override
  String get travelerMagnolia =>
      'Cream jacket with embroidered blossoms, wine-red skirt';

  @override
  String get travelerWillow => 'Light jacket with green cuffs, green skirt';

  @override
  String get travelerRiver => 'Light blue jacket, dark purple skirt';

  @override
  String get travelerAzalea =>
      'Coral jacket with embroidered blossoms, pink skirt';

  @override
  String get travelerPersimmon =>
      'Ochre jacket with embroidered blossoms, rust-red skirt';

  @override
  String get travelerPlumBlossom =>
      'Lilac jacket with embroidered blossoms, purple skirt';

  @override
  String get travelerPine =>
      'Dark green coat with wide sleeves, light trousers';

  @override
  String get travelerMidnight => 'Dark blue coat, light trousers';

  @override
  String get travelerMaple =>
      'Rust-red coat, light trousers, sitting on a wooden bench';

  @override
  String get travelerHarvest => 'Ochre vest over a blue jacket, brown trousers';

  @override
  String get travelerReed =>
      'Sand-coloured coat with wide sleeves, grey trousers';

  @override
  String get travelerMoonrise =>
      'Plum-coloured coat and a black wide-brimmed hat';

  @override
  String get hanokChanggoVinesTitle => 'This is where the storehouse goes';

  @override
  String get hanokChanggoVinesBody =>
      'Vines have covered everything. Everybody pull!';

  @override
  String get hanokChanggoVinesButton => 'Pull the vines';

  @override
  String get hanokChanggoStonesTitle => 'Everyone\'s on their backside!';

  @override
  String get hanokChanggoStonesGloss => 'vine';

  @override
  String get hanokChanggoStonesBody =>
      'The vines are gone. Now you can see the stones.';

  @override
  String get hanokChanggoStonesButton => 'Lift the stones';

  @override
  String get hanokChanggoGroundTitle => 'Somebody lives here';

  @override
  String get hanokChanggoGroundGloss => 'toad';

  @override
  String get hanokChanggoGroundBody =>
      'The toad isn\'t moving. It gets a shady spot of its own.';

  @override
  String get hanokChanggoGroundButton => 'Stamp the ground';

  @override
  String get hanokChanggoReadyTitle => 'The ground is firm';

  @override
  String get hanokChanggoReadyGloss => 'building site';

  @override
  String get hanokChanggoReadyBody => 'Now you can build here.';

  @override
  String get hanokChanggoSignsTitle => 'The signs are mixed up';

  @override
  String get hanokChanggoSignsBody =>
      'Dokkaebi wrote them. Put the syllables in the right order.';

  @override
  String hanokChanggoSignsMeaning(String gloss) {
    return 'The sign should say: $gloss';
  }

  @override
  String get hanokChanggoSignsAgain =>
      'Listen once more. Which syllable comes first?';

  @override
  String get hanokChanggoSignWood => 'wood, tree';

  @override
  String get hanokChanggoSignTool => 'tool';

  @override
  String get hanokChanggoSignFloor => 'wooden floor';

  @override
  String get hanokChanggoMaterial1Title => 'A pile of rough stones';

  @override
  String get hanokChanggoMaterial1Body =>
      'No two are alike. They go in just as they are.';

  @override
  String get hanokChanggoResult1Title => 'Stones as they come';

  @override
  String get hanokChanggoResult1Gloss => 'undressed stone';

  @override
  String get hanokChanggoResult1Body =>
      'Undressed stones edge a long, low base.';

  @override
  String get hanokChanggoMaterial2Title => 'Fourteen posts';

  @override
  String get hanokChanggoMaterial2Body =>
      'Seven for the front, seven for the back.';

  @override
  String get hanokChanggoResult2Title => 'Posts in two rows';

  @override
  String get hanokChanggoResult2Gloss => 'timber post';

  @override
  String get hanokChanggoResult2Body =>
      'Fourteen posts divide the building into six bays.';

  @override
  String get hanokChanggoMaterial3Title => 'Long timbers and short ones';

  @override
  String get hanokChanggoMaterial3Body =>
      'The long ones become purlins, the short ones beams.';

  @override
  String get hanokChanggoResult3Title => 'Tying the posts together';

  @override
  String get hanokChanggoResult3Gloss => 'purlin';

  @override
  String get hanokChanggoResult3Body => 'The purlins will carry the long roof.';

  @override
  String get hanokChanggoMaterial4Title => 'Bundles of rafters';

  @override
  String get hanokChanggoMaterial4Body =>
      'Only slim, straight timbers will do.';

  @override
  String get hanokChanggoResult4Title => 'The eaves reach out';

  @override
  String get hanokChanggoResult4Gloss => 'eaves';

  @override
  String get hanokChanggoResult4Body =>
      'The rafters reach past the walls to keep the rain off.';

  @override
  String get hanokChanggoMaterial5Title => 'Wide boards';

  @override
  String get hanokChanggoMaterial5Body =>
      'They go side by side on top of the rafters.';

  @override
  String get hanokChanggoResult5Title => 'Closing the sky, board by board';

  @override
  String get hanokChanggoResult5Gloss => 'roof boarding';

  @override
  String get hanokChanggoResult5Body => 'The boards make a bed for the tiles.';

  @override
  String get hanokChanggoMaterial6Title => 'New tiles for the roof';

  @override
  String get hanokChanggoMaterial6Body =>
      'Row by row, they cover the long roof.';

  @override
  String get hanokChanggoResult6Title => 'The highest line of the roof';

  @override
  String get hanokChanggoResult6Gloss => 'roof ridge';

  @override
  String get hanokChanggoResult6Body =>
      'The ridge runs where the two slopes meet.';

  @override
  String get hanokChanggoMaterial7Title => 'Boards, lath and straw';

  @override
  String get hanokChanggoMaterial7Body =>
      'Three bays stay open. The doors go there later.';

  @override
  String get hanokChanggoResult7Title => 'Walls against wind and rain';

  @override
  String get hanokChanggoResult7Gloss => 'plank wall';

  @override
  String get hanokChanggoResult7Body =>
      'Planks along the front, a thick earth wall at the side.';

  @override
  String get hanokChanggoMaterial8Title => 'Six door leaves';

  @override
  String get hanokChanggoMaterial8Body =>
      'They\'re made of planks and fitted with iron handles.';

  @override
  String get hanokChanggoResult8Title => 'Your storehouse is complete';

  @override
  String get hanokChanggoResult8Gloss => 'plank door';

  @override
  String get hanokChanggoResult8Body =>
      'Three doors, two leaves each. The first bay stays an open shed.';

  @override
  String get hanokChanggoBoxTitle => 'There was a box just now';

  @override
  String get hanokChanggoBoxBody =>
      'It was tied with a knotted cord. You don\'t know who left it there.';

  @override
  String get hanokChanggoBoxButton => 'Note only that';

  @override
  String get hanokChanggoOpen => 'Open the storehouse';

  @override
  String get hanokChanggoPouchTitle => 'An empty pouch';

  @override
  String get hanokChanggoPouchBody =>
      'Dokkaebi doesn\'t know why he can\'t throw it away. It\'s safe in his own bay now.';

  @override
  String get hanokChanggoPouchButton => 'Keep it safe';

  @override
  String get hanokChanggoWall1Title => 'A toad in the way';

  @override
  String get hanokChanggoWall1Body =>
      'The wall has to go here. The toad stays put.';

  @override
  String get hanokChanggoWall1Button => 'Place the stones';

  @override
  String get hanokChanggoWall2Title => 'Leave this bit open';

  @override
  String get hanokChanggoWall2Body =>
      'A flat stone now sits over the toad like a roof.';

  @override
  String get hanokChanggoWall2Button => 'Fill the gaps';

  @override
  String get hanokChanggoWall3Title => 'A door for the toad';

  @override
  String get hanokChanggoWall3Gloss => 'wall';

  @override
  String get hanokChanggoWall3Body =>
      'Next up: 중문간채, the second gate on the way in.';

  @override
  String get hanokBuildLine17 =>
      'After this unit, you’ll lay the stone base for the storehouse.';

  @override
  String get hanokBuildLine18 =>
      'After this unit, you’ll raise the posts of the storehouse.';

  @override
  String get hanokBuildLine19 =>
      'After this unit, you’ll join the posts with beams and purlins.';

  @override
  String get hanokBuildLine20 =>
      'After this unit, you’ll put up the rafters of the storehouse.';

  @override
  String get hanokBuildLine21 =>
      'After this unit, you’ll lay the boards on the storehouse roof.';

  @override
  String get hanokBuildLine22 =>
      'After this unit, you’ll tile the roof of the storehouse.';

  @override
  String get hanokBuildLine23 =>
      'After this unit, you’ll close three walls of the storehouse.';

  @override
  String get hanokBuildLine24 =>
      'After this unit, you’ll hang the doors and finish the storehouse.';

  @override
  String get hanokRuinPlotNext => 'This is where you go on.';

  @override
  String get hanokRuinPlotStands => 'This house stands again.';

  @override
  String get hanokJungmunTilesTitle => 'Listen to the tiles';

  @override
  String get hanokJungmunTilesBody =>
      'A clear ring means the tile is still sound.';

  @override
  String get hanokJungmunTilesButton => 'Tap the tiles';

  @override
  String get hanokJungmunBranchesTitle => 'Only the sound ones stay';

  @override
  String get hanokJungmunBranchesGloss => 'sound';

  @override
  String get hanokJungmunBranchesBody =>
      'There aren\'t many, but you keep them. The earth will go into the walls.';

  @override
  String get hanokJungmunBranchesButton => 'Clear the timber';

  @override
  String get hanokJungmunPathTitle => 'The way is clear';

  @override
  String get hanokJungmunPathGloss => 'branch';

  @override
  String get hanokJungmunPathBody =>
      'Only Joy is still stuck somewhere with a long branch.';

  @override
  String get hanokJungmunPathButton => 'Find the old path';

  @override
  String get hanokJungmunReadyTitle => 'His feet remembered';

  @override
  String get hanokJungmunReadyGloss => 'way, path';

  @override
  String get hanokJungmunReadyBody =>
      'Dokkaebi always lifts his foot at the same spot. This was the way through.';

  @override
  String get hanokJungmunMaterial1Title => 'Pegs and rope again';

  @override
  String get hanokJungmunMaterial1Body =>
      'This time you mark the path before the rooms.';

  @override
  String get hanokJungmunResult1Title => 'The way through comes first';

  @override
  String get hanokJungmunResult1Gloss => 'passage';

  @override
  String get hanokJungmunResult1Body =>
      'Beside the two rooms, a way through stays open.';

  @override
  String get hanokJungmunMaterial2Title => 'Undressed stones';

  @override
  String get hanokJungmunMaterial2Body =>
      'This base will be much higher than the storehouse\'s.';

  @override
  String get hanokJungmunResult2Title => 'High above the courtyard';

  @override
  String get hanokJungmunResult2Gloss => 'stone steps';

  @override
  String get hanokJungmunResult2Body => 'A base this high needs steps.';

  @override
  String get hanokJungmunMaterial3Title => 'Timber for fourteen posts';

  @override
  String get hanokJungmunMaterial3Body =>
      'Some will stand by the rooms, others by the gate.';

  @override
  String get hanokJungmunResult3Title => 'Same posts, different places';

  @override
  String get hanokJungmunResult3Gloss => 'timber post';

  @override
  String get hanokJungmunResult3Body =>
      'Fourteen posts divide the maru, the rooms and the passage.';

  @override
  String get hanokJungmunMaterial4Title => 'Long and short timbers';

  @override
  String get hanokJungmunMaterial4Body =>
      'They\'ll lock together on top of the posts.';

  @override
  String get hanokJungmunResult4Title => 'You can see the house now';

  @override
  String get hanokJungmunResult4Gloss => 'timber frame';

  @override
  String get hanokJungmunResult4Body =>
      'Long and short timbers join into a frame.';

  @override
  String get hanokJungmunMaterial5Title => 'Bundles of rafters';

  @override
  String get hanokJungmunMaterial5Body =>
      'You did this for the storehouse. It\'ll go faster now.';

  @override
  String get hanokJungmunResult5Title => 'Two slopes, one roof';

  @override
  String get hanokJungmunResult5Gloss => 'gable roof';

  @override
  String get hanokJungmunResult5Body =>
      'The front and back slopes meet at the top.';

  @override
  String get hanokJungmunMaterial6Title => 'Boards for the roof';

  @override
  String get hanokJungmunMaterial6Body =>
      'They\'ll cover the sky between the rafters.';

  @override
  String get hanokJungmunResult6Title => 'A roof over your head';

  @override
  String get hanokJungmunResult6Gloss => 'roof';

  @override
  String get hanokJungmunResult6Body =>
      'The boards are down, and the passage falls into shade.';

  @override
  String get hanokJungmunMaterial7Title => 'New roof tiles';

  @override
  String get hanokJungmunMaterial7Body => 'This whole roof gets new tiles.';

  @override
  String get hanokJungmunResult7Title => 'A path for the rain';

  @override
  String get hanokJungmunResult7Gloss => 'channel between tile rows';

  @override
  String get hanokJungmunResult7Body =>
      'Rain runs down between the rows of tiles.';

  @override
  String get hanokJungmunMaterial8Title => 'Wattle, straw and earth';

  @override
  String get hanokJungmunMaterial8Body =>
      'Bamboo and twigs are woven, then daubed with earth and straw.';

  @override
  String get hanokJungmunResult8Title => 'No more peeking in';

  @override
  String get hanokJungmunResult8Gloss => 'lime-plastered wall';

  @override
  String get hanokJungmunResult8Body =>
      'Woven, daubed and plastered, two rooms appear.';

  @override
  String get hanokJungmunMaterial9Title => 'Flat stones for the floor';

  @override
  String get hanokJungmunMaterial9Body =>
      'The flatter the better. These stones hold the warmth.';

  @override
  String get hanokJungmunResult9Title => 'Stones hidden under the floor';

  @override
  String get hanokJungmunResult9Gloss => 'heated-floor slab';

  @override
  String get hanokJungmunResult9Body =>
      'Flat stones carry the floor of both rooms. Smoke rises from the first test fire.';

  @override
  String get hanokJungmunMaterial10Title => 'Floorboards';

  @override
  String get hanokJungmunMaterial10Body =>
      'They go at the south end. No walls there.';

  @override
  String get hanokJungmunResult10Title => 'A good place to wait';

  @override
  String get hanokJungmunResult10Gloss => 'floorboard';

  @override
  String get hanokJungmunResult10Body =>
      'The breeze passes over the open maru.';

  @override
  String get hanokJungmunMaterial11Title => 'Doors of wood and paper';

  @override
  String get hanokJungmunMaterial11Body =>
      'These are for the rooms. The passage gets two wooden leaves.';

  @override
  String get hanokJungmunResult11Title => 'One step over';

  @override
  String get hanokJungmunResult11Gloss => 'threshold';

  @override
  String get hanokJungmunResult11Body =>
      'Two gate leaves close above the curved threshold.';

  @override
  String get hanokJungmunMaterial12Title => 'A broom and a few tiles';

  @override
  String get hanokJungmunMaterial12Body =>
      'Sweep up, stack the tiles, and you\'re done.';

  @override
  String get hanokJungmunResult12Title => 'Your jungmunganchae is complete';

  @override
  String get hanokJungmunResult12Gloss => 'middle-gate building';

  @override
  String get hanokJungmunResult12Body => 'Maru, rooms and gate share one roof.';

  @override
  String get hanokJungmunTagsGo => 'Hang the name tags';

  @override
  String get hanokJungmunTagsTitle => 'What goes where?';

  @override
  String get hanokJungmunTagsBody =>
      'Hang each tag in its place and nobody will get lost.';

  @override
  String get hanokJungmunTagsRetry => 'Listen once more. Which tag fits?';

  @override
  String get hanokJungmunTagGate => 'gate, door';

  @override
  String get hanokJungmunTagRoom => 'room';

  @override
  String get hanokJungmunTagYard => 'courtyard';

  @override
  String get hanokJungmunGatekeeperGo => 'Go to the passage';

  @override
  String get hanokJungmunGatekeeperTitle => 'Dokkaebi is the gatekeeper today';

  @override
  String get hanokJungmunGatekeeperBody =>
      'Tell him your name. If you miss something, just ask again.';

  @override
  String get hanokJungmunGatekeeperButton => 'Answer';

  @override
  String get hanokJungmunGatekeeperWho => 'Who are you?';

  @override
  String get hanokJungmunGatekeeperAgain => 'Please say that again.';

  @override
  String get hanokJungmunGatekeeperWind =>
      'The wind swallows what Dokkaebi says.';

  @override
  String get hanokJungmunAskGo => 'Step up to the gate';

  @override
  String get hanokJungmunAskTitle => 'May I come in?';

  @override
  String get hanokJungmunAskBody =>
      'At the gate, you ask first. Dokkaebi is waiting inside.';

  @override
  String get hanokJungmunAskButton => 'Cross the threshold';

  @override
  String get hanokJungmunMemoryTitle => 'Someone ran past';

  @override
  String get hanokJungmunMemoryBody =>
      'You heard rain and footsteps. You saw books wrapped in a cloth. You don\'t know who it was.';

  @override
  String get hanokJungmunRestTitle => 'The sun is back';

  @override
  String get hanokJungmunRestBody =>
      'Joy and Taego sit down next to Dokkaebi. Nobody says a word.';

  @override
  String get hanokJungmunNextTitle => 'Dokkaebi is pointing ahead';

  @override
  String get hanokJungmunNextBody =>
      'Next up: 아랫채. Dokkaebi says he already has a schedule.';

  @override
  String get hanokBuildLine25 =>
      'After this unit, you’ll mark out the way through the middle gate.';

  @override
  String get hanokBuildLine26 =>
      'After this unit, you’ll build the high stone base by the middle gate.';

  @override
  String get hanokBuildLine27 =>
      'After this unit, you’ll raise fourteen posts on the high base.';

  @override
  String get hanokBuildLine28 =>
      'After this unit, you’ll join the posts by the middle gate into a frame.';

  @override
  String get hanokBuildLine29 =>
      'After this unit, you’ll put up the rafters over the middle gate.';

  @override
  String get hanokBuildLine30 =>
      'After this unit, you’ll lay the roof boards over the middle gate.';

  @override
  String get hanokBuildLine31 =>
      'After this unit, you’ll tile the roof over the middle gate.';

  @override
  String get hanokBuildLine32 =>
      'After this unit, you’ll give the two rooms by the middle gate their walls.';

  @override
  String get hanokBuildLine33 =>
      'After this unit, you’ll lay flat stones under the warm floor of the two rooms.';

  @override
  String get hanokBuildLine34 =>
      'After this unit, you’ll lay the boards of the open maru.';

  @override
  String get hanokBuildLine35 =>
      'After this unit, you’ll hang the gate leaves and the paper doors.';

  @override
  String get hanokBuildLine36 =>
      'After this unit, you’ll finish the middle-gate building.';

  @override
  String get hanokAraeWellTitle => 'The well is still here';

  @override
  String get hanokAraeWellBody =>
      'There’s an old well in the tall grass. Try calling into it.';

  @override
  String get hanokAraeWellButton => 'Call into it';

  @override
  String get hanokAraeGrassTitle => 'Joy meets Joy';

  @override
  String get hanokAraeGrassBody =>
      'Joy calls “누구예요?” and “누구예요?” comes back. Now for the grass.';

  @override
  String get hanokAraeGrassButton => 'Cut the grass';

  @override
  String get hanokAraeGrassGloss => 'echo';

  @override
  String get hanokAraeReadyTitle => 'Room for a house';

  @override
  String get hanokAraeReadyBody =>
      'There’s plenty of space behind the well now. Two rooms and a wood-floored room will go here.';

  @override
  String get hanokAraeReadyGloss => 'well';

  @override
  String get hanokAraeMaterial1Title => 'Pegs and a basket of rope';

  @override
  String get hanokAraeMaterial1Body =>
      'Stretch the first line a few steps behind the well.';

  @override
  String get hanokAraeMaterial2Title => 'Big, flat natural stones';

  @override
  String get hanokAraeMaterial2Body =>
      'Nobody cuts them. You find the spot where each one fits.';

  @override
  String get hanokAraeMaterial3Title => 'Thick logs for the posts';

  @override
  String get hanokAraeMaterial3Body =>
      'This time you raise the posts and build the floor frame, too.';

  @override
  String get hanokAraeMaterial4Title => 'Squared timbers';

  @override
  String get hanokAraeMaterial4Body => 'They’ll become the beams and purlins.';

  @override
  String get hanokAraeMaterial5Title => 'Round logs for the rafters';

  @override
  String get hanokAraeMaterial5Body =>
      'Lay logs of about the same thickness side by side.';

  @override
  String get hanokAraeMaterial6Title => 'Boards and thin sticks';

  @override
  String get hanokAraeMaterial6Body =>
      'Use them to cover the rafters without a gap.';

  @override
  String get hanokAraeMaterial7Title => 'Two kinds of tile';

  @override
  String get hanokAraeMaterial7Body =>
      'The concave ones go down first. The round ones cover the gaps.';

  @override
  String get hanokAraeMaterial8Title => 'Wattle, earth and straw';

  @override
  String get hanokAraeMaterial8Body =>
      'Fill in between the posts, but leave the doorways open.';

  @override
  String get hanokAraeMaterial9Title => 'Flat stone slabs';

  @override
  String get hanokAraeMaterial9Body =>
      'They’re only for the two rooms. The third gets a wooden floor.';

  @override
  String get hanokAraeMaterial10Title => 'Boards for the porch';

  @override
  String get hanokAraeMaterial10Body =>
      'A long, narrow wooden floor goes in front of the rooms.';

  @override
  String get hanokAraeMaterial11Title => 'Lattice doors with paper';

  @override
  String get hanokAraeMaterial11Body =>
      'They let light in and keep the wind out.';

  @override
  String get hanokAraeMaterial12Title => 'A broom and leftover tiles';

  @override
  String get hanokAraeMaterial12Body =>
      'Sweep the yard, clear away the tiles, and you’re done.';

  @override
  String get hanokAraeResult1Gloss => 'peg';

  @override
  String get hanokAraeResult1Title => 'Three rooms in a row';

  @override
  String get hanokAraeResult1Body =>
      'Between the ropes you can make out two rooms and the wood-floored one.';

  @override
  String get hanokAraeResult2Gloss => 'natural stone';

  @override
  String get hanokAraeResult2Title => 'A low stone base';

  @override
  String get hanokAraeResult2Body =>
      'Natural stones line the edge, and the earth inside is packed down.';

  @override
  String get hanokAraeResult3Gloss => 'floor frame';

  @override
  String get hanokAraeResult3Title => 'Where the floor will rest';

  @override
  String get hanokAraeResult3Body =>
      'Timbers join the posts near the ground. They’ll carry the floor.';

  @override
  String get hanokAraeResult4Gloss => 'ridge purlin';

  @override
  String get hanokAraeResult4Title => 'The highest timber';

  @override
  String get hanokAraeResult4Body =>
      'With the ridge purlin on top, you know how high the roof will be.';

  @override
  String get hanokAraeResult5Gloss => 'spacing';

  @override
  String get hanokAraeResult5Title => 'All in a row';

  @override
  String get hanokAraeResult5Body =>
      'The rafters are evenly spaced. You can see the sky between them.';

  @override
  String get hanokAraeResult6Gloss => 'shade';

  @override
  String get hanokAraeResult6Title => 'Already cool under the roof';

  @override
  String get hanokAraeResult6Body =>
      'The boards keep the sun out, and shade falls where the floor will be.';

  @override
  String get hanokAraeResult7Gloss => 'concave roof tile';

  @override
  String get hanokAraeResult7Title => 'Let it rain';

  @override
  String get hanokAraeResult7Body =>
      'Concave and round tiles alternate. The roof is closed.';

  @override
  String get hanokAraeResult8Gloss => 'door frame';

  @override
  String get hanokAraeResult8Title => 'White walls, empty door frames';

  @override
  String get hanokAraeResult8Body =>
      'The doors are still missing between the white walls.';

  @override
  String get hanokAraeResult9Gloss => 'warmth';

  @override
  String get hanokAraeResult9Title => 'Rooms with a warm floor';

  @override
  String get hanokAraeResult9Body =>
      'The fire heats the stones, and the warmth lasts.';

  @override
  String get hanokAraeResult10Gloss => 'narrow wooden porch';

  @override
  String get hanokAraeResult10Title => 'A seat with a view of the well';

  @override
  String get hanokAraeResult10Body =>
      'The porch is done, with a stepping stone in front of each room.';

  @override
  String get hanokAraeResult11Gloss => 'lattice door';

  @override
  String get hanokAraeResult11Title => 'Light in every door';

  @override
  String get hanokAraeResult11Body => 'Paper glows between the thin bars.';

  @override
  String get hanokAraeResult12Gloss => 'lower house';

  @override
  String get hanokAraeResult12Title => 'Your araechae is complete';

  @override
  String get hanokAraeResult12Body =>
      'A house with three rooms now stands behind the well.';

  @override
  String get hanokAraeScheduleGo => 'See the schedule';

  @override
  String get hanokAraeScheduleTitle => 'Dokkaebi’s schedule';

  @override
  String get hanokAraeScheduleBody =>
      '“We start before dawn!” But there’s no time written down.';

  @override
  String get hanokAraeScheduleButton => 'Ask about the time';

  @override
  String get hanokAraeScheduleTime => 'What time is it?';

  @override
  String get hanokAraeScheduleDay => 'What day is it?';

  @override
  String get hanokAraeScheduleDayBody =>
      'You settle on nine o’clock, well after sunrise. Now the day is missing.';

  @override
  String get hanokAraeMemoryGo => 'Step into the shade';

  @override
  String get hanokAraeMemoryTitle => 'Black ink over the names';

  @override
  String get hanokAraeMemoryBody =>
      'A frightened girl painted over the names and ran off with books wrapped in a cloth. You don’t know why yet.';

  @override
  String get hanokAraeTalkGo => 'Go to Dokkaebi';

  @override
  String get hanokAraeTalkTitle => '“Nobody’s on my side!”';

  @override
  String get hanokAraeTalkBody =>
      'Dokkaebi says the girl stole the books. But she looked scared.';

  @override
  String get hanokAraeTalkButton => 'Answer honestly';

  @override
  String get hanokAraeTalkGloss => 'I don’t know yet.';

  @override
  String get hanokAraeRestTitle => 'That’s enough for today';

  @override
  String get hanokAraeRestBody =>
      'Dokkaebi turns away. Joy sits down beside him without a word.';

  @override
  String get hanokAraeNextTitle => 'Joy can’t wait';

  @override
  String get hanokAraeNextBody => 'Next up: 측간, the outhouse.';

  @override
  String get hanokBuildLine37 =>
      'After this unit, you’ll mark out the lower house behind the well.';

  @override
  String get hanokBuildLine38 =>
      'After this unit, you’ll build the low stone base for the lower house.';

  @override
  String get hanokBuildLine39 =>
      'After this unit, you’ll raise the posts and floor frame of the lower house.';

  @override
  String get hanokBuildLine40 =>
      'After this unit, you’ll set the ridge purlin on the lower house.';

  @override
  String get hanokBuildLine41 =>
      'After this unit, you’ll put up the rafters of the lower house.';

  @override
  String get hanokBuildLine42 =>
      'After this unit, you’ll cover the rafters of the lower house with boards.';

  @override
  String get hanokBuildLine43 =>
      'After this unit, you’ll tile the roof of the lower house.';

  @override
  String get hanokBuildLine44 =>
      'After this unit, you’ll give the lower house its white walls.';

  @override
  String get hanokBuildLine45 =>
      'After this unit, you’ll lay the slabs for the warm floor of the lower house.';

  @override
  String get hanokBuildLine46 =>
      'After this unit, you’ll build the wooden porch of the lower house.';

  @override
  String get hanokBuildLine47 =>
      'After this unit, you’ll hang the lattice doors of the lower house.';

  @override
  String get hanokBuildLine48 =>
      'After this unit, you’ll finish the lower house.';

  @override
  String get hanokPrivyHurryTitle => 'Joy has to go';

  @override
  String get hanokPrivyHurryBody =>
      'But there isn’t one here yet. Joy has flown off to the woods.';

  @override
  String get hanokPrivyHurryButton => 'Find a spot';

  @override
  String get hanokPrivyHurryGloss => 'Where is the bathroom?';

  @override
  String get hanokPrivyGrassTitle => 'A corner of the front yard';

  @override
  String get hanokPrivyGrassBody =>
      'Far from the rooms and close to the wall. The grass has to go first.';

  @override
  String get hanokPrivyGrassButton => 'Cut the grass';

  @override
  String get hanokPrivyGrassGloss => 'corner';

  @override
  String get hanokPrivyReadyTitle => 'This is where it goes';

  @override
  String get hanokPrivyReadyBody =>
      'It’s not far from the main gate, so guests can find it too.';

  @override
  String get hanokPrivyReadyGloss => 'front yard';

  @override
  String get hanokPrivyBoastGo => 'Go to Dokkaebi';

  @override
  String get hanokPrivyBoastTitle => '“I don’t need one of those!”';

  @override
  String get hanokPrivyBoastBody =>
      'Dokkaebi says a guardian is always fine. He’s hiding soft persimmons behind his back.';

  @override
  String get hanokPrivyBoastButton => 'Ask him';

  @override
  String get hanokPrivyBoastGloss => 'Are you okay?';

  @override
  String get hanokPrivyAdviceGo => 'Help Dokkaebi';

  @override
  String get hanokPrivyAdviceTitle => 'Dokkaebi has a stomachache';

  @override
  String get hanokPrivyAdviceBody =>
      'He secretly ate too many persimmons. What might help?';

  @override
  String get hanokPrivyAdviceButton => 'Give advice';

  @override
  String get hanokPrivyAdviceGloss => 'Try drinking warm water.';

  @override
  String get hanokPrivyColdBody =>
      '“Warm water… that doesn’t sound bad.” Joy has some advice too.';

  @override
  String get hanokPrivyColdGloss => 'You mustn’t eat anything cold.';

  @override
  String get hanokPrivyKnockGo => 'Knock on the door';

  @override
  String get hanokPrivyKnockTitle => 'Knock, knock';

  @override
  String get hanokPrivyKnockBody =>
      'Joy is back, but the door is shut. Knock twice, softly, and ask.';

  @override
  String get hanokPrivyKnockButton => 'Ask';

  @override
  String get hanokPrivyKnockGloss => 'Is anyone in there?';

  @override
  String get hanokPrivyBusyBody =>
      'It’s Dokkaebi. It seems a guardian needs one after all.';

  @override
  String get hanokPrivyBusyGloss => 'Occupied!';

  @override
  String get hanokPrivyRestTitle => '“Your advice was quite useful.”';

  @override
  String get hanokPrivyRestBody =>
      'Dokkaebi quietly puts his cup away. He no longer turns his back on you.';

  @override
  String get hanokPrivyNextTitle => 'Someone is laughing in the inner yard';

  @override
  String get hanokPrivyNextBody =>
      'Next up: 안채, the family’s main house. But nobody is there.';

  @override
  String get hanokPrivyMaterial1Title => 'A heap of flat stones';

  @override
  String get hanokPrivyMaterial1Body =>
      'For a low base and the stones under the posts.';

  @override
  String get hanokPrivyMaterial2Title => 'Short timbers for the posts';

  @override
  String get hanokPrivyMaterial2Body =>
      'It’s a small building, so the posts are short. You need six.';

  @override
  String get hanokPrivyMaterial3Title => 'Timber for beams and purlins';

  @override
  String get hanokPrivyMaterial3Body =>
      'Lay it on the posts and fit the ends together.';

  @override
  String get hanokPrivyMaterial4Title => 'Slim round logs';

  @override
  String get hanokPrivyMaterial4Body =>
      'The roof slopes four ways, so rafters go on all four sides.';

  @override
  String get hanokPrivyMaterial5Title => 'Boards for the roof';

  @override
  String get hanokPrivyMaterial5Body =>
      'Lay them side by side until no gap shows.';

  @override
  String get hanokPrivyMaterial6Title => 'A stack of tiles';

  @override
  String get hanokPrivyMaterial6Body =>
      'Start at the eaves and work your way up.';

  @override
  String get hanokPrivyMaterial7Title => 'Clay, straw and white lime';

  @override
  String get hanokPrivyMaterial7Body =>
      'A wall down the middle makes two stalls.';

  @override
  String get hanokPrivyMaterial8Title => 'Two plank doors';

  @override
  String get hanokPrivyMaterial8Body =>
      'No paper this time. Nobody should be able to see in.';

  @override
  String get hanokPrivyMaterial9Title => 'A broom and leftover tiles';

  @override
  String get hanokPrivyMaterial9Body =>
      'Sweep in front of the doors, then you can call Joy.';

  @override
  String get hanokPrivyResult1Gloss => 'base stone';

  @override
  String get hanokPrivyResult1Title => 'Low but solid';

  @override
  String get hanokPrivyResult1Body =>
      'A stone now marks the place of every post.';

  @override
  String get hanokPrivyResult2Gloss => 'six (things)';

  @override
  String get hanokPrivyResult2Title => 'All the posts are up';

  @override
  String get hanokPrivyResult2Body => 'Three in front and three at the back.';

  @override
  String get hanokPrivyResult3Gloss => 'wood joint';

  @override
  String get hanokPrivyResult3Title => 'Wood locks into wood';

  @override
  String get hanokPrivyResult3Body =>
      'Beams and purlins lock together on top of the posts.';

  @override
  String get hanokPrivyResult4Gloss => 'hip rafter';

  @override
  String get hanokPrivyResult4Title => 'Four corners turn up';

  @override
  String get hanokPrivyResult4Body =>
      'At each corner a thick hip rafter carries the eaves.';

  @override
  String get hanokPrivyResult5Gloss => 'board';

  @override
  String get hanokPrivyResult5Title => 'No more sky';

  @override
  String get hanokPrivyResult5Body =>
      'Boards now cover all four sides of the roof.';

  @override
  String get hanokPrivyResult6Gloss => 'hipped roof';

  @override
  String get hanokPrivyResult6Title => 'A roof that slopes four ways';

  @override
  String get hanokPrivyResult6Body =>
      'When it rains, the water runs off on every side.';

  @override
  String get hanokPrivyResult7Gloss => 'partition';

  @override
  String get hanokPrivyResult7Title => 'Two stalls, one roof';

  @override
  String get hanokPrivyResult7Body =>
      'A partition stands behind the white walls. Only the doors are missing.';

  @override
  String get hanokPrivyResult8Gloss => 'door hinge';

  @override
  String get hanokPrivyResult8Title => 'Now the doors close';

  @override
  String get hanokPrivyResult8Body => 'Both plank doors hang on iron hinges.';

  @override
  String get hanokPrivyResult9Gloss => 'outhouse';

  @override
  String get hanokPrivyResult9Title => 'The outhouse is finished';

  @override
  String get hanokPrivyResult9Body =>
      'Two stalls now stand in the corner of the front yard. Today people say 화장실.';

  @override
  String get hanokBuildLine49 =>
      'After this unit, you’ll lay the base of the outhouse.';

  @override
  String get hanokBuildLine50 =>
      'After this unit, you’ll raise the six posts of the outhouse.';

  @override
  String get hanokBuildLine51 =>
      'After this unit, you’ll set the beams and purlins of the outhouse.';

  @override
  String get hanokBuildLine52 =>
      'After this unit, you’ll put up the rafters of the outhouse.';

  @override
  String get hanokBuildLine53 =>
      'After this unit, you’ll cover the rafters of the outhouse with boards.';

  @override
  String get hanokBuildLine54 =>
      'After this unit, you’ll tile the roof of the outhouse.';

  @override
  String get hanokBuildLine55 =>
      'After this unit, you’ll give the outhouse its walls and two stalls.';

  @override
  String get hanokBuildLine56 =>
      'After this unit, you’ll hang the doors of the outhouse.';

  @override
  String get hanokBuildLine57 => 'After this unit, you’ll finish the outhouse.';

  @override
  String get hanokAnchaeHelloTitle => 'Nobody answers';

  @override
  String get hanokAnchaeHelloBody =>
      'Someone was laughing here a moment ago. But there’s no one in sight.';

  @override
  String get hanokAnchaeHelloButton => 'Look in the grass';

  @override
  String get hanokAnchaeHelloGloss => 'Hello, is anyone here?';

  @override
  String get hanokAnchaeGrassTitle => 'Just grass and fallen timbers';

  @override
  String get hanokAnchaeGrassBody =>
      'The main house stood here. Cut the grass and clear the timbers away.';

  @override
  String get hanokAnchaeGrassButton => 'Clear the site';

  @override
  String get hanokAnchaeGrassGloss => 'inner yard';

  @override
  String get hanokAnchaeReadyTitle => 'The longest house here';

  @override
  String get hanokAnchaeReadyBody =>
      'It’s clear now, all the way to the end of the courtyard. The main house goes here.';

  @override
  String get hanokAnchaeReadyGloss => 'building site';

  @override
  String get hanokAnchaeLaughGo => 'Listen closely';

  @override
  String get hanokAnchaeLaughTitle => 'A child is laughing';

  @override
  String get hanokAnchaeLaughBody =>
      'Small footsteps run across the yard. You don’t know yet whose they are.';

  @override
  String get hanokAnchaeLaughButton => 'Say what you hear';

  @override
  String get hanokAnchaeLaughGloss => 'I can hear laughter.';

  @override
  String get hanokAnchaeSlowBody =>
      '“We heard laughter,” says Sujin. “We can learn whose it was in time.”';

  @override
  String get hanokAnchaeSlowGloss => 'I don’t know who it is.';

  @override
  String get hanokAnchaeSunGo => 'See the memory';

  @override
  String get hanokAnchaeSunTitle => 'Sunlight on the wooden floor';

  @override
  String get hanokAnchaeSunBody =>
      'A small child is learning to write here. Dokkaebi, Taego and Joy are joking around too.';

  @override
  String get hanokAnchaeSunButton => 'Ask Dokkaebi';

  @override
  String get hanokAnchaeAskGo => 'Go to Dokkaebi';

  @override
  String get hanokAnchaeAskTitle => '“It sounds familiar”';

  @override
  String get hanokAnchaeAskBody =>
      'Dokkaebi looks toward the yard. Ask whether he’s heard that laugh before.';

  @override
  String get hanokAnchaeAskButton => 'Ask';

  @override
  String get hanokAnchaeAskGloss => 'Have you heard it before?';

  @override
  String get hanokAnchaeSorryBody =>
      'Joy said the child was laughing at Dokkaebi. On a second listen, they’re laughing together.';

  @override
  String get hanokAnchaeSorryButton => 'Set it right';

  @override
  String get hanokAnchaeSorryGloss => 'What I said was wrong.';

  @override
  String get hanokAnchaeFamilyGo => 'Listen to the memory';

  @override
  String get hanokAnchaeFamilyTitle => 'The memory is clear now';

  @override
  String get hanokAnchaeFamilyBody =>
      'That’s what the girl asks Dokkaebi. “I’m a guardian. I don’t need one!”';

  @override
  String get hanokAnchaeFamilyButton => 'Hear what she says';

  @override
  String get hanokAnchaeFamilyGloss => 'Do you have a family?';

  @override
  String get hanokAnchaePromiseBody => 'She says it with a big smile.';

  @override
  String get hanokAnchaePromiseGloss => 'Then I’ll be your family.';

  @override
  String get hanokAnchaeNameTitle => '“Yeoni. That was her name.”';

  @override
  String get hanokAnchaeNameBody =>
      'Dokkaebi stands in the yard for a long time. Together, you decide to find out why Yeoni left.';

  @override
  String get hanokAnchaeNextTitle => 'The house that remembers Yeoni';

  @override
  String get hanokAnchaeNextBody =>
      'Next up: 안채곳간채, the storehouse of the main house.';

  @override
  String get hanokAnchaeMaterial1Title => 'Pegs and straw rope';

  @override
  String get hanokAnchaeMaterial1Body =>
      'The front alone is eight bays wide. This will be your longest line yet.';

  @override
  String get hanokAnchaeMaterial2Title => 'Rounded natural stones';

  @override
  String get hanokAnchaeMaterial2Body =>
      'One low row is enough. The main house sits close to the ground.';

  @override
  String get hanokAnchaeMaterial3Title => 'Squared timbers for the posts';

  @override
  String get hanokAnchaeMaterial3Body =>
      'There are no round posts here. They’re all square.';

  @override
  String get hanokAnchaeMaterial4Title => 'Thick beams and long purlins';

  @override
  String get hanokAnchaeMaterial4Body =>
      'The beams run front to back, the purlins along the house.';

  @override
  String get hanokAnchaeMaterial5Title => 'Heavy curved timbers';

  @override
  String get hanokAnchaeMaterial5Body =>
      'One for each corner of the roof, with the curve facing up.';

  @override
  String get hanokAnchaeMaterial6Title => 'A stack of straight logs';

  @override
  String get hanokAnchaeMaterial6Body =>
      'They’re long enough to reach out past the posts.';

  @override
  String get hanokAnchaeMaterial7Title => 'Thin boards';

  @override
  String get hanokAnchaeMaterial7Body =>
      'They go on top of the rafters. It’s a long roof, so you’ll need plenty.';

  @override
  String get hanokAnchaeMaterial8Title => 'Row after row of tiles';

  @override
  String get hanokAnchaeMaterial8Body =>
      'Start at the eaves and work your way to the top.';

  @override
  String get hanokAnchaeMaterial9Title => 'Earth, lime and thin sticks';

  @override
  String get hanokAnchaeMaterial9Body =>
      'A wall goes between the rooms and the kitchen too. Leave the doorways open.';

  @override
  String get hanokAnchaeMaterial10Title => 'A stack of sturdy boards';

  @override
  String get hanokAnchaeMaterial10Body =>
      'They go in above the kitchen and turn the space under the roof into a loft.';

  @override
  String get hanokAnchaeMaterial11Title => 'Flat stone slabs';

  @override
  String get hanokAnchaeMaterial11Body =>
      'Heat from the fire will pass under these stones.';

  @override
  String get hanokAnchaeMaterial12Title => 'Wide floorboards';

  @override
  String get hanokAnchaeMaterial12Body =>
      'They’re for the big open space between the rooms.';

  @override
  String get hanokAnchaeMaterial13Title => 'Lattice doors and windows';

  @override
  String get hanokAnchaeMaterial13Body =>
      'Paper doors go on the rooms, board doors at the back of the hall.';

  @override
  String get hanokAnchaeMaterial14Title => 'A broom and a few spare tiles';

  @override
  String get hanokAnchaeMaterial14Body =>
      'Sweep the yard first. Then hang a shelf under the eaves for the small tables.';

  @override
  String get hanokAnchaeResult1Gloss => 'eight bays';

  @override
  String get hanokAnchaeResult1Title => 'The line goes on and on';

  @override
  String get hanokAnchaeResult1Body =>
      'The space between two posts is one bay. Count eight along the front.';

  @override
  String get hanokAnchaeResult2Gloss => 'stepping stone';

  @override
  String get hanokAnchaeResult2Title => 'A place for shoes';

  @override
  String get hanokAnchaeResult2Body =>
      'Broad stepping stones lie in front of the low base.';

  @override
  String get hanokAnchaeResult3Gloss => 'square post';

  @override
  String get hanokAnchaeResult3Title => 'Post after post';

  @override
  String get hanokAnchaeResult3Body =>
      'You can already guess which parts will be rooms and which will stay open.';

  @override
  String get hanokAnchaeResult4Gloss => 'main beam';

  @override
  String get hanokAnchaeResult4Title => 'The thickest timber is up';

  @override
  String get hanokAnchaeResult4Body =>
      'The main beam across the hall is the heaviest in the house.';

  @override
  String get hanokAnchaeResult5Gloss => 'corner';

  @override
  String get hanokAnchaeResult5Title => 'The roof has its corners';

  @override
  String get hanokAnchaeResult5Body =>
      'Another row of timber runs along the top, and hip rafters reach out at the corners.';

  @override
  String get hanokAnchaeResult6Gloss => 'single eaves';

  @override
  String get hanokAnchaeResult6Title => 'Stand under the eaves';

  @override
  String get hanokAnchaeResult6Body =>
      'There’s just one layer of rafters. That’s called 홑처마.';

  @override
  String get hanokAnchaeResult7Gloss => 'slope';

  @override
  String get hanokAnchaeResult7Title => 'It’s quiet under the roof';

  @override
  String get hanokAnchaeResult7Body =>
      'Boards follow the slope, and the wind suddenly sounds far away.';

  @override
  String get hanokAnchaeResult8Gloss => 'hip-and-gable roof';

  @override
  String get hanokAnchaeResult8Title => 'A roof with two faces';

  @override
  String get hanokAnchaeResult8Body =>
      'A triangle stands at each end, and below it the roof slopes down on all four sides.';

  @override
  String get hanokAnchaeResult9Gloss => 'kitchen';

  @override
  String get hanokAnchaeResult9Title => 'A kitchen past the white walls';

  @override
  String get hanokAnchaeResult9Body =>
      'At the front, the kitchen has thick boards instead of white plaster.';

  @override
  String get hanokAnchaeResult10Gloss => 'loft';

  @override
  String get hanokAnchaeResult10Title => 'A little room above the kitchen';

  @override
  String get hanokAnchaeResult10Body =>
      'The kitchen ceiling is also the loft floor. Now there’s room for supplies.';

  @override
  String get hanokAnchaeResult11Gloss => 'warmest spot on the floor';

  @override
  String get hanokAnchaeResult11Title => 'The warmest spot in the room';

  @override
  String get hanokAnchaeResult11Body =>
      'The floor warms up first on the side nearest the fire. That spot is called 아랫목.';

  @override
  String get hanokAnchaeResult12Gloss => 'open wooden hall';

  @override
  String get hanokAnchaeResult12Title => 'Room for everyone';

  @override
  String get hanokAnchaeResult12Body =>
      'A wide wooden floor now lies between the rooms. You can see the whole inner yard from here.';

  @override
  String get hanokAnchaeResult13Gloss => 'Korean paper';

  @override
  String get hanokAnchaeResult13Title => 'Closed, but still bright';

  @override
  String get hanokAnchaeResult13Body =>
      'The paper lets a soft light into the rooms.';

  @override
  String get hanokAnchaeResult14Gloss => 'main house';

  @override
  String get hanokAnchaeResult14Title => 'Your main house is complete';

  @override
  String get hanokAnchaeResult14Body =>
      'The shelf is up, and a small table waits in the hall. The home has its heart back.';

  @override
  String get hanokBuildLine58 =>
      'After this unit, you’ll mark out where the main house goes.';

  @override
  String get hanokBuildLine59 =>
      'After this unit, you’ll lay the stone base of the main house.';

  @override
  String get hanokBuildLine60 =>
      'After this unit, you’ll raise the posts of the main house.';

  @override
  String get hanokBuildLine61 =>
      'After this unit, you’ll set the beams and purlins of the main house.';

  @override
  String get hanokBuildLine62 =>
      'After this unit, you’ll build the four roof corners of the main house.';

  @override
  String get hanokBuildLine63 =>
      'After this unit, you’ll put up the rafters of the main house.';

  @override
  String get hanokBuildLine64 =>
      'After this unit, you’ll cover the rafters of the main house with boards.';

  @override
  String get hanokBuildLine65 =>
      'After this unit, you’ll tile the roof of the main house.';

  @override
  String get hanokBuildLine66 =>
      'After this unit, you’ll give the main house its walls and a kitchen.';

  @override
  String get hanokBuildLine67 =>
      'After this unit, you’ll build the hearth and loft of the main house.';

  @override
  String get hanokBuildLine68 =>
      'After this unit, you’ll give the rooms of the main house a warm floor.';

  @override
  String get hanokBuildLine69 =>
      'After this unit, you’ll lay the wooden floor of the open hall.';

  @override
  String get hanokBuildLine70 =>
      'After this unit, you’ll hang the doors and windows of the main house.';

  @override
  String get hanokBuildLine71 =>
      'After this unit, you’ll finish the main house.';

  @override
  String get hanokStoreGrassTitle => 'Something’s missing here';

  @override
  String get hanokStoreGrassBody =>
      'Stones and old beams lie in the tall grass. Clear the site.';

  @override
  String get hanokStoreGrassButton => 'Clear the site';

  @override
  String get hanokStoreGrassGloss => 'across from';

  @override
  String get hanokStoreReadyTitle => 'A long, narrow spot';

  @override
  String get hanokStoreReadyBody =>
      'The storehouse of the main house goes here.';

  @override
  String get hanokStoreReadyGloss => 'storehouse';

  @override
  String get hanokStoreMaterial1Title => 'Rope for four bays';

  @override
  String get hanokStoreMaterial1Body =>
      'Drive in the pegs and stretch the rope. The front will be four bays wide.';

  @override
  String get hanokStoreResult1Title => 'Facing the main house';

  @override
  String get hanokStoreResult1Body =>
      'The storehouse will stand inside the rope, with its front toward the main house.';

  @override
  String get hanokStoreResult1Gloss => 'four bays';

  @override
  String get hanokStoreKnotTitle => 'You know this knot';

  @override
  String get hanokStoreKnotBody =>
      'Joy has found traces of a seed pouch. It was tied just like the empty one from the first storehouse.';

  @override
  String get hanokStoreKnotButton => 'Say what you don’t know';

  @override
  String get hanokStoreKnotGloss => 'It’s the same kind of knot.';

  @override
  String get hanokStoreSenderBody =>
      'The same knot doesn’t have to mean the same person.';

  @override
  String get hanokStoreSenderGloss => 'I don’t know who sent it.';

  @override
  String get hanokStoreMaterial2Title => 'Fieldstones of every size';

  @override
  String get hanokStoreMaterial2Body =>
      'Big ones go at the corners, small ones in the gaps.';

  @override
  String get hanokStoreResult2Title => 'One step off the ground';

  @override
  String get hanokStoreResult2Body =>
      'On this low base, less damp rises from the ground.';

  @override
  String get hanokStoreResult2Gloss => 'fieldstone';

  @override
  String get hanokStoreMaterial3Title => 'Ten posts';

  @override
  String get hanokStoreMaterial3Body => 'Five go in front, five at the back.';

  @override
  String get hanokStoreResult3Title => 'Now you can see the bays';

  @override
  String get hanokStoreResult3Body =>
      'Count the spaces between the posts. There are four.';

  @override
  String get hanokStoreResult3Gloss => 'post';

  @override
  String get hanokStoreMaterial4Title => 'Timber for beams and purlins';

  @override
  String get hanokStoreMaterial4Body =>
      'The beams curve a little, just as the tree grew.';

  @override
  String get hanokStoreResult4Title => 'The frame is up';

  @override
  String get hanokStoreResult4Body =>
      'Beams link front and back. Purlins run along the length.';

  @override
  String get hanokStoreResult4Gloss => 'beam';

  @override
  String get hanokStoreMaterial5Title => 'Logs for the rafters';

  @override
  String get hanokStoreMaterial5Body =>
      'They slope down from the ridge, to the front and to the back.';

  @override
  String get hanokStoreResult5Title => 'Just two slopes';

  @override
  String get hanokStoreResult5Body =>
      'Unlike the main house, this roof doesn’t slope down at the sides.';

  @override
  String get hanokStoreResult5Gloss => 'gable roof';

  @override
  String get hanokStoreMaterial6Title => 'Boards for the roof';

  @override
  String get hanokStoreMaterial6Body =>
      'Cover the rafters without leaving gaps.';

  @override
  String get hanokStoreResult6Title => 'It’s cool inside now';

  @override
  String get hanokStoreResult6Body =>
      'With the boards in place, there’s shade under the roof.';

  @override
  String get hanokStoreResult6Gloss => 'roof';

  @override
  String get hanokStoreSeedsTitle => 'Every spring';

  @override
  String get hanokStoreSeedsBody =>
      'After Yeoni left, a few short messages came. She was safe.';

  @override
  String get hanokStoreSeedsButton => 'Hear what came next';

  @override
  String get hanokStoreSeedsGloss => 'At first, there was still news.';

  @override
  String get hanokStoreSpringBody =>
      'Every spring, someone left them at the gate. Even Dokkaebi doesn’t know who.';

  @override
  String get hanokStoreSpringGloss => 'After that, only flower seeds came.';

  @override
  String get hanokStoreMaterial7Title => 'Two kinds of tiles';

  @override
  String get hanokStoreMaterial7Body =>
      'Wide ones form the channels. Round ones cover the joints.';

  @override
  String get hanokStoreResult7Title => 'Rain is no problem now';

  @override
  String get hanokStoreResult7Body =>
      'Water runs down the channels to the front and the back.';

  @override
  String get hanokStoreResult7Gloss => 'tile channel';

  @override
  String get hanokStoreMaterial8Title => 'Earth for the floor';

  @override
  String get hanokStoreMaterial8Body =>
      'Mix it with lime and sand, then pack it down layer by layer.';

  @override
  String get hanokStoreResult8Title => 'Packed down hard';

  @override
  String get hanokStoreResult8Body =>
      'There’s no heated floor here and no boards. Lime makes the earth pale and hard.';

  @override
  String get hanokStoreResult8Gloss => 'earth floor';

  @override
  String get hanokStoreMaterial9Title => 'Boards for the walls';

  @override
  String get hanokStoreMaterial9Body =>
      'Boards go below and clay above. Inside, a wall goes across the middle too.';

  @override
  String get hanokStoreResult9Title => 'Two rooms inside';

  @override
  String get hanokStoreResult9Body => 'Only the three doorways are still open.';

  @override
  String get hanokStoreResult9Gloss => 'board wall';

  @override
  String get hanokStoreMaterial10Title => 'Plank doors';

  @override
  String get hanokStoreMaterial10Body =>
      'Hang three pairs. Small windows go in the side walls.';

  @override
  String get hanokStoreResult10Title => 'All three pairs are closed';

  @override
  String get hanokStoreResult10Body =>
      'Air still gets in through the small windows.';

  @override
  String get hanokStoreResult10Gloss => 'plank door';

  @override
  String get hanokStoreMaterial11Title => 'Straw sacks and a jar';

  @override
  String get hanokStoreMaterial11Body =>
      'Put wooden runners underneath. The sacks shouldn’t sit right on the earth.';

  @override
  String get hanokStoreResult11Title => 'Your storehouse is complete';

  @override
  String get hanokStoreResult11Body =>
      'One pair of doors stands open. You can see the straw sacks inside.';

  @override
  String get hanokStoreResult11Gloss => 'storehouse of the main house';

  @override
  String get hanokStoreBloomTitle => 'Until the flowers bloom';

  @override
  String get hanokStoreBloomBody =>
      'Dokkaebi has grown weak. He’s planting seeds in the ruined yard. Say what happens in order.';

  @override
  String get hanokStoreBloomButton => 'Go on';

  @override
  String get hanokStoreBloomGloss => 'He planted the seeds, then watered them.';

  @override
  String get hanokStoreFlowerBody =>
      'Dokkaebi mutters, “At least it’ll look a little nicer here when they bloom.”';

  @override
  String get hanokStoreFlowerGloss =>
      'As soon as spring came, the flowers bloomed.';

  @override
  String get hanokStoreWonderTitle => '“At first I wondered if it was Yeoni”';

  @override
  String get hanokStoreWonderBody =>
      'Dokkaebi ran out and called, “Who’s there?” But no one could see or hear him.';

  @override
  String get hanokStoreNextTitle => 'A storehouse waiting for spring';

  @override
  String get hanokStoreNextBody =>
      'Next up: 북측 측간, the small outhouse by the inner yard.';

  @override
  String get hanokStoreKnotGo => 'Look at the knot';

  @override
  String get hanokStoreSeedsGo => 'See the memory';

  @override
  String get hanokStoreBloomGo => 'Listen to the memory';

  @override
  String get hanokBuildLine72 =>
      'After this unit, you’ll mark out where the second storehouse goes.';

  @override
  String get hanokBuildLine73 =>
      'After this unit, you’ll lay the stone base of the second storehouse.';

  @override
  String get hanokBuildLine74 =>
      'After this unit, you’ll raise the posts of the second storehouse.';

  @override
  String get hanokBuildLine75 =>
      'After this unit, you’ll set the beams and purlins of the second storehouse.';

  @override
  String get hanokBuildLine76 =>
      'After this unit, you’ll put up the rafters of the second storehouse.';

  @override
  String get hanokBuildLine77 =>
      'After this unit, you’ll cover the rafters of the second storehouse with boards.';

  @override
  String get hanokBuildLine78 =>
      'After this unit, you’ll tile the roof of the second storehouse.';

  @override
  String get hanokBuildLine79 =>
      'After this unit, you’ll pack down the earth floor of the second storehouse.';

  @override
  String get hanokBuildLine80 =>
      'After this unit, you’ll give the second storehouse its walls.';

  @override
  String get hanokBuildLine81 =>
      'After this unit, you’ll hang the doors of the second storehouse.';

  @override
  String get hanokBuildLine82 =>
      'After this unit, you’ll finish the second storehouse.';
}
