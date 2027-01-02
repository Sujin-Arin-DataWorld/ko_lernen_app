'use strict';
// Only the first stages of one building are public. The roof, the finished house and
// the other buildings stay in the app, so their artwork must not be added here.
const BASE='./';
const $ = id => document.getElementById(id);
let building, step = 0, timer = null;

const copy = {
  en: {
    language: 'Read together',
    eyebrow: 'Building a place for everyday life',
    intro: 'Follow the Jungmunganchae, the house with the middle gate, from bare ground to its wooden frame.',
    role: 'Passage · two rooms · open maru', stages: 'Choose a construction stage',
    enlarge: 'Enlarge picture', close: 'Close', speak: 'Say it in Korean', observe: 'Look at the space',
    next: 'Next stage', last: 'And the roof?', previous: 'Back', play: 'Play sequence', pause: 'Pause',
    count: 'of', title: 'The first four stages',
    endingTitle: 'The roof will be yours to raise',
    endingText: 'What this house looks like in the end stays a secret here. You will build it yourself in the app. That part is still in the works. You can already start learning Korean.',
    cta: 'Test the app', error: 'The construction stages could not be loaded.',
    links: [['Hangul Sori', '/en'], ['Features', '/features'], ['Help', '/support'], ['Privacy', '/privacy?lang=en'], ['Impressum', '/impressum']]
  },
  de: {
    language: 'Gemeinsam lesen',
    eyebrow: 'Ein Haus für den Alltag entsteht',
    intro: 'Sieh zu, wie das Jungmunganchae, das Haus mit dem mittleren Tor, vom Bauplatz bis zum Holzgerüst wächst.',
    role: 'Durchgang · zwei Räume · offener Maru', stages: 'Bauschritt wählen',
    enlarge: 'Bild vergrößern', close: 'Schließen', speak: 'Sag es auf Koreanisch', observe: 'Betrachte den Raum',
    next: 'Nächster Bauschritt', last: 'Und das Dach?', previous: 'Zurück', play: 'Ablauf abspielen', pause: 'Pause',
    count: 'von', title: 'Die ersten vier Bauschritte',
    endingTitle: 'Das Dach setzt du später selbst auf',
    endingText: 'Wie dieses Haus am Ende aussieht, verraten wir hier nicht. In der App wirst du es selbst bauen. Daran arbeiten wir noch. Koreanisch lernen kannst du dort schon jetzt.',
    cta: 'App testen', error: 'Die Bauschritte konnten nicht geladen werden.',
    links: [['Hangul Sori', '/de'], ['Funktionen', '/features'], ['Hilfe', '/support'], ['Datenschutz', '/privacy'], ['Impressum', '/impressum']]
  }
};
const lang = () => $('language').value === 'de' ? 'de' : 'en';

function translate() {
  const language = lang(), text = copy[language], last = step === building.steps.length - 1;
  const labels = {
    '.heading .eyebrow': text.eyebrow, '.intro': text.intro, '#building-role': text.role,
    '#enlarge': text.enlarge, '#close-zoom': text.close, '#speak': text.speak, '#observe': text.observe,
    '#next': last ? text.last : text.next, '#previous': text.previous, '#play': timer ? text.pause : text.play,
    '#timeline-title': text.title, '#ending-title': text.endingTitle, '#ending-text': text.endingText, '#ending-link': text.cta
  };
  for (const [selector, value] of Object.entries(labels)) {
    const element = document.querySelector(selector);
    element.textContent = value;
    element.lang = language;
  }
  document.querySelector('header label').firstChild.textContent = text.language + ' ';
  $('language').setAttribute('aria-label', text.language);
  $('timeline').setAttribute('aria-label', text.stages);
  document.querySelector('.brand').href = '/' + language;
  $('site-links').lang = language;
  text.links.forEach(([label, href], index) => {
    $('site-links').children[index].textContent = label;
    $('site-links').children[index].href = href;
  });
  for (const id of ['stage-translation', 'sentence-translation', 'note', 'count']) $(id).lang = language;
}

function show(index) {
  step = Number.isInteger(index) ? Math.max(0, Math.min(building.steps.length - 1, index)) : 0;
  const stage = building.steps[step], language = lang();
  $('stage-image').src = BASE + stage.file;
  $('stage-image').alt = building.name + ' · ' + stage.ko;
  $('count').textContent = (step + 1) + ' ' + copy[language].count + ' ' + building.steps.length + ' · ' + building.name;
  $('stage-title').textContent = stage.ko;
  $('stage-translation').textContent = stage[language];
  $('sentence-ko').textContent = stage.sentence.ko;
  $('sentence-translation').textContent = stage.sentence[language];
  $('note').textContent = stage.observe[language];
  $('previous').disabled = step === 0;
  [...$('timeline').children].forEach((button, n) => {
    const item = building.steps[n];
    button.classList.toggle('active', n === step);
    button.setAttribute('aria-pressed', String(n === step));
    button.setAttribute('aria-label', item.number + ' · ' + item.ko + ' · ' + item[language]);
  });
  translate();
  const url = new URL(location);
  url.searchParams.delete('building');
  url.searchParams.set('stage', String(step + 1));
  url.searchParams.set('lang', language);
  history.replaceState(null, '', url);
}

function stop() {
  clearInterval(timer);
  timer = null;
  $('play').setAttribute('aria-pressed', 'false');
}
function go(index) { stop(); show(index); }

$('previous').onclick = () => go(step - 1);
$('next').onclick = () => {
  if (step < building.steps.length - 1) return go(step + 1);
  stop();
  const calm = matchMedia('(prefers-reduced-motion: reduce)').matches;
  $('ending').scrollIntoView({ block: 'center', behavior: calm ? 'auto' : 'smooth' });
  $('ending').focus({ preventScroll: true });
};
$('language').onchange = () => show(step);
$('play').onclick = () => {
  if (timer) return go(step);
  timer = setInterval(() => step === building.steps.length - 1 ? go(step) : show(step + 1), 3000);
  $('play').setAttribute('aria-pressed', 'true');
  show(step === building.steps.length - 1 ? 0 : step);
};
$('enlarge').onclick = () => {
  $('zoom-image').src = $('stage-image').src;
  $('zoom-image').alt = $('stage-image').alt;
  $('zoom').showModal();
};
$('close-zoom').onclick = () => $('zoom').close();
document.addEventListener('keydown', event => {
  if (!building || event.target.tagName === 'SELECT' || $('zoom').open) return;
  if (event.key === 'ArrowRight') go(step + 1);
  if (event.key === 'ArrowLeft') go(step - 1);
});

const query = new URLSearchParams(location.search);
$('language').value = query.get('lang') === 'de' ? 'de' : 'en';
fetch(BASE + 'construction_catalog.json')
  .then(response => { if (!response.ok) throw Error(response.status); return response.json(); })
  .then(catalog => {
    building = catalog.buildings[0];
    for (const [index, stage] of building.steps.entries()) {
      const button = document.createElement('button'), number = document.createElement('b'), name = document.createElement('span');
      number.textContent = stage.number;
      name.textContent = stage.ko;
      button.append(number, name);
      button.onclick = () => go(index);
      $('timeline').append(button);
    }
    show(Number(query.get('stage') || 1) - 1);
  })
  .catch(() => { $('stage-title').textContent = copy[lang()].error; });
