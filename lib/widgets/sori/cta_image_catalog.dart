import 'dart:ui';

/// Whole, localized ImageGen files. Positions describe only outer alpha margins.
class CtaArtwork {
  const CtaArtwork(
    this.asset, {
    this.canvas = const Size(2148, 732),
    this.face = const Rect.fromLTRB(42, 163, 2107, 521),
  });
  final String asset;
  final Size canvas;
  final Rect face;
}

const _inscriptions = <String, String>{
  "Los geht’s": "los-gehts",
  "Später": "spaeter",
  "Niveau übernehmen": "niveau",
  "Auswahl bestätigen": "auswahl",
  "Mit Taego beginnen": "taego",
  "Mit Joy beginnen": "joy",
  "Anhören": "anhoeren",
  "Stopp": "stopp",
  "Schließen": "schliessen",
  "Erneut versuchen": "erneut-versuchen",
  "Mehr entdecken": "mehr-entdecken",
  "Das bin ich": "das-bin-ich",
  "Anmelden": "anmelden",
  "Zur ersten Auswahl": "zur-ersten-auswahl",
  "Mit Google registrieren": "mit-google-registrieren",
  "Mit Apple registrieren": "mit-apple-registrieren",
  "Als Gast weiterlernen": "als-gast-weiterlernen",
  "Kontakte synchronisieren": "kontakte-synchronisieren",
  "Ohne Synchronisierung weiter": "ohne-synchronisierung-weiter",
  "SMS-Code anfordern": "sms-code-anfordern",
  "Code bestätigen": "code-bestaetigen",
  "Code erneut senden": "code-erneut-senden",
  "Nummer ändern": "nummer-aendern",
  "Mit Google anmelden": "google-login",
  "Mit Facebook anmelden": "facebook-login",
  "Mit Apple anmelden": "apple-login",
  "Mit Facebook registrieren": "mit-facebook-registrieren",
  "Let’s begin": "los-gehts-en",
  "Later": "spaeter-en",
  "Use this level": "niveau-en",
  "Confirm my choice": "auswahl-en",
  "Begin with Taego": "taego-en",
  "Begin with Joy": "joy-en",
  "Listen": "anhoeren-en",
  "Stop": "stopp-en",
  "Close": "schliessen-en",
  "Try again": "erneut-versuchen-en",
  "Discover more": "mehr-entdecken-en",
  "That's me": "das-bin-ich-en",
  "Sign in": "anmelden-en",
  "Back to the first selection": "zur-ersten-auswahl-en",
  "Register with Google": "mit-google-registrieren-en",
  "Register with Facebook": "mit-facebook-registrieren-en",
  "Register with Apple": "mit-apple-registrieren-en",
  "Continue as a guest": "als-gast-weiterlernen-en",
  "Sync contacts": "kontakte-synchronisieren-en",
  "Continue without syncing": "ohne-synchronisierung-weiter-en",
  "Request SMS code": "sms-code-anfordern-en",
  "Confirm code": "code-bestaetigen-en",
  "Resend code": "code-erneut-senden-en",
  "Change number": "nummer-aendern-en",
  "Sign in with Google": "google-login-en",
  "Sign in with Facebook": "facebook-login-en",
  "Sign in with Apple": "apple-login-en",
};

const _compact = <String, CtaArtwork>{
  "Anmelden": CtaArtwork(
    'assets/illustrations/cta_images/anmelden-compact.png',
    canvas: Size(2173, 724),
    face: Rect.fromLTRB(49, 117, 2124, 597),
  ),
  "Schließen": CtaArtwork(
    'assets/illustrations/cta_images/schliessen-compact.png',
    canvas: Size(2172, 724),
    face: Rect.fromLTRB(97, 166, 2073, 552),
  ),
  "Sign in": CtaArtwork(
    'assets/illustrations/cta_images/anmelden-en-compact.png',
    canvas: Size(2172, 724),
    face: Rect.fromLTRB(38, 113, 2134, 610),
  ),
  "Close": CtaArtwork(
    'assets/illustrations/cta_images/schliessen-en-compact.png',
    canvas: Size(2172, 724),
    face: Rect.fromLTRB(16, 81, 2152, 616),
  ),
};
const _gold = <String, CtaArtwork>{
  'Weiter': CtaArtwork(
    'assets/illustrations/cta_masters/gold-weiter.png',
    face: Rect.fromLTRB(58, 173, 2089, 516),
  ),
  'Next': CtaArtwork(
    'assets/illustrations/cta_images/gold-next.png',
    face: Rect.fromLTRB(58, 169, 2091, 515),
  ),
  'Continue': CtaArtwork(
    'assets/illustrations/cta_images/gold-continue.png',
    face: Rect.fromLTRB(57, 168, 2089, 517),
  ),
};

CtaArtwork? ctaImageFor(
  String label, {
  required bool compact,
  required bool gold,
}) {
  if (gold) return _gold[label];
  if (compact && _compact.containsKey(label)) return _compact[label];
  final file = _inscriptions[label];
  return file == null
      ? null
      : CtaArtwork('assets/illustrations/cta_images/$file.png');
}
