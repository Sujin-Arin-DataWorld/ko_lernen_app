import type { Metadata } from "next";
import { LegalShell } from "../legal";
import { languageAlternates, localeFrom, sharedPage } from "../share";

type PageProps = { searchParams: Promise<{ lang?: string }> };

const content = {
  de: {
    eyebrow: "Anbieterkennzeichnung", title: "Impressum",
    description: "Anbieterkennzeichnung für Hangul Sori.",
    intro: "Angaben gemäß § 5 DDG für die Website und die App Hangul Sori.",
    provider: "Anbieter", country: "Deutschland", contact: "Kontakt",
    responsible: "Verantwortlich für den Inhalt", sameAddress: "Sujin Park, Anschrift wie oben",
    disputes: "Streitbeilegung",
    disputesText: "Wir sind nicht bereit oder verpflichtet, an Streitbeilegungsverfahren vor einer Verbraucherschlichtungsstelle teilzunehmen.",
  },
  en: {
    eyebrow: "Legal notice", title: "Impressum",
    description: "Legal notice and provider details for Hangul Sori.",
    intro: "Provider details under Section 5 of the German Digital Services Act (DDG) for the Hangul Sori website and app.",
    provider: "Provider", country: "Germany", contact: "Contact",
    responsible: "Responsible for the content", sameAddress: "Sujin Park, address as above",
    disputes: "Dispute resolution",
    disputesText: "We are neither willing nor obliged to take part in dispute resolution proceedings before a consumer arbitration board.",
  },
  ko: {
    eyebrow: "법적 고지", title: "사업자 정보",
    description: "Hangul Sori의 사업자 정보와 법적 고지입니다.",
    intro: "독일 디지털서비스법(DDG) 제5조에 따른 Hangul Sori 웹사이트와 앱의 사업자 정보예요.",
    provider: "사업자", country: "독일", contact: "연락처",
    responsible: "콘텐츠 책임자", sameAddress: "Sujin Park, 주소는 위와 같아요",
    disputes: "분쟁 해결",
    disputesText: "소비자 분쟁조정기관의 조정 절차에는 참여하지 않으며, 참여할 의무도 없습니다.",
  },
} as const;

export async function generateMetadata({ searchParams }: PageProps): Promise<Metadata> {
  const locale = localeFrom((await searchParams).lang);
  return { ...sharedPage(locale, content[locale].title, content[locale].description), alternates: languageAlternates("/impressum", locale) };
}

export default async function Impressum({ searchParams }: PageProps) {
  const locale = localeFrom((await searchParams).lang);
  const c = content[locale];
  return <LegalShell art="b-sujin" locale={locale} langBase="/impressum" eyebrow={c.eyebrow} title={c.title} intro={c.intro}>
    <div className="legal-card">
      <h2>{c.provider}</h2>
      <p>
        <b>Sujin Park</b><br />
        Sujin Arin DataWorld<br />
        Kurfürstenstraße 14<br />
        60486 Frankfurt am Main<br />
        {c.country}
      </p>
      <p><b>{c.contact}</b><br /><a href="mailto:hello@hangul-sori.com">hello@hangul-sori.com</a></p>
      <p><b>{c.responsible}</b><br />{c.sameAddress}</p>
    </div>
    <div className="legal-card">
      <h2>{c.disputes}</h2>
      <p>{c.disputesText}</p>
    </div>
  </LegalShell>;
}
