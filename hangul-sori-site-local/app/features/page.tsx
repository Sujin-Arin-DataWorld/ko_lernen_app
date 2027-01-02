import type { Metadata } from "next";
import { LegalShell } from "../legal";

export const metadata: Metadata = { title: "Alle Funktionen", description: "Hangul, SRS-Wortschatz, Grammatik, Szenarien, Spiele, eigene Lernpakete und die wachsende Hanok-Welt im Überblick.", alternates: { canonical: "/features" } };

const groups = [
  ["i-laut", "Hangul lernen", "19 Konsonanten, 21 Vokale, Batchim, animierte Strichreihenfolge, Finger-Nachzeichnen und Erkennen, Schreiben sowie Hören."],
  ["seal", "Vokabeln A1 bis C2", "1.188 Wörter in 117 kleinen Packs, koreanische Aussprache, deutsche und englische Übersetzung, Karten und SM-2-Wiederholungsplan."],
  ["i-buch", "Eigene Wortlisten", "Wörter selbst ergänzen, Übersetzungen erstellen lassen, Fotos anhängen, CSV-Listen importieren und als Karten oder Quiz üben."],
  ["stand", "Grammatik", "176 Muster von den Grundlagen bis C2, verständliche Erklärungen, Audio und natürliche Beispielsätze für Alltag, Studium und öffentliche Diskussionen."],
  ["i-ton", "Szenarien", "Dialoge, Wortschatz, Mini-Quests und Kulturhinweise für Café, Markt, Hotel, U-Bahn, Taxi, Apotheke und weitere Alltagssituationen."],
  ["book", "책 한 컷", "Buchseite fotografieren, lokal zuschneiden und per On-Device-OCR erkennen. Auf Wunsch wird der extrahierte Text analysiert, übersetzt und als eigenes Lernpaket gespeichert."],
  ["j-wink", "Spiele", "Anlaut-Quiz, Hangul Wordle, 끝말잇기 Wortkette, Lückentexte, Hör- und Übersetzungsaufgaben mit unmittelbarem Feedback."],
  ["w-bell", "Hörmodus und Aussprache", "Szenario-Audio mit Untertiteln und Tempi, integrierte Aussprache sowie dynamische TTS-Ausgabe für unterstützte Texte."],
  ["i-haus", "Hanok und Fortschritt", "Stufenweiser Ausbau vom leeren Hof bis zum Jongga-Anwesen, Verzierungen, Streaks, Quests, Level, Belohnungen und saisonale Inhalte."],
  ["hopae", "Teilen, Sync und Gye", "Optionale Pack-Freigabe, Google- oder Apple-Verknüpfung für angebotene Backups sowie Lerngruppen ab 16 Jahren mit festen Reaktionen, Stickern und Moderation."],
  ["w-fish", "Erinnerungen und Feedback", "Optionale Lern-Erinnerungen, Push-Mitteilungen für unterstützte Community-Aktionen und freiwilliges strukturiertes Tester-Feedback."],
  ["box0", "Local-first und Kontrolle", "Lernstand und Fotos bleiben lokal maßgeblich. Analytics, Crashlytics und Benachrichtigungen sind getrennt wählbar. Konto, Backup und lokale Daten haben eigene Löschwege."],
];

export default function Features(){return <LegalShell art="j-sing" eyebrow="Produktübersicht" title="Alle Funktionen von Hangul Sori" intro="Die vollständige, nach aktuellem Projektstand belegte Funktionsübersicht. Die endgültige Store-Freigabe einzelner Online-Funktionen hängt vom signierten Release-Build und der produktiven Konfiguration ab."><div className="support-grid">{groups.map(([icon,name,text])=><article key={name}><img src={`/journey/a/${icon}.webp`} alt=""/><h3>{name}</h3><p>{text}</p></article>)}</div></LegalShell>}
