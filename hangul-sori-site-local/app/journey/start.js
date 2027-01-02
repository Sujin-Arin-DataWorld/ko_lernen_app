// The homepage journey: gate, characters, first syllable, friends, house, tone, dancheong, travel book.
import EN from "./en.json";
import VO from "./voices.json";

/** @param {HTMLElement} root @param {"de" | "en" | "ko"} lang */
export function startJourney(root, lang) {
  const esc = (t) => t.replace(/[&<>"]/g, (c) => `&#${c.charCodeAt(0)};`);
  const $ = (i) => document.getElementById(i),
    all = (s) => [...document.querySelectorAll(s)],
    calm = matchMedia("(prefers-reduced-motion:reduce)").matches;
  const KEY = "hangul-sori-journey-1";
  let S = { snd: true, who: null, name: "", st: {}, b: 0, sl: {}, op: 0 };
  try {
    S = { ...S, ...JSON.parse(localStorage.getItem(KEY) || "{}") };
  } catch {}
  S.lang = lang;
  const save = () => {
    try {
      localStorage.setItem(KEY, JSON.stringify(S));
    } catch {}
  };
  const E = (t) => (S.lang === "en" ? (EN[t] ?? t) : t),
    L = (a) => (S.lang === "ko" ? a[1] : S.lang === "en" ? (a[2] ?? E(a[0])) : a[0]);
  const T = ["heroP", "openB"].map((i) => [$(i), $(i).textContent]);
  let tt;
  const toast = (m, p) => {
    $("toast").replaceChildren(m);
    if (p) {
      const i = new Image();
      i.src = "/journey/a/" + p + ".webp";
      i.alt = "";
      $("toast").prepend(i);
    }
    $("toast").classList.add("on");
    clearTimeout(tt);
    tt = setTimeout(() => $("toast").classList.remove("on"), 3200);
  };
  // sound
  const fx = (n) => {
    if (!S.snd) return;
    const a = new Audio("/journey/a/" + n + ".mp3");
    a.volume = 0.5;
    a.play().catch(() => {});
  };
  let ac;
  const bell = (f, d = 1.6, v = 0.16, w = 0) => {
    if (!S.snd) return;
    try {
      ac = ac || new AudioContext();
      ac.resume();
      const t = ac.currentTime + w;
      [
        [1, 1],
        [2.76, 0.45],
        [5.4, 0.2],
      ].forEach(([m, a]) => {
        const o = ac.createOscillator(),
          g = ac.createGain();
        o.frequency.value = f * m;
        g.gain.setValueAtTime(0, t);
        g.gain.linearRampToValueAtTime(v * a, t + 0.006);
        g.gain.exponentialRampToValueAtTime(0.0001, t + d / m ** 0.5);
        o.connect(g).connect(ac.destination);
        o.start(t);
        o.stop(t + d);
      });
    } catch {}
  };
  const thud = () => {
    if (!S.snd) return;
    try {
      ac = ac || new AudioContext();
      ac.resume();
      const t = ac.currentTime,
        o = ac.createOscillator(),
        g = ac.createGain();
      o.frequency.setValueAtTime(150, t);
      o.frequency.exponentialRampToValueAtTime(48, t + 0.12);
      g.gain.setValueAtTime(0.5, t);
      g.gain.exponentialRampToValueAtTime(0.0001, t + 0.2);
      o.connect(g).connect(ac.destination);
      o.start(t);
      o.stop(t + 0.22);
    } catch {}
  };
  // brush lettering for names: bold script, slow green ink, dry bristle streaks
  const GREEN = ["#0a3d0b", "#17591a", "#b4d292"],
    GOLD = ["#e0ae4a", "#ffe9b0", "#fffbe8"];
  const ink = (t, z = 200, c = GREEN) => {
    const a = document.createElement("canvas"),
      x = a.getContext("2d"),
      F = `${z}px Courgette,CourgetteX,YeonSung,MaruB,serif`;
    x.font = F;
    const m = x.measureText(t),
      p = z * 0.09,
      l = m.actualBoundingBoxLeft + p,
      A = m.actualBoundingBoxAscent + p,
      B = m.actualBoundingBoxDescent + p;
    a.width = Math.ceil(l + m.actualBoundingBoxRight + p);
    a.height = Math.ceil(A + B);
    x.font = F;
    x.lineJoin = x.lineCap = "round";
    x.lineWidth = z * (/[가-힣]/.test(t) ? 0.022 : 0.062);
    x.fillStyle = x.strokeStyle = c[0];
    x.strokeText(t, l, A);
    x.fillText(t, l, A);
    x.globalCompositeOperation = "source-atop";
    let s = 7;
    for (const q of t) s = ((s * 31 + q.charCodeAt(0)) % 2147483646) + 1;
    const R = () => (s = (s * 16807) % 2147483647) / 2147483647,
      W = a.width,
      H = a.height;
    for (let i = 0; i < (W / z) * 9; i++) {
      const X = R() * W,
        Y = R() * H,
        g = x.createRadialGradient(X, Y, 0, X, Y, z * 0.3);
      g.addColorStop(0, c[1] + "99");
      g.addColorStop(1, c[1] + "00");
      x.fillStyle = g;
      x.fillRect(0, 0, W, H);
    }
    for (let i = 0; i < (W / z) * 420; i++) {
      const k = R(),
        Y = A * (0.2 + k ** 0.42 * 1.08),
        X = R() * W,
        n = z * (0.06 + R() * 0.2),
        low = Math.max(0, (Y - A * 0.55) / (A * 0.45));
      x.strokeStyle = c[2];
      x.globalAlpha = 0.02 + R() * 0.06 + low ** 1.5 * R() * 0.5;
      x.lineWidth = z * (0.002 + R() * 0.0055);
      x.beginPath();
      x.moveTo(X + n * 0.34, Y - n * 0.9);
      x.quadraticCurveTo(X + n * 0.12, Y - n * 0.1, X - n * 0.42, Y + n * 0.3);
      x.stroke();
    }
    x.globalAlpha = 1;
    return a;
  };
  const nameTo = (cv, t, sub, p = 1, c) => {
    const x = cv.getContext("2d"),
      W = cv.width,
      H = cv.height;
    x.clearRect(0, 0, W, H);
    if (!t) return 0;
    const a = ink(t, 200, c),
      b = sub && sub !== t ? ink(sub, 120, c) : null,
      h = b ? H * 0.68 : H * 0.94,
      k = Math.min((W * 0.98) / a.width, h / a.height),
      w = a.width * k,
      L = (W - w) / 2,
      hb = H * 0.3;
    x.save();
    x.beginPath();
    x.moveTo(0, 0);
    x.lineTo(L + w * p * 1.04, 0);
    x.lineTo(L + w * p * 1.04 - H * 0.2 * (p < 1), H);
    x.lineTo(0, H);
    x.clip();
    x.drawImage(a, L, (h - a.height * k) / 2, w, a.height * k);
    x.restore();
    if (b && p === 1) {
      const q = Math.min(hb / b.height, (W * 0.9) / b.width);
      x.drawImage(b, (W - b.width * q) / 2, H - b.height * q, b.width * q, b.height * q);
    }
    return (L + w * p) / W;
  };
  // Korean voice: only the app's own ElevenLabs recordings, never the voice of the device.
  const vo = new Audio(),
    vu = (t) => "/api/voice?v=2&t=" + encodeURIComponent(t),
    known = new Map();
  // phones only play sound later if the player was started once by a tap
  root.addEventListener(
    "pointerup",
    () => {
      vo.muted = true;
      vo.src = "/journey/a/correct.mp3";
      vo.play().catch(() => {});
    },
    { once: true, capture: true },
  );
  const has = (t) => {
    if (!(t in VO)) return Promise.resolve(false);
    if (!known.has(t))
      known.set(
        t,
        fetch(vu(t))
          .then((r) => r.ok)
          .catch(() => (known.delete(t), false)),
      );
    return known.get(t);
  };
  // a listen button only appears when its recording exists
  const hearable = (btn, t) => {
    btn.hidden = true;
    btn.dataset.for = t;
    has(t).then((ok) => {
      if (btn.dataset.for === t) btn.hidden = !ok;
    });
  };
  let vj = 0;
  const hush = () => {
    vj++;
    vo.pause();
    all(".hear.on").forEach((b) => b.classList.remove("on"));
  };
  const say = (t, btn) => {
    if (!S.snd) {
      if (btn)
        toast(
          L(["Der Ton ist aus. Oben kannst du ihn einschalten.", "소리가 꺼져 있어요. 위에서 켤 수 있어요."]),
        );
      return;
    }
    hush();
    const j = vj;
    has(t).then((ok) => {
      if (!ok || j !== vj) return;
      const off = () => btn?.classList.remove("on");
      btn?.classList.add("on");
      vo.onended = vo.onerror = off;
      vo.muted = false;
      vo.src = vu(t);
      vo.play().catch(off);
    });
  };
  root.addEventListener("click", (e) => {
    const b = e.target.closest("[data-say]");
    if (b) say(b.dataset.say, b);
  });
  // stamps
  const ST = [
    ["tor", "문", "Tor", "대문"],
    ["figur", "나", "Figur", "여행자"],
    ["laut", "아", "Erster Laut", "첫 소리"],
    ["freunde", "벗", "Freunde", "친구들"],
    ["haus", "집", "Haus", "집짓기"],
    ["ton", "말", "Tonfall", "말투"],
  ];
  const NV = [
      ["tor", "i-tor"],
      ["figur", "hopae"],
      ["laut", "i-laut"],
      ["freunde", "b-dokkaebi"],
      ["haus", "i-haus"],
      ["ton", "i-ton"],
      ["atelier", "i-atelier"],
      ["pass", "i-buch"],
    ],
    NT = [...ST.map((s) => [s[2], s[3]]), ["Atelier", "아틀리에"], ["Reisebuch", "여행책"]];
  $("nav").innerHTML = NV.map(
    (v) => `<a href="#${v[0]}"><img src="/journey/a/${v[1]}.webp" alt=""></a>`,
  ).join("");
  const io = new IntersectionObserver(
    (es) =>
      es.forEach((e) => {
        if (e.isIntersecting)
          NV.forEach((v, i) => $("nav").children[i].classList.toggle("on", v[0] === e.target.id));
      }),
    { rootMargin: "-45% 0px -50%" },
  );
  NV.forEach((v) => io.observe($(v[0])));
  const stamp = (k) => {
    if (S.st[k]) return;
    S.st[k] = 1;
    save();
    pass();
    const x = ST.find((s) => s[0] === k);
    toast(
      L([
        `Ein Siegel wartet in deinem Buch: ${x[2]}`,
        `여행책에 찍을 도장이 생겼어요: ${x[3]}`,
        `A seal is waiting in your book: ${E(x[2])}`,
      ]),
      "j-fly",
    );
    if (inB) seals();
  };
  const pct = () => {
    const n = ST.filter((s) => S.sl[s[0]]).length;
    $("pct").textContent =
      n === 6
        ? L(["Dein Buch ist voll.", "책이 가득 찼어요."])
        : L([`${n} von 6 Siegeln`, `도장 여섯 개 중 ${n}개`, `${n} of 6 seals`]);
  };
  const pass = () => {
    NV.forEach((v, i) => $("nav").children[i].classList.toggle("y", !!S.st[v[0]] || i > 5));
    $("sts").innerHTML = ST.map(
      (s, i) =>
        `<a href="#${s[0]}" class="c${i}${S.sl[s[0]] ? " y" : ""}"><img src="/journey/a/${NV[i][1]}.webp" alt=""><span>${L([s[2], s[3]])}</span><b class="sl" lang="ko">${s[1]}</b></a>`,
    ).join("");
    pct();
    chest();

    const pn = S.name.trim();
    nameTo($("pnm"), pn, ko());
    $("pnm").setAttribute("aria-label", pn);
    $("pnm").hidden = !pn;
    $("pnl").hidden = !!pn;
    $("pim").hidden = !S.who;
    $("pim").src = "/journey/a/p-" + (S.who || "magnolia") + ".webp";
    $("pim").style.visibility = S.who ? "" : "hidden";
  };
  let dtxt = () => {};
  let inB = 0,
    sb = 0;
  const wait = (t) => new Promise((f) => setTimeout(f, t));
  const seals = async () => {
    if (sb) return;
    sb = 1;
    for (const [i, x] of ST.entries()) {
      if (!S.st[x[0]] || S.sl[x[0]]) continue;
      const e = $("seal");
      if (!calm) {
        await wait(250);
        e.style.left = (i % 2 ? 61 : 15) + "%";
        e.style.top = [-2, 20.5, 43][i >> 1] + "%";
        e.animate(
          [
            { opacity: 0, transform: "translate(70%,-90%) rotate(18deg) scale(1.5)" },
            { opacity: 1, transform: "translate(26%,-34%) rotate(8deg) scale(1.25)", offset: 0.45 },
            { opacity: 1, transform: "translate(20%,8%) scale(.96)", offset: 0.62 },
            { opacity: 1, transform: "translate(20%,8%) scale(.96)", offset: 0.74 },
            { opacity: 0, transform: "translate(80%,-70%) rotate(16deg) scale(1.4)" },
          ],
          { duration: 1050, easing: "ease-in-out" },
        );
        await wait(650);
      }
      if (!S.st[x[0]]) break;
      S.sl[x[0]] = 1;
      save();
      $("sts").children[i].classList.add("y");
      thud();
      pct();
      if (!calm) {
        document
          .querySelector(".leaf")
          .animate([{ transform: "none" }, { transform: "translateY(4px)" }, { transform: "none" }], 160);
        await wait(480);
      }
    }
    sb = 0;
    chest();
  };
  new IntersectionObserver(
    (e) => {
      inB = e.at(-1).isIntersecting;
      if (inB) seals();
    },
    { threshold: 0.35 },
  ).observe($("sts").parentElement);
  // treasure chest
  const copy = () => {
    const x = $("s1").getContext("2d");
    x.clearRect(0, 0, 576, 720);
    x.drawImage($("cv"), 0, 0, 576, 720);
    nameTo($("s2"), S.name.trim(), ko());
    document.querySelector(".rs").classList.toggle("nn", A.t === "name");
  };
  const chest = () => {
    const n = ST.filter((s) => S.sl[s[0]]).length,
      f = n === 6,
      o = f && S.op,
      m = ST.find((s) => !S.st[s[0]]);
    $("bx").classList.toggle("rdy", f && !o);
    $("bx").classList.toggle("op", !!o);
    if (o) copy();
    $("th").textContent = o ? L(["Bekommen!", "받았어요!"]) : L(["Deine Schatztruhe", "나의 보물함"]);
    $("tp2").textContent = o
      ? S.name.trim()
        ? L([
            "Dein Dancheong als Rollbild, mit deinem Namen.",
            "내 단청이 족자가 되었어요. 이름도 적혀 있어요.",
          ])
        : L([
            "Dein Dancheong als Rollbild. Trag oben deinen Namen ein, dann steht er darauf.",
            "내 단청이 족자가 되었어요. 이름을 쓰면 여기에도 적혀요.",
          ])
      : f
        ? L(["Alle sechs Siegel sind da. Mach sie auf.", "도장 여섯 개를 모두 모았어요. 열어 보세요."])
        : L([
            n === 5 ? "Noch ein Siegel, dann geht sie auf." : `Noch ${6 - n} Siegel, dann geht sie auf.`,
            `도장 ${6 - n}개를 더 모으면 열려요.`,
            n === 5 ? "One more seal and it opens." : `${6 - n} more seals and it opens.`,
          ]);
    $("tb2").hidden = !f;
    $("tb2").textContent = o ? L(["Wieder schließen", "다시 닫기"]) : L(["Truhe öffnen", "보물함 열기"]);
    $("ta").hidden = f || !m;
    if (m) {
      $("ta").href = "#" + m[0];
      $("ta").textContent = L(["Weiter: " + m[2], "다음: " + m[3], "Next: " + E(m[2])]);
    }
  };
  const tog = () => {
    if (ST.some((s) => !S.sl[s[0]])) return;
    S.op = S.op ? 0 : 1;
    save();
    chest();
    if (S.op) {
      thud();
      [659, 784, 988, 1319].forEach((f, i) => bell(f, 1.8, 0.1, 0.35 + i * 0.13));
      setTimeout(() => fx("levelup"), 700);
    }
  };
  $("tb2").onclick = $("bx").onclick = tog;
  // names: reading aids, sample list
  const N = {
    anna: "안나",
    lena: "레나",
    lea: "레아",
    mia: "미아",
    emma: "엠마",
    laura: "라우라",
    julia: "율리아",
    sarah: "자라",
    sara: "자라",
    marie: "마리",
    maria: "마리아",
    sophie: "조피",
    lisa: "리자",
    hannah: "하나",
    hanna: "하나",
    nina: "니나",
    lukas: "루카스",
    leon: "레온",
    paul: "파울",
    felix: "펠릭스",
    jonas: "요나스",
    max: "막스",
    tim: "팀",
    ben: "벤",
    finn: "핀",
    noah: "노아",
    elias: "엘리아스",
    daniel: "다니엘",
    david: "다비트",
    thomas: "토마스",
    christian: "크리스티안",
    maya: "마야",
    maja: "마야",
    mina: "미나",
    andrea: "안드레아",
    sujin: "수진",
    jin: "진",
  };
  const NE = {
    james: "제임스",
    emily: "에밀리",
    john: "존",
    michael: "마이클",
    olivia: "올리비아",
    sophia: "소피아",
    william: "윌리엄",
    jessica: "제시카",
    grace: "그레이스",
    kate: "케이트",
    daniel: "대니얼",
    david: "데이비드",
    anna: "애나",
    julia: "줄리아",
    thomas: "토머스",
    sarah: "세라",
    sara: "세라",
    paul: "폴",
    max: "맥스",
    laura: "로라",
    lisa: "리사",
    sophie: "소피",
    chris: "크리스",
    alex: "알렉스",
    emma: "에마",
    noah: "노아",
    ben: "벤",
    tim: "팀",
    mia: "미아",
    lucy: "루시",
    jack: "잭",
    henry: "헨리",
    alice: "앨리스",
    peter: "피터",
    mark: "마크",
    ryan: "라이언",
    kevin: "케빈",
    rachel: "레이철",
    maria: "마리아",
    hannah: "해나",
  };
  const ko = () =>
    /^[가-힣 ]+$/.test(S.name.trim())
      ? S.name.trim()
      : (S.lang === "en" && NE[S.name.trim().toLowerCase()]) || N[S.name.trim().toLowerCase()] || "";
  let pn0 = "",
    pj = 0;
  const plate = (n, k) => {
    const j = ++pj,
      o = pn0,
      c = $("plc");
    pn0 = n;
    const B = $("pbr");
    if (n === o || !n || calm || (!n.startsWith(o) && n.length < o.length)) {
      nameTo(c, n, k);
      B.style.opacity = 0;
      return;
    }
    const m = document.createElement("canvas").getContext("2d");
    m.font = "200px Courgette,CourgetteX,YeonSung,MaruB,serif";
    const f = n.startsWith(o) ? m.measureText(o).width / m.measureText(n).width : 0,
      t0 = performance.now(),
      d = 260 + 420 * (1 - f);
    const go = (t) => {
      if (j !== pj) return;
      const q = Math.max(0, Math.min(1, (t - t0) / d)),
        p = f + (1 - f) * q,
        x = nameTo(c, n, k, p);
      B.style.opacity = q < 1 ? 1 : 0;
      B.style.left = 17 + 75 * x + "%";
      B.style.transform = `translate(-50%,${Math.sin(q * 9) * 14}px) rotate(20deg)`;
      if (q < 1) requestAnimationFrame(go);
    };
    go(t0);
  };
  const nm = () => {
    const k = ko(),
      n = S.name.trim();
    $("plate").textContent = L(["Name", "이름"]);
    $("plate").lang = S.lang;
    $("plate").hidden = !!n;
    $("plc").hidden = !n;
    $("plc").setAttribute("aria-label", n);
    plate(n, k);
    if (n) A.t = "name";
    else if (A.t === "name") A.t = "사랑";
    ctl();
    $("nmh").textContent = !n
      ? L(["Probier Lena, Paul, Julia oder Jonas.", "Lena, Paul, Julia, Jonas를 써 보세요."])
      : k
        ? L([
            `So wird „${n}“ auf Koreanisch geschrieben: ${k}`,
            `한글 표기: ${k}`,
            `In Korean, “${n}” is written ${k}.`,
          ])
        : L([
            "Dieser Name fehlt noch in der geprüften Liste. Wir raten lieber nicht.",
            "아직 확인된 목록에 없는 이름이에요. 틀리게 추측하지 않을게요.",
          ]);
    pass();
    draw();
  };
  $("nm").value = S.name;
  $("nm").addEventListener("input", (e) => {
    S.name = e.target.value;
    save();
    nm();
  });
  // gate
  const stops = [];
  const vid = $("vid");
  let opened = false;
  const enter = () => {
    $("heroP").textContent = L([
      "Nur das Tor steht. Dahinter warten Steine, Gras und ein altes Buch.",
      "대문만 서 있어요. 안쪽에는 돌과 풀, 그리고 낡은 책이 기다려요.",
    ]);
    $("openB").textContent = L(["Hineingehen", "안으로 들어가기"]);
    stamp("tor");
  };
  // Nobody comes in? Dokkaebi pretends not to mind.
  {
    const ko = document.querySelector("#gateBub .ko"),
      tr = ko.nextElementSibling,
      lines = [
        ["…안 들어오고 뭐 해?", "…Kommst du nicht rein?"],
        ["기, 기다린 거 아니다!", "I-ich hab nicht gewartet!"],
        [ko.textContent.slice(1, -1), "Mach, was du willst. Das Tor ist ja offen."],
      ];
    let n = 0;
    const calls = setInterval(() => {
      if (document.hidden || opened || !$("opening").classList.contains("open")) return;
      if (scrollY > innerHeight * 0.6) return;
      const [k, d] = lines[n++ % lines.length];
      ko.textContent = `“${k}”`;
      if (S.lang !== "ko") tr.textContent = S.lang === "en" ? `“${E(d)}”` : `„${d}“`;
      $("gateBub").classList.remove("calls");
      void $("gateBub").offsetWidth;
      $("gateBub").classList.add("calls");
    }, 9000);
    stops.push(() => clearInterval(calls));
  }
  const openGate = () => {
    if (opened) {
      $("figur").scrollIntoView();
      return;
    }
    opened = true;
    $("tor").classList.add("open");
    $("gateBub").style.display = "none";
    if (calm) {
      document.querySelector("#gate .g").src = "/journey/a/yard.webp";
      enter();
      return;
    }
    vid.hidden = false;
    vid.muted = !S.snd;
    vid.onended = enter;
    vid.play().catch(() => {
      document.querySelector("#gate .g").src = "/journey/a/yard.webp";
      vid.hidden = true;
      enter();
    });
  };
  $("gate").onclick = $("openB").onclick = openGate;
  // travellers
  const W = [
    ["magnolia", "Cremefarbene Jacke, weinroter Rock"],
    ["willow", "Helle Jacke, grüner Rock"],
    ["river", "Hellblaue Jacke, violetter Rock"],
    ["azalea", "Korallenrote Jacke, rosa Rock"],
    ["persimmon", "Ockerfarbene Jacke, rostroter Rock"],
    ["plum-blossom", "Fliederfarbene Jacke, violetter Rock"],
    ["pine", "Dunkelgrüner Mantel"],
    ["midnight", "Dunkelblauer Mantel"],
    ["maple", "Rostroter Mantel"],
    ["harvest", "Ockerfarbene Weste, blaue Jacke"],
    ["reed", "Sandfarbener Mantel"],
    ["moonrise", "Pflaumenfarbener Mantel, schwarzer Hut"],
  ];
  let grp = S.who && W.findIndex((w) => w[0] === S.who) > 5 ? 1 : 0;
  const board = () => {
    $("gt").innerHTML = [
      ["Frauen", "여자"],
      ["Männer", "남자"],
    ]
      .map((n, i) => `<button data-g="${i}" aria-pressed="${i === grp}">${L(n)}</button>`)
      .join("");
    $("faces").innerHTML = W.slice(grp * 6, grp * 6 + 6)
      .map(
        (w, i) =>
          `<button class="k${i}" data-w="${w[0]}" aria-pressed="${w[0] === S.who}" aria-label="${E(w[1])}"><img src="/journey/a/p-${w[0]}.webp" alt=""></button>`,
      )
      .join("");
  };
  $("gt").onclick = (e) => {
    const b = e.target.closest("button");
    if (!b) return;
    grp = +b.dataset.g;
    board();
    $("gt").children[grp].focus({ preventScroll: true });
  };
  board();
  const who = (w, user) => {
    all("#faces button").forEach((b) => b.setAttribute("aria-pressed", b.dataset.w === w));
    const v = w || "pine";
    $("fig").style.visibility = $("shd").style.visibility = $("hand").style.visibility = w ? "" : "hidden";
    $("fig").src = "/journey/a/f-" + v + ".webp";
    $("fig").classList.remove("in2");
    void $("fig").offsetWidth;
    $("fig").classList.add("in2");
    $("hand").src = "/journey/a/h-" + v + ".webp";
    if (user) {
      S.who = w;
      save();
      stamp("figur");
    }
    pass();
  };
  $("faces").onclick = (e) => {
    const b = e.target.closest("button");
    if (b) who(b.dataset.w, 1);
  };
  // book
  const bk = $("bk"),
    put = {};
  const place = (p) => {
    const s = p.dataset.s;
    if (put[s]) return;
    put[s] = 1;
    p.style.left = s === "l" ? "23%" : "56%";
    p.style.top = "29.5%";
    p.classList.remove("hint");
    fx("correct");
    if (put.l && put.r)
      setTimeout(() => {
        bk.classList.add("done");
        $("lg").classList.add("awake");
        write(1450, 1, () => {
          say("아");
          stamp("laut");
        });
      }, 520);
  };
  const home = (p) => {
    p.style.left = "";
    p.style.top = "";
  };
  all(".pc").forEach((p) => {
    let d = null;
    p.addEventListener("pointerdown", (e) => {
      if (put[p.dataset.s]) return;
      d = { x: e.clientX, y: e.clientY, m: 0 };
      p.setPointerCapture(e.pointerId);
    });
    p.addEventListener("pointermove", (e) => {
      if (!d) return;
      if (Math.hypot(e.clientX - d.x, e.clientY - d.y) > 6) d.m = 1;
      if (!d.m) return;
      p.classList.add("drag");
      const r = bk.getBoundingClientRect(),
        h = p.offsetWidth / 2;
      p.style.left = Math.max(0, Math.min(r.width - 2 * h, e.clientX - r.left - h)) + "px";
      p.style.top = Math.max(0, Math.min(r.height - 2 * h, e.clientY - r.top - h)) + "px";
    });
    p.addEventListener("pointerup", () => {
      if (!d) return;
      p.classList.remove("drag");
      if (d.m) {
        if (p.offsetTop < bk.clientHeight * 0.62) place(p);
        else home(p);
      } else place(p);
      d = null;
    });
    p.addEventListener("pointercancel", () => {
      d = null;
      p.classList.remove("drag");
      home(p);
    });
    p.addEventListener("click", (e) => {
      if (e.detail === 0) place(p);
    });
  });
  bk.addEventListener("pointermove", (e) => {
    if (bk.classList.contains("done") || calm) return;
    const r = bk.getBoundingClientRect();
    $("hand").style.transform =
      `translate(${((e.clientX - r.left) / r.width) * 26}%,${((e.clientY - r.top) / r.height - 1) * 22}%)`;
  });
  $("again").onclick = () => {
    wj++;
    $("br").style.opacity = $("bs").style.opacity = 0;
    bk.classList.remove("wrote");
    ci = vi = 0;
    syl();
    delete put.l;
    delete put.r;
    bk.classList.remove("done");
    $("lg").classList.remove("awake");
    $("hand").style.transform = "";
    all(".pc").forEach((p) => {
      home(p);
      p.classList.add("hint");
    });
  };
  // brush: writes each block in real stroke order, the ink follows the tip
  // BP = per block, per stroke: ink width, then the centre line x,y,x,y… measured in the lettering font
  const BP = {
    아: [
      [
        159, 310, 270, 270, 273, 231, 284, 195, 303, 165, 327, 142, 357, 125, 390, 116, 425, 113, 460, 116,
        495, 125, 530, 142, 563, 165, 593, 195, 617, 231, 636, 270, 647, 310, 651, 351, 647, 389, 636, 425,
        617, 455, 593, 478, 563, 494, 530, 504, 495, 507, 460, 504, 425, 494, 390, 478, 357, 455, 327, 425,
        302, 389, 284, 351, 273, 310, 270,
      ],
      [
        166, 632, 88, 723, 138, 740, 193, 740, 246, 740, 298, 739, 350, 739, 402, 739, 454, 739, 506, 739,
        558, 739, 610, 739, 661, 739, 713, 739, 766, 739, 818, 738, 869, 736, 921, 733, 973, 729, 1033,
      ],
      [140, 693, 494, 752, 494, 805, 493, 859, 485, 912, 480, 969, 486],
    ],
    어: [
      [
        159, 337, 270, 295, 272, 255, 283, 218, 300, 186, 326, 162, 356, 146, 390, 136, 424, 133, 460, 136,
        495, 145, 529, 162, 563, 186, 593, 217, 619, 254, 637, 295, 648, 337, 650, 379, 645, 418, 633, 453,
        612, 481, 586, 502, 556, 517, 524, 524, 492, 528, 460, 525, 427, 516, 395, 502, 363, 481, 333, 452,
        307, 417, 288, 378, 275, 337, 270,
      ],
      [118, 470, 452, 523, 452, 574, 447, 628, 440, 689, 440],
      [
        166, 687, 88, 778, 138, 795, 193, 794, 246, 794, 298, 794, 350, 794, 401, 794, 454, 794, 506, 794,
        558, 794, 610, 794, 661, 794, 713, 793, 766, 793, 818, 793, 870, 791, 921, 788, 973, 784, 1033,
      ],
    ],
    오: [
      [
        158, 500, 190, 457, 193, 418, 203, 384, 219, 334, 260, 309, 296, 295, 336, 292, 412, 338, 504, 386,
        543, 441, 564, 499, 571, 558, 564, 612, 543, 662, 505, 708, 412, 705, 336, 690, 296, 665, 259, 615,
        219, 581, 203, 542, 193, 500, 190,
      ],
      [162, 504, 590, 504, 660, 504, 731],
      [
        137, 60, 818, 115, 832, 166, 844, 217, 844, 269, 840, 320, 839, 372, 839, 423, 839, 474, 839, 526,
        839, 577, 839, 628, 839, 680, 839, 731, 840, 783, 836, 834, 829, 885, 832, 945, 840,
      ],
    ],
    우: [
      [
        158, 500, 164, 461, 167, 423, 177, 389, 193, 337, 241, 312, 300, 312, 360, 337, 419, 389, 467, 423,
        483, 461, 493, 500, 496, 539, 493, 577, 483, 611, 467, 663, 419, 688, 360, 688, 300, 663, 241, 611,
        193, 577, 177, 539, 167, 500, 164,
      ],
      [
        137, 60, 633, 115, 647, 166, 658, 217, 659, 269, 655, 320, 654, 372, 654, 423, 654, 474, 654, 526,
        654, 577, 654, 628, 654, 680, 654, 731, 655, 783, 651, 834, 644, 885, 647, 944, 655,
      ],
      [166, 509, 627, 508, 735, 508, 785, 507, 835, 507, 886, 505, 936, 503, 986, 502, 1036],
    ],
    이: [
      [
        159, 340, 270, 300, 273, 261, 284, 225, 303, 195, 327, 172, 357, 155, 390, 146, 425, 143, 460, 146,
        495, 155, 530, 172, 563, 195, 593, 225, 617, 261, 636, 300, 647, 340, 651, 381, 647, 419, 636, 455,
        617, 485, 593, 508, 563, 524, 530, 534, 495, 537, 460, 534, 425, 524, 390, 508, 357, 485, 327, 455,
        302, 419, 284, 381, 273, 340, 270,
      ],
      [
        166, 677, 88, 768, 138, 786, 193, 784, 246, 784, 298, 784, 350, 784, 401, 784, 454, 784, 506, 784,
        558, 784, 610, 784, 662, 783, 714, 783, 766, 783, 818, 783, 870, 781, 922, 778, 974, 774, 1033,
      ],
    ],
    가: [
      [
        167, 65, 248, 116, 253, 167, 266, 219, 266, 271, 263, 322, 264, 374, 264, 425, 265, 477, 270, 490,
        293, 471, 344, 449, 395, 423, 445, 404, 475, 377, 517, 348, 557, 316, 596, 287, 627, 255, 659, 215,
        692, 173, 723, 130, 750, 64, 783,
      ],
      [
        166, 632, 88, 723, 138, 740, 193, 740, 246, 740, 298, 739, 350, 739, 402, 739, 454, 739, 506, 739,
        558, 739, 610, 739, 661, 739, 713, 739, 766, 739, 818, 738, 869, 736, 921, 733, 973, 729, 1033,
      ],
      [140, 693, 494, 752, 494, 805, 493, 859, 485, 912, 480, 969, 486],
    ],
    거: [
      [
        164, 85, 246, 138, 253, 190, 266, 242, 266, 295, 264, 347, 264, 399, 264, 452, 266, 504, 273, 512,
        291, 492, 342, 470, 393, 443, 442, 427, 471, 399, 513, 370, 554, 338, 593, 311, 624, 278, 656, 238,
        690, 196, 722, 151, 749, 84, 784,
      ],
      [123, 413, 425, 521, 464, 575, 483, 628, 480, 686, 480],
      [
        166, 687, 88, 778, 138, 795, 193, 794, 246, 794, 298, 794, 350, 794, 402, 794, 454, 794, 506, 794,
        558, 794, 610, 794, 661, 794, 713, 793, 766, 793, 818, 793, 870, 791, 921, 788, 973, 784, 1033,
      ],
    ],
    고: [
      [
        170, 184, 208, 255, 225, 306, 232, 358, 227, 410, 226, 462, 226, 514, 226, 566, 226, 618, 226, 670,
        226, 722, 224, 774, 221, 773, 274, 768, 326, 761, 378, 752, 430, 742, 481, 731, 533, 718, 584, 702,
        636, 690, 670,
      ],
      [163, 362, 493, 449, 540, 454, 595, 453, 648, 453, 700, 453, 730],
      [
        137, 60, 818, 115, 832, 166, 844, 217, 844, 269, 840, 320, 839, 372, 839, 423, 839, 474, 839, 526,
        839, 577, 839, 628, 839, 680, 839, 731, 840, 783, 836, 834, 829, 885, 832, 945, 840,
      ],
    ],
    구: [
      [
        175, 90, 176, 142, 176, 194, 184, 245, 197, 297, 201, 348, 197, 400, 196, 451, 196, 503, 196, 554,
        196, 606, 196, 657, 194, 718, 196, 746, 206, 752, 240, 751, 282, 742, 334, 732, 386, 716, 443, 709,
        467,
      ],
      [
        138, 60, 563, 115, 577, 166, 588, 217, 589, 269, 585, 320, 584, 372, 584, 423, 584, 474, 584, 526,
        584, 577, 584, 630, 587, 684, 573, 723, 583, 783, 581, 834, 574, 885, 577, 944, 585,
      ],
      [164, 492, 625, 493, 735, 493, 785, 492, 835, 491, 886, 489, 936, 488, 986, 487, 1036],
    ],
    기: [
      [
        167, 95, 248, 146, 253, 197, 266, 249, 266, 301, 263, 352, 264, 404, 264, 455, 265, 507, 270, 520,
        293, 501, 344, 479, 395, 453, 445, 434, 475, 407, 517, 378, 557, 346, 596, 317, 627, 285, 659, 245,
        692, 203, 723, 160, 750, 94, 783,
      ],
      [
        166, 677, 88, 768, 138, 786, 193, 784, 246, 784, 298, 784, 350, 784, 401, 784, 454, 784, 506, 784,
        558, 784, 610, 784, 662, 783, 714, 783, 766, 783, 818, 783, 870, 781, 922, 778, 974, 774, 1033,
      ],
    ],
    나: [
      [
        166, 181, 235, 183, 286, 187, 337, 187, 388, 187, 439, 187, 491, 188, 542, 188, 593, 184, 644, 161,
        645, 212, 674, 266, 698, 320, 691, 373, 685, 425, 677, 477, 668, 530, 658, 611, 638,
      ],
      [
        166, 632, 88, 723, 138, 740, 193, 740, 246, 740, 298, 739, 350, 739, 402, 739, 454, 739, 506, 739,
        558, 739, 610, 739, 661, 739, 713, 739, 766, 739, 818, 738, 869, 736, 921, 733, 973, 729, 1033,
      ],
      [140, 693, 494, 752, 494, 805, 493, 859, 485, 912, 480, 969, 486],
    ],
    너: [
      [
        166, 109, 244, 201, 233, 203, 287, 207, 340, 207, 392, 207, 444, 207, 496, 207, 549, 208, 601, 205,
        653, 182, 654, 231, 683, 282, 708, 334, 701, 385, 693, 435, 684, 485, 673, 536, 660, 586, 645, 622,
        633,
      ],
      [128, 466, 398, 560, 395, 650, 393, 684, 393],
      [
        166, 687, 88, 778, 138, 795, 193, 794, 246, 794, 298, 794, 350, 794, 402, 794, 454, 794, 506, 794,
        558, 794, 610, 794, 661, 794, 713, 793, 766, 793, 818, 793, 870, 791, 921, 788, 973, 784, 1033,
      ],
    ],
    노: [
      [
        177, 175, 196, 260, 240, 270, 299, 270, 353, 268, 415, 262, 415, 266, 470, 288, 512, 351, 528, 408,
        529, 462, 530, 515, 531, 567, 531, 673, 528, 786, 517,
      ],
      [164, 506, 491, 506, 544, 505, 596, 505, 648, 504, 700, 504, 730],
      [
        137, 60, 818, 115, 832, 166, 844, 217, 844, 269, 840, 320, 839, 372, 839, 423, 839, 474, 839, 526,
        839, 577, 839, 628, 839, 680, 839, 731, 840, 783, 836, 834, 829, 885, 832, 945, 840,
      ],
    ],
    누: [
      [
        168, 185, 155, 269, 199, 279, 253, 278, 304, 279, 354, 275, 407, 266, 409, 316, 427, 369, 443, 423,
        442, 476, 442, 529, 442, 582, 442, 634, 441, 687, 437, 740, 433, 815, 438,
      ],
      [
        137, 60, 613, 115, 627, 166, 639, 217, 639, 269, 635, 320, 634, 372, 634, 423, 634, 474, 634, 526,
        634, 577, 634, 628, 634, 680, 634, 731, 634, 783, 631, 834, 624, 885, 627, 945, 634,
      ],
      [166, 509, 609, 508, 721, 508, 774, 507, 826, 507, 879, 505, 931, 503, 983, 502, 1036],
    ],
    니: [
      [
        166, 211, 235, 213, 286, 217, 337, 217, 388, 217, 439, 218, 491, 218, 542, 218, 593, 215, 644, 193,
        645, 241, 674, 294, 698, 346, 691, 397, 685, 448, 678, 499, 670, 550, 661, 601, 649, 655, 638,
      ],
      [
        166, 677, 88, 768, 138, 786, 193, 784, 246, 784, 298, 784, 350, 784, 401, 784, 454, 784, 506, 784,
        558, 784, 610, 784, 662, 783, 714, 783, 766, 783, 818, 783, 870, 781, 922, 778, 974, 774, 1033,
      ],
    ],
    마: [
      [
        169, 152, 235, 152, 294, 153, 346, 155, 398, 157, 451, 159, 503, 161, 556, 163, 608, 165, 660, 168,
        729,
      ],
      [
        170, 60, 263, 151, 263, 203, 263, 255, 263, 306, 263, 358, 263, 410, 262, 462, 261, 509, 266, 501,
        315, 498, 368, 496, 421, 494, 474, 491, 527, 488, 580, 482, 633, 482, 686, 482, 713,
      ],
      [112, 100, 660, 151, 660, 203, 660, 255, 660, 306, 660, 358, 660, 410, 660, 462, 660, 553, 660],
      [
        166, 632, 88, 723, 138, 740, 193, 740, 246, 740, 298, 739, 350, 739, 402, 739, 454, 739, 506, 739,
        558, 739, 610, 739, 661, 739, 713, 739, 766, 739, 818, 738, 869, 736, 921, 733, 973, 729, 1033,
      ],
      [140, 693, 494, 752, 494, 805, 493, 859, 485, 912, 480, 969, 486],
    ],
    머: [
      [
        169, 172, 235, 172, 293, 173, 346, 175, 398, 177, 450, 179, 503, 181, 555, 183, 607, 186, 660, 189,
        728,
      ],
      [
        173, 79, 263, 173, 263, 226, 263, 279, 263, 332, 263, 384, 263, 437, 264, 488, 276, 523, 276, 519,
        315, 518, 368, 516, 421, 513, 474, 511, 527, 508, 580, 502, 632, 502, 685, 502, 712,
      ],
      [112, 121, 660, 173, 660, 226, 660, 279, 660, 332, 660, 384, 660, 437, 660, 490, 660, 574, 660],
      [118, 470, 432, 523, 432, 575, 435, 628, 442, 689, 442],
      [
        166, 687, 88, 778, 138, 795, 193, 794, 246, 794, 298, 795, 350, 793, 402, 793, 453, 794, 505, 794,
        558, 794, 610, 794, 661, 794, 713, 793, 766, 793, 818, 793, 870, 791, 921, 788, 973, 784, 1033,
      ],
    ],
    모: [
      [165, 271, 183, 271, 233, 275, 284, 277, 335, 279, 386, 281, 437, 283, 522],
      [
        169, 186, 219, 285, 219, 336, 219, 388, 219, 439, 219, 490, 219, 542, 219, 593, 219, 644, 216, 694,
        215, 712, 220, 720, 275, 715, 329, 712, 382, 709, 436, 703, 522,
      ],
      [
        141, 215, 545, 300, 549, 388, 549, 439, 549, 490, 556, 541, 553, 593, 549, 644, 549, 695, 549, 763,
        549,
      ],
      [163, 506, 491, 506, 544, 505, 596, 504, 648, 504, 700, 504, 730],
      [
        137, 60, 818, 115, 832, 166, 844, 217, 844, 269, 840, 320, 839, 372, 839, 423, 839, 474, 839, 526,
        839, 577, 839, 628, 839, 680, 839, 731, 840, 783, 836, 834, 829, 885, 832, 945, 840,
      ],
    ],
    무: [
      [168, 276, 157, 276, 210, 280, 262, 283, 314, 285, 366, 287, 418, 288, 471, 288, 533],
      [
        167, 192, 188, 291, 188, 344, 188, 398, 188, 451, 188, 504, 188, 557, 188, 611, 187, 664, 186, 705,
        184, 714, 227, 710, 281, 707, 335, 704, 388, 698, 442, 698, 496, 698, 523,
      ],
      [111, 192, 470, 290, 470, 398, 470, 451, 470, 504, 470, 557, 470, 611, 470, 664, 470, 759, 470],
      [
        137, 60, 633, 115, 647, 166, 658, 217, 659, 269, 655, 320, 654, 372, 654, 423, 654, 474, 654, 526,
        654, 577, 654, 628, 654, 680, 654, 731, 655, 783, 651, 834, 644, 885, 647, 944, 655,
      ],
      [166, 509, 627, 508, 735, 508, 785, 507, 835, 507, 886, 505, 936, 503, 986, 502, 1036],
    ],
    미: [
      [
        169, 182, 235, 182, 294, 183, 346, 185, 398, 187, 451, 189, 503, 191, 556, 193, 608, 195, 660, 198,
        729,
      ],
      [
        170, 90, 263, 181, 263, 233, 263, 285, 263, 336, 263, 388, 263, 440, 262, 492, 261, 539, 266, 531,
        315, 528, 368, 526, 421, 524, 474, 521, 527, 518, 580, 512, 633, 512, 686, 512, 713,
      ],
      [112, 130, 660, 181, 660, 233, 660, 285, 660, 336, 660, 388, 660, 440, 660, 492, 660, 583, 660],
      [
        166, 677, 88, 768, 138, 786, 193, 784, 246, 784, 298, 784, 350, 784, 401, 784, 454, 784, 506, 784,
        558, 784, 610, 784, 662, 783, 714, 783, 766, 783, 818, 783, 870, 781, 922, 778, 974, 774, 1033,
      ],
    ],
    사: [
      [
        172, 397, 214, 389, 264, 375, 313, 354, 362, 331, 410, 296, 473, 269, 515, 240, 557, 210, 597, 178,
        636, 142, 672, 104, 706, 42, 748,
      ],
      [141, 299, 363, 353, 451, 381, 494, 417, 532, 449, 565, 482, 597, 519, 634, 550, 677, 594, 705],
      [
        166, 632, 88, 723, 138, 740, 193, 740, 246, 740, 298, 739, 350, 739, 402, 739, 454, 739, 506, 739,
        558, 739, 610, 739, 661, 739, 713, 739, 766, 739, 818, 738, 869, 736, 921, 733, 973, 729, 1033,
      ],
      [140, 693, 494, 752, 494, 805, 493, 859, 485, 912, 480, 969, 486],
    ],
    서: [
      [
        173, 397, 214, 390, 265, 375, 314, 354, 363, 330, 410, 294, 476, 265, 521, 234, 565, 202, 608, 166,
        648, 128, 686, 84, 720, 42, 748,
      ],
      [141, 302, 357, 356, 447, 384, 490, 418, 529, 447, 562, 479, 594, 513, 633, 543, 677, 588, 702],
      [148, 505, 420, 589, 419, 674, 419],
      [
        166, 686, 86, 778, 138, 796, 193, 795, 246, 795, 298, 795, 350, 794, 402, 794, 454, 794, 506, 794,
        558, 794, 610, 794, 661, 794, 713, 794, 766, 794, 818, 793, 870, 791, 921, 788, 973, 784, 1033,
      ],
    ],
    소: [
      [
        177, 535, 170, 521, 222, 499, 272, 464, 317, 425, 366, 389, 405, 352, 442, 313, 476, 272, 508, 228,
        536, 182, 561, 108, 587,
      ],
      [
        142, 444, 284, 527, 357, 573, 382, 619, 407, 657, 428, 699, 447, 748, 470, 795, 495, 838, 528, 860,
        545,
      ],
      [168, 432, 587, 509, 628, 514, 680, 514, 728],
      [
        136, 60, 818, 115, 833, 166, 845, 217, 844, 269, 841, 320, 840, 372, 840, 423, 840, 474, 840, 526,
        840, 577, 840, 628, 840, 680, 840, 731, 840, 783, 836, 834, 829, 885, 833, 945, 840,
      ],
    ],
    수: [
      [
        162, 532, 132, 517, 183, 489, 231, 453, 279, 414, 319, 375, 353, 333, 385, 290, 413, 244, 439, 196,
        460, 122, 483,
      ],
      [133, 460, 214, 550, 283, 598, 307, 647, 331, 680, 347, 727, 367, 774, 388, 819, 414, 863, 444],
      [
        137, 60, 613, 115, 627, 166, 639, 217, 639, 269, 635, 320, 634, 372, 634, 423, 634, 474, 634, 526,
        634, 577, 634, 628, 634, 680, 634, 731, 634, 783, 631, 834, 624, 885, 627, 945, 634,
      ],
      [166, 509, 609, 508, 721, 508, 774, 507, 826, 507, 879, 505, 931, 503, 983, 502, 1036],
    ],
    시: [
      [
        172, 427, 214, 419, 264, 405, 313, 384, 362, 361, 410, 326, 473, 299, 515, 270, 557, 240, 597, 208,
        636, 172, 672, 134, 706, 72, 748,
      ],
      [141, 329, 363, 383, 451, 411, 494, 447, 532, 479, 565, 512, 597, 549, 634, 580, 677, 624, 705],
      [
        166, 677, 88, 768, 138, 786, 193, 784, 246, 784, 298, 784, 350, 784, 401, 784, 454, 784, 506, 784,
        558, 784, 610, 784, 662, 783, 714, 783, 766, 783, 818, 783, 870, 781, 922, 778, 974, 774, 1033,
      ],
    ],
    하: [
      [134, 171, 167, 222, 181, 272, 196, 323, 198, 375, 200, 426, 202, 479, 203],
      [
        133, 44, 326, 97, 334, 149, 345, 202, 340, 255, 337, 307, 337, 360, 337, 412, 337, 465, 336, 518, 329,
        570, 330, 625, 336,
      ],
      [
        160, 345, 452, 288, 460, 235, 487, 196, 534, 182, 595, 196, 656, 235, 703, 288, 730, 345, 738, 402,
        730, 455, 703, 494, 656, 508, 595, 494, 534, 455, 487, 402, 460, 345, 452,
      ],
      [
        166, 632, 88, 723, 138, 740, 193, 740, 246, 740, 298, 739, 350, 739, 402, 739, 454, 739, 506, 739,
        558, 739, 610, 739, 661, 739, 714, 739, 766, 739, 818, 738, 869, 736, 921, 733, 973, 729, 1033,
      ],
      [140, 693, 533, 752, 534, 805, 533, 859, 525, 912, 520, 969, 526],
    ],
    허: [
      [134, 191, 167, 242, 181, 292, 196, 343, 198, 395, 200, 446, 202, 499, 203],
      [
        133, 64, 326, 117, 334, 169, 345, 222, 340, 275, 337, 327, 337, 380, 337, 432, 337, 485, 336, 538,
        329, 590, 330, 645, 336,
      ],
      [
        160, 365, 452, 308, 460, 255, 487, 216, 534, 202, 595, 216, 656, 255, 703, 308, 730, 365, 738, 422,
        730, 475, 703, 514, 656, 528, 595, 514, 534, 475, 487, 422, 460, 365, 452,
      ],
      [155, 530, 571, 600, 570, 670, 570],
      [
        166, 687, 88, 778, 138, 795, 193, 795, 246, 795, 298, 794, 350, 794, 402, 794, 454, 794, 506, 794,
        558, 794, 610, 794, 661, 794, 713, 794, 766, 794, 818, 793, 869, 791, 921, 788, 973, 784, 1033,
      ],
    ],
    호: [
      [136, 321, 117, 374, 134, 427, 151, 481, 153, 535, 155, 588, 157, 644, 159],
      [
        135, 144, 276, 196, 278, 247, 291, 298, 292, 350, 288, 401, 287, 452, 287, 504, 287, 555, 287, 607,
        287, 658, 286, 710, 280, 761, 279, 812, 283, 840, 286,
      ],
      [
        164, 500, 396, 439, 403, 382, 429, 340, 475, 325, 535, 340, 595, 382, 641, 439, 667, 500, 677, 561,
        667, 618, 641, 660, 595, 674, 535, 660, 475, 618, 429, 561, 403, 500, 396,
      ],
      [169, 504, 680, 504, 709, 504, 738],
      [
        138, 60, 828, 115, 842, 166, 854, 217, 854, 269, 850, 320, 850, 372, 850, 423, 850, 474, 850, 526,
        850, 577, 850, 628, 850, 680, 850, 731, 850, 783, 846, 834, 839, 885, 842, 945, 849,
      ],
    ],
    후: [
      [136, 321, 67, 374, 84, 427, 101, 481, 103, 535, 105, 588, 107, 644, 109],
      [
        135, 144, 216, 196, 218, 247, 231, 298, 232, 350, 228, 401, 227, 452, 227, 504, 227, 555, 227, 607,
        227, 658, 226, 710, 220, 761, 219, 812, 223, 840, 226,
      ],
      [
        160, 500, 336, 438, 342, 382, 363, 340, 402, 324, 455, 340, 508, 382, 547, 438, 568, 500, 574, 562,
        568, 618, 547, 660, 508, 676, 455, 660, 402, 618, 363, 562, 342, 500, 336,
      ],
      [
        137, 60, 703, 115, 717, 166, 729, 217, 729, 269, 725, 320, 725, 372, 725, 423, 725, 474, 725, 526,
        725, 577, 725, 628, 725, 680, 725, 731, 724, 783, 721, 834, 714, 885, 717, 945, 724,
      ],
      [166, 509, 697, 508, 795, 508, 849, 507, 903, 505, 957, 503, 1010, 502, 1037],
    ],
    히: [
      [134, 201, 167, 252, 181, 302, 196, 353, 198, 405, 200, 456, 202, 509, 203],
      [
        133, 74, 326, 127, 334, 179, 345, 232, 340, 285, 337, 337, 337, 390, 337, 442, 337, 495, 336, 548,
        329, 600, 330, 655, 336,
      ],
      [
        160, 375, 452, 318, 460, 265, 487, 226, 534, 212, 595, 226, 656, 265, 703, 318, 730, 375, 738, 432,
        730, 485, 703, 524, 656, 538, 595, 524, 534, 485, 487, 432, 460, 375, 452,
      ],
      [
        166, 677, 88, 768, 138, 786, 193, 784, 246, 784, 298, 784, 350, 784, 401, 784, 454, 784, 506, 784,
        558, 784, 610, 784, 662, 783, 714, 783, 766, 783, 818, 783, 870, 781, 922, 778, 974, 774, 1033,
      ],
    ],
  };
  // BC = where strokes meet: real width of every stroke, then [stroke, width, x,y…] of the piece of a later
  // stroke that must stay hidden until the brush gets there. Without it ㅡ already shows the start of ㅜ.
  const BC = {
    아: [[110, 122, 100], [2, 126, 751, 494, 783, 493, 810, 492, 836, 488, 863, 485, 890, 482, 908, 481]],
    어: [[110, 86, 122], [1, 112, 539, 450, 566, 448, 592, 445, 619, 442, 648, 440, 676, 440, 689, 440], [2, 148, 794, 346, 794, 371, 794, 397, 794, 423, 794, 449, 794, 476, 794, 502, 794, 523]],
    오: [[108, 122, 86], [1, 148, 504, 590, 504, 623, 504, 651, 504, 683, 504, 713, 504, 731], [2, 112, 376, 839, 402, 839, 427, 839, 453, 839, 478, 839, 504, 839, 530, 839, 556, 839, 581, 839, 607, 839, 620, 839]],
    우: [[101, 87, 122], [2, 148, 509, 653, 509, 680, 508, 708, 508, 738, 508, 768, 508, 793, 508, 806]],
    이: [[110, 122]],
    가: [[99, 122, 100], [2, 126, 751, 494, 783, 493, 810, 492, 836, 488, 863, 485, 890, 482, 908, 481]],
    거: [[101, 87, 122], [1, 113, 454, 440, 480, 449, 506, 459, 537, 470, 566, 479, 593, 482, 610, 481], [2, 148, 794, 385, 794, 411, 794, 437, 794, 463, 794, 489, 794, 515, 794, 541, 794, 562]],
    고: [[98, 116, 86], [2, 112, 324, 839, 350, 839, 376, 839, 402, 839, 427, 839, 453, 839, 478, 839, 504, 839, 530, 839, 556, 839, 569, 839]],
    구: [[95, 92, 122], [1, 118, 582, 585, 608, 586, 635, 584, 661, 579, 686, 576, 707, 579, 730, 582, 758, 582, 786, 580, 813, 577, 834, 575], [2, 148, 492, 625, 492, 651, 492, 679, 493, 708, 493, 738, 493, 742]],
    기: [[99, 122]],
    나: [[117, 122, 100], [1, 148, 739, 532, 739, 558, 739, 584, 739, 610, 739, 636, 739, 661, 739, 687, 739, 713, 739, 731], [2, 126, 751, 494, 783, 493, 810, 492, 836, 488, 863, 485, 890, 482, 908, 481]],
    너: [[109, 80, 122], [2, 148, 794, 294, 794, 320, 794, 346, 794, 372, 794, 398, 794, 424, 794, 450, 794, 476, 794, 480]],
    노: [[102, 120, 86], [1, 146, 506, 530, 506, 565, 505, 592, 505, 618, 505, 644, 505, 670, 504, 694, 504, 701], [2, 112, 372, 839, 398, 839, 423, 839, 448, 839, 474, 839, 500, 839, 526, 839, 552, 839, 577, 839, 602, 839, 620, 839]],
    누: [[95, 87, 122], [2, 148, 509, 631, 509, 660, 508, 687, 508, 715, 508, 748, 508, 774, 508, 787]],
    니: [[115, 122], [1, 148, 784, 536, 784, 562, 784, 588, 784, 614, 784, 640, 784, 666, 783, 692, 783, 718, 783, 731]],
    마: [[120, 110, 82, 122, 100], [1, 136, 60, 263, 89, 263, 113, 263, 119, 263], [1, 136, 167, 263, 194, 263, 220, 263, 246, 263, 272, 263, 298, 263, 323, 263, 323, 263], [2, 124, 55, 660, 613, 660], [4, 126, 751, 494, 783, 493, 810, 492, 836, 488, 863, 485, 890, 482, 908, 481]],
    머: [[120, 110, 82, 86, 122], [1, 136, 79, 263, 108, 263, 134, 263, 140, 263], [1, 136, 189, 263, 217, 263, 244, 263, 270, 263, 297, 263, 323, 263, 341, 263], [2, 124, 76, 660, 634, 660], [3, 112, 523, 433, 553, 434, 580, 436, 606, 439, 634, 441, 663, 442, 689, 442, 689, 442], [4, 148, 795, 346, 794, 372, 793, 398, 793, 423, 793, 449, 793, 475, 794, 501, 794, 527, 794, 527]],
    모: [[118, 102, 88, 120, 86], [1, 128, 186, 219, 217, 219, 244, 219, 244, 219], [1, 128, 281, 219, 315, 219, 340, 219, 366, 219, 392, 219, 418, 219, 439, 219], [2, 130, 170, 549, 823, 549], [3, 146, 506, 491, 506, 523, 506, 555], [3, 146, 506, 555, 505, 583, 505, 609, 504, 635, 504, 661, 504, 686, 504, 707, 504, 707], [4, 112, 376, 839, 402, 839, 427, 839, 453, 839, 478, 839, 504, 839, 530, 839, 556, 839, 581, 839, 607, 839, 620, 839]],
    무: [[119, 99, 82, 87, 122], [1, 125, 192, 188, 223, 188, 246, 188], [1, 125, 283, 188, 318, 188, 344, 188, 371, 188, 398, 188, 424, 188, 447, 188], [2, 124, 147, 470, 819, 470], [3, 113, 179, 658, 204, 659, 230, 658, 256, 656, 282, 655, 307, 654, 333, 654, 359, 654, 385, 654, 393, 654], [3, 113, 598, 654, 624, 654, 650, 654, 676, 654, 701, 654, 727, 654, 753, 653, 779, 651, 787, 650], [4, 148, 509, 653, 509, 680, 508, 708, 508, 738, 508, 768, 508, 793, 508, 806]],
    미: [[120, 110, 82, 122], [1, 136, 90, 263, 119, 263, 143, 263, 149, 263], [1, 136, 197, 263, 224, 263, 250, 263, 276, 263, 302, 263, 328, 263, 353, 263, 353, 263], [2, 124, 85, 660, 643, 660]],
    사: [[116, 98, 122, 100], [1, 124, 340, 430, 355, 454, 372, 480, 387, 500, 405, 519, 422, 537, 438, 554, 441, 557], [3, 126, 751, 494, 783, 493, 810, 492, 836, 488, 863, 485, 890, 482, 908, 481]],
    서: [[116, 98, 82, 122], [1, 124, 340, 420, 356, 447, 372, 472, 387, 493, 404, 513, 420, 531, 435, 548, 442, 556], [3, 148, 795, 320, 795, 346, 795, 372, 794, 398, 794, 424, 794, 450, 794, 476, 794, 502, 794, 506]],
    소: [[113, 98, 118, 85], [1, 124, 478, 313, 499, 332, 524, 352, 550, 370, 573, 382, 596, 394, 614, 405], [3, 111, 385, 840, 410, 840, 436, 840, 461, 840, 487, 840, 513, 840, 539, 840, 564, 840, 590, 840, 615, 840, 632, 840]],
    수: [[107, 91, 87, 122], [1, 117, 492, 239, 516, 256, 538, 272, 564, 289, 590, 303, 614, 315, 630, 323], [2, 113, 60, 613, 86, 620, 126, 630, 140, 633], [3, 148, 509, 631, 509, 660, 508, 687, 508, 715, 508, 748, 508, 774, 508, 787]],
    시: [[116, 98, 122], [1, 124, 370, 430, 385, 454, 402, 480, 417, 500, 435, 519, 452, 537, 468, 554, 471, 557]],
    하: [[94, 85, 106, 122, 100], [2, 132, 345, 452, 318, 456, 283, 465, 253, 478, 253, 478], [2, 132, 445, 484, 420, 469, 392, 460, 365, 455, 345, 452], [3, 148, 740, 241, 740, 268, 740, 294, 740, 320, 739, 346, 739, 372, 739, 398, 739, 419], [4, 126, 751, 534, 783, 533, 810, 532, 836, 528, 863, 525, 890, 522, 908, 521]],
    허: [[94, 85, 106, 88, 122], [2, 132, 365, 452, 338, 456, 303, 465, 273, 478, 273, 478], [2, 132, 465, 484, 440, 469, 412, 460, 385, 455, 365, 452], [3, 114, 530, 571, 563, 571, 591, 570, 622, 570, 652, 570, 670, 570], [4, 148, 794, 471, 794, 497, 794, 523, 794, 549, 794, 575, 794, 601, 794, 627, 794, 653, 794, 657]],
    호: [[94, 84, 110, 125, 86], [1, 110, 551, 287, 577, 287, 603, 287, 628, 287, 654, 286, 680, 283, 706, 281, 706, 281], [2, 136, 500, 396, 472, 400, 440, 406, 406, 418, 384, 432], [2, 136, 628, 441, 603, 423, 575, 410, 546, 402, 517, 398, 500, 396], [3, 151, 503, 698, 503, 795], [4, 112, 372, 850, 398, 850, 423, 850, 448, 850, 474, 850, 500, 850, 526, 850, 552, 850, 577, 850, 602, 850, 624, 850]],
    후: [[94, 84, 101, 87, 122], [1, 110, 367, 228, 392, 227, 418, 227, 444, 227, 469, 227, 495, 227, 521, 227, 547, 227, 572, 227, 598, 227, 624, 227, 650, 226, 675, 224, 701, 221, 727, 220, 736, 220], [2, 127, 500, 336, 471, 339, 439, 345, 405, 354, 380, 368, 376, 370], [2, 127, 635, 379, 612, 363, 585, 351, 556, 343, 527, 339, 500, 336, 500, 336], [4, 148, 509, 723, 508, 750, 508, 782, 508, 817, 508, 844, 508, 872, 507, 880]],
    히: [[94, 85, 106, 122], [2, 132, 375, 452, 348, 456, 313, 465, 283, 478, 283, 478], [2, 132, 475, 484, 450, 469, 422, 460, 395, 455, 375, 452]],
  };
  let wj = 0;
  const write = (wait, speed, end) => {
    const j = ++wj,
      t = $("gl").textContent,
      b = BP[t],
      g = $("ms");
    bk.classList.remove("wrote");
    const done = () => {
      $("gl").removeAttribute("mask");
      bk.classList.add("wrote");
      end();
    };
    if (calm || !b) {
      done();
      return;
    }
    const line = (f) => {
        let d = "M" + f[0] + "," + f[1];
        for (let i = 2; i < f.length - 2; i += 2)
          d += `Q${f[i]},${f[i + 1]} ${(f[i] + f[i + 2]) / 2},${(f[i + 1] + f[i + 3]) / 2}`;
        return `${d}L${f.at(-2)},${f.at(-1)}`;
      },
      path = (i, w) => `<path data-i="${i}" stroke-width="${w}" d="${line(b[i].slice(1))}"/>`,
      [real, ...covers] = BC[t];
    g.innerHTML = b
      .map(([w], i) => {
        const c = covers.filter((x) => x[0] === i);
        return (
          c
            .map((x) => `<path stroke="#000" stroke-linecap="butt" stroke-width="${x[1]}" d="${line(x.slice(2))}"/>`)
            .join("") +
          (c.length ? real.slice(0, i).map((v, k) => path(k, v)).join("") : "") +
          path(i, w)
        );
      })
      .join("");
    const P = b.map((_, i) => {
      const es = [...g.querySelectorAll(`[data-i="${i}"]`)],
        n = es[0].getTotalLength();
      es.forEach((e) => {
        e.style.strokeDasharray = `${n} ${n + 400}`;
        e.style.strokeDashoffset = n + 0.5;
        e.style.visibility = "hidden";
      });
      return { es, e: es[0], n };
    });
    $("gl").setAttribute("mask", "url(#im)");
    // timeline: come down, write, lift to the next stroke, leave
    const seg = [];
    let T = wait;
    const add = (d, f) => {
      seg.push([T, T + d / speed, f]);
      T += d / speed;
    };
    const at = (i, k) => P[i].e.getPointAtLength(P[i].n * k),
      A0 = at(0, 0);
    add(520, (k) => pose(A0.x + (1 - k) * 260, A0.y - (1 - k) * 200, 1 - k, Math.min(1, k * 2)));
    P.forEach((p, i) => {
      add(230 + p.n * 0.62, (k) => {
        const q = at(i, k);
        p.es.forEach((e) => {
          e.style.visibility = "";
          e.style.strokeDashoffset = p.n * (1 - k);
        });
        pose(q.x, q.y, 0, 1);
      });
      if (i < P.length - 1) {
        const a = at(i, 1),
          z = at(i + 1, 0);
        add(210, (k) => pose(a.x + (z.x - a.x) * k, a.y + (z.y - a.y) * k, Math.sin(k * Math.PI) * 0.32, 1));
      }
    });
    const Z = at(P.length - 1, 1);
    let told = 0;
    add(560, (k) => {
      if (!told) {
        told = 1;
        done();
      }
      pose(Z.x + k * 330, Z.y - k * 260, k, 1 - k * k);
    });
    const B = $("br"),
      H = $("bs");
    // lift 0 = tip on the paper, 1 = high above it
    const pose = (x, y, lift, o) => {
      const r = bk.getBoundingClientRect(),
        v = $("ah").getBoundingClientRect(),
        u = v.width / 1000,
        w = B.offsetWidth,
        h = B.offsetHeight,
        X = v.left - r.left + x * u - w / 2,
        Y = v.top - r.top + y * u - h,
        a = 24 + (x - 500) * 0.012 - (y - 500) * 0.008;
      B.style.opacity = o;
      B.style.transform = `translate(${X}px,${Y - lift * 46 + 4}px) rotate(${a}deg)`;
      H.style.opacity = o * (0.34 - 0.2 * lift);
      H.style.transform = `translate(${X + lift * 34}px,${Y + lift * 10 + 4}px) rotate(${a + 27}deg) scaleY(.8)`;
    };
    const t0 = performance.now();
    let n = 0;
    const ease = (k) => (k < 0.5 ? 2 * k * k : 1 - (2 - 2 * k) ** 2 / 2);
    const go = (now) => {
      if (j !== wj) return;
      const e = now - t0;
      while (n < seg.length && e >= seg[n][1]) seg[n++][2](1);
      if (n === seg.length) {
        B.style.opacity = H.style.opacity = 0;
        return;
      }
      if (e >= seg[n][0]) seg[n][2](ease((e - seg[n][0]) / (seg[n][1] - seg[n][0])));
      requestAnimationFrame(go);
    };
    B.style.opacity = H.style.opacity = 0;
    requestAnimationFrame(go);
  };
  // syllables: consonant + vowel = one block
  const CC = [
      ["ㅇ", 11, ""],
      ["ㄱ", 0, "g"],
      ["ㄴ", 2, "n"],
      ["ㅁ", 6, "m"],
      ["ㅅ", 9, "s"],
      ["ㅎ", 18, "h"],
    ],
    VV = [
      ["ㅏ", 0, "a", ["wie in „Tag“", "밝은 “아”"]],
      ["ㅓ", 4, "eo", ["offenes o, wie in „Sonne“", "입을 벌린 “어”"]],
      ["ㅗ", 8, "o", ["wie in „Ofen“", "입술을 모은 “오”"]],
      ["ㅜ", 13, "u", ["wie in „Hut“", "입술을 내민 “우”"]],
      ["ㅣ", 20, "i", ["wie in „Kino“", "옆으로 당긴 “이”"]],
    ];
  const MN = {
    나: ["ich", "나"],
    너: ["du", "너"],
    소: ["Kuh", "동물 소"],
    무: ["Rettich", "채소 무"],
    구: ["neun", "숫자 9"],
    사: ["vier", "숫자 4"],
    오: ["fünf", "숫자 5"],
    이: ["zwei", "숫자 2"],
    시: ["Uhr (bei der Uhrzeit)", "몇 시의 시"],
    가: ["Geh!", "가!"],
  };
  let ci = 0,
    vi = 0;
  const fnd = new Set();
  const chain = (u) => {
    const n = fnd.size;
    $("ch").innerHTML =
      Array.from(
        { length: 10 },
        (_, i) =>
          `<i class="${i < n ? "on" : ""}${u && i === n - 1 ? " nw" : ""}">${i < n ? '<img src="/journey/a/w-knot.webp" alt="">' : ""}</i>`,
      ).join("") +
      `<div class="wc${u ? " go" : ""}${n === 10 ? " all" : ""}"><img class="k" src="/journey/a/w-clapper.webp" alt=""><img class="b" src="/journey/a/w-bell.webp" alt=""><img class="f" src="/journey/a/w-fish.webp" alt=""></div>`;
  };
  const syl = (u) => {
    const c = CC[ci],
      v = VV[vi],
      t = String.fromCharCode(44032 + (c[1] * 21 + v[1]) * 28),
      w = MN[t];
    $("gl").textContent = t;
    $("ah").setAttribute("aria-label", t);
    $("rom").textContent = c[2] + v[2];
    $("rd").textContent = L(v[3]);
    $("mn").textContent = w ? L(w) : "";
    $("hs").dataset.say = $("hl").textContent = t;
    hearable($("hs"), t);
    const nu = u && w && !fnd.has(t);
    if (u) {
      if (w) fnd.add(t);
      write(0, 1.7, () => {
        say(t);
        if (nu) {
          chain(1);
          bell(520 * 2 ** (fnd.size / 12), 1.4);
          if (fnd.size === 10) {
            [784, 988, 1175, 1568].forEach((f, i) => bell(f, 2.6, 0.12, 0.3 + i * 0.2));
            toast(
              L([
                "Alle 10 Wörter gefunden. Hörst du das Windspiel?",
                "낱말 10개를 모두 찾았어요. 풍경 소리가 들리나요?",
              ]),
            );
          }
        }
      });
    } else chain();
    $("fd").textContent = L([
      `${fnd.size} von 10 versteckten Wörtern gefunden`,
      `숨은 낱말 10개 중 ${fnd.size}개를 찾았어요`,
      `${fnd.size} of 10 hidden words found`,
    ]);
    $("tc").innerHTML = CC.map(
      (x, i) => `<button data-i="${i}" aria-pressed="${i === ci}" lang="ko">${x[0]}</button>`,
    ).join("");
    $("tv").innerHTML = VV.map(
      (x, i) => `<button data-i="${i}" aria-pressed="${i === vi}" lang="ko">${x[0]}</button>`,
    ).join("");
  };
  $("tc").onclick = $("tv").onclick = (e) => {
    const b = e.target.closest("button");
    if (!b) return;
    const p = b.parentElement,
      i = +b.dataset.i;
    if (p.id === "tc") ci = i;
    else vi = i;
    syl(1);
    p.children[i].focus({ preventScroll: true });
  };
  const nori = () => {
    $("nd").showModal();
    $("nv").click();
  };
  $("nv").onclick = () => {
    const v = $("nv");
    v.classList.remove("sw");
    void v.offsetWidth;
    v.classList.add("sw");
    bell(1760, 0.9, 0.05);
  };
  $("nx").onclick = () => $("nd").close();
  $("nd").onclick = (e) => {
    if (e.target === $("nd")) $("nd").close();
  };
  document.querySelector("[data-ng]").onclick = nori;
  // fan: open, hold, close, hold
  all(".sp").forEach((e) => {
    let k = 0,
      on = 0,
      T0 = 0,
      run = 0;
    const set = (n) => {
        k = n;
        e.style.backgroundPosition = `${(k % 6) * 20}% ${((k / 6) | 0) * 25}%`;
      },
      go = (t) => {
        if (!on) {
          run = 0;
          return;
        }
        T0 = T0 || t;
        const q = (t - T0) % 7600,
          n = q < 2000 ? (q / 2000) * 29 : q < 4800 ? 29 : q < 6000 ? 29 - ((q - 4800) / 1200) * 29 : 0;
        if (Math.round(n) !== k) set(Math.round(n));
        requestAnimationFrame(go);
      };
    if (calm) {
      set(29);
      return;
    }
    new IntersectionObserver(
      (x) => {
        on = x.at(-1).isIntersecting;
        if (on && !run) {
          run = 1;
          T0 = 0;
          requestAnimationFrame(go);
        }
      },
      { threshold: 0.2 },
    ).observe(e);
  });
  // friends
  const C = [
    {
      i: "sujin",
      n: ["Sujin", "수진"],
      d: [
        "Deine beste Freundin aus Korea. Sie erklärt, wenn du sie brauchst, und wartet, wenn du es allein schaffst.",
        "한국인 단짝 친구예요. 필요할 땐 설명해 주고, 혼자 할 수 있을 땐 기다려 줘요.",
      ],
      q: [
        ["동그라미 ㅇ 옆에 ㅏ를 놓아 볼래?", "Magst du ㅏ neben den Kreis ㅇ legen?"],
        ["말하고 싶은 만큼만 말해도 돼요.", "Du darfst so viel sagen, wie du möchtest."],
      ],
    },
    {
      i: "taego",
      p: ["taego", "t-proud", "t-stalk", "t-rest", "t-leap"],
      g: "taego-god",
      s: "greet_tiger",
      n: ["Taego, der weiße Tiger", "백호 태고"],
      d: [
        "Ein Berggeist von wenigen Worten. Er sieht zuerst, was fehlt.",
        "말수가 적은 산의 신수예요. 무엇이 사라졌는지 가장 먼저 알아봐요.",
      ],
      q: [
        [
          "이 친구들이 배지를 깨워 준 덕에 우리가 돌아왔다.",
          "Diese Freunde haben das Abzeichen geweckt. Darum sind wir zurück.",
        ],
        ["문이…… 이렇지 않았다.", "Das Tor … sah früher anders aus."],
      ],
    },
    {
      i: "joy",
      p: ["joy", "j-wink", "j-sing", "j-bow", "j-fly", "j-flip"],
      g: "joy-god",
      chime: 1,
      n: ["Joy, die Elster", "까치 조이"],
      d: [
        "Fliegt voraus, findet alles und sagt es sofort weiter.",
        "먼저 날아가고, 먼저 찾고, 바로 말해 버려요.",
      ],
      q: [
        ["우리가 왔잖아!", "Wir sind doch da!"],
        ["이거 봐! 책이야!", "Schau mal! Ein Buch!"],
      ],
    },
    {
      i: "dokkaebi",
      g: "dg2",
      n: ["Dokkaebi", "도깨비"],
      d: [
        "Bewacht das Haus seit fünfhundert Jahren. Brummt viel und freut sich heimlich.",
        "오백 년 동안 집을 지켰어요. 툴툴거리지만 속으로는 반가워해요.",
      ],
      q: [
        ["누, 누가 너희 따위를 기다렸다고!", "W-wer soll denn auf euch gewartet haben!"],
        ["이 문은 내가 안다. 눈 감고도 안다!", "Dieses Tor kenne ich. Sogar mit geschlossenen Augen!"],
      ],
    },
    {
      i: "tal2",
      n: ["TalSunbi", "탈선비"],
      d: [
        "Der Gelehrte mit der Holzmaske schlief im alten Buch, bis du „아“ gelesen hast.",
        "나무 탈을 쓴 선비예요. “아” 소리가 들릴 때까지 책 속에서 잠들어 있었어요.",
      ],
      q: [
        ["소리가 먼저이고 글자는 그 소리의 옷이라네.", "Zuerst kommt der Laut. Die Schrift ist sein Gewand."],
        ["아플 때 아프다고 말하는 것도 공부일세.", "Auch zu sagen, dass etwas wehtut, will gelernt sein."],
      ],
    },
  ];
  let c = 1,
    q = 0,
    gd = 0,
    ps = 0;
  const AIR = { "t-leap": 1, "j-sing": 1, "j-fly": 1, "j-flip": 1 };
  const met = new Set();
  const cast = (u) => {
    const x = C[c];
    $("cast").innerHTML = C.map(
      (y, i) =>
        `<button data-c="${i}" aria-pressed="${i === c}"><img src="/journey/a/b-${y.i}.webp" alt=""><span>${L([y.n[0].split(",")[0], y.n[1], y.n[0].split(",")[0]])}</span></button>`,
    ).join("");
    $("cn").textContent = L(x.n);
    $("pq").textContent = x.n[1];
    $("scene").classList.toggle("fire", !!gd && x.i === "dokkaebi");
    $("cd").textContent = L(x.d);
    $("ck").textContent = "“" + x.q[q][0] + "”";
    hearable($("cs"), x.q[q][0]);
    $("ct").textContent = S.lang === "en" ? "“" + E(x.q[q][1]) + "”" : "„" + x.q[q][1] + "“";
    $("scene").classList.toggle("god", !!gd);
    const im = gd ? x.g : x.p ? x.p[ps % x.p.length] : x.i,
      tl = x.i === "tal2";
    $("ci").src = "/journey/a/" + im + ".webp";
    $("ci").hidden = tl;
    $("tf2").hidden = !tl;
    $("tf2").setAttribute("aria-label", L(x.n));
    $("ci").classList.toggle("air", !!AIR[im]);
    $("ci").classList.toggle("low", im === "t-rest");
    $("ci").alt = L(x.n);
    $("ci").classList.remove("pop");
    void $("ci").offsetWidth;
    $("ci").classList.add("pop");
    const su = x.i === "sujin";
    $("god").hidden = !x.g && !su;
    $("god").style.display = x.g || su ? "" : "none";
    $("god").textContent = su
      ? L(["Ihr Norigae ansehen", "노리개 자세히 보기"])
      : gd
        ? L(["Zurückverwandeln", "평소 모습으로"])
        : L(["Verwandlung ansehen", "변신 보기"]);
    $("scene").setAttribute("aria-label", x.g ? $("god").textContent : L(["Noch ein Satz", "한마디 더"]));
    if (u) {
      met.add(c);
      if (met.size >= 3) stamp("freunde");
    }
  };
  // Joy gets two quiet notes: the recorded magpie call was too shrill.
  const greet = () => {
    if (C[c].s) fx(C[c].s);
    if (C[c].chime) {
      bell(784, 0.7, 0.045);
      bell(1047, 0.9, 0.035, 0.13);
    }
  };
  $("cast").onclick = (e) => {
    const b = e.target.closest("button");
    if (!b) return;
    c = +b.dataset.c;
    q = gd = ps = 0;
    cast(1);
    $("cast").children[c].focus({ preventScroll: true });
    greet();
  };
  const nx = () => {
      q = 1 - q;
      ps++;
      if (gd) {
        gd = 0;
      }
      cast(1);
      say(C[c].q[q][0], $("cs"));
    },
    gg = () => {
      gd = 1 - gd;
      cast(1);
      if (gd) greet();
      const v = $("dv");
      v.pause();
      if (gd && C[c].i === "dokkaebi") {
        const bad = () => $("scene").classList.add("nv");
        $("scene").classList.remove("nv");
        v.onerror = bad;
        if (calm) {
          v.onloadedmetadata = () => (v.currentTime = v.duration - 0.05);
          v.preload = "auto";
          v.load();
        } else {
          v.currentTime = 0;
          v.play().catch((e) => {
            if (e.name !== "AbortError") bad();
          });
          bell(98, 3, 0.2, 0.1);
          bell(147, 3, 0.14, 2.4);
          let hit = 0;
          v.ontimeupdate = () => {
            if (!hit && v.currentTime > 4.3) {
              hit = 1;
              thud();
              [392, 523, 784].forEach((f, i) => bell(f, 2, 0.1, i * 0.12));
            }
          };
        }
      }
    };
  $("cnx").onclick = nx;
  $("god").onclick = () => (C[c].i === "sujin" ? nori() : gg());
  $("cs").onclick = () => {
    met.add(c);
    say(C[c].q[q][0], $("cs"));
  };
  $("scene").onclick = () => (C[c].g ? gg() : nx());
  // house
  const IM = ["s00", "s03", "s05", "s07", "s08"],
    NM = [
      ["Leerer Bauplatz", "빈 집터"],
      ["Steinsockel", "돌기단"],
      ["Pfeiler", "기둥"],
      ["Balken", "보와 도리"],
      ["Dachsparren", "서까래"],
    ];
  const Q = [
    {
      q: ["Welches Zeichen klingt wie a?", "“a” 소리가 나는 글자는?"],
      o: ["오", "아", "이"],
      a: "아",
      h: ["Das kennst du schon aus dem Buch.", "책에서 이미 만난 글자예요."],
    },
    {
      q: ["Welches klingt wie o in „Ofen“?", "“o” 소리가 나는 글자는?"],
      o: ["이", "아", "오"],
      a: "오",
      h: ["Der Strich steht hier unter dem Kreis.", "동그라미 아래에 획이 있어요."],
    },
    {
      q: ["Und welches klingt wie i?", "“i” 소리가 나는 글자는?"],
      o: ["이", "오", "아"],
      a: "이",
      h: ["Ein einziger senkrechter Strich.", "곧게 선 획 하나예요."],
    },
    {
      q: ["„a-i“ heißt Kind. Welches Wort ist das?", "“a-i”라고 읽는 낱말은?"],
      o: ["오이", "아이", "이오"],
      a: "아이",
      h: ["Lies von links nach rechts, Zeichen für Zeichen.", "왼쪽부터 한 글자씩 읽어 보세요."],
    },
  ];
  const SND = { 아: "a", 오: "o", 이: "i", 오이: "o-i, das heißt Gurke", 이오: "i-o" },
    SE = {
      아: "a as in “father”",
      오: "o as in “go”",
      이: "ee as in “see”",
      오이: "o-i, which means cucumber",
      이오: "i-o",
    },
    SK = { 아: "아", 오: "오", 이: "이", 오이: "오이, 먹는 오이예요", 이오: "이오" };
  $("pic").insertAdjacentHTML(
    "afterbegin",
    IM.map((x) => `<img src="/journey/a/${x}.webp" alt="">`).join(""),
  );
  const view = (i) => {
    all("#pic img").forEach((m, j) => m.classList.toggle("v", j <= i));
    all("#rg button").forEach((b, j) => b.setAttribute("aria-pressed", j === i));
  };
  const house = () => {
    const b = S.b,
      x = Q[b];
    $("st").innerHTML = x ? `<img src="/journey/a/d${b + 1}.webp" alt="${b + 1}">` : "";
    $("st").hidden = !x;
    $("rg").innerHTML = NM.slice(0, b + 1)
      .map((n, i) => `<button data-i="${i}">${L(n)}</button>`)
      .join("");
    view(b);
    if (x) {
      $("qq").textContent = L(x.q);
      $("qh").textContent = L(x.h);
      $("op").innerHTML = x.o
        .map((o) => `<button data-o="${o}" lang="ko"${o.length > 1 ? ' class="two"' : ""}>${o}</button>`)
        .join("");
    } else {
      $("qq").textContent = L([
        "Bis hierher. Den Rest baust du in der App.",
        "여기까지예요. 나머지는 앱에서 직접 지어요.",
      ]);
      $("qh").textContent = L([
        "Du kannst jetzt 아, 오, 이 und 아이 lesen. Tippe auf einen Bauschritt, um ihn noch einmal zu sehen.",
        "이제 아, 오, 이, 아이를 읽을 수 있어요. 공정 이름을 누르면 다시 볼 수 있어요.",
      ]);
      $("op").innerHTML = "";
    }
  };
  let busy = 0;
  $("op").onclick = (e) => {
    const b = e.target.closest("button");
    if (!b || busy) return;
    const o = b.dataset.o;
    say(o);
    if (o === Q[S.b].a) {
      busy = 1;
      b.classList.add("ok");
      fx("correct");
      setTimeout(() => {
        busy = 0;
        S.b++;
        save();
        house();
        $("dust").classList.remove("go");
        void $("dust").offsetWidth;
        $("dust").classList.add("go");
        if (S.b === 4) {
          fx("levelup");
          stamp("haus");
        }
      }, 750);
    } else {
      b.classList.remove("no");
      void b.offsetWidth;
      b.classList.add("no");
      $("qh").textContent = L([
        `Das klingt wie ${SND[o]}. Hör noch einmal hin.`,
        `그건 “${SK[o]}” 소리예요. 다시 들어 보세요.`,
        `That one is ${SE[o]}. Have another listen.`,
      ]);
    }
  };
  $("rg").onclick = (e) => {
    const b = e.target.closest("button");
    if (b) view(+b.dataset.i);
  };
  // tone
  const M = [
    {
      n: ["Guter Freund", "친한 친구"],
      p: [
        "집주인이 다음 달부터 월세를 십만 원 올린대. 문자로 딱 한 줄 왔어.",
        "Ab nächstem Monat soll ich 100.000 Won mehr Miete zahlen. Kam per SMS, ein einziger Satz.",
      ],
      v: [
        [
          "아니 근데, 그걸 그냥 문자 하나로 통보한 거야?",
          "Nee, aber mal ehrlich: Das kommt einfach so per SMS?",
          18,
          [
            "Unter Freunden heißt das: „Ich bin auf deiner Seite.“ Ihr schimpft zusammen.",
            "친구 사이에서는 “나 네 편이야”라는 말이에요. 같이 화내 주는 거죠.",
          ],
        ],
        [
          "헐, 진짜? 한 번에 많이 오르네.",
          "Krass, echt? Das ist ja auf einmal ganz schön viel.",
          8,
          ["Ruhiger, aber genauso mitfühlend.", "더 차분하지만 똑같이 마음을 알아줘요."],
        ],
      ],
    },
    {
      n: ["Vermieterin", "집주인"],
      p: [
        "다음 달부터 월세를 십만 원 올리려고 해요.",
        "Ich möchte die Miete ab nächstem Monat um 100.000 Won erhöhen.",
      ],
      v: [
        [
          "아니 근데, 그걸 그냥 문자 하나로 통보한 거야?",
          "Nee, aber mal ehrlich: Das kommt einfach so per SMS?",
          95,
          [
            "Derselbe Satz, direkt zur Vermieterin: Jetzt klingt er nach Streit. Außerdem fehlt die höfliche Form.",
            "같은 말도 집주인에게 직접 하면 따지는 말이 돼요. 존댓말도 아니고요.",
          ],
        ],
        [
          "아, 그러세요? 혹시 갑자기 올리시는 이유를 여쭤봐도 될까요?",
          "Ach so? Darf ich fragen, warum die Erhöhung so plötzlich kommt?",
          22,
          [
            "Mit „아, 그러세요?“ zeigst du zuerst, dass du zugehört hast. Die Frage klingt nicht nach Vorwurf.",
            "“아, 그러세요?”는 먼저 들었다는 신호예요. 이유를 물어도 따지는 느낌이 없어요.",
          ],
        ],
      ],
    },
    {
      n: ["Teamleiter", "팀장님"],
      p: [
        "재택을 하면 아무래도 업무 효율이 떨어지는 것 같아요.",
        "Im Homeoffice leidet die Effizienz einfach, finde ich.",
      ],
      v: [
        [
          "아니 근데, 그건 너무 일반화 아니야?",
          "Nee, aber ist das nicht ein bisschen pauschal?",
          90,
          ["Im Meeting wirkt das wie offene Konfrontation.", "회의에서는 정면으로 맞서는 말처럼 들려요."],
        ],
        [
          "말씀하신 부분도 일리가 있는데요, 재택 때 성과가 더 좋았다는 자료도 있어서요.",
          "Da ist sicher etwas dran. Es gibt allerdings auch Zahlen, nach denen die Ergebnisse im Homeoffice besser waren.",
          24,
          [
            "Du widersprichst genauso, aber es kommt als Beitrag an, nicht als Angriff.",
            "똑같이 반대하지만 공격이 아니라 의견을 보태는 말로 들려요.",
          ],
        ],
      ],
    },
  ];
  let m = 0,
    z = 0;
  const seen = new Set();
  const tone = (u) => {
    const x = M[m],
      v = x.v[z];
    $("tl").innerHTML = M.map(
      (y, i) => `<button data-m="${i}" aria-pressed="${i === m}">${L(y.n)}</button>`,
    ).join("");
    $("chat").innerHTML =
      `<div><small>${L(x.n)}</small><span class="ko" lang="ko">${x.p[0]}</span>${E(x.p[1])}</div><div class="me hanji${u ? " ch" : ""}"><small>${L(["Du", "나"])}</small><span class="ko" lang="ko">${v[0].replace("아니 근데", "<mark>아니 근데</mark>")}</span>${E(v[1])}</div>`;
    const f = v[2] > 80 ? 3 : v[2] > 15 && v[2] < 20 ? 0 : v[2] > 20 ? 1 : 6;
    $("tb").src = "/journey/a/dk" + f + ".webp";
    $("tb").classList.remove("pop");
    void $("tb").offsetWidth;
    $("tb").classList.add("pop");
    $("tp").textContent =
      v[2] > 80
        ? L(["Klingt nach Streit", "따지는 느낌"])
        : v[2] < 16
          ? L(["Ganz entspannt", "아주 편안해요"])
          : v[2] < 20
            ? L(["Auf deiner Seite", "내 편이에요"])
            : L(["Höflich und klar", "정중하고 분명해요"]);
    $("tx").textContent = L(v[3]);
    hearable($("ts"), v[0]);
    $("sw").textContent = z
      ? L(["Wieder mit 아니 근데", "다시 “아니 근데”로"])
      : L(["Anders sagen", "다르게 말하기"]);
    if (u) {
      seen.add(m + "" + z);
      if (seen.size >= 3) stamp("ton");
    }
  };
  $("tl").onclick = (e) => {
    const b = e.target.closest("button");
    if (!b) return;
    m = +b.dataset.m;
    z = 0;
    tone(1);
    $("tl").children[m].focus({ preventScroll: true });
  };
  $("sw").onclick = () => {
    z = 1 - z;
    tone(1);
  };
  $("ts").onclick = () => say(M[m].v[z][0], $("ts"));
  // atelier
  const P = {};
  const img = (n) =>
    P[n] ||
    (P[n] = new Promise((r, j) => {
      const i = new Image();
      i.onload = () => r(i);
      i.onerror = j;
      i.src = "/journey/a/" + n + ".webp";
    }));
  const WO = [
    ["사랑", "Liebe"],
    ["안녕", "Hallo"],
    ["봄", "Frühling"],
    ["한글", "Hangul"],
  ];
  const A = { m: "flower", c: "full", f: "lotus_frame", g: "jade", t: "사랑", r: 0 },
    OP = {
      get wo() {
        return [
          ...(S.name.trim()
            ? [
                [
                  "name",
                  [
                    esc(S.name.trim()) + " · dein Name",
                    esc(S.name.trim()) + " · 내 이름",
                    esc(S.name.trim()) + " · your name",
                  ],
                ],
              ]
            : []),
          ...WO.map((w) => [w[0], [w[0] + " · " + w[1], w[0], w[0] + " · " + E(w[1])]]),
        ];
      },
      gr: [
        ["jade", ["Jadeseide", "옥색 비단"]],
        ["blau", ["Nachtblau", "쪽빛"]],
        ["rot", ["Dancheong-Rot", "석간주"]],
        ["hanji", ["Hanji", "한지"]],
      ],
      mo: [["lotus"], ["cloud"], ["flower"]],
      co: [
        ["full", ["Großes Dancheong", "큰 단청"]],
        ["ring", ["Blütenkranz", "꽃둘레"]],
        ["grid", ["Seidenmuster", "비단 무늬"]],
        ["one", ["Motiv & Hangul", "무늬와 한글"]],
      ],
      fr: [
        ["lotus_frame", ["Lotus & Ranken", "연꽃 덩굴"]],
        ["brocade_flow_frame", ["Fließende Seide", "흐르는 비단"]],
        ["color_ribbon_frame", ["Farbbänder", "색띠"]],
      ],
    };
  const SAFE = {
    lotus_frame: [232, 256, 887, 1142],
    brocade_flow_frame: [320, 300, 1060, 1060],
    color_ribbon_frame: [244, 304, 876, 1082],
  };
  const ctl = () => {
    for (const [k, a] of [
      ["wo", "t"],
      ["mo", "m"],
      ["gr", "g"],
      ["co", "c"],
      ["fr", "f"],
    ])
      $(k).innerHTML = OP[k]
        .map(
          (o, i) =>
            `<button data-v="${o[0]}" aria-pressed="${A[a] === o[0]}"${o[1] ? "" : ` aria-label="${L([["Lotus", "Wolke", "Blüte"][i], ["연꽃", "구름", "꽃"][i]])}"`}>${o[1] ? L(o[1]) : `<img src="/journey/a/${o[0]}.webp" alt="">`}</button>`,
        )
        .join("");
  };
  let job = 0;
  async function draw() {
    const j = ++job;
    let mo, fr, cl, dc;
    try {
      [mo, fr, cl, dc] = await Promise.all([
        img(A.m),
        img(A.f),
        img(A.g === "hanji" ? "hanji" : "cloth"),
        A.c === "full" ? img("dc") : 0,
        document.fonts.load("700 60px MaruB", "한글"),
      ]);
    } catch {
      return;
    }
    if (j !== job) return;
    const x = $("cv").getContext("2d"),
      s = 720 / 1122,
      top = (900 - 1402 * s) / 2,
      [l, t, r, b] = SAFE[A.f].map((v, i) => v * s + (i % 2 ? top : 0)),
      w = r - l,
      tx = A.t === "name" ? "" : A.t,
      ab = t + (b - t) * 0.74,
      cx = (l + r) / 2,
      cy = (t + ab) / 2;
    const put = (X, Y, z, a) => {
      const k = z / Math.max(mo.width, mo.height);
      x.save();
      x.translate(X, Y);
      x.rotate(a);
      x.drawImage(mo, (-mo.width * k) / 2, (-mo.height * k) / 2, mo.width * k, mo.height * k);
      x.restore();
    };
    x.clearRect(0, 0, 720, 900);
    const [gx, gy, gw, gh] = {
      lotus_frame: [56, 40, 610, 818],
      brocade_flow_frame: [0, 0, 714, 900],
      color_ribbon_frame: [40, 62, 640, 758],
    }[A.f];
    x.save();
    x.beginPath();
    x.roundRect(gx, gy, gw, gh, A.f === "brocade_flow_frame" ? 10 : 30);
    x.clip();
    if (A.g === "hanji") x.drawImage(cl, 240, 90, 820, 260, 0, 0, 720, 900);
    else {
      x.fillStyle = { jade: "#0b5a48", blau: "#1d4488", rot: "#b8392a" }[A.g];
      x.fillRect(0, 0, 720, 900);
      x.globalCompositeOperation = "soft-light";
      x.globalAlpha = 0.9;
      x.drawImage(cl, 0, 0, 720, 1080);
      x.globalCompositeOperation = "source-over";
      x.globalAlpha = 1;
      const gl = x.createRadialGradient(cx, cy, 20, cx, cy, 430);
      gl.addColorStop(0, "#ffe9b03d");
      gl.addColorStop(1, "#00000059");
      x.fillStyle = gl;
      x.fillRect(0, 0, 720, 900);
    }
    x.restore();
    x.save();
    x.beginPath();
    x.rect(l, t, w, ab - t);
    x.clip();
    if (A.c === "full") {
      const q = Math.min(w, ab - t) * 1.02;
      x.drawImage(dc, cx - q / 2, cy - q / 2, q, q);
      x.save();
      x.beginPath();
      x.arc(cx, cy, q * 0.272, 0, 7);
      x.clip();
      x.translate(cx, cy);
      x.rotate(A.r);
      x.drawImage(dc, -q / 2, -q / 2, q, q);
      x.restore();
    } else if (A.c === "ring") {
      const R = Math.min(w, ab - t) * 0.37;
      for (let i = 0; i < 8; i++) {
        const a = (i * Math.PI) / 4 + A.r;
        put(cx + Math.cos(a) * R, cy + Math.sin(a) * R, R * 0.68, a + Math.PI / 2);
      }
      put(cx, cy, R * 1.3, -A.r);
    } else if (A.c === "grid") {
      const g = w / 3,
        n = Math.floor((ab - t) / g),
        o = (ab - t - n * g) / 2;
      for (let y = 0; y < n; y++)
        for (let i = 0; i < 3; i++)
          put(l + g * (i + 0.5), t + o + g * (y + 0.5), g * 0.9, (i + y) % 2 ? -A.r : A.r);
    } else put(cx, cy, Math.min(w, ab - t) * 0.96, A.r);
    x.restore();
    let z = 92;
    x.textAlign = "center";
    x.textBaseline = "middle";
    x.fillStyle = A.g === "hanji" ? "#143d33" : "#ffe7ae";
    x.shadowColor = A.g === "hanji" ? "#0000" : "#0009";
    x.shadowBlur = 6;
    x.shadowOffsetY = 3;
    do {
      x.font = `700 ${z}px MaruB,serif`;
      z -= 4;
    } while (x.measureText(tx).width > w * 0.86 && z > 26);
    x.fillText(tx, cx, ab + (b - ab) * 0.5);
    if (A.t === "name" && S.name.trim()) {
      const q = document.createElement("canvas");
      q.width = w * 1.7;
      q.height = (b - ab) * 1.7;
      nameTo(q, S.name.trim(), ko(), 1, A.g === "hanji" ? GREEN : GOLD);
      x.drawImage(q, l + w * 0.05, ab + (b - ab) * 0.06, w * 0.9, (b - ab) * 0.9);
    }
    x.shadowColor = "#0000";
    x.drawImage(fr, 0, top, 720, 1402 * s);
    if (S.op) copy();
  }
  for (const [k, a] of [
    ["wo", "t"],
    ["mo", "m"],
    ["gr", "g"],
    ["co", "c"],
    ["fr", "f"],
  ])
    $(k).onclick = (e) => {
      const b = e.target.closest("button");
      if (!b) return;
      A[a] = b.dataset.v;
      if (a === "m" && A.c === "full") A.c = "ring";
      const i = [...$(k).children].indexOf(b);
      ctl();
      $(k).children[i].focus({ preventScroll: true });
      draw();
    };
  // painting table: line drawing first, then one pigment after the other
  {
    const PG = [
        ["r", "Rot", "빨강", "#c43a2c", 790, 560],
        ["b", "Blau", "파랑", "#1f4f96", 740, 760],
        ["g", "Grün", "초록", "#0f6a54", 260, 800],
        ["y", "Ocker", "노랑", "#e5a24e", 820, 720],
      ],
      am = { r: 0, b: 0, g: 0, y: 0 },
      X = $("dk").getContext("2d"),
      mk = document.createElement("canvas"),
      tm = document.createElement("canvas");
    mk.width = mk.height = tm.width = tm.height = 720;
    const mx = mk.getContext("2d"),
      tx = tm.getContext("2d");
    let I = null,
      auto = 0,
      self = 0,
      cell = new Set(),
      free = 0,
      run = 0;
    const full = () => PG.every((p) => am[p[0]] >= 1);
    const paint = () => {
      if (!I) return;
      X.globalAlpha = 1;
      X.fillStyle = "#f4ddb5";
      X.fillRect(0, 0, 720, 720);
      if (full()) X.drawImage(I.dc, 0, 0, 720, 720);
      else {
        X.globalAlpha = 0.8;
        X.drawImage(I["dc-l"], 0, 0);
        X.globalAlpha = 1;
        for (const p of PG) {
          const a = am[p[0]];
          if (!a) continue;
          X.save();
          if (a < 1) {
            X.beginPath();
            for (let i = 0; i <= 40; i++) {
              const t = (i / 40) * Math.PI * 2,
                R = a * 1120 * (1 + 0.035 * Math.sin(t * 9 + a * 8) + 0.02 * Math.sin(t * 23));
              X.lineTo(p[4] + Math.cos(t) * R, p[5] + Math.sin(t) * R);
            }
            X.clip();
          }
          X.drawImage(I["dc-" + p[0]], 0, 0);
          X.restore();
        }
        if (free) {
          tx.globalCompositeOperation = "copy";
          tx.drawImage(mk, 0, 0);
          tx.globalCompositeOperation = "source-in";
          tx.drawImage(I.dc, 0, 0, 720, 720);
          X.drawImage(tm, 0, 0);
        }
      }
      const g = X.createLinearGradient(0, 0, 720, 720);
      g.addColorStop(0, "#ffcf8030");
      g.addColorStop(1, "#3a140026");
      X.fillStyle = g;
      X.fillRect(0, 0, 720, 720);
    };
    const go = (k, to, d = 900) =>
      new Promise((f) => {
        if (calm) {
          am[k] = to;
          paint();
          f();
          return;
        }
        const a = am[k],
          t0 = performance.now(),
          j = run;
        const st = (t) => {
          if (j !== run) return f();
          const q = Math.max(0, Math.min(1, (t - t0) / d));
          am[k] = a + (to - a) * (1 - (1 - q) ** 2);
          if (q === 1) am[k] = to;
          paint();
          if (q < 1) requestAnimationFrame(st);
          else f();
        };
        requestAnimationFrame(st);
      });
    dtxt = () => {
      $("dh").textContent = self
        ? full()
          ? L([
              "Fertig! So leuchtet es auf dem Holz der Paläste und Tempel.",
              "완성! 궁궐과 절의 나무 위에서 이렇게 빛나요.",
            ])
          : L([
              "Streich mit dem Pinsel über das Papier oder tippe auf einen Farbtopf.",
              "붓으로 종이를 문지르거나 물감 그릇을 눌러 보세요.",
            ])
        : L([
            "Rot, Blau, Grün und Ocker: Aus wenigen Erdfarben wird ein ganzer Himmel voller Blüten.",
            "빨강, 파랑, 초록, 노랑. 몇 가지 색만으로 꽃이 가득 피어요.",
          ]);
      $("dz").textContent =
        full() || !self
          ? L(["Selbst ausmalen", "직접 칠하기"])
          : L(["Fertig malen lassen", "나머지 칠해 주기"]);
      $("cs2").innerHTML = PG.map(
        (p) =>
          `<button data-p="${p[0]}" aria-pressed="${am[p[0]] >= 1}" style="--c:${p[3]}"><b></b>${L([p[1], p[2]])}</button>`,
      ).join("");
      all("#dks button").forEach((b) => {
        const p = PG.find((p) => p[0] === b.dataset.p);
        b.setAttribute("aria-label", L([p[1], p[2]]));
        b.classList.toggle("nx", !!self && am[p[0]] < 1);
      });
    };
    const end = () => {
      self = 1;
      free = 0;
      mx.clearRect(0, 0, 720, 720);
      cell.clear();
      dtxt();
      fx("levelup");
      toast(L(["Dein Dancheong leuchtet.", "단청이 환하게 완성됐어요."]));
    };
    const pot = async (k) => {
      if (!I) return;
      if (auto && !self) {
        auto = 2;
        run++;
        for (const p of PG) am[p[0]] = am[p[0]] >= 0.5 ? 1 : 0;
      }
      const was = full();
      self = 1;
      const to = am[k] >= 1 ? 0 : 1;
      bell({ r: 523, b: 659, g: 587, y: 784 }[k], 0.9, 0.08);
      if (was || !to) {
        am[k] = 0;
        paint();
        dtxt();
        return;
      }
      await go(k, 1);
      if (full()) end();
      else dtxt();
    };
    $("dks").addEventListener("click", (e) => {
      const b = e.target.closest("button");
      if (b) pot(b.dataset.p);
    });
    $("cs2").onclick = (e) => {
      const b = e.target.closest("button");
      if (!b) return;
      const k = b.dataset.p;
      pot(k);
      $("cs2").querySelector(`[data-p=${k}]`).focus({ preventScroll: true });
    };
    $("dz").onclick = async () => {
      if (!I) return;
      run++;
      if (full() || !self) {
        self = 1;
        auto = 2;
        free = 0;
        mx.clearRect(0, 0, 720, 720);
        cell.clear();
        for (const p of PG) am[p[0]] = 0;
        paint();
        dtxt();
      } else {
        await Promise.all(PG.filter((p) => am[p[0]] < 1).map((p) => go(p[0], 1)));
        if (full()) end();
      }
    };
    // screen point -> point on the tilted paper
    const M = [0.6956482, -0.2554802, 226, -0.03158735, 0.393239, 346, -0.0001061226, -0.0002207143, 1],
      inv = (u, v) => {
        const [a, b, c, d, e, f, g, h, i] = M,
          x = (e * i - f * h) * u + (c * h - b * i) * v + (b * f - c * e),
          y = (f * g - d * i) * u + (a * i - c * g) * v + (c * d - a * f),
          w = (d * h - e * g) * u + (b * g - a * h) * v + (a * e - b * d);
        return [x / w, y / w];
      };
    let lp = null;
    const B = $("dbr"),
      at = (e) => {
        const r = $("dks").getBoundingClientRect(),
          X0 = e.clientX - r.left,
          Y0 = e.clientY - r.top;
        B.style.opacity = 1;
        B.style.transform = `translate(${X0 - B.offsetWidth / 2}px,${Y0 - B.offsetHeight}px) rotate(24deg)`;
        return inv((X0 / r.width) * 867, (Y0 / r.width) * 867);
      };
    const dab = (p) => {
      if (!self || full()) return;
      const q = lp || p;
      mx.strokeStyle = "#000";
      mx.lineCap = "round";
      mx.shadowColor = "#000";
      mx.shadowBlur = 14;
      mx.lineWidth = 88;
      mx.beginPath();
      mx.moveTo(...q);
      mx.lineTo(p[0] + 0.1, p[1]);
      mx.stroke();
      free = 1;
      const n = Math.ceil(Math.hypot(p[0] - q[0], p[1] - q[1]) / 30) + 1;
      for (let i = 0; i <= n; i++) {
        const X1 = q[0] + ((p[0] - q[0]) * i) / n,
          Y1 = q[1] + ((p[1] - q[1]) * i) / n;
        for (const [a, b] of [
          [0, 0],
          [36, 0],
          [-36, 0],
          [0, 36],
          [0, -36],
        ]) {
          const c = ((X1 + a) / 60) | 0,
            d = ((Y1 + b) / 60) | 0;
          if (c >= 0 && c < 12 && d >= 0 && d < 12) cell.add(c * 12 + d);
        }
      }
      lp = p;
      paint();
      if (cell.size > 112) {
        lp = null;
        for (const p of PG) am[p[0]] = 1;
        paint();
        end();
      }
    };
    $("dk").addEventListener("pointerdown", (e) => {
      if (!self && I) $("dz").click();
      lp = null;
      $("dk").setPointerCapture(e.pointerId);
      B.dataset.d = 1;
      dab(at(e));
    });
    $("dk").addEventListener("pointermove", (e) => {
      const p = at(e);
      if (B.dataset.d) dab(p);
    });
    for (const n of ["pointerup", "pointercancel", "pointerleave"])
      $("dk").addEventListener(n, (e) => {
        B.dataset.d = "";
        lp = null;
        if (n !== "pointerup" || e.pointerType === "touch") B.style.opacity = 0;
      });
    new ResizeObserver(() => $("dks").style.setProperty("--k", $("dks").clientWidth / 867)).observe($("dks"));
    const ld = new IntersectionObserver(
      (e) => {
        if (!e.at(-1).isIntersecting) return;
        ld.disconnect();
        Promise.all(["dc", "dc-l", "dc-r", "dc-b", "dc-g", "dc-y"].map((n) => img(n).then((i) => [n, i])))
          .then((a) => {
            I = Object.fromEntries(a);
            paint();
            new IntersectionObserver(
              async (e, o) => {
                if (!e.at(-1).isIntersecting) return;
                o.disconnect();
                if (auto || self) return;
                auto = 1;
                const j = run;
                for (const p of [PG[0], PG[1], PG[2], PG[3]]) {
                  if (j !== run) return;
                  const d = go(p[0], 1, 1000).then(dtxt);
                  await Promise.race([d, wait(620)]);
                }
              },
              { threshold: 0.35 },
            ).observe($("dks"));
          })
          .catch(() => {});
      },
      { rootMargin: "900px" },
    );
    ld.observe($("dks"));
  }
  let sp = 0;
  $("cv").onclick = () => {
    const to = (sp += Math.PI / 4);
    if (calm) {
      A.r = to;
      draw();
      return;
    }
    const f = A.r,
      t0 = performance.now();
    const go = (n) => {
      if (to !== sp) return;
      const k = Math.min(1, (n - t0) / 600);
      A.r = f + (to - f) * (1 - (1 - k) ** 3);
      draw();
      if (k < 1) requestAnimationFrame(go);
    };
    requestAnimationFrame(go);
  };
  $("rnd").onclick = () => {
    const o = A.m + A.c + A.f + A.g,
      pk = (a) => a[(Math.random() * a.length) | 0][0];
    do {
      A.m = pk(OP.mo);
      A.c = pk(OP.co);
      A.f = pk(OP.fr);
      A.g = pk(OP.gr);
    } while (o === A.m + A.c + A.f + A.g);
    ctl();
    draw();
  };
  // shell
  const show = () => {
    [...$("nav").children].forEach((a, i) => a.setAttribute("aria-label", L(NT[i])));
    board();
    if (opened) enter();
    $("snd").textContent = S.snd ? L(["Ton an", "소리 켬"]) : L(["Ton aus", "소리 끔"]);
    $("snd").setAttribute("aria-pressed", S.snd);
    nm();
    syl();
    cast();
    house();
    tone();
    ctl();
    dtxt();
  };
  $("snd").onclick = () => {
    S.snd = !S.snd;
    if (!S.snd) hush();
    vid.muted = !S.snd;
    save();
    show();
  };
  $("rst").onclick = () => {
    S = { ...S, who: null, name: "", st: {}, b: 0, sl: {}, op: 0 };
    save();
    fnd.clear();
    grp = 0;
    $("nm").value = "";
    met.clear();
    seen.clear();
    c = 1;
    q = gd = ps = 0;
    who(null);
    $("again").click();
    show();
    opened = false;
    vid.pause();
    vid.currentTime = 0;
    vid.hidden = true;
    $("tor").classList.remove("open");
    $("gateBub").style.display = "";
    document.querySelector("#gate .g").src = "/journey/a/gate.webp";
    T.forEach(([e, t]) => {
      e.textContent = t;
    });
    $("tor").scrollIntoView();
  };
  who(S.who);
  show();
  // The lettering fonts for names are heavy, so they wait until the first screen stands.
  root.addEventListener(
    "journey-open",
    () =>
      Promise.all(
        [
          ["Courgette", "Le"],
          ["CourgetteX", "ł"],
          ["YeonSung", "레"],
        ].map((f) => document.fonts.load("200px " + f[0], f[1])),
      )
        .then(() => {
          pn0 = S.name.trim();
          nm();
        })
        .catch(() => {}),
    { once: true },
  );

  return () => {
    stops.forEach((f) => f());
    all("video").forEach((v) => v.pause());
    hush();
  };
}
