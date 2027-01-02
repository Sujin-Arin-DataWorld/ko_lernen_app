import Link from "next/link";
import { CookieSettingsButton } from "./cookie-settings-button";
import { CulturalLocaleSync, CulturalTerm } from "./cultural-glossary";
import { Journey } from "./journey/journey";
import { renderJourney } from "./journey/render";
import { STORE_LINKS } from "./store-links";
import { TesterAccessForm } from "./tester-access-form";
import "./journey/journey.css";

export type Locale = "de" | "en" | "ko";

const content = {
  en: {
    nav: ["How it works", "Features"],
    proof: ["Made for English speakers", "Natural Korean audio", "Lessons take 5 to 10 minutes"],
    opening: "One moment, the house is waking up.",
    voice: "The Korean voices were generated with AI (ElevenLabs).",
    memory: "This estate is a memory. The real Ildu Gotaek still stands in Hamyang, South Korea.",
    construction: "How a hanok is built",
    help: "Help",
    privacy: "Privacy",
  },
  de: {
    nav: ["So funktioniert’s", "Funktionen"],
    proof: ["Für Deutschsprachige", "Natürliches Koreanisch", "Lektionen dauern 5 bis 10 Minuten"],
    opening: "Einen Moment, das Haus wacht auf.",
    voice: "Die koreanischen Stimmen wurden mit KI erzeugt (ElevenLabs).",
    memory: "Dieses Gehöft ist eine Erinnerung. Das echte Ildu Gotaek steht bis heute in Hamyang.",
    construction: "So entsteht ein Hanok",
    help: "Hilfe",
    privacy: "Datenschutz",
  },
  ko: {
    nav: ["학습 방식", "주요 기능"],
    proof: ["독일어와 영어 설명", "자연스러운 한국어 음성", "5분에서 10분 학습"],
    opening: "잠깐만요, 집이 깨어나고 있어요.",
    voice: "한국어 음성은 AI(ElevenLabs)로 만들었어요.",
    memory: "이곳은 기억 속의 집이에요. 함양의 일두고택은 지금도 서 있어요.",
    construction: "한옥 짓기",
    help: "문의",
    privacy: "개인정보",
  },
} as const;

const testerCopy = {
  en: {
    android: "Android open test",
    short: "Test the app",
  },
  de: {
    android: "Offener Android-Test",
    short: "App testen",
  },
  ko: {
    android: "Android 공개 테스트",
    short: "앱 테스트",
  },
} as const;

function localeHref(locale: Locale) {
  return locale === "en" ? "/en" : locale === "ko" ? "/ko" : "/de";
}

export function Header({ locale, langBase }: { locale: Locale; langBase?: string }) {
  return <header><div className="in">
    <Link className="b" href={localeHref(locale)}><img src="/journey/a/fog.webp" alt=""/><span>Hangul Sori</span></Link>
    <div className="nav-actions">
      {langBase
        ? <div className="locale-switch" role="group" aria-label="Language">{(["de", "en", "ko"] as const).map(l => <Link key={l} hrefLang={l} aria-current={l === locale ? "page" : undefined} href={l === "de" ? langBase : `${langBase}?lang=${l}`}>{l === "ko" ? "한" : l.toUpperCase()}</Link>)}</div>
        : <div className="locale-switch" aria-label="Language" role="group"><Link hrefLang="de" href="/de">DE</Link><Link hrefLang="en" href="/en">EN</Link><Link hrefLang="ko" href="/ko">한</Link></div>}
      <a className="gold button-compact" href={STORE_LINKS.android} target="_blank" rel="noopener noreferrer" aria-label={`Google Play · ${testerCopy[locale].android}`}>{testerCopy[locale].short}</a>
    </div>
  </div></header>;
}

const culturalHeroCopy = {
  en: {
    headlineBefore: "Learn Korean now. Your ", hanok: "hanok", headlineAfter: " opens later.",
    introBefore: "Tiger and Magpie guide you through Hangul, pronunciation, everyday Korean and games. We are still building the houses in the app, so you can start with the language today. In ", gye: "Gye", introAfter: ", learners can share progress and encourage each other.",
  },
  de: {
    headlineBefore: "Koreanisch lernst du schon jetzt. Dein ", hanok: "Hanok", headlineAfter: " öffnet später.",
    introBefore: "Tiger und Elster begleiten dich durch Hangul, Aussprache, Alltagssprache und Spiele. An den Häusern in der App bauen wir noch, mit der Sprache kannst du heute anfangen. In ", gye: "Gye", introAfter: " können Lernende Fortschritte teilen und sich gegenseitig ermutigen.",
  },
  ko: {
    headlineBefore: "한국어는 지금 시작하고, ", hanok: "한옥", headlineAfter: "은 나중에 만나요.",
    introBefore: "호랑이와 까치가 한글, 발음, 생활 한국어, 게임 학습을 안내해요. 앱 속의 집은 아직 짓고 있지만, 한국어는 오늘부터 배울 수 있어요. ", gye: "계", introAfter: "에서는 학습자들이 진도를 나누고 서로 응원할 수 있어요.",
  },
} as const;

function CulturalHeroHeadline({ locale }: { locale: Locale }) {
  const copy = culturalHeroCopy[locale];
  return <>{copy.headlineBefore}<CulturalTerm termId="hanok" locale={locale}>{copy.hanok}</CulturalTerm>{copy.headlineAfter}</>;
}

function CulturalHeroIntro({ locale }: { locale: Locale }) {
  const copy = culturalHeroCopy[locale];
  return <>{copy.introBefore}<CulturalTerm termId="gye" locale={locale}>{copy.gye}</CulturalTerm>{copy.introAfter}</>;
}

function AboutTheApp({ locale }: { locale: Locale }) {
  return <section className="about-app"><div className="in"><div className="hanji">
    <h2><CulturalHeroHeadline locale={locale}/></h2>
    <p><CulturalHeroIntro locale={locale}/></p>
    <ul>{content[locale].proof.map(item => <li key={item}>{item}</li>)}</ul>
  </div></div></section>;
}

export function Footer({ locale, home = false }: { locale: Locale; home?: boolean }) {
  const c = content[locale];
  const query = locale === "de" ? "" : `?lang=${locale}`;
  return <footer className={home ? undefined : "short"}><div className="in">
    {home && <p>{c.memory}</p>}
    <a href={`/impressum${query}`}>Impressum</a><a href={`/privacy${query}`}>{c.privacy}</a><a href={`/features${query}`}>{c.nav[1]}</a><a href={`/hanok/construction/?lang=${locale === "de" ? "de" : "en"}`}>{c.construction}</a><a href={`/support${query}`}>{c.help}</a><a href="https://www.instagram.com/hangulsori_learnkorean/" target="_blank" rel="noreferrer">Instagram</a><CookieSettingsButton locale={locale}/>
    {home && <p>{c.voice}</p>}
  </div></footer>;
}

/** "아" writes itself while the first screen loads; opening.ts moves --p from 0 to 1. */
function Opening({ locale }: { locale: Locale }) {
  return <div id="opening" role="status">
    <svg viewBox="0 0 400 320" aria-hidden="true">
      <g className="trace"><path d="M130 70a75 75 0 1 0 .01 0"/><path d="M285 25V295"/><path d="M285 140H365"/></g>
      <g className="ink"><path pathLength="1" d="M130 70a75 75 0 1 0 .01 0"/><path pathLength="1" d="M285 25V295"/><path pathLength="1" d="M285 140H365"/></g>
    </svg>
    <p>{content[locale].opening}</p>
  </div>;
}

function FirstScreenFiles() {
  return <>
    {["Source", "LernenInhalt", "HeuteLektion", "Lernpfad", "Maru-Bold"].map(name => <link key={name} rel="preload" as="font" type="font/woff2" crossOrigin="anonymous" fetchPriority="low" href={`/journey/f/${name}.woff2`}/>)}
    {["gate", "hanji", "pl-gold", "fog", "cloth", "dk1"].map(name => <link key={name} rel="preload" as="image" fetchPriority="low" href={`/journey/a/${name}.webp`}/>)}
  </>;
}

export function Landing({ locale }: { locale: Locale }) {
  return <main>
    <FirstScreenFiles/>
    <Opening locale={locale}/>
    <div className="petals" aria-hidden="true">{Array.from({ length: 7 }, (_, index) => <i key={index}/>)}</div>
    <CulturalLocaleSync locale={locale}/>
    <div className="hsj" lang={locale}>
      <Journey html={renderJourney(locale)} locale={locale}/>
      <AboutTheApp locale={locale}/>
      <Footer locale={locale} home/>
    </div>
    <TesterAccessForm locale={locale}/>
  </main>;
}
