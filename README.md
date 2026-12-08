# ZYX Browser

Minimalistyczna, zorientowana na prywatność i niskie zużycie RAM-u dystrybucja portable oparta na silniku Gecko (Firefox ESR).

## Struktura

- `config/policies.json` — polityki wyłączające telemetrię, Pocket, AI i zbędne usługi oraz ustawiające DuckDuckGo jako domyślną wyszukiwarkę.
- `config/zyx-prefs.js` — ustawienia `user.js` ograniczające zużycie RAM-u, cache i śledzenie.
- `theme/` — minimalistyczny układ One-Bar (`userChrome.css`) oraz styl stron wewnętrznych (`userContent.css`).
- `startpage/` — lokalny ekran startowy bez zewnętrznych połączeń z przełącznikiem DuckDuckGo / Brave / Startpage.
- `extension/` — wbudowane rozszerzenie ZYX Eco do automatycznego i ręcznego usypiania nieaktywnych kart.
- `scripts/build-portable.ps1` — skrypt budujący paczkę portable dla Windows x64.

## Budowanie i uruchomienie (Windows)

```powershell
.\scripts\build-portable.ps1
```

Po zakończeniu budowania uruchom:

```powershell
.\dist\ZYX-Browser-Portable\ZYX-Browser.bat
```
