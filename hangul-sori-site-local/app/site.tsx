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
    voice: "The Korean voice on this page comes from your own device.",
    memory: "This estate is a memory. The real Ildu Gotaek still stands in Hamyang, South Korea.",
    construction: "How a hanok is built",
    help: "Help",
    privacy: "Privacy",
  },
  de: {
    nav: ["So funktioniert’s", "Funktionen"],
    proof: ["Für Deutschsprachige", "Natürliches Koreanisch", "Lektionen dauern 5 bis 10 Minuten"],
    voice: "Die koreanische Stimme auf dieser Seite kommt von deinem Gerät.",
    memory: "Dieses Gehöft ist eine Erinnerung. Das echte Ildu Gotaek steht bis heute in Hamyang.",
    construction: "So entsteht ein Hanok",
    help: "Hilfe",
    privacy: "Datenschutz",
  },
  ko: {
    nav: ["학습 방식", "주요 기능"],
    proof: ["독일어와 영어 설명", "자연스러운 한국어 음성", "5분에서 10분 학습"],
    voice: "이 페이지의 한국어 목소리는 쓰고 계신 기기에서 나와요.",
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
    headlineBefore: "Learn Korean and build your own ", hanok: "hanok", headlineAfter: ".",
    introBefore: "Tiger and Magpie guide you through Hangul, pronunciation, everyday Korean and games. Each completed lesson adds to your hanok. In ", gye: "Gye", introAfter: ", learners can share progress and encourage each other.",
  },
  de: {
    headlineBefore: "Lerne Koreanisch und baue deinen eigenen ", hanok: "Hanok", headlineAfter: ".",
    introBefore: "Tiger und Elster begleiten dich durch Hangul, Aussprache, Alltagssprache und Spiele. Jede abgeschlossene Lektion erweitert deinen Hanok. In ", gye: "Gye", introAfter: " können Lernende Fortschritte teilen und sich gegenseitig ermutigen.",
  },
  ko: {
    headlineBefore: "한국어를 배우며 나만의 ", hanok: "한옥", headlineAfter: "을 지어요.",
    introBefore: "호랑이와 까치가 한글, 발음, 생활 한국어, 게임 학습을 안내합니다. 수업을 마칠 때마다 한옥에 새로운 부분이 생깁니다. ", gye: "계", introAfter: "에서는 학습자들이 진도를 나누고 서로 응원할 수 있습니다.",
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
    <a href="/impressum">Impressum</a><a href={`/privacy${query}`}>{c.privacy}</a><a href="/features">{c.nav[1]}</a><a href={`/hanok/construction/?lang=${locale === "de" ? "de" : "en"}`}>{c.construction}</a><a href="/support">{c.help}</a><a href="https://www.instagram.com/hangulsori_learnkorean/" target="_blank" rel="noreferrer">Instagram</a><CookieSettingsButton locale={locale}/>
    {home && <p>{c.voice}</p>}
  </div></footer>;
}

export function Landing({ locale }: { locale: Locale }) {
  return <main>
    <CulturalLocaleSync locale={locale}/>
    <div className="hsj" lang={locale}>
      <Journey html={renderJourney(locale)} locale={locale}/>
      <AboutTheApp locale={locale}/>
      <Footer locale={locale} home/>
    </div>
    <TesterAccessForm locale={locale}/>
  </main>;
}
