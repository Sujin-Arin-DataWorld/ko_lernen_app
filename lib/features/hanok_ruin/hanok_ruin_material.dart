import '../../l10n/generated/app_localizations.dart';

/// Materials that come as several pieces. English needs "them" instead of "it".
const hanokRuinSeveralPieces = {1, 2, 3, 5, 6, 8, 9, 11, 13, 14, 15};

/// Title and sentence of the material that lies ready for [stage].
(String, String) hanokRuinMaterialCopy(AppL10n t, int stage) => switch (stage) {
  1 => (t.hanokRuinMaterial1Title, t.hanokRuinMaterial1Body),
  2 => (t.hanokRuinMaterial2Title, t.hanokRuinMaterial2Body),
  3 => (t.hanokRuinMaterial3Title, t.hanokRuinMaterial3Body),
  4 => (t.hanokRuinMaterial4Title, t.hanokRuinMaterial4Body),
  5 => (t.hanokRuinMaterial5Title, t.hanokRuinMaterial5Body),
  6 => (t.hanokRuinMaterial6Title, t.hanokRuinMaterial6Body),
  7 => (t.hanokRuinMaterial7Title, t.hanokRuinMaterial7Body),
  8 => (t.hanokRuinMaterial8Title, t.hanokRuinMaterial8Body),
  9 => (t.hanokRuinMaterial9Title, t.hanokRuinMaterial9Body),
  10 => (t.hanokRuinMaterial10Title, t.hanokRuinMaterial10Body),
  11 => (t.hanokRuinMaterial11Title, t.hanokRuinMaterial11Body),
  12 => (t.hanokRuinMaterial12Title, t.hanokRuinMaterial12Body),
  13 => (t.hanokRuinMaterial13Title, t.hanokRuinMaterial13Body),
  14 => (t.hanokRuinMaterial14Title, t.hanokRuinMaterial14Body),
  15 => (t.hanokRuinMaterial15Title, t.hanokRuinMaterial15Body),
  _ => (t.hanokRuinMaterial16Title, t.hanokRuinMaterial16Body),
};
