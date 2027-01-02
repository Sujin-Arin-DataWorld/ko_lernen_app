import Link from "next/link";
import { CookieSettingsButton } from "./cookie-settings-button";
import { CulturalLocaleSync, CulturalTerm } from "./cultural-glossary";
import { Journey } from "./journey/journey";
import { renderJourney } from "./journey/render";
import { IOS_TEST_ACCESS_ID, STORE_LINKS } from "./store-links";
import { TesterAccessForm } from "./tester-access-form";
import "./journey/journey.css";

export type Locale = "de" | "en" | "ko";

const content = {
  en: {
    nav: ["How it works", "Features"],
    proof: ["Made for English speakers", "Natural Korean audio", "Lessons take 5 to 10 minutes"],
    footerLine: "Hangul, pronunciation, everyday Korean and learning groups for German and English speakers.",
    voice: "The Korean voice on this page comes from your own device.",
    memory: "This estate is a memory. The real Ildu Gotaek still stands in Hamyang, South Korea.",
    construction: "How a hanok is built",
    help: "Help",
    privacy: "Privacy",
  },
  de: {
    nav: ["So funktioniert’s", "Funktionen"],
    proof: ["Für Deutschsprachige", "Natürliches Koreanisch", "Lektionen dauern 5 bis 10 Minuten"],
    footerLine: "Hangul, Aussprache, Alltagssprache und Lerngruppen für deutsch- und englischsprachige Lernende.",
    voice: "Die koreanische Stimme auf dieser Seite kommt von deinem Gerät.",
    memory: "Dieses Gehöft ist eine Erinnerung. Das echte Ildu Gotaek steht bis heute in Hamyang.",
    construction: "So entsteht ein Hanok",
    help: "Hilfe",
    privacy: "Datenschutz",
  },
  ko: {
    nav: ["학습 방식", "주요 기능"],
    proof: ["독일어와 영어 설명", "자연스러운 한국어 음성", "5분에서 10분 학습"],
    footerLine: "독일어와 영어 사용자를 위한 한글, 발음, 생활 한국어, 학습 모임.",
    voice: "이 페이지의 한국어 목소리는 쓰고 계신 기기에서 나와요.",
    memory: "이곳은 기억 속의 집이에요. 함양의 일두고택은 지금도 서 있어요.",
    construction: "한옥 짓기",
    help: "문의",
    privacy: "개인정보",
  },
} as const;

const testerCopy = {
  en: {
    ios: "Request iOS access",
    android: "Android open test",
  },
  de: {
    ios: "iOS-Einladung anfragen",
    android: "Offener Android-Test",
  },
  ko: {
    ios: "iOS 초대 신청",
    android: "Android 공개 테스트",
  },
} as const;

function localeHref(locale: Locale) {
  return locale === "en" ? "/en" : locale === "ko" ? "/ko" : "/de";
}

function Brand() {
  return <span className="brand-mark" aria-label="Hangul Sori"><picture><source media="(max-width: 560px)" srcSet="/icon-192.png"/><img className="brand-logo" src="/hangul-sori-logo.png" alt="" width="44" height="44"/></picture><span><b>Hangul Sori</b><small>한글소리</small></span></span>;
}

function InstagramIcon({ size = 18 }: { size?: number }) {
  return <svg aria-hidden="true" width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"><rect width="18" height="18" x="3" y="3" rx="5"/><circle cx="12" cy="12" r="4"/><circle cx="17.5" cy="6.5" r="1" fill="currentColor" stroke="none"/></svg>;
}

export function Header({ locale }: { locale: Locale }) {
  const c = content[locale];
  return <header className="site-header"><div className="nav-shell">
    <Link className="brand-link" href={localeHref(locale)}><Brand /></Link>
    <nav className="desktop-nav" aria-label="Primary navigation"><Link href={`${localeHref(locale)}#laut`}>{c.nav[0]}</Link><Link href="/features">{c.nav[1]}</Link></nav>
    <div className="nav-actions">
      <div className="locale-switch" aria-label="Language"><Link className={locale === "de" ? "active" : ""} href="/de">DE</Link><Link className={locale === "en" ? "active" : ""} href="/en">EN</Link><Link className={locale === "ko" ? "active" : ""} href="/ko">KO</Link></div>
      <a className="ios-test-link" href={`#${IOS_TEST_ACCESS_ID}`} aria-label={testerCopy[locale].ios} aria-haspopup="dialog">iOS</a>
      <a className="button button-primary button-compact" href={STORE_LINKS.android} target="_blank" rel="noopener noreferrer" aria-label={`Google Play · ${testerCopy[locale].android}`}>Google Play</a>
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

export function Footer({ locale }: { locale: Locale }) {
  const c = content[locale];
  const constructionLabel = { ko: "한옥 짓기", en: "How a hanok is built", de: "So entsteht ein Hanok" }[locale];
  return <footer className="site-footer"><div className="footer-top"><Brand/><p>{c.footerLine}</p><div className="footer-links"><Link href={`${localeHref(locale)}#laut`}>{c.nav[0]}</Link><Link href="/features">{c.nav[1]}</Link><a href={`/hanok/construction/?lang=${locale === "de" ? "de" : "en"}`}>{constructionLabel}</a><a href="https://www.instagram.com/hangulsori_learnkorean/" target="_blank" rel="noreferrer"><InstagramIcon size={15}/>Instagram</a><Link href="/support">Support</Link><Link href="/privacy">Privacy</Link><Link href="/impressum">Impressum</Link><CookieSettingsButton locale={locale}/></div></div><div className="footer-bottom"><span>© 2026 Hangul Sori</span><span>Frankfurt am Main, Germany</span></div></footer>;
}

function AboutTheApp({ locale }: { locale: Locale }) {
  return <section className="about-app"><div className="in"><div className="hanji">
    <h2><CulturalHeroHeadline locale={locale}/></h2>
    <p><CulturalHeroIntro locale={locale}/></p>
    <ul>{content[locale].proof.map(item => <li key={item}>{item}</li>)}</ul>
  </div></div></section>;
}

function JourneyFooter({ locale }: { locale: Locale }) {
  const c = content[locale];
  const query = locale === "de" ? "" : `?lang=${locale}`;
  return <footer><div className="in">
    <p>{c.memory}</p>
    <a href="/impressum">Impressum</a><a href={`/privacy${query}`}>{c.privacy}</a><a href="/features">{c.nav[1]}</a><a href={`/hanok/construction/?lang=${locale === "de" ? "de" : "en"}`}>{c.construction}</a><a href="/support">{c.help}</a><a href="https://www.instagram.com/hangulsori_learnkorean/" target="_blank" rel="noreferrer">Instagram</a><CookieSettingsButton locale={locale}/>
    <p>{c.voice}</p>
  </div></footer>;
}

export function Landing({ locale }: { locale: Locale }) {
  return <main>
    <CulturalLocaleSync locale={locale}/>
    <div className="hsj" lang={locale}>
      <Journey html={renderJourney(locale)} locale={locale}/>
      <AboutTheApp locale={locale}/>
      <JourneyFooter locale={locale}/>
    </div>
    <TesterAccessForm locale={locale}/>
  </main>;
}
