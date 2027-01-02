import type { Locale } from "../site";
import en from "./en.json";
import { markup } from "./markup";

const english: Record<string, string> = en;
const escape = (text: string) => text.replaceAll("&", "&amp;").replaceAll("<", "&lt;").replaceAll('"', "&quot;");

/** Writes one language into the markup on the server, so every locale page ships finished text. */
export function renderJourney(locale: Locale) {
  const text = markup.replace(
    /( data-ko="([^"]*)")([^>]*)>([^<]*)</g,
    (_match, _attribute, korean: string, rest: string, german: string) =>
      `${rest}>${locale === "ko" ? korean : locale === "en" ? escape(english[german] ?? german) : german}<`,
  );
  const labelled = locale !== "en" ? text : text.replace(
    / (alt|aria-label)="([^"]+)"/g,
    (_match, name: string, german: string) => ` ${name}="${escape(english[german] ?? german)}"`,
  );
  return labelled.replace(`<a href="/${locale}"`, `<a aria-current="page" href="/${locale}"`);
}
