import type { Metadata } from "next";

type Locale = "de" | "en" | "ko";

const alt: Record<Locale, string> = {
  de: "Taego, der weiße Tiger, und die Elster Joy vor dem Tor eines koreanischen Hauses",
  en: "Taego the white tiger and Joy the magpie at the gate of a Korean house",
  ko: "한옥 대문 앞에 선 백호 태고와 까치 조이",
};
const ogLocale: Record<Locale, string> = { de: "de_DE", en: "en_US", ko: "ko_KR" };

/** Title, description and the cover that chat apps and social networks show for a shared link. */
export function sharedPage(locale: Locale, title: string, description: string): Pick<Metadata, "title" | "description" | "openGraph" | "twitter"> {
  const image = { url: `/share/cover-${locale}.jpg`, width: 1200, height: 630, alt: alt[locale] };
  return {
    title,
    description,
    openGraph: { title: `${title} | Hangul Sori`, description, type: "website", siteName: "Hangul Sori", locale: ogLocale[locale], images: [image] },
    twitter: { card: "summary_large_image", title: `${title} | Hangul Sori`, description, images: [image] },
  };
}

export function localeFrom(lang?: string): Locale {
  return lang === "en" ? "en" : lang === "ko" ? "ko" : "de";
}

export function languageAlternates(path: string, locale: Locale): Metadata["alternates"] {
  return {
    canonical: locale === "de" ? path : `${path}?lang=${locale}`,
    languages: { "de-DE": path, en: `${path}?lang=en`, ko: `${path}?lang=ko`, "x-default": path },
  };
}
