/** Shows the first screen, and every section below it, only when its pictures and lettering are complete. */

const LONGEST_OPENING = 6000;
const LONGEST_SECTION = 5000;
const FONTS: [string, string][] = [
  ["500 18px Source", "Aa"], ["28px Inhalt", "Aa"], ["22px Lektion", "Aa"], ["28px Pfad", "Aa"], ["28px MaruB", "아"],
];

function pictures(elements: Element[]) {
  const found = new Set<string>();
  const read = (style: CSSStyleDeclaration) => {
    for (const value of [style.backgroundImage, style.borderImageSource])
      for (const match of value.matchAll(/url\("?([^")]+)"?\)/g)) found.add(match[1]);
  };
  for (const top of elements)
    for (const element of [top, ...top.querySelectorAll("*")]) {
      if (element.closest("[hidden]")) continue;
      if (element instanceof HTMLImageElement && element.getAttribute("src")) found.add(element.src);
      read(getComputedStyle(element));
      read(getComputedStyle(element, "::before"));
      read(getComputedStyle(element, "::after"));
    }
  return [...found];
}

const load = (source: string) => {
  const image = new Image();
  image.src = source;
  return image.decode().catch(() => {});
};
const within = (limit: number, work: Promise<unknown>[]) =>
  Promise.race([Promise.all(work), new Promise(resolve => setTimeout(resolve, limit))]);

export function openJourney(root: HTMLElement) {
  const curtain = document.getElementById("opening");
  const sections = [...root.querySelectorAll<HTMLElement>("section:not(#tor)")];
  sections.forEach(section => section.classList.add("wait"));

  const near = new IntersectionObserver(entries => {
    for (const { isIntersecting, target } of entries) {
      if (!isIntersecting) continue;
      near.unobserve(target);
      target.classList.add("near");
      void within(LONGEST_SECTION, pictures([target]).map(load)).then(() => target.classList.remove("wait"));
    }
  }, { rootMargin: "700px 0px" });

  const first = ["#bg", "header", "#tor", "nav"].flatMap(selector => [...root.querySelectorAll(selector)].slice(0, 1));
  const work = [
    ...pictures([...first, ...document.querySelectorAll(".privacy-consent-panel")]).map(load),
    ...FONTS.map(([font, text]) => document.fonts.load(font, text).catch(() => {})),
  ];
  let done = 0;
  work.forEach(task => void task.then(() => curtain?.style.setProperty("--p", String(++done / work.length))));
  void within(LONGEST_OPENING, work).then(() => {
    curtain?.style.setProperty("--p", "1");
    curtain?.classList.add("open");
    root.dispatchEvent(new Event("journey-open"));
    sections.forEach(section => near.observe(section));
  });
  return () => near.disconnect();
}
