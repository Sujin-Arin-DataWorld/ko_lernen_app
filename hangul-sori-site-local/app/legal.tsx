import { Footer, Header } from "./site";

type Locale = "de" | "en" | "ko";

export function LegalShell({
  children,
  eyebrow,
  title,
  intro,
  art,
  locale = "de",
  langBase,
}: {
  children: React.ReactNode;
  eyebrow: string;
  title: string;
  intro: string;
  /** Picture from /journey/a that stands on the first sheet of the page. */
  art: string;
  locale?: Locale;
  langBase?: string;
}) {
  return (
    <main className="legal-page" lang={locale}>
      <div className="hsj">
        <div id="bg" />
        <Header locale={locale} langBase={langBase} />
        <div className="legal-wrap in">
          <div className="legal-head">
            <div>
              <p className="eyebrow">{eyebrow}</p>
              <h1>{title}</h1>
              <p className="intro">{intro}</p>
            </div>
            <img className={art.startsWith("b-") ? "bust" : undefined} src={`/journey/a/${art}.webp`} alt="" />
          </div>
          {children}
        </div>
        <Footer locale={locale} />
      </div>
    </main>
  );
}
