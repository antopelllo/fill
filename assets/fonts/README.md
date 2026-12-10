# Schriften

Aktuell im Einsatz:

- `NotoSans-Regular.ttf`, `NotoSans-Bold.ttf` (SIL OFL 1.1)
- `NotoSansMath-Regular.ttf`, `NotoSansSymbols2-Regular.ttf` als Fallbacks für
  Mathe- und Sonderzeichen (SIL OFL 1.1)

## Optionaler Display-Font

Die Art Bible empfiehlt **Fredoka** oder **Baloo 2** für Überschriften,
Fill-Sprechblasen und große Zahlen. Der Code ist vorbereitet: Wird

```text
assets/fonts/Fredoka-SemiBold.ttf
```

abgelegt, nutzt `FillTheme.display_font()` sie automatisch für Titel und
Buttons; ohne Datei bleibt Noto Sans Bold der Fallback. Die Datei muss unter
SIL OFL 1.1 stehen; die Lizenz danach in `LICENSES/` und
`THIRD-PARTY-NOTICES.md` ergänzen.
