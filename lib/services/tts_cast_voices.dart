/// Characters recorded in their own voice, with the Storage folder they use.
///
/// A character clip is addressed as `sha1("{character}|{text}")` inside the
/// existing female/male folder. Lines without such a clip, and characters not
/// listed here, use the plain female/male voice. Keep in sync with
/// `CAST_VOICES` in `tool/generate_tts.py`.
const Map<String, String> ttsCastVoices = {
  'sujin': 'female',
  'jun': 'male',
  'christian': 'male',
  'maya': 'female',
  'hyuna': 'female',
  'andrea': 'female',
  'lena': 'female',
  'daniel': 'male',
  'minho': 'male',
  'dongsun': 'female',
  'byeongcheol': 'male',
};
