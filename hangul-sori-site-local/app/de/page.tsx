import type { Metadata } from "next";
import { sharedPage } from "../share";
import { Landing } from "../site";

export const metadata: Metadata = {
  ...sharedPage("de", "Koreanisch lernen mit Tiger und Elster", "Lerne Hangul, Wortschatz, Grammatik und echte Dialoge mit Tiger und Elster. Local-first, werbefrei und zum Start kostenlos."),
  alternates: {
    canonical: "/de",
    languages: { "de-DE": "/de", en: "/en", ko: "/ko", "x-default": "/de" },
  },
};

export default function GermanHome(){ return <Landing locale="de"/>; }
