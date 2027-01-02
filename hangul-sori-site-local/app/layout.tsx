import type { Metadata } from "next";
import "@fontsource/gowun-dodum/400.css";
import "pretendard/dist/web/variable/pretendardvariable-dynamic-subset.css";
import "./globals.css";
import "./journey/fonts.css";
import "./pages.css";
import { CookiebotConsentScripts } from "./cookiebot";
import { PrivacyConsentPanel } from "./privacy-consent-panel";
import { CulturalGlossaryProvider } from "./cultural-glossary";
import { AnalyticsPageViews } from "./analytics-page-views";

export const metadata: Metadata = {
  title: {
    default: "Hangul Sori | Learn Korean with a tiger and a magpie",
    template: "%s | Hangul Sori",
  },
  description: "Learn Hangul, pronunciation and everyday Korean with a tiger and a magpie.",
  metadataBase: new URL("https://www.hangul-sori.com"),
  openGraph: {
    title: "Hangul Sori",
    description: "Learn Hangul, pronunciation and everyday Korean with a tiger and a magpie.",
    type: "website",
    siteName: "Hangul Sori",
    images: [{ url: "/share/cover-en.jpg", width: 1200, height: 630, alt: "Taego the white tiger and Joy the magpie at the gate of a Korean house" }],
  },
  twitter: { card: "summary_large_image", images: ["/share/cover-en.jpg"] },
  other: {
    "theme-color": "#1f7a6b",
  },
  icons: { icon: "/icon-192.png", apple: "/hangul-sori-logo.png" },
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  const applicationJsonLd = {
    "@context": "https://schema.org",
    "@type": "SoftwareApplication",
    name: "Hangul Sori",
    operatingSystem: "Android, iOS",
    applicationCategory: "EducationalApplication",
    url: "https://www.hangul-sori.com/de",
    description: "Korean learning with Hangul, natural pronunciation, real-life dialogue, games and Gye learning circles.",
    offers: { "@type": "Offer", price: "0", priceCurrency: "EUR" },
  };
  return <html lang="de"><head>
    <CookiebotConsentScripts />
  </head><body><AnalyticsPageViews /><CulturalGlossaryProvider>{children}</CulturalGlossaryProvider><PrivacyConsentPanel /><script type="application/ld+json" dangerouslySetInnerHTML={{__html:JSON.stringify(applicationJsonLd)}}/></body></html>;
}
