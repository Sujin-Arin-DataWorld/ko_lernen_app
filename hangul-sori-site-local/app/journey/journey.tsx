"use client";

import { useEffect, useRef } from "react";
import type { Locale } from "../site";
import { startJourney } from "./start.js";

/** The markup belongs to start.js after mount; React never re-renders inside it. */
export function Journey({ html, locale }: { html: string; locale: Locale }) {
  const root = useRef<HTMLDivElement>(null);
  const started = useRef(false);
  useEffect(() => {
    if (!root.current || started.current) return;
    started.current = true;
    return startJourney(root.current, locale);
  }, [locale]);
  return <div ref={root} dangerouslySetInnerHTML={{ __html: html }}/>;
}
