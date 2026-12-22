// icon_gamepad – 32×32 UI-Icon (Spielplatz/Spielen), eigene Pixelart (MIT).
// Build (pxl): node <pxl>/bin/pxl.js build pixelart/icons/icon_gamepad.px.js --only icon_gamepad
// Ergebnis: out/sprites/icon_gamepad.png (32×32) nach assets/alt/ui/icon_gamepad.png kopieren (Altbestand).
pal({
  k: "#174952", // outline / deep teal
  d: "#4BA3A1", // mid teal shade
  D: "#2E7F86", // deep teal shade
  B: "#65BAB5", // body teal
  L: "#A9E0D3", // light teal
  w: "#D8F3E8", // specular
  p: "#0F4A54", // d-pad deep
  q: "#3A8B93", // d-pad edge light
  y: "#D99A2B", Y: "#FFE177", h: "#FFF3C4", // yellow button
  r: "#C4605C", R: "#F08E7D", c: "#FFC7B8", // coral button
})

sprite("icon_gamepad", { w: 30, h: 30, outline: "k" }, (c) => {
  // ---- Silhouette (Innenkoordinaten; Outline ergänzt 1 px ringsum) ----
  c.ellipse(14.5, 10, 12, 6, "B")
  c.rect(2, 10, 26, 8, "B")
  c.ellipse(5.5, 17, 4, 7, "B")
  c.ellipse(23.5, 17, 4, 7, "B")
  c.ellipse(14.5, 23, 5.5, 7, "_")
  for (let y = 0; y < 30; y++) {
    for (let x = 0; x < 15; x++) {
      const v = c.key(x, y)
      c.px(29 - x, y, v === "." ? "_" : v)
    }
  }

  // ---- Kantenlicht: oben/links hell, unten/rechts schattiert ----
  const opaque = (x, y) => x >= 0 && y >= 0 && x < 30 && y < 30 && c.get(x, y) !== 0
  for (let y = 0; y < 30; y++) {
    for (let x = 0; x < 30; x++) {
      if (c.key(x, y) !== "B") continue
      const left = !opaque(x - 1, y)
      const up = !opaque(x, y - 1)
      const right = !opaque(x + 1, y)
      const down = !opaque(x, y + 1)
      if (right || down) c.px(x, y, "d")
      else if (left || up) c.px(x, y, "L")
    }
  }

  // ---- tiefere Schattierung an den Griffunterseiten ----
  for (let y = 0; y < 30; y++) {
    for (let x = 0; x < 30; x++) {
      if (c.key(x, y) !== "d") continue
      if (y >= 22 && (x < 10 || x > 19)) c.px(x, y, "D")
    }
  }

  // ---- Glanzstreifen auf der oberen linken Wölbung ----
  c.hline(10, 5, 3, "w")
  c.hline(7, 6, 4, "w")
  c.hline(5, 7, 3, "w")
  c.hline(4, 8, 2, "L")
  c.hline(3, 9, 2, "L")
  // Highlight am linken Griff
  c.vline(1, 15, 3, "L")
  c.vline(2, 13, 2, "L")

  // ---- D-Pad (x 5..11, y 9..15) ----
  c.rect(5, 11, 7, 3, "p")
  c.rect(7, 9, 3, 7, "p")
  // Fase: Ober- und linke Kanten fangen Licht
  c.hline(7, 9, 3, "q")
  c.hline(5, 11, 2, "q")
  c.hline(10, 11, 2, "q")
  c.vline(5, 11, 3, "q")

  // ---- Select-/Start-Pillen ----
  c.hline(13, 12, 2, "p")
  c.hline(17, 12, 2, "p")

  // ---- Aktionsknopf oben: Gelb ----
  c.circ(19, 9, 2, "Y")
  c.px(18, 7, "h"); c.px(19, 7, "h")
  c.px(17, 8, "h"); c.px(17, 9, "h")
  c.px(21, 9, "y"); c.px(21, 10, "y")
  c.px(19, 11, "y"); c.px(20, 11, "y")

  // ---- Aktionsknopf unten: Koralle ----
  c.circ(23, 13, 2, "R")
  c.px(22, 11, "c"); c.px(23, 11, "c")
  c.px(21, 12, "c"); c.px(21, 13, "c")
  c.px(25, 13, "r"); c.px(25, 14, "r")
  c.px(23, 15, "r"); c.px(24, 15, "r")
})
