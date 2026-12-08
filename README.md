# ZYX Browser

Minimalistyczna, zorientowana na prywatność i niskie zużycie RAM-u dystrybucja portable oparta na silniku Gecko (Firefox ESR).

## Struktura

- `config/policies.json` — polityki wyłączające telemetrię, Pocket, AI i zbędne usługi oraz ustawiające DuckDuckGo jako domyślną wyszukiwarkę.
- `config/zyx-prefs.js` — ustawienia `user.js` ograniczające zużycie RAM-u, cache i śledzenie.
- `theme/` — minimalistyczny układ One-Bar (`userChrome.css`) oraz styl stron wewnętrznych (`userContent.css`).
- `startpage/` — lokalny ekran startowy bez zewnętrznych połączeń z przełącznikiem DuckDuckGo / Brave / Startpage.
- `extension/` — wbudowane rozszerzenie ZYX Eco do automatycznego i ręcznego usypiania nieaktywnych kart.
- `scripts/build-portable.ps1` — skrypt budujący paczkę portable dla Windows x64 (Etap 1).
- `gecko/` — konfiguracja `mozconfig`, własny branding (`browser/branding/zyx`) oraz skrypty przygotowania i pakowania źródeł Gecko (Etap 2).
- `.github/workflows/build-gecko-win64.yml` — workflow GitHub Actions kompilujący własną binarkę `zyx.exe` na Windows x64.

## Budowanie i uruchomienie (Windows)

```powershell
.\scripts\build-portable.ps1
```

Po zakończeniu budowania uruchom:

```powershell
.\dist\ZYX-Browser-Portable\ZYX-Browser.bat
```

## Etap 2 — kompilacja własnej binarki `zyx.exe` ze źródeł Gecko

Pełna kompilacja źródeł Gecko wymaga ~80 GB wolnego miejsca na dysku i co najmniej 32 GB RAM (lub szybkiego swapu) oraz środowiska MozillaBuild/Visual Studio. Zalecane jest budowanie przez workflow GitHub Actions (`Build ZYX Browser (Gecko Win64)`):

1. Wypchnij repozytorium na GitHub:
   ```powershell
   git push -u origin main
   ```
2. W zakładce **Actions** uruchom ręcznie workflow **Build ZYX Browser (Gecko Win64)** i pobierz artefakt `ZYX-Browser-win64` (`ZYX-Browser-win64.zip`).
