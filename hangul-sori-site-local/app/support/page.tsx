import type { Metadata } from "next";
import { LegalShell } from "../legal";
import { languageAlternates, localeFrom, sharedPage } from "../share";

type PageProps = { searchParams: Promise<{ lang?: string }> };

const content = {
  de: {
    eyebrow: "Wir helfen dir", title: "Hilfe",
    description: "Hilfe zu Hangul Sori, Konto, Daten, Verfügbarkeit und kostenlosem Start.",
    intro: "Antworten zu Lernen, Konto, Verfügbarkeit und Datenschutz. Wenn etwas nicht klappt, erreichst du uns direkt per E-Mail.",
    contact: ["Direkter Kontakt", "Beschreibe kurz dein Gerät, deine App-Version und was du erwartet hast. Sende keine Passwörter oder Einmal-Links."],
    account: ["Konto und Daten", "Lokale Daten zurücksetzen, Cloud-Backup löschen oder das vollständige Konto entfernen.", "Löschwege ansehen"],
    free: ["Kostenloser Start", "Während der Testphase und zum ersten öffentlichen Release gibt es kein Abo und keinen In-App-Kauf.", "Bedingungen ansehen"],
    quick: "Schnelle Antworten",
    answers: [
      ["Die App startet, aber eine Online-Funktion geht nicht", "Prüfe die Internetverbindung und ob die Funktion in deiner installierten Version angeboten wird. Kernlektionen können lokal verfügbar sein, Analyse, Übersetzung, dynamische Aussprache, Sync und Community benötigen eine Verbindung und eine freigeschaltete Produktivkonfiguration."],
      ["Mein Lernstand ist nach einer Neuinstallation weg", "Ohne vorherige Google- oder Apple-Verknüpfung ist der lokale Lernstand nicht automatisch geräteübergreifend gesichert. Eine anonyme Firebase-Identität allein aktiviert kein Lern-Backup."],
      ["Ist Hangul Sori kostenlos?", "Ja. Die Testphase und der erste öffentliche Release sind ohne Abonnement, In-App-Kauf oder Werbung geplant. Eine spätere Änderung würde vorab transparent angekündigt."],
    ],
  },
  en: {
    eyebrow: "We are here to help", title: "Help",
    description: "Help with Hangul Sori, your account, your data, availability and the free start.",
    intro: "Answers about learning, your account, availability and privacy. If something does not work, you can reach us directly by email.",
    contact: ["Contact us directly", "Briefly describe your device, your app version and what you expected to happen. Please do not send passwords or one-time links."],
    account: ["Account and data", "Reset local data, delete your cloud backup or remove your whole account.", "See how to delete data"],
    free: ["Free to start", "There is no subscription and no in-app purchase during the test phase and the first public release.", "View the terms (in German)"],
    quick: "Quick answers",
    answers: [
      ["The app starts, but an online feature does not work", "Check your internet connection and whether your installed version offers the feature. Core lessons can be available on your device. Analysis, translation, dynamic pronunciation, sync and community need a connection and must be switched on for your version."],
      ["My progress is gone after reinstalling", "Without an earlier Google or Apple link, the progress on your device is not backed up across devices automatically. An anonymous Firebase identity alone does not turn on a learning backup."],
      ["Is Hangul Sori free?", "Yes. The test phase and the first public release are planned without a subscription, in-app purchases or advertising. We would announce any later change openly and in advance."],
    ],
  },
  ko: {
    eyebrow: "도와드릴게요", title: "도움말",
    description: "한글소리 사용법, 계정, 데이터, 이용 가능 여부와 무료 시작에 대한 도움말이에요.",
    intro: "학습, 계정, 이용 가능 여부, 개인정보에 대한 답을 모았어요. 잘 안 되는 것이 있으면 이메일로 바로 알려 주세요.",
    contact: ["직접 문의하기", "사용하는 기기, 앱 버전, 어떻게 되기를 기대했는지 간단히 적어 주세요. 비밀번호나 일회용 링크는 보내지 마세요."],
    account: ["계정과 데이터", "기기에 있는 데이터를 초기화하거나, 클라우드 백업을 지우거나, 계정 전체를 삭제할 수 있어요.", "삭제 방법 보기"],
    free: ["무료로 시작", "테스트 기간과 첫 공개 버전에는 구독도 앱 안 결제도 없어요.", "이용약관 보기 (독일어)"],
    quick: "자주 묻는 질문",
    answers: [
      ["앱은 열리는데 온라인 기능이 안 돼요", "인터넷 연결과, 설치한 버전에 그 기능이 있는지 확인해 주세요. 기본 수업은 기기에서 바로 쓸 수 있는 것도 있어요. 분석, 번역, 음성 읽기, 동기화, 학습 모임은 인터넷 연결이 필요하고, 사용 중인 버전에서 열려 있어야 해요."],
      ["다시 설치했더니 학습 기록이 사라졌어요", "미리 Google이나 Apple 계정을 연결하지 않았다면 기기의 학습 기록은 다른 기기로 자동 백업되지 않아요. 익명 Firebase 계정만으로는 학습 백업이 켜지지 않아요."],
      ["한글소리는 무료인가요?", "네. 테스트 기간과 첫 공개 버전은 구독, 앱 안 결제, 광고 없이 제공할 계획이에요. 나중에 바뀌면 미리 투명하게 알려 드릴게요."],
    ],
  },
} as const;

export async function generateMetadata({ searchParams }: PageProps): Promise<Metadata> {
  const locale = localeFrom((await searchParams).lang);
  return { ...sharedPage(locale, content[locale].title, content[locale].description), alternates: languageAlternates("/support", locale) };
}

export default async function Support({ searchParams }: PageProps) {
  const locale = localeFrom((await searchParams).lang);
  const c = content[locale];
  const query = locale === "de" ? "" : `?lang=${locale}`;
  return <LegalShell art="j-bow" locale={locale} langBase="/support" eyebrow={c.eyebrow} title={c.title} intro={c.intro}>
    <div className="support-grid">
      <article><img src="/journey/a/j-fly.webp" alt=""/><h3>{c.contact[0]}</h3><p>{c.contact[1]}</p><a href="mailto:hello@hangul-sori.com">hello@hangul-sori.com</a></article>
      <article><img src="/journey/a/box0.webp" alt=""/><h3>{c.account[0]}</h3><p>{c.account[1]}</p><a href={`/account-deletion${query}`}>{c.account[2]}</a></article>
      <article><img src="/journey/a/i-haus.webp" alt=""/><h3>{c.free[0]}</h3><p>{c.free[1]}</p><a href="/terms" hrefLang="de">{c.free[2]}</a></article>
    </div>
    <div className="legal-card">
      <h2>{c.quick}</h2>
      {c.answers.map(([question, answer]) => <div key={question}><h3>{question}</h3><p>{answer}</p></div>)}
    </div>
  </LegalShell>;
}
