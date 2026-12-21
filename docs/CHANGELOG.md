# Mekkio (Thryve): dziennik techniczny

Pełna historia aplikacji od pierwszego commita (2026-08-21) do teraz: każda wersja, data, co się zmieniło i który commit to zrobił. Służy do szybkiego odnalezienia, **kiedy i dlaczego** coś się zmieniło, oraz do cofnięcia zmiany, jeśli coś się zepsuje.

- **Aktualna wersja:** 4.124.3 (2026-12-21)
- **Liczba wersji:** 288 · **commitów:** 677
- Wpisy są ułożone od najnowszego. Nowy wpis dopisuje się na górze sekcji „Dziennik wersji” przy każdym bumpie `APP_VERSION`.

## Spis treści

1. [Jak z tego korzystać](#jak-z-tego-korzystać)
2. [Zasady wersjonowania](#zasady-wersjonowania)
3. [Architektura w skrócie](#architektura-w-skrócie)
4. [Oś czasu: najważniejsze etapy](#oś-czasu-najważniejsze-etapy)
5. [Dziennik wersji](#dziennik-wersji)

---

## Jak z tego korzystać

Każdy wpis ma skrót commita (np. `bdaa94e`). Z nim w terminalu (w folderze `THRYVE`):

```bash
git show bdaa94e
```
Pełny opis commita i dokładny diff: co i dlaczego się zmieniło.

```bash
git log --oneline --grep="Trener AI"
```
Wszystkie commity z danym słowem w opisie.

```bash
git show 4b0796a:index.html > /tmp/index-4.43.1.html
```
Podgląd całej aplikacji w danej wersji, bez ruszania bieżącego kodu.

```bash
git revert bdaa94e
```
Cofnięcie jednego commita nowym commitem. Historia zostaje nietknięta.

Szukanie: `Cmd+F` po nazwie ekranu (GYM, Dashboard, Stats, BUILDER), funkcji (sync, kcal, AI) albo numerze wersji.

**Uwaga o nazwach:** commity do ~4.36 są po angielsku, późniejsze po polsku. Sekcje przemianowano w 4.41.0: GYM → Trening, HISTORY → Dziennik, BUILDER → Kreator, STATS → Postępy. W kodzie i starszych wpisach zostały stare nazwy.

---

## Zasady wersjonowania

`MAJOR.MINOR.PATCH`, numer w stałej `APP_VERSION` w `index.html`. Widać go w panelu konta.

| Część | Kiedy | Wpis „Co nowego” w apce |
|---|---|---|
| MAJOR (x.0.0) | duża nowa funkcja zmieniająca apkę | tak |
| MINOR (4.x.0) | nowa funkcja lub widoczna zmiana UI/UX | tak |
| PATCH (4.44.x) | poprawki, drobne błędy, refaktor | zwykle nie (popup się nie pokazuje) |

Wpisy dla użytkownika (PL + EN) siedzą w obiekcie `CHANGELOG` w `index.html`. Ekran „Historia zmian” w panelu konta pokazuje je wszystkie. Ten dokument jest ich technicznym odpowiednikiem: obejmuje **każdą** wersję, także PATCH, i podaje commity.

Service worker (`sw.js`) działa w trybie network-first, więc nowa wersja dociera bez zmiany `CACHE_NAME` (obecnie `mekkio-cache-v27`). Nazwę cache podbija się tylko przy zmianie samego `sw.js` albo listy plików w cache.

---

## Architektura w skrócie

Stan na 4.44.0.

| Element | Gdzie | Uwagi |
|---|---|---|
| Biblioteki | `vendor/supabase-2.117.2.js` | od 4.47.3 lokalnie zamiast CDN |
| Aplikacja | `index.html` | jeden plik: CSS w `<style>`, JS w `<script>`. PWA na iPhone'a |
| Service worker | `sw.js` | network-first, tylko własna domena, bez cache'owania Supabase |
| Manifest / ikony | `manifest.json`, `icon-192.png`, `icon-512.png`, `icon-maskable-192.png`, `icon-maskable-512.png` (Android, od 4.112.4), `apple-touch-icon.png`, `favicon.png` | |
| Animacja sukcesu | `lottie.min.js`, `success.json` | ekran końca treningu (od 4.11.0) |
| Ikony ćwiczeń | `icons/exercises/` | render 3D od 4.43.0 |
| Udostępnianie treningu | `index.html` (`renderWorkoutCard`, `openShareSheet`, `workoutRecord`), `icons/share/hero-1..5.jpg` | od 4.63.0; klucz `mekkio_share_state_v1` (format, układ, tło, kolor); oryginały teł w `assets-src/share-originals/` (poza repo) |
| Polityka prywatności | `polityka-prywatnosci.html` | od 4.40.0 (RODO) |
| Schemat bazy | `supabase-schema.sql` | idempotentny, można puszczać ponownie |
| Edge Functions | `supabase/functions/ai-proxy`, `supabase/functions/delete-account`, `supabase/functions/apple-store-token`, `supabase/functions/_shared/apple.ts` | proxy do Claude, usuwanie konta (unieważnia też token Apple), zapis tokenu Apple po logowaniu; sekrety `APPLE_TEAM_ID`/`APPLE_KEY_ID`/`APPLE_PRIVATE_KEY` |
| Dashboard statystyk | `stats.html` → **app.mekkio.app/stats** + Edge Function `supabase/functions/admin-stats` | od 2026-10-01, prywatny: tylko zbiorcze liczby, tylko konta z sekretu `STATS_ADMIN_EMAILS`; `service_role` ma `select` na `workouts`. Goście niewidoczni, pobrania w App Store Connect |
| Ćwiczenia czasowe | `index.html` (`mode:'time'`, `tm*`), `docs/mekkio_domyslne_wartosci.md`, `docs/exercise-defaults-review.md` | od 4.51.0; seria czasowa = `{weight:0, reps:0, durationSec, perSide?}`; klucz `mekkio_tm_notif_asked_v1` (bez prefiksu `fitlog_`); natywnie wtyczka `@capacitor-community/keep-awake` (`native/package.json`) i powiadomienia lokalne id 91000+ |; kardio od 4.52.0: `metrics` w bibliotece, pola serii `distanceM`/`inclinePct`/`level`/`floors`/`jumps` (bez kalorii na serii), kalorie całego treningu z `CARDIO_MET` + ACSM
| Zasady ruchu / animacji | `CLAUDE.md` + tokeny `--m-*` w `:root` | od 4.42.4 |
| Hosting (główny) | Cloudflare Workers (static assets): **app.mekkio.app** | od 2026-09-28; repo `mekkio`, build `sh scripts/build-web.sh` → `dist/` (tylko pliki apki), `wrangler.jsonc` |
| Hosting (lustro) | GitHub Pages: `maciejmleczko-ux.github.io/thryve/` | stare ikony na pulpicie; jeden `git push` idzie do obu repo (`origin` ma dwa push URL). Inny adres = osobny localStorage |

**Dane lokalne (localStorage, prefiks `fitlog_`, sufiks `_v1`):** `workouts`, `runs`, `training_plans`, `starred_plan`, `deleted_builtin_plans`, `custom_exercises`, `exercise_notes`, `gym_live_timer`, `exercise_order`, `weight_log`, `body_data`, `avatar`, `kcal_factor`, `profile_name`, `gym_session_draft`, `gym_session_timing`, `gym_today_swaps`, `onboard_seen`, `install_prompt_dismissed`, `last_seen_version`, `load_nudge` (4.112.2), `mekkio_show_plans_v1`, `mekkio_gym_deck_v1`, `mekkio_gym_deck_move_v1` (4.119.0, bez prefiksu `fitlog_`; `0` = plany Mekkio ukryte, tylko lokalnie), `workout_reminder` (4.47.8), `health` (4.47.14, Apple Zdrowie: enabled/lastSync), `update_snooze` (4.47.21, `{build, until}`). Wpisy wagi ze Zdrowia mają `src:"health"` (4.47.16). Pola treningu tylko lokalne: `startedAt`, `endedAt`, `kcalWatch`, `kcalWatchSrc`. Losowy trening: `mekkio_random_v1` (lista ćwiczeń, ustawienia, wylosowany zestaw, przypięcia; tylko lokalnie, od 4.124.0).

**Chmura (Supabase, od 4.35.0):** tabele `profiles` (plus kolumny JSON: `weight_log`, `body_data`, `ai_preferences`, `custom_exercises`, `exercise_notes`; tekst: `avatar`), `plans` (od 4.47.19 z kolumną `periodized`), `workouts`, `ai_usage`, `apple_tokens` (refresh token z Sign in with Apple, tylko `service_role`, klient nigdy nie czyta — do unieważnienia przy usuwaniu konta). RLS włączone na wszystkich. Logowanie: e-mail + hasło, Google, Apple (natywnie w apce iOS od 4.47.2). Tryb gościa działa bez konta. Nie synchronizują się: biegi (`runs`, tylko odczyt, nowych nie da się dodać) i lista usuniętych wbudowanych planów. Ulubione ćwiczenia usunięte w 4.44.1.

---

## Oś czasu: najważniejsze etapy

| Okres | Wersje | Co się wydarzyło |
|---|---|---|
| 21.08 | przed 2.1.1 | Start jako **Thryve**: jeden plik HTML, ekrany GYM / RUNNING / HISTORY / STATS według Figmy v2.0, analityka GoatCounter |
| 22–23.08 | 2.1.1 → 2.6.0 | PWA (manifest, service worker, auto-reload), lokalny profil, popup „Co nowego” i semver, przesuwanie między zakładkami, formularz opinii |
| 24.08 | 2.7.0 → 3.5.0 | Karty do udostępniania, pływające menu (pigułka), **wersja angielska (3.0.0)**, własne ćwiczenia, przeciąganie kafli, pierwsze plany treningowe (beta) |
| 24–26.08 | **4.0.0** → 4.7.1 | **Plany treningowe oficjalnie**: wybór planu na starcie, ulubione, filtr sprzętu, udostępnianie planu kodem, kettlebell, rozgrzewka/rozciąganie, popup logowania serii |
| 27.08–01.09 | 4.7.1 (build 1–128) | Ukryty podgląd **redesignu v3 z Figmy**: Dashboard, GYM v2, Plans v2, edytor planu v2, History v2, Stats v2, nowe menu. Rozwijane jako numerowane buildy w jednej wersji |
| 01.09 | 4.8.0 → 4.10.2 | **Zmiana nazwy na Mekkio**, v3 staje się główną wersją apki, ekran ładowania, ekran końca treningu |
| 02.09 | 4.10.3 → 4.10.40 | Wielkie sprzątanie: tokeny designu (kolory, promienie, typografia, font Geist), usunięcie całego starego UI v2 (etapy L5), tłumaczenia i18n nowych ekranów |
| 02–09.09 | 4.11.0 → 4.17.x | Animacja Lottie po treningu, podsumowania, karta na Instagram, wspólna powłoka bottom sheet `.m-sheet`, zamiana ćwiczenia, notatki, „Powtórz ostatni trening” |
| 09.09 | 4.18.0 → 4.23.x | **Panel konta** (tryb gościa), dziennik wagi, **kalorie na trening** (model tonażowy v2), automatyczna kolejność ćwiczeń, avatar, kopia zapasowa w panelu |
| 10–11.09 | 4.24.0 → 4.34.0 | Statystyki: rekordy e1RM, karuzela wykresów, ring tygodniowy „kometa”, swipe w kalendarzu, animowane menu, **kalistenika**, pominięte dni planu, nowa ikona apki |
| 12–15.09 | 4.35.0 → 4.36.x | **Konta w chmurze (Supabase)** i synchronizacja, logowanie Google, poprawki klawiatury iOS, koniec czerwonego tła GYM/BUILDER |
| 16–17.09 | 4.37.0 → 4.39.x | **Trener AI** (Edge Function → Claude): analiza ostatniego treningu, preferencje, podpowiedzi przy ćwiczeniach |
| 17–21.09 | 4.40.0 → 4.41.x | **RODO**: usuwanie konta, polityka prywatności. Nowe nazwy sekcji. Walka z paskiem iOS 27 |
| 22–24.09 | 4.42.0 → 4.43.0 | **Periodyzacja falująca** w Kreatorze, kolejność antagonistyczna, system ruchu Mekkio + `CLAUDE.md`, sheety nad klawiaturą, **ikony ćwiczeń 3D** |
| 25.09 | 4.43.1 → 4.44.0 | Audyt: sync edycji, XSS, service worker, limit AI. **Sync własnych ćwiczeń i notatek**, scalanie danych gościa przy logowaniu |
| 14.10 | 4.67.0 | **Profil v2** wg Figmy: osobny ekran (push z awatara), arkusze Rekordy i Odznaki, Ustawienia, wspólny silnik odznak, koniec starego panelu konta |
| 10.12 | 4.122.0 | **Mekkio Wrap**: podsumowanie roku w formie stories (do 10 slajdów) z kartą 9:16 do udostępnienia, liczone lokalnie |

---

## Dziennik wersji

Każdy wpis: numer wersji, typ (MAJOR/MINOR/PATCH), daty, opis dla użytkownika (jeśli wersja go ma), lista commitów od najnowszego. Pełne uzasadnienie zmian jest w opisie commita (`git show <hash>`).

<!-- NOWE WPISY DOPISUJ PONIŻEJ TEJ LINII (najnowszy na górze) -->

### 4.124.3 · PATCH · 2026-12-21

Trening (dotychczasowy wygląd): dotknięcie karty w „Moich treningach” albo „Treningach z planów” otwierało trening z sąsiedniej karty (zgłoszenie z filmem: „Kalistenika” z 2 ćwiczeniami otwierała „Kalistenikę 5 ćwiczeń”). Od 4.124.0 karta Losowego treningu była dopisywana do rzędu po zbudowaniu `gymWsList`, więc indeksy kart przesunęły się o 1. Teraz lista powstaje po dodaniu wszystkich kart.

**Commity (1):**

- `610019f` 2026-12-20 — iOS: Build 105 (1.0.3) z 4.124.2

### 4.124.2 · PATCH · 2026-12-20

Wrap: po odkryciu wszystkich kart Top 5 na dole pojawia się przycisk „Dalej” (dotknięcie karty tylko ją obraca, więc łatwo było utknąć). Ponowne otwarcie Wrapu w trakcie zamykania nie chowa już nowego okna przy grającej muzyce; wywołane tylko z kodu, przyczyna pustego ekranu zgłoszonego na iPhonie (Build 104) nadal nieznana.

**Commity (1):**

- `b814525` 2026-12-20 — Wrap: przycisk Dalej, spóźnione zamknięcie

### 4.124.1 · PATCH · 2026-12-19

Mekkio Wrap: karty Top 5 odkryte wcześniej zostają odkryte po powrocie na slajd (częściowo odkryty zestaw wznawia się od następnej karty). Stan żyje do zamknięcia Wrapu (`slides[i].open`).

**Commity (2):**

- `1e460aa` 2026-12-19 — Wrap: odkryte karty Top 5 zostaja odkryte po powrocie na slajd
- `42347ec` 2026-12-19 — iOS: Build 103 (1.0.3) z 4.124.0

### 4.124.0 · MINOR · 2026-12-19

**Dla użytkownika (wpis „Co nowego”):**

> **Losowy trening.** Dodano: Zaznacz ćwiczenia, które znasz, a Mekkio ułoży z nich trening. Po każdym zapisanym dostajesz nowy zestaw. Przypnij ćwiczenia, które mają zostać, zamień te, które Ci nie pasują, albo wylosuj resztę jeszcze raz. Wybierz, czy ćwiczysz całe ciało, górę, dół czy na zmianę, ile chcesz ćwiczeń i jak często zestaw ma się zmieniać. Ustawienia otworzysz zębatką na karcie. Ulepszono: Wróć do wyboru treningu także w dniu z planem: dopóki nie zapiszesz serii, na ekranie Trening masz strzałkę wstecz.

**Zakres techniczny:** moduł `rtw` (przed `gymDeck`), okna `#rtSheet`, `#rtPoolSheet`, `#rtSetSheet`, karta w `gymDeck` (`rtHtml`) i w dotychczasowym wyglądzie (`rtw.wsEntry`), wiersz w Ustawieniach → Trening. Stan w `mekkio_random_v1`, bez synchronizacji z kontem; kasuje go `clearAllLocalUserData()`. Teksty EN pod kluczami `rt*` w `T_EN`. Wstecz w dniu z planem: flaga `gymPick` (w pamięci), `gymEmptyStateV2()` zwraca wtedy true, pierwsza karta to dzisiejszy trening (`planToday` → `startTodayPlanV2()`), a pusty trening startuje przez `repeatMode` z pustą listą, żeby nie dołączać ćwiczeń z planu.

**Commity (13):**

- `0b40c76` 2026-12-19 — Trening: w dniu z planem wstecz wraca do wyboru treningu (pierwsza karta = dzisiejszy trening), pusty trening bez cwiczen z planu
- `ec7fede` 2026-12-19 — Losowy trening: angielska wersja (karta, okno zestawu, Moje cwiczenia, ustawienia, komunikaty, etykiety dla czytnika)
- `e8f48ee` 2026-12-18 — Losowy trening: odpiete stale cwiczenia nie wracaja jako zablokowane przy kolejnym losowaniu
- `10280bf` 2026-12-18 — Losowy trening: rzadsze i o 10% grubsze kreski na zablokowanych cwiczeniach
- `ab0fd51` 2026-12-18 — Losowy trening: ciensze i gestsze kreski na zablokowanych cwiczeniach
- `60810dd` 2026-12-18 — Losowy trening: zablokowane cwiczenia w oknie zestawu w cienkie pomaranczowe kreski zamiast grafitu
- `05fe6c0` 2026-12-18 — Losowy trening: przypiete i stale cwiczenia w oknie zestawu w grafitowym kolorze (platki, pastylka, klodka)
- `14446cc` 2026-12-18 — Losowy trening: wiersz w nowej sekcji Trening na gorze Ustawien zamiast w Wygladzie
- `44ed979` 2026-12-18 — Losowy trening: wiersz w Ustawieniach (Wyglad) otwiera ustawienia losowego treningu
- `c1db01e` 2026-12-18 — Losowy trening: w dotychczasowym wygladzie karta w rzedzie Moje treningi (partie, ikona, liczba cwiczen) zamiast banera
- `a666234` 2026-12-17 — Losowy trening: baner z tym samym gradientem co karta (bez szkla z reguly zbiorczej)
- `e410644` 2026-12-17 — Losowy trening: baner w dotychczasowym wygladzie Treningu, zebatka ustawien w oknie zestawu
- `fa3b3b2` 2026-12-17 — Losowy trening: karta w Treningu, okno zestawu, Moje ćwiczenia i ustawienia (lokalnie, bez synchronizacji)

### 4.123.1 · PATCH · 2026-12-19

**Zakres techniczny:** zgłoszenie użytkownika, że nie dostał maila z potwierdzeniem konta. Okno logowania ma przycisk `#authResendBtn` („Wyślij mail ponownie”, `resendConfirmation()` → `auth.resend({type:'signup'})`), widoczny po rejestracji i po logowaniu na niepotwierdzone konto. Po wysyłce odlicza 60 s (limit Supabase). Komunikaty pokazują adres, na który poszedł link, i podpowiadają spam oraz zakładkę z ofertami. Rejestracja na adres z potwierdzonym kontem (puste `identities`, Supabase nie wysyła wtedy maila) pokazuje „To konto już istnieje” zamiast „Konto założone”.

### 4.123.0 · MINOR · 2026-12-14

**Dla użytkownika (wpis „Co nowego”):**

> **Przerwa w tle.** Ulepszono: Zwiń ekran przerwy przyciskiem „Zwiń” albo ruchem palca w dół i w trakcie przerwy dodaj ćwiczenie albo zajrzyj do innego. Po zwinięciu odliczanie widać na ekranie Trening i w menu na dole. Dotknij czasu, a ekran przerwy wróci.

**Zakres techniczny:** zgłoszenie użytkownika (plansza przerwy zasłaniała wszystko, nie dało się dodać ćwiczenia). Wariant A + D z makiet `mockups/przerwa-zwijanie/`. Plansza `.rst` ma przycisk `.rst-min` („Zwiń”) i ściąganie w dół (`rstWireDrag`: 1:1 z palcem, rzut >25% wysokości albo vY>0,5 → `rstMinimize()`, inaczej snapback `.is-snap`; dotyk nie przechodzi do `mSheetDrag`). Stan `rstMin`; `restPaint` pokazuje planszę tylko gdy `!rstMin`, czerwony chip `#lgRest` odlicza zawsze i po dotknięciu (`rstChipTap`) rozwija planszę. `restMiniPaint()`: pastylka czasu na Treningu dostaje `.is-rest` („Przerwa 1:04”, pomarańcz z wypełnieniem postępu `--rst-p`, tap → `gymPillTimeTap`), kulka Trening w menu dostaje `.nav-rst` (czas + zamykający się pierścień SVG). `navTap('gym')` w czasie przerwy → `rstExpand()` (przejście na Trening, otwarcie okna ćwiczenia z przerwy i plansza). Otwarcie innego ćwiczenia w trakcie przerwy zostawia ją zwiniętą. `rstFit` czeka, aż okno ma wysokość (tarcza była za mała po rozwinięciu z pastylki). `rstGhost()`: 450 ms po otwarciu planszy „Zakończ przerwę” i „Zwiń” nie reagują (opóźnione kliknięcie z kulki, która leży pod „Zakończ przerwę”). Po teście Macieja w symulatorze: „Zwiń” i ruch w dół zamykają też okno ćwiczenia (okno zasłaniało menu i pastylkę, przerwa wyglądała na zakończoną), przez 400 ms po zwinięciu kliknięcia są blokowane (`rstShieldUntil`, pod palcem leży X Treningu), a pastylka i pierścień w kulce pokazują czas, który został (maleją jak tarcza), zamiast rosnąć. Kod przerwy trafił do repo razem z commitem `b93d9dc` innej sesji (Wrap), poprawki i wersja w osobnym commicie. Bez nowych kluczy localStorage.

**Commity (2):**

- `3097973` 2026-12-14 — 4.123.0: przerwę można zwinąć, odliczanie w chipie, pastylce i kulce menu
- `b93d9dc` 2026-12-14 — 4.122.0: Wrap - slajd Rekordy (zawiera też kod zwijania przerwy)

### 4.122.0 · MINOR · 2026-12-10

**Dla użytkownika (wpis „Co nowego”):**

> **Twój rok 2026.** Dodano: Zobacz swój rok w Mekkio: treningi, godziny na siłowni, podniesiony ciężar, ćwiczenie i partię roku, rekordy i najdłuższą serię tygodni. Udostępnij kartę z podsumowaniem albo zapisz ją jako obraz. Podsumowanie znajdziesz na Pulpicie do 15 stycznia.

**Zakres techniczny:** Mekkio Wrap, wersja okrojona na 2026 (decyzja 2026-12-10, werdykt roadmapy: free, tylko lokalnie). Pełnoekranowe stories `#wrapOverlay` (CSS `.wr-*`, JS `wrapModel` / `wrapSlides` / `wrapOpen` / `wrapShow` / `wrapClose` / `wrapWire`): intro, treningi i czas, ciężar (porównanie: słonie / samochody / pianina), ćwiczenie roku + top 5, partia roku, rekordy (zdarzenia `recordTimeline()` w roku) i największy postęp szacowanego maksa (Epley, min. 3 sesje, +5%), regularność (53 słupki tygodni, najdłuższa seria tygodni, najlepszy miesiąc), karta 9:16 (`wrapBlob`, PNG 1080×1920, bez wagi ciała i kcal) przez `shareBlob` / `scSaveBlob`. Slajd bez danych jest pomijany. Tap w prawo/lewo, przytrzymanie = pauza, ściągnięcie w dół = zamknięcie, automatyczne przejście po `--m-dur-story` (nowy token, 7 s). Wejście: ciemna karta na górze Pulpitu (`wrapDashCardHtml` w `renderDashCards`), grudzień i 1–15 stycznia, min. 5 treningów w roku; `?wrap=RRRR` w adresie wymusza rok (podgląd). Karta wyłączona z reguły szkła `.dash-card:not(.dash-cons)`. Bez nowych kluczy localStorage, bez Supabase i AI.

**Uzupełnienie 2026-12-15 (ruch całego Wrapu):** przejście między slajdami to przejazd kamery w bok zamiast gaśnięcia: każdy slajd jest osobną sceną `.wr-scene` w `#wrapScenes`, nagłówek `#wrapHead` stoi nad nimi, a klasa slajdu (`wr-s--*`) siedzi na scenie i nagłówku, nie na `#wrapOverlay` (`wrapGo` / `wrapShow(i, dir)` / `wrapDrop`; przerwany przejazd rusza z bieżącego miejsca). Start treści: `wrapBase()` / `--wr-base`. Slajd ciężaru: stado szklanych zwierząt z dokładną liczbą (słonie od 6 t, hipopotamy od 1,5 t, konie niżej; `WR_HERD`, `wrapHerd`, pliki `*-chod.webp/.mov`) zamiast maskotki. Slajd partii: stykające się słupki od najmniejszego (`wrapGb`, `wrapGbT`, `wrapGbFit`), oddalenie, słupek zwycięzcy rośnie na cały ekran i zjeżdża, odsłaniając białą kartę; karta PNG przerysowana w tym samym stylu. Pełny film na slajdzie 1. Nowe tokeny `--m-dur-pan`, `--m-dur-zoom`. Naprawione: przy ograniczonym ruchu slajd 1 trwał około sekundy.

**Uzupełnienie 2026-12-15 (dźwięk Wrapu):** nowa muzyka „Fractured riff flow” (`music.m4a`, stereo, 2 min, `MUS_VOL` .45, 1,45 s ciszy na początku); mocne wejście (`MUS_DROP`) trafia w slajd po intro, a przy wcześniejszym przejściu `WRS.musicDrop()` przeskakuje do niego z krótkim przenikaniem. Nowe pyknięcie (`pop.m4a`, `GAIN.pop` 1,5) i osobny dźwięk odkrycia karty w Top 5 (`card.m4a`). Poprawka: zakończenie starego źródła muzyki nie zeruje już nowo uruchomionego.

**Uzupełnienie 2026-12-15 (różowa yeti):** kobiety (płeć z profilu, `iconSetIsFemale()`) widzą osobne filmy `wrap-{intro,rekordy,final}-f.mp4` z klatkami `-start` / `-end`, także w obrazach do udostępniania; wybór w `wrVidF()`, bez płci zostaje niebieski yeti. Filmy MP4 muszą mieć `moov` przed `mdat` (z indeksem na końcu intro nie ruszyło na iPhonie). Zabezpieczenie w `wrapVideo()`: film bez postępu przez 1,2 s zastępuje ostatnia klatka i teksty wchodzą. Obrazy karty roku liczą się dopiero, gdy karta stoi.

**Uzupełnienie 2026-12-16 (nowy wygląd Wrapu):** slajdy na ciemnym tle z poświatą (`.wr-s--k`, warianty `wk-indigo` / `wk-plum` / `wk-navy`; jaśniejszy granat na ciężarze, partiach i karcie roku), jedna duża liczba wypełniona hologramem (`icons/wrap/holo-cyfry.webp`, wycinek `bg-tecza.webp`; pozycja wycinka na cyfrę `--bx` / `--bw`), teksty wyśrodkowane. Wykresy: treningi w miesiącach, 24 godziny, 52 tygodnie i ranking partii, kolory z `WR_MIX`. Nowy slajd „Twoja godzina” (`hr`, tylko gdy godzina startu jest znana dla min. 60% i min. 5 treningów), razem do 10 slajdów. Procenty na słupkach partii liczą się od zera. Obrazy do udostępniania (`wrapSlideBlob`) w tym samym stylu. Angielskie nazwy symboli roku i podpowiedzi przy kartach. Część starych klas `.wr-*` jest już nieużywana, do posprzątania.

**Commity (1):**

- `335845b` 2026-12-10 — 4.121.1: ptaszek zapisuje domyślne wartości przy pierwszej serii nowego ćwiczenia

### 4.121.1 · PATCH · 2026-12-10

**Zakres techniczny:** zgłoszenie użytkownika: przy pierwszym podejściu do ćwiczenia (brak historii) ptaszek w wierszu serii nie zapisywał domyślnych wartości (20 kg × dolny zakres powtórzeń), trzeba było ruszyć ciężar i powtórzenia „+/−”. `lgCanCommit()` przyjmuje teraz każde sensowne wartości (ciężar podany, powtórzenia ≥ 1), więc wiersz pokazuje je od razu i ptaszek zapisuje serię. Auto-zapis po 3 s (`lgReady()`) bez zmian: nadal czeka, aż użytkownik sam zmieni obie wartości. Bez wpisu Co nowego.

**Commity (1):**

- `80eb42c` 2026-12-09 — 4.121.0: nowe ćwiczenia Dumbbell Skull Crusher i Lying Cable Triceps Extension

### 4.121.0 · MINOR · 2026-12-09

**Dla użytkownika (wpis „Co nowego”):**

> **Triceps na leżąco.** Dodano: Zapisuj wyciskanie francuskie leżąc z hantlami jako osobne ćwiczenie „Dumbbell Skull Crusher” z własną historią i rekordami. Dodaj do planu prostowanie ramion leżąc na wyciągu: „Lying Cable Triceps Extension”.

**Zakres techniczny:** nowe ćwiczenia „Lying Cable Triceps Extension” (Triceps, maszyny/wyciąg, 3×10–15, 60 s, `lying_ext`, import `lying triceps extension (cable)`, własne ikony M/K `lying_cable_triceps_extension.png` z Weave: ławka ze „Skull Crusher” + wyciąg z „Cable Overhead Triceps Extension”) oraz „Dumbbell Skull Crusher” (Triceps, hantle, 3×10–12, 60 s), wzorzec `lying_ext` w `EXERCISE_META`, opisy PL/EN, słowa do wyszukiwania (`EX_SEARCH_PL` + `scripts/exercise-names-pl.json`). Import Strong/Hevy: `skullcrusher (dumbbell)`, `skull crusher (dumbbell)` i `lying triceps extension (dumbbell)` trafiają teraz do nowego ćwiczenia zamiast do „Skull Crusher”. Własne ikony M/K `icons/exercises/dumbbell_skull_crusher.png` i `female/` (Weave GPT Image 2.5, przeróbka ikon „Skull Crusher”: dwa hantle zamiast łamanej sztangi).

**Commity (2):**

- `610a651` 2026-12-09 — 4.120.0: nowy wygląd wyboru treningu (karty) obok dotychczasowego, przełączniki w Ustawieniach
- (ten commit) 2026-12-09 — nowe ćwiczenia Dumbbell Skull Crusher i Lying Cable Triceps Extension

### 4.120.0 · MINOR · 2026-12-09

**Dla użytkownika (wpis „Co nowego”):**

> **Nowy ekran Trening.** Dodano: Wybierz trening z dużych kart, gdy na dziś nie masz nic w planie: widzisz czas, liczbę ćwiczeń i objętość albo serie, a START od razu zaczyna trening. Stuknij w kwiatek na karcie i sprawdź ćwiczenia: każdy płatek to jedno ćwiczenie z seriami, powtórzeniami i celem na dziś. Wróć do poprzedniego wyglądu, jeśli wolisz listę: w Ustawieniach, w sekcji Wygląd, wyłącz „Nowy ekran Trening”. Tam też zmienisz sposób przesuwania kart.

**Zakres techniczny:** stan pusty Treningu ma dwa wyglądy do porównania w testach. Nowy to moduł `gymDeck` (CSS `.gd-*`, okno `#gymDeckSheet`), domyślnie włączony; dotychczasowy (`renderGymEmptyV2`) zostaje bez zmian i włącza się w Ustawieniach → Wygląd. Rozgałęzienie w `syncGymEmptyV2()`. Klucze tylko lokalne: `mekkio_gym_deck_v1` (`'0'` = dotychczasowy wygląd) i `mekkio_gym_deck_move_v1` (`'circle'` = karty po okręgu, brak klucza = stos). Cel na dziś i długość płatków z `buildSuggestion()`, START przez `startGymEntryV2()`. Dopisywanie treningu z przeszłości zostaje na dotychczasowym wyglądzie. Plany Mekkio+ się nie pokazują (`visiblePlans()`).

**Commity (1):**

- (ten commit) 2026-12-09 — nowy wygląd wyboru treningu obok dotychczasowego, przełączniki w Ustawieniach

### 4.119.1 · PATCH · 2026-12-08

**Zakres techniczny:** jedno nazewnictwo planów (PL i EN). „Wybrany plan” = plan z gwiazdką, własny albo Mekkio (wcześniej „Twój plan” i „Aktywny plan”); „Moje plany” = plany użytkownika; „Plan na dziś” = zmiana na jeden dzień (także tytuł okna z Pulpitu). Trening w toku na Pulpicie: „Plan na dziś” przy zmianie na dziś, „Trening w toku” bez planu (nowy klucz `dashInProgress`). Bez wpisu „Co nowego”.

**Commity (1):**

- `f616d23` 2026-12-08 — spójne nazwy: Wybrany plan, Moje plany, Plan na dziś

### 4.119.0 · MINOR · 2026-12-08

**Dla użytkownika (wpis „Co nowego”):**

> Dodano: Ukryj gotowe plany Mekkio, jeśli trenujesz według własnych: w Ustawieniach, w sekcji Wygląd, wyłącz „Plany Mekkio”. W każdej chwili włączysz je z powrotem.

**Zakres techniczny:** przełącznik w Ustawieniach → Wygląd (`setMekkioPlansOn`, klucz `mekkio_show_plans_v1`, tylko lokalnie). Listy do wyboru (Plany, Wszystkie plany, Plan na dziś, Treningi z planów) idą przez `listedPlans()`; wejście po id (szczegół, Start, polecany plan) dalej przez `visiblePlans()`. Plan Mekkio aktywny albo wybrany na dziś zostaje na listach, onboarding pokazuje wszystkie. Link „Pokaż plany Mekkio” w Planach i Wszystkich planach. Zmienia część decyzji P14: planów Mekkio nadal nie da się usunąć, ale można je ukryć.

**Commity (1):**

- `4c266a7` 2026-12-08 — przełącznik „Plany Mekkio” w Ustawieniach, wpis Co nowego

### 4.118.3 · PATCH · 2026-12-04

**Commity (1):**

- (ten commit) 2026-12-04 — kafel „Objętość” (koniec treningu i Historia) pokazuje, ile objętości pochodzi z masy ciała („w tym X kg z masy ciała”, bez dodatkowego ciężaru; wspomaganie zmniejsza tę część); zastępuje linijkę „Liczone z masą ciała” pod kaflami; bez wpisu Co nowego

### 4.118.2 · PATCH · 2026-12-03

**Commity (1):**

- (ten commit) 2026-12-03 — poprawione ikony M/K „Leg Press Calf Raise”: pełna platforma suwnicy z całą dolną krawędzią pod stopami, bez wpisu Co nowego

### 4.118.1 · PATCH · 2026-12-03

**Commity (1):**

- (ten commit) 2026-12-03 — własne ikony M/K dla „Leg Press Calf Raise” (`icons/exercises/leg_press_calf_raise.png` i `female/`, Weave GPT Image 2.5, wzór: ikona suwnicy), bez wpisu Co nowego

### 4.118.0 · MINOR · 2026-12-03

**Dla użytkownika (wpis „Co nowego”):**

> Dodano: Zapisuj wspięcia na palce na suwnicy jako osobne ćwiczenie „Leg Press Calf Raise” z własną historią i rekordami.

**Commity (1):**

- (ten commit) 2026-12-03 — nowe ćwiczenie „Leg Press Calf Raise” (Łydki, maszyny, 3×12–20, ikona `leg_press`): `GYM_PLAN_EXTRA_V2`, `EXERCISE_META`, opisy PL/EN, `EX_SEARCH_PL` + `scripts/exercise-names-pl.json`, alias importu „calf press on leg press” przeniesiony z „Calf Raise”

### 4.117.5 · PATCH · 2026-12-03

**Commity (1):**

- (ten commit) 2026-12-03 — ćwiczenia z masą ciała: wspomaganie (guma, maszyna) do 100 kg (220 lb) zamiast 60 kg (130 lb), bez wpisu Co nowego

### 4.117.4 · PATCH · 2026-12-03

**Commity (1):**

- (ten commit) 2026-12-03 — ćwiczenia z masą ciała: dodatkowy ciężar do 250 kg (550 lb) zamiast 150 kg (330 lb), na prośbę użytkownika; wspomaganie zostaje do 60 kg (130 lb), bez wpisu Co nowego

### 4.117.3 · PATCH · 2026-12-02

**Commity (2):**

- `813f715` 2026-12-02 — 4.117.2: zamknięcie ćwiczenia gra systemowy dźwięk serii zamiast starego
- (ten commit) 2026-12-02 — ekran Trening: bez belki „Powtórz ostatni trening” nad ćwiczeniami (zostaje na Pulpicie i w pustym stanie), bez wpisu Co nowego

### 4.117.2 · PATCH · 2026-12-02

**Commity (2):**

- `92daaa0` 2026-12-02 — 4.117.1: zegar przerwy zawsze na środku między info o serii a przyciskiem
- (ten commit) 2026-12-02 — w aplikacji iOS zamknięcie ćwiczenia (i inne „done”) gra systemowy dźwięk zapisu serii zamiast starego syntetycznego, bez wpisu Co nowego

### 4.117.1 · PATCH · 2026-12-02

**Commity (2):**

- `65e210d` 2026-12-02 — Build 98 (4.117.0)
- (ten commit) 2026-12-02 — ekran przerwy: zegar zawsze na środku odstępu między informacją o serii a przyciskiem „Zakończ przerwę”, bez wpisu Co nowego

### 4.117.0 · MINOR · 2026-12-02

**Dla użytkownika (wpis „Co nowego”):**

> **Dodano:** Zobacz przerwę między seriami na całym ekranie: duży zegar odlicza czas, a pod nazwą ćwiczenia widać, która seria jest następna. · Wróć do serii wcześniej przyciskiem „Zakończ przerwę”.

**Commity (1):**

- 2026-12-02: ekran przerwy na oknie ćwiczenia (klasy `.rst-*`, funkcje `rstOpen/rstFit/rstFrame` przy `restPaint`). Pomarańczowa plansza 95% nad `#exercisePopupSheetV2`, tarcza z 60 kreskami, które płynnie kurczą się do kropek od godziny 12 w lewo, nazwa ćwiczenia do dwóch linijek, „Następna: seria N z M”, przycisk „Zakończ przerwę”; ±15 s usunięte. Zegar na środku okna, a na niższym ekranie na środku wolnego miejsca. Przy naturalnym końcu krótki „pop” tarczy.

### 4.116.5 · PATCH · 2026-12-02

**Commity (1):**

- 2026-12-02: wszystkie cyfry w aplikacji bez stałej szerokości (usunięte `font-variant-numeric:tabular-nums`), więc jedynka ma wszędzie ten sam kształt, bez podstawki. Dodana też reguła na końcu `<style>`, która wyłącza cyfry tabelaryczne globalnie, żeby nowy kod ich nie włączył. Bez wpisu „Co nowego”.

### 4.116.4 · PATCH · 2026-12-02

**Commity (1):**

- 2026-12-02: koniec przerwy gra systemowy `health_notification.caf` zamiast Tri-tone. Bez wpisu „Co nowego”.

### 4.116.3 · PATCH · 2026-12-02

**Commity (1):**

- 2026-12-02: dźwięk po zapisie nowej serii (`SFX.play('set')` w `lgCommit`, nie przy edycji): w iOS systemowy `payment_success.caf` przez `MekkioSound.playEvent` (mimo wyciszenia), w przeglądarce nasze „Zaliczone”. Bez wpisu „Co nowego”.

### 4.116.2 · PATCH · 2026-12-02

**Commity (1):**

- 2026-12-02: rekord gra systemowe Fanfare (`New/Fanfare.caf`), ostrzeżenie systemowe Warsaw (`warsaw.caf`), oba przez `MekkioSound.playEvent` (mimo wyciszenia); zapas: nasze klipy. W przeglądarce bez zmian. Bez wpisu „Co nowego”.

### 4.116.1 · PATCH · 2026-12-02

**Commity (1):**

- 2026-12-02: koniec przerwy gra systemowy Tri-tone (`sms-received1.caf` z `/System/Library/Audio/UISounds`) przez `MekkioSound.playEvent` (sesja `.playback` + `.mixWithOthers`, więc także przy wyciszeniu); gdy pliku nie da się odczytać, gra nasz własny dzwoneczek. Bez wpisu „Co nowego”.

### 4.116.0 · MINOR · 2026-12-01

**Dla użytkownika (wpis „Co nowego”):**

> Dostań powiadomienie, gdy kończy się przerwa między seriami, także przy zgaszonym ekranie. Pojawia się jako wyraźny baner z dźwiękiem systemowym. · Dźwięk i wibracja na koniec przerwy oraz po zapisie serii działają też przy wyciszonym telefonie.

**Commity (1):**

- 2026-12-01: powiadomienie lokalne na koniec przerwy (`restNotifSchedule`, id 91100, Time Sensitive, dźwięk domyślny, jednorazowa zgoda z wyjaśnieniem); dźwięk i `interruptionLevel: 'timeSensitive'` także w powiadomieniach serii na czas i przypomnieniu o treningu (wcześniej bez dźwięku). Nowa metoda `MekkioSound.playEvent` (natywny klip PCM, sesja `.playback` + `.mixWithOthers`: dźwięk mimo przełącznika wyciszenia, muzyka gra dalej); `SFX.play` używa jej w aplikacji natywnej, a Web Audio zostaje jako zapas. Tyknięcie linijki nadal respektuje wyciszenie. Wymaga nowego buildu: entitlement `com.apple.developer.usernotifications.time-sensitive` w `App.entitlements`.

### 4.115.0 · MINOR · 2026-12-01

**Dla użytkownika (wpis „Co nowego”):**

> Wybierz uginanie nóg siedząc albo stojąc jako osobne ćwiczenie z własną historią i rekordami. · Dodaj do planu 17 nowych ćwiczeń, głównie na maszynach i wyciągach, np. hip thrust i wiosłowanie na maszynie, pendulum squat albo belt squat. · Zaimportuj treningi z innej aplikacji: ćwiczenia na maszynach trafią teraz do właściwych ćwiczeń w Mekkio.

**Commity (1):**

- 2026-12-01: 19 nowych ćwiczeń w `GYM_PLAN_EXTRA_V2` (day 'E'): Seated Leg Curl (stara ikona `seated_leg_curl`), Standing Leg Curl, Dumbbell Curl, Machine Biceps Curl, Machine Lateral Raise, Cable Overhead Triceps Extension, Machine Triceps Extension, Seated Dip Machine, Machine Pullover, Close-Grip Lat Pulldown, High Row Machine, Iso-Lateral Row, Decline Chest Press Machine, Machine Shrug, Rotary Torso Machine, Machine Hip Thrust, Smith Machine Hip Thrust, Pendulum Squat, Belt Squat. 18 nowych ikon M/K (Weave, GPT Image 2.5), `EXERCISE_META`, `COMPOUND_EXERCISES`, opisy PL/EN, `EX_SEARCH_PL` + `scripts/exercise-names-pl.json`, aliasy importu (seated leg curl, iso-lateral row, lateral raise / bicep curl / triceps extension na maszynie, bicep curl z hantlami przemapowane). „Leg Curl” = wersja leżąc (poprawiony opis, hasło „leżąc”). Własne ćwiczenie o nazwie wbudowanego jest ukrywane w bibliotece (`BUILTIN_NAME_KEYS`).

### 4.114.1 · PATCH · 2026-11-29

**Commity (1):**

- 2026-11-29: Pastylki z sumą w oknie serii pojawiają się od 4 zapisanych serii (`LG_SUM_MIN`) i tylko w ćwiczeniach z powtórzeniami; ćwiczenia na czas i kardio ich nie mają. Poprawiony tekst „Co nowego” z 4.114.0.

### 4.114.0 · MINOR · 2026-11-29

**Dla użytkownika (wpis „Co nowego”):**

> Od czwartej serii zobacz w oknie ćwiczenia, ile serii i powtórzeń masz już za sobą w tym treningu.

**Commity (1):**

- 2026-11-29: Okno serii: pod kolorowymi pastylkami dwie pastylki z sumą zapisanych serii i powtórzeń (przy ćwiczeniach na czas i kardio łączny czas), dla wszystkich ćwiczeń, od pierwszej zapisanej serii (`lgSumPaint`). Odmiana „serie/serii” w niebieskiej pastylce. Pomysł od użytkownika kalisteniki, makiety w `mockups/licznik-powtorzen/`. Sprawdzone w Chrome i symulatorze iPhone 17, bez iPhone’a.

### 4.113.0 · MINOR · 2026-11-29

**Dla użytkownika (wpis „Co nowego”):**

> Powtórz dowolny trening z Historii: dotknij okrągłej strzałki obok niego albo otwórz go i wybierz „Powtórz trening”.

**Commity (1):**

- 2026-11-29: Historia: pomarańczowe kółko „Powtórz” obok karty treningu i przycisk „Powtórz trening” w otwartym treningu (`histRepeatV2`, silnik `applyRepeatWorkout`); przy zalogowanych seriach pytanie o zastąpienie; puchar obok nazwy; „Udostępnij kartę” jako przycisk drugorzędny. Sprawdzone w Chrome (375 i 393 pt, PL i EN), bez symulatora i iPhone’a.

### 4.112.6 · PATCH · 2026-11-29

**Commity (1):**

- 2026-11-29: Ćwiczenia z masą ciała: dodatkowy ciężar do 150 kg (330 lb) zamiast 60 kg (130 lb), na suwaku i z klawiatury. Wspomaganie zostaje do 60 kg (130 lb). Sprawdzone w symulatorze iPhone 17. Bez wpisu „Co nowego”.

### 4.112.4 · PATCH · 2026-11-29

**Commity (1):**

- 2026-11-29: Pierwsza klatka po uruchomieniu: przed wczytaniem skryptu było widać stary ciemny nagłówek z logo „Thryve” i przyciskiem „Plany treningowe” (zgłoszenie z Androida). Usunięty martwy nagłówek, a ekran ładowania z logo Mekkio jest widoczny od razu z HTML. Android: osobne ikony `maskable` (`icon-maskable-192/512.png`) ze znakiem w strefie bezpiecznej, bo koło launchera przycinało „K”. Ikona „T” u dawnych użytkowników to ikona sprzed zmiany nazwy; jeśli sama się nie zaktualizuje, trzeba usunąć skrót i dodać aplikację ponownie. Bez wpisu „Co nowego”.

### 4.112.3 · PATCH · 2026-11-29

**Commity (1):**

- 2026-11-29: Android (PWA), poprawka systemowego „wstecz”: drugie cofnięcie z rzędu wychodziło z aplikacji. Chrome honoruje tylko jeden wpis historii na jedno tapnięcie, więc każde tapnięcie dokłada jednego strażnika (limit 12), a nadmiar znika, gdy nie ma już dokąd wracać. Sprawdzone na emulatorze Pixel 8 w Chrome i w zainstalowanej aplikacji. Bez wpisu „Co nowego”.

### 4.112.2 · PATCH · 2026-11-29

Suwak obciążenia przy ćwiczeniach z masą ciała (zgłoszenie: mylący przy zerze). Trzy stany: „Masa ciała” (neutralny), „Wspomaganie” (zielony, w lewo), „Dodatkowy ciężar” (pomarańczowy, w prawo); liczba i linijka bez minusa, wyższa kreska na zerze, stałe podpisy „Pomoc” i „Ciężar” z ikoną `arrow-left` zamiast tekstu „Przesuń w lewo”. Jednorazowa animacja podpowiedzi (`lgMaybeNudge`, klucz `fitlog_load_nudge_v1`): linijka przesuwa się w obie strony i wraca na zero, nic nie zapisuje, dotknięcie ją przerywa, wyłączona przy ograniczonym ruchu. Bez wpisu Co nowego.

**Commity:** jeden commit tej wersji.

### 4.112.1 · PATCH · 2026-11-29

Android (PWA / Chrome): systemowe „wstecz” cofa teraz o krok zamiast zamykać aplikację (zgłoszenie użytkownika). Kolejność w `appBack()`: menu „…” → okno na wierzchu (jak tapnięcie w tło / ✕; logowanie serii: najpierw klawiatura liczbowa, potem ✕ z potwierdzeniem) → ekran końca treningu → krok onboardingu → otwarty trening w Historii → ekran w głąb (jak ←) → zakładka wraca na Pulpit → z Pulpitu wyjście. W historii przeglądarki trzymany jest jeden wpis-strażnik (`mkBack`), dodawany po tapnięciu. iOS i aplikacja natywna bez zmian. Bez wpisu Co nowego.

**Commity:** jeden commit tej wersji.

### 4.112.0 · MINOR · 2026-11-28

**Dla użytkownika (wpis „Co nowego”):**

> Przenieś historię treningów z Just 6 Weeks: w Ustawieniach wybierz „Importuj z innej aplikacji” i wskaż plik CSV.

Import z innej aplikacji obsługuje trzecie źródło, Just 6 Weeks (`impDetect` → `j6w`): jeden wiersz = jeden trening, kolumny „Seria 1…5” to serie z powtórzeniami, „Czas” mm:ss, „Pompki” → Push-up. Bez pytania o jednostkę (brak ciężarów), cel i kcal z pliku pomijane. Ten sam trening z dwóch eksportów nie dubluje się. Uzupełnione polityki prywatności (aplikacja i landing).

**Commity:** jeden commit tej wersji.

### 4.111.15 · PATCH · 2026-11-28

Trening, kafel ćwiczenia: licznik rozpoczętego ćwiczenia liczy też serie dodane ponad plan („+ Seria ponad plan”). Po wyjściu z ćwiczenia z 3 z 4 serii pokazuje 3/4 (wcześniej 3/3). Bez wpisu Co nowego.

**Commity:** jeden commit tej wersji.

### 4.111.14 · PATCH · 2026-11-20

Okno kardio (bieżnia i inne): przesuwanie linijki czasu lub dystansu przewracało stronę między kartami (Przegląd / Ćwiczenie / Jak ćwiczyć). Linijka celu (`#cgRuler`), pola parametrów i panel parametrów na żywo (`#cgLive`) dostały `data-nopage`, tak jak linijka ciężaru i wiersze serii. Bez wpisu Co nowego.

**Commity:** jeden commit tej wersji.

### 4.111.13 · PATCH · 2026-11-20

Okno logowania serii: pop na końcu zapisu robi cały panel serii (kontener wiersza, scale 1 → 1.035 → 1, `--m-ease-spring`), bo wcześniej wiersz był przycinany przez kontener i efektu nie było widać. Bez wpisu Co nowego.

**Commity:** jeden commit tej wersji.

### 4.111.12 · PATCH · 2026-11-20

Okno logowania serii: czerwona warstwa usuwania serii prześwitywała zza wiersza podczas animacji zapisu. Teraz jest widoczna tylko przy przesuwaniu wiersza w lewo. Bez wpisu Co nowego.

**Commity:** jeden commit tej wersji.

### 4.111.11 · PATCH · 2026-11-20

Okno logowania serii: na końcu rozlewu zieleni wiersz „wyskakuje” (scale 1 → 1.045 → 1, krzywa `--m-ease-spring`, `--m-dur-pop`, start w 70% rozlewu, fill `backwards`). Bez wpisu Co nowego.

**Commity:** jeden commit tej wersji.

### 4.111.10 · PATCH · 2026-11-20

Okno logowania serii, koniec animacji zapisu: tło wiersza przełącza się na zielony, gdy zielone koło już je zakrywa (90% czasu), a koło gaśnie dopiero na końcu nad takim samym tłem, więc nie ma błysku ani skoku koloru w ostatniej klatce (`lgSetSettle`, `lgSetFill`). Bez wpisu Co nowego.

**Commity:** jeden commit tej wersji.

### 4.111.9 · PATCH · 2026-11-20

Pulpit, hero „Dziś zaliczone”: tytuł pokazywał nazwę planu na dziś (np. „Kalistenika 5 ćwiczeń”) zamiast nazwy wykonanego treningu („Kalistenika”). Teraz bierze nazwę ostatniego dzisiejszego treningu (`dashWorkoutPlanName`), a nazwa planu zostaje tylko jako zapas. Zgłoszenie użytkownika. Bez wpisu Co nowego.

**Commity:** jeden commit tej wersji.

### 4.111.8 · PATCH · 2026-11-13

Okno logowania serii: odliczanie do automatycznego zapisu to teraz obrys biegnący wokół wiersza (SVG, `stroke-dashoffset`, 3 s, od środka górnej krawędzi, `lgRingFit`) zamiast paska pod wierszem. Zapisana seria ma zielone tło jak pastylka Powtórzenia (`--m-reps`), biały tekst i sam biały ptaszek wielkości dawnego kółka (klasa `is-done`), a w chwili zapisu zielone koło rośnie spod ptaszka i zalewa wiersz (0,7 s, tokeny `--m-dur-fill`, `--m-ease-fill`), tekst robi się biały, gdy zieleń jest pod nim, a ptaszek wskakuje z lekkim obrotem. Edycja zostaje pomarańczowa, pozostałe serie podczas edycji białe i przygaszone. Makieta: `mockups/seria-odliczanie-obrys.html`. Bez wpisu Co nowego. Niesprawdzone w aplikacji na iPhonie.

**Commity:** jeszcze nie zacommitowane.

### 4.111.7 · PATCH · 2026-11-13

„Eksportuj dane”: zamiast okna od dołu małe menu przy wierszu (mPopover, Figma 479:15847) z dwiema pozycjami: Arkusz i Inna aplikacja; wybór od razu eksportuje. Bez osobnego wpisu Co nowego.

**Commity:** jeden commit tej wersji.

### 4.111.6 · PATCH · 2026-11-13

Jeden wiersz „Eksportuj dane” w Ustawieniach zamiast dwóch; po kliknięciu małe okno (jak Jednostki) z wyborem: Arkusz (układ PL, Excel) albo Inna aplikacja (układ międzynarodowy). Poprawiony niewydany wpis Co nowego 4.111.0.

**Commity:** jeden commit tej wersji.

### 4.111.5 · PATCH · 2026-11-13

Eksport do arkusza zawiera tylko historię treningów: usunięty drugi plik z wagą ciała, poprawione podpisy i niewydany wpis Co nowego 4.111.0. Bez osobnego wpisu Co nowego.

**Commity:** jeden commit tej wersji.

### 4.111.4 · PATCH · 2026-11-13

Teksty eksportu („Eksportuj dane”, wpis Co nowego 4.111.0) nie wspominają formatu Strong; sam układ pliku bez zmian. Bez osobnego wpisu Co nowego.

**Commity:** jeden commit tej wersji.

### 4.111.3 · PATCH · 2026-11-13

Wiersz eksportu w formacie Strong nazywa się „Eksportuj dane” (wcześniej „Przenieś historię do innej aplikacji”); zaktualizowany też niewydany wpis Co nowego 4.111.0.

**Commity:** jeden commit tej wersji.

### 4.111.2 · PATCH · 2026-11-13

Eksport CSV: drugi wiersz w Ustawieniach, „Przenieś historię do innej aplikacji” (`csvStrongFile`, `exportCsv('strong')`). Plik w układzie eksportu Strong (Date, Workout Name, Duration, Exercise Name, Set Order, Weight (kg), Reps, Distance, Seconds, Notes, Workout Notes, RPE), przecinek i kropka, data z godziną, ciężary w kg; służy do importu w Strong, Hevy i podobnych. Wczytuje się z powrotem przez własny import Mekkio (sprawdzone). Nie testowane w cudzych aplikacjach. Dopisane zdanie do niewydanego wpisu Co nowego 4.111.0.

**Commity:** jeden commit tej wersji.

### 4.111.1 · PATCH · 2026-11-13

Eksport CSV: dodana kolumna „Sprzęt” (maszyny, sztanga, hantle, gumy, kettlebell, masa ciała) z biblioteki ćwiczeń; wartość pusta dla ćwiczeń własnych bez sprzętu. Bez wpisu Co nowego.

**Commity:** jeden commit tej wersji.

### 4.111.0 · MINOR · 2026-11-13

**Dla użytkownika (wpis „Co nowego”):**

> Dodano: Wyeksportuj swoje treningi i wagę do pliku CSV, który otworzysz w Excelu, Numbers albo Arkuszach Google: w Ustawieniach, w sekcji Dane i prywatność, wybierz „Eksportuj do arkusza”.

Eksport do arkusza (`exportCsv`, `csvExportFiles`), prośba użytkownika. Wiersz = seria: data, trening, plan, ćwiczenie, grupa, numer serii, ciężar (kg), powtórzenia, dodatkowy ciężar, czas serii, wersja, notatka, czas treningu. Drugi plik z wagą ciała, jeśli jest wpisana. Polski układ (średnik, przecinek dziesiętny) albo angielski (przecinek, kropka) zależnie od języka aplikacji, BOM UTF-8, zabezpieczenie przed formułami w polach tekstowych. Natywnie przez istniejące wtyczki Filesystem i Share (arkusz udostępniania iOS), w przeglądarce zwykłe pobranie. Bez nowych wtyczek i uprawnień, bez nowego zbierania danych.

**Commity:** jeden commit tej wersji.

### 4.110.8 · PATCH · 2026-11-10

Karta udostępniania: nowe tło z siłowni `gym-6` (podciąganie, 1080×1920, przyciemnienie 0,30 z pomiaru kontrastu białego tekstu) w `SHARE_BG_IMAGES` i w cache offline (`sw.js`, cache v34). Bez wpisu Co nowego.

**Commity:** jeden commit tej wersji.

### 4.110.7 · PATCH · 2026-11-10

Wskazówka treningowa: sugerowane ciężary są zaokrąglane do kroku, jaki da się ustawić na sprzęcie (`tipSnap`, `tipNextWeight`, `tipStepKg`): 1,25 kg sztanga, 2,5 kg maszyny i hantle, 5 lb w jednostkach imperialnych. Wcześniej zdarzało się np. 63,25 kg na maszynie. Dotyczy kroku w górę, celu z szacunku, zejścia o 10% i lżejszego treningu przy zastoju. Bez wpisu Co nowego.

**Commity:** jeden commit tej wersji.

### 4.110.6 · PATCH · 2026-11-10

Wskazówka treningowa: nowa warstwa wykrywania zastoju (`buildSuggestion` opakowuje `buildSuggestionCore`). Patrzy na 3+ ostatnie sesje ćwiczenia (każda wersja wykonania, porównanie przez szacowany 1RM). Jeśli żadna późniejsza sesja nie pobiła najstarszej z okna o więcej niż 1%, mówi to wprost: 3 treningi = „zostań przy ciężarze i dobij do góry zakresu”, 4+ = lżejszy trening (ok. 90%) i powrót za tydzień. Nie działa dla ćwiczeń czasowych i z masą ciała, nie nadpisuje wskazówek „w górę” i „w dół”. Bez wpisu Co nowego.

**Commity:** jeden commit tej wersji.

### 4.110.5 · PATCH · 2026-11-10

Wskazówka treningowa (`buildSuggestion`): przy włączonej zmiennej aktywności podpowiedź brała ostatnią sesję tej samej wersji wykonania, nawet gdy nowsza sesja (inna wersja) miała większy ciężar (62,5 kg × 15, a wskazówka proponowała 60 kg). Teraz, gdy nowsza sesja ma cięższą serię, wskazówka liczy od niej (ścieżka „inna wersja”). Bez wpisu Co nowego.

**Commity:** jeden commit tej wersji.

### 4.110.4 · PATCH · 2026-11-07

Postępy, szczegół ćwiczenia: oś czasu wykresu liczy się teraz z pełnych miesięcy kalendarzowych (`statsFWindow`). 3m = 3 ostatnie miesiące, 6m = 6, 1r = 12, Wszystko = od pierwszego treningu; gdy danych jest krócej niż zakres, okno zaczyna się od miesiąca pierwszego treningu. Podpisy miesięcy są rozłożone równo od lewej do prawej krawędzi: do 4 miesięcy każdy, 5–6 co drugi, więcej co 3 (rok zawsze 4), a miesiące bez podpisu to mała kreska (`.stf-axis i`, powyżej 18 miesięcy bez kresek). Wykres rysuje się na całą szerokość od pierwszego do ostatniego punktu; pole pod linią kończy się na ostatniej kropce. Gęsta seria (> 24 punktów): kropki tylko na najwyższym i najniższym wyniku. Ostatnia kropka (`.stf-head`) o 20% mniejsza (12,8 px, obwódka 2,4 px). Naprawiło to znikający październik na osi 3m i identyczną oś przy 3m i 6m. Bez wpisu „Co nowego”.

**Commity:** jeden commit tej wersji.

### 4.110.3 · PATCH · 2026-11-07

Limit 3 własnych planów i treningów (`MAX_OWN_PLANS`, `ownPlansCount()`, `planLimitReached()` pokazuje toast). Bramka stoi w `openPlanEditorV2` (nowy plan, kopia planu Mekkio), `duplicatePlanV2`, forkach „Dostosuj” (`applyPlanCustomizeV2`, `planv2CommitCustomized`) i w `savePlanEditor`. Plany Mekkio nie wliczają się. Import i udostępnianie planu wyłączone flagą `PLAN_SHARE_ENABLED = false` (karta i przycisk „Importuj”, „Udostępnij” w menu planu, link `?importPlan=`); kod zostaje do przywrócenia.

**Commity:** jeden commit tej wersji.

### 4.110.2 · PATCH · 2026-11-06

Plany: na kartach własnych planów i treningów („Moje plany”, „Moje treningi”) w prawym górnym rogu są trzy kropki. Otwierają mały popup (`mPopover`) z jedną pozycją „Usuń plan” albo „Usuń trening” (dla planu bez dni). Usunięcie idzie tą samą drogą co ze szczegółu planu (`requestPlanDeleteV2` / `performPlanDeleteV2`): pytanie tylko przy aktywnym planie, potem komunikat z COFNIJ, kasowanie także z chmury. Plany Mekkio nie mają kropek (nieusuwalne). Wcześniej trening bez dni nie miał żadnej drogi do usunięcia, bo karta otwiera od razu edytor, a „Usuń plan” było tylko w szczegółach. Bez wpisu „Co nowego” (do decyzji). Dotyczy tylko ekranu Plany; lista „Wszystkie plany” bez zmian.


### 4.110.1 · PATCH · 2026-11-06

Naprawa fałszywych próśb o logowanie zaraz po starcie: przypomnienie „Nie zgub swoich treningów / Załóż konto” oraz karta „Zapisz swoje dane” w Profilu pokazywały się zalogowanym, bo `cloudSession` jest pusta do czasu odpowiedzi `getSession()`. Dodano flagę `cloudAuthReady`; przypomnienie czeka na nią i nie pokazuje się, gdy w `localStorage` leży zapisana sesja Supabase (start bez internetu). Bez wpisu „Co nowego”.

### 4.110.0 · MINOR · 2026-11-05

**Dla użytkownika (wpis „Co nowego”):**

> Dodano: ćwiczenie Hex Bar Deadlift (ikona, opis); zamiana na dziś także dla ćwiczeń dodanych ręcznie. Ulepszono: wyszukiwanie „low row”; okno zamian podpowiada ten sam ruch. Naprawiono: zamienione ćwiczenie znów można dodać z listy.

Wpis zbiera zmiany 4.108.4, 4.108.5, 4.108.8, 4.109.2 i 4.109.3 widoczne dla użytkownika, które nie miały własnego wpisu. Bez zmian w kodzie poza obiektem `CHANGELOG` i `APP_VERSION`.

**Commity (3):**

- `d792d5f` 2026-11-05 — 4.109.2: wyszukiwarka ćwiczeń znajduje „low row”
- `3b8ffe3` 2026-11-05 — 4.109.3: nowe ćwiczenie Hex Bar Deadlift
- `c2e9420` 2026-11-05 — 4.109.3: ikony Hex Bar, dokładniejsze wycięcie tła


### 4.109.3 · PATCH · 2026-11-05

Nowe ćwiczenie **Hex Bar Deadlift** (martwy ciąg ze sztangą heksagonalną): grupa Plecy (dół, całość), 3 × 5–8, przerwa 150 s, wzorzec `hinge`. Ikony męska i kobieca (`icons/exercises/hex_bar_deadlift.png`, `…/female/…`), opis wykonania PL/EN, słowa kluczowe wyszukiwania („hex bar”, „trap bar”) i aliasy importu (Hevy/Strong: „trap bar deadlift”). Bez wpisu „Co nowego”.


### 4.109.2 · PATCH · 2026-11-05

Wyszukiwarka ćwiczeń: fraza „low row” (nazwa z maszyn Technogym) znajduje Seated Row i Chest-Supported Row Machine. Zmiana w `EX_SEARCH_PL` i `scripts/exercise-names-pl.json`. Bez wpisu „Co nowego”.


### 4.109.1 · PATCH · 2026-11-04

Postępy: tytuły nad kartami karuzeli (Siła, Objętość, Treningi i czas) miały 18 px odstępu od karty zamiast 8 px jak Rekordy i Ciało. `.stv2-eyebrow{margin:0 0 10px}` (niżej w pliku) wygrywał z `.stv2-slide-t{margin:0}` i do `gap` 8 px dokładał 10 px; reguła jest teraz `.stv2-slide > .stv2-slide-t{margin:0}`, więc wygrywa specyficznością.

**Commity (1):**

- _ten commit_ 2026-11-04 — 4.109.1: Postępy, równy odstęp tytułu nad kartą karuzeli (8 px)

### 4.109.0 · MINOR · 2026-11-04

**Dla użytkownika (wpis „Co nowego”):**

> Ulepszono: nowy wygląd kafelków ćwiczeń (okrągły przycisk zmiany w rogu, czerwony ptaszek przy zrobionym albo wybranym ćwiczeniu); podpisy mieszczą się w kaflu na małych ekranach. Naprawiono: nakładanie się ikon na zrobionym ćwiczeniu dodanym ręcznie.

Kafelek wg Figmy 746:7598: wycięcie 40 px w prawym górnym rogu (maska na `::before`), kółko 32 px, strzałki 16 px (`#5B5555`), ptaszek 14 px biały na `--m-orange`; ten sam ptaszek dla stanów „zrobione” (GYM), „wybrane” (edytor planu, okno zamiany). Ikony ćwiczeń w skali 1,0 (było 1,12), podpisy 10 px poniżej 380 px szerokości. Zrobione ćwiczenie dodane ręcznie nie dostaje już przycisku zamiany (brakowało `!inSession` w warunku).

**Commity (1):**

- _ten commit_ 2026-11-04 — 4.109.0: nowy kafelek ćwiczenia z przyciskiem w wycięciu


### 4.108.8 · PATCH · 2026-11-04

Bez wpisu „Co nowego”. Ćwiczenie dodane ręcznie do treningu na dziś („Dodaj ćwiczenie”, np. przy treningu bez planu) ma teraz na kaflu ikonę „Zamień na dziś”, tak jak ćwiczenia z planu. Zamiennik zajmuje miejsce kafla (nie ma „oryginału z planu”, więc bez „Przywróć oryginał”). Powód: trening ułożony w domu, a na siłowni brakuje sprzętu albo jest zajęty. W oknie „Zamień ćwiczenie” usunięta linijka „Zamiast: … · Ta sama grupa: …” (zbędna: tytuł i dotknięty kafel mówią, co się zamienia).

**Commity (1):**

- (hash po commicie) 2026-11-04 — 4.108.8: zamiana ćwiczenia na kaflach dodanych ręcznie

### 4.108.7 · PATCH · 2026-11-03

Bez wpisu „Co nowego” (tylko wygląd w przeglądarce na komputerze, telefon bez zmian). Tło ze zdjęciem (Pulpit, Plany, GYM, Historia, Postępy, Profil oraz onboarding) było kadrem pod telefon, więc w szerokim oknie wisiało przy lewej krawędzi i urywało się twardą krawędzią. W oknie szerszym niż 440 px (`@media (min-width:441px)`) zdjęcie rysuje pseudo-element `.pg-bg::before` (onboarding: `.ob-bgl::before`) w wycentrowanej kolumnie 440 px z miękkimi bokami (maska 56 px), a pasma obok kolumny mają sam gradient z kolorów brzegów zdjęcia. Węższe okna (telefon, PWA) bez zmian.

**Commity (1):**

- (hash po commicie) 2026-11-03 — 4.108.7: tło ze zdjęciem wycentrowane na desktopie

### 4.108.6 · PATCH · 2026-11-02

Bez zmian dla użytkownika (zapis w tle, bez ekranu). Roadmapa Mekkio+, A3: zdarzenia zastoju. Po zapisaniu treningu (`saveWorkoutV2`) i raz po starcie (3 s) `stallEventsRecord()` zapisuje wyniki `statsV2Stalled(today, true)` (nowy parametr `all` zdejmuje limit 5) w `localStorage` `mekkio_stall_events_v1` = `{ [ćwiczenie]: { first, last, value, unit, weeks, status, statusAt, ended } }`. Jedno zdarzenie na ćwiczenie; gdy rekord znów urośnie, zdarzenie dostaje `ended`, a kolejny zastój ożywia je, zachowując `status` i `statusAt`, żeby limity działały między odcinkami. Statusy: `new`, `shown`, `dismissed`, `accepted` (`stallEventShown/Dismiss/Accept`). `stallEventsDue()` zwraca zdarzenia, o których wolno przypomnieć: odrzucone wraca po 56 dniach, pokazane lub przyjęte po 42 (limity 8 i 6 tygodni z roadmapy). Dane tylko lokalnie, bez synca i kopii zapasowej (da się je wyliczyć z historii, tracimy najwyżej status „odrzucone”); klucz czyści `clearAllLocalUserData` (RODO). Brak zmian w bazie i w chmurze.

**Commity (1):**

- (hash po commicie) 2026-11-02 — 4.108.6: zdarzenia zastoju (zapis w tle)

### 4.108.5 · PATCH · 2026-11-02

Okno „Zamień ćwiczenie”: na górze listy są ćwiczenia z tym samym wzorcem ruchu (np. przy Shoulder Press inne wyciskania nad głowę), potem z tej samej rodziny (np. przy Barbell Curl inne uginania), na końcu reszta grupy. Kolejność w obrębie rangi zostaje jak w bibliotece, filtr sprzętu i wyszukiwarka działają jak dotąd. Wygląd okna bez zmian.

Roadmapa Mekkio+, A2 (rodziny wariantów): `MOVE_FAMILY_OF_PATTERN` skleja drobne wzorce z `EXERCISE_META` w rodziny (wyciskanie klatki poziome i skośne, przysiad i wyciskanie nogami, uginania biceps, triceps, barki boczne, brzuch zginanie i stabilizacja, pośladki). Funkcje `movePatternOf`, `moveFamilyOf`, `moveRank`, `variantsOf(name)` zwracają `{ same, related }`; ćwiczenie bez wpisu (własne, kardio, rozgrzewka, rozciąganie) nie ma wariantów i w oknie zamiany ląduje na końcu. `EXERCISE_META` dostał brakujące Band Chest Fly i Band Pulldown (153 wpisy). Bez zmian w danych, sync i bazie.

**Commity (1):**

- (hash po commicie) 2026-11-02 — 4.108.5: rodziny wariantów, okno zamiany ćwiczenia podpowiada ten sam ruch

### 4.108.4 · PATCH · 2026-11-02

Trening: po zamianie ćwiczenia na dziś („Zamień na dziś”) oryginał można znów dodać przez „Dodaj ćwiczenie”. Lista wykluczała nazwy z planu zamiast tego, co faktycznie widać na kaflach, więc np. Chest Press zamieniony na Incline Chest znikał z wyboru.

**Commity (1):**

- (hash po commicie) 2026-11-02 — 4.108.4: zamienione ćwiczenie wraca na listę dodawania


### 4.108.3 · PATCH · 2026-11-02

Pulpit znów się przewija (błąd z 4.108.0: blokada przewijania nie wyłączała się, bo `dashRefreshScroll` mierzył kontener `#dashBlocks` o wysokości 0). Build 77 (4.108.2) tej poprawki nie ma, dlatego Build 78.

**Commity (1):**

- (hash po commicie) 2026-11-02 — 4.108.3: poprawka przewijania Pulpitu, wersja pod Build 78


### 4.108.2 · PATCH · 2026-11-02

Okno „Co nowego” w nowym układzie: wpis CHANGELOG może mieć trzy sekcje (`added`, `improved`, `fixed`, opcjonalnie `headline`), a każda wersja jest rozwijanym wierszem „Mekkio - wersja v.X” (16 px) ze strzałką. Najnowsza wersja otwarta, starsze zwinięte, treść wchodzi klasą `.m-rise`. Stare wpisy (kafle) działają bez zmian, „Historia zmian” spłaszcza nowy format do listy zdań. Reguła zapisana w CLAUDE.md.

**Commity (1):**

- (hash po commicie) 2026-11-02 — 4.108.2: Co nowego w trzech sekcjach, rozwijana wersja

### 4.108.1 · PATCH · 2026-11-02

Menu na dole kurczy się do 85% podczas przewijania ekranu i wraca do pełnego rozmiaru 220 ms po zatrzymaniu. Kurczenie jest szybkie (`--m-dur-fade`, `--m-ease`), powrót wolniejszy i miękki z małym przeskokiem (`--m-dur-in`, `--m-ease-spring`). Próg ruchu 6 px odsiewa drgania, a zmiana ekranu (reset przewinięcia) nie uruchamia kurczenia. Tylko `transform`, bez ruchu przy ograniczeniu ruchu i przy otwartym oknie. Poprawka z 4.108.0: Pulpit znów się przewija. `dashRefreshScroll` mierzył ostatnią kartę w kolumnie, a nowy kontener `#dashBlocks` (`display:contents`) ma wysokość 0, więc blokada przewijania nie wyłączała się; teraz mierzy jego dzieci.

**Commity (1):**

- (hash po commicie) 2026-11-02 — 4.108.1: menu kurczy się podczas przewijania


### 4.108.0 · MINOR · 2026-11-02

Pulpit do własnego ułożenia: Ustawienia → Wygląd → Pulpit otwiera okno „Dostosuj pulpit”. Dziewięć niezależnych bloków (Ten tydzień, Rekord, Odznaka, Konsystencja, Ostatni trening, Trener, Plan tygodnia, Waga, Kalorie), każdy z przełącznikiem i uchwytem do przeciągania, plus „Przywróć domyślne”. Plan i START zawsze zostają na górze. Rekord i Odznaka obok „Tego tygodnia” stoją w kolumnie po prawej, pozostałe małe kafle (Rekord, Odznaka, Waga, Kalorie) układają się po dwa w rzędzie albo same na całą szerokość. Blok bez danych nadal się nie pokazuje. W Ustawieniach nowa sekcja „Wygląd” z wierszami „Pulpit” i „Postępy”.

**Zakres techniczny:** `renderDashCards` składa teraz bloki przez `dashComposeBlocks(htmlById, order)` w jednym kontenerze `#dashBlocks` (zamiast sześciu `<section>`); `dashWeekParts` i `dashBodyParts` zwracają osobne kafle. Układ: `localStorage` `mekkio_dash_layout_v1` = `{order, hidden}` (jak `mekkio_stats_layout_v1`, tylko lokalnie, bez chmury), `dashLayoutAllowed()` to przyszła bramka Mekkio+ (dziś zawsze `true`). Okno `#dashCustSheet` (`.m-sheet2`, klasy `.std-*`) używa przeciągania z Postępów, uogólnionego o kontekst (`statsDGripDown(e,row,ctx)`). Klasa układu `.dash-smalls` (nazwa `.dash-pair` jest zajęta przez hero). Slot Trenera `#dashCoachSlot` odświeża się cicho po odpowiedzi AI.

**Commity (1):**

- (hash po commicie) 2026-11-02 — 4.108.0: Dostosuj pulpit (Ustawienia → Wygląd), bloki i układ małych kafli


### 4.107.4 · PATCH · 2026-11-02

Trening: wyjście z samego zajrzenia. Dotknięcie kafla (start licznika) nie jest już „postępem”: X wraca bez ostrzeżenia i zeruje licznik. Okno przy zalogowanych seriach mówi, co zniknie („Wyjść z treningu? Masz 2 ćwiczenia i 1 240 kg”, „Przerwij i usuń”). Pusty „ZAKOŃCZ TRENING” ma przycisk „Wyjdź z treningu”. Przełączenie zakładki w dolnym menu nie wychodzi z trwającego treningu: wybór, kafle, licznik i serie zostają. X i „Wyjdź z treningu” bez zalogowanych serii czyszczą też zbudowane kafle i zamiany ćwiczeń na dziś (wcześniej po powrocie wracał ten sam zbudowany trening). Przycisk „Zbuduj trening” w wyborze treningu nazywa się „Trening na dziś”, żeby było jasne, że to jednorazowy trening. Belka „Ostatni trening / Dotknij, żeby wrócić do planu” znika: po wyborze treningu nie ma jej wcale, a belka „Powtórz ostatni trening” zostaje tylko w stanie wyjściowym. Tytuł Treningu: dzień planu i trening wybrany z planu mają nazwę planu, a „Trening na dziś”, powtórzony i zbudowany ręcznie mają domyślnie „Trening” (wcześniej brał się z automatu plan oznaczony gwiazdką). Edytor planu: nowy plan ma domyślną nazwę „Nowy plan” (pole zaznacza się przy dotknięciu). Pole imienia (onboarding i okno „Imię i zdjęcie”): podpowiedź „Imię” zamiast „np. Maciek”. Pulpit po wyborze planu, przed pierwszym treningiem: lista „Pierwsze kroki” znika; w dzień wolny zamiast „Plan gotowy” działa zwykły hero „Dziś wolny dzień / następny trening”, a od pierwszego dnia widać Plan tygodnia i Wagę (Ten tydzień, Rekord, Odznaka, Konsystencja, Ostatni trening, Kalorie i Trener czekają na pierwszy trening). Pulpit i dopisywanie wstecz używają tej samej definicji postępu co Trening: sam ruszony licznik nie robi z Pulpitu „Trening trwa”. Poprawka z 4.107.3: pusta pastylka z datą nie pokazuje się już w zwykłym treningu (atrybut `hidden` przegrywał z `display:flex`).

**Commity (1):**

- (hash po commicie) 2026-11-02 — 4.107.4: wyjście z treningu bez ostrzeżenia, gdy nic nie zalogowano


### 4.107.3 · PATCH · 2026-11-02

Trening dopisywany wstecz: tytuł to „Mój trening”, a data (np. „1 listopada”) jest w pastylce obok ćwiczeń i ciężaru, w miejscu licznika czasu, którego tu nie ma (`#gymV2PillDate`). Pasek „wróć do planu” nie dubluje już nazwy, gdy sesja nazywa się tak samo jak plan („Mój trening · Mój trening” → „Mój trening”, `gymWorkoutCatalogV2`).

**Commity (1):**

- (hash po commicie) 2026-11-02 — Trening wstecz: tytuł Mój trening, data w pastylce, bez zdublowanej nazwy

### 4.107.2 · PATCH · 2026-11-02

Kafle ćwiczeń mają wszędzie tę samą proporcję: `115.667/150` zamiast 136, ikona 58% wysokości (Trening, edytor planu, okno wyboru ćwiczeń, Plany, okno Rozgrzewka/Rozciąganie). Usunięte osobne wyjątki dla `.pdt-grid`, `.pickex-body` i `.bk-tiles`; kafle „Wybierz inne” i „Dodaj ćwiczenie” dopasowane do tej samej wysokości. Powód: trzywierszowe nazwy (np. „World's Greatest Stretch”) wychodziły poza kafel.

**Commity (1):**

- (hash po commicie) 2026-11-02 — Rozgrzewka: trzywierszowe nazwy mieszczą się w kafelku

### 4.107.1 · PATCH · 2026-11-02

Rozgrzewka i Rozciąganie: zawsze 6 ćwiczeń (`BLOCK_EX = 6`; zastąpiło `BLOCK_MIN_EX`/`BLOCK_MAX_EX`/`BLOCK_BUDGET_SEC`). Gdy dzień ćwiczy mało partii, blok dopełniają pozostałe ruchy z listy (`capBlock()`), sprawdzone na wszystkich dniach wszystkich planów (6/6). W oknie ćwiczenia „Jak ćwiczyć” to zwijany panel (domyślnie zwinięty, wybór pamiętany między ćwiczeniami, `bkToggleHow()`). Ikona „Pomiń krok” z Figmy (721:7588, SkipForward).

**Commity (1):**

- (hash po commicie) 2026-11-02 — Rozgrzewka i Rozciąganie: 6 ćwiczeń, zwijany panel Jak ćwiczyć, ikona skip z Figmy

### 4.107.0 · MINOR · 2026-10-31

Okna Rozgrzewka i Rozciąganie (`renderBlockSheet`, `renderBlockRun`):

- Podgląd: bez dużego tytułu pod paskiem, zostaje tytuł w nagłówku okna i pastylki (liczba ćwiczeń, czas).
- Ćwiczenie: odliczanie widać też w kreskach u góry. Kreska bieżącego ćwiczenia wypełnia się płynnie (`transform: scaleX`, `bkExFrac()` liczy przygotowanie, ćwiczenie i zmianę strony), zrobione są pełne. W nagłówku licznik „2/7”.
- Typografia: nazwa ćwiczenia cienka wersalikami (jak nazwy planów), nad licznikiem pomarańczowy podpis fazy („Przygotuj się”, „Ćwicz”, „Strona 1 z 2”, „Zmień stronę”), opis pod etykietą „Jak ćwiczyć”.
- Przyciski: koła jak w timerze serii (`lg-tm-ic`, `lg-tm-play`): Przerwij, duże Pauza/Wznów, Pomiń krok z podpisami. Pasek ze szkłem (70% bieli + rozmycie 20 px) przypięty do dołu, treść przewija się pod nim.

**Commity (1):**

- (hash po commicie) 2026-10-31 — Rozgrzewka i Rozciąganie: kreski odliczają, nowa typografia i przyciski

### 4.106.7 · PATCH · 2026-10-31

Trening: kafle Rozgrzewka i Rozciąganie są białe jak zwykłe ćwiczenia (bez niebieskiego tła). Odróżnia je pastylka z czasem w kolorze licznika czasu (`--m-metric-time`, biały tekst). Zmiana tylko w CSS (`.gymv2-block-min`).

**Commity (1):**

- (hash po commicie) 2026-10-31 — Trening: kafle bloków białe, pastylka w kolorze licznika czasu

### 4.106.6 · PATCH · 2026-10-31

Trening: Rozgrzewka i Rozciąganie to kafle w siatce ćwiczeń (ten sam rozmiar, `buildExerciseTileV2` + klasa `gymv2-block-tile`, jasnoniebieskie tło, pastylka z minutami w rogu, ptaszek po wykonaniu) zamiast szerokich belek. Rozgrzewka jest pierwszym kaflem, Rozciąganie ostatnim, przed „Wybierz inne” i „Dodaj”. Dotyk otwiera to samo okno z krokami. Usunięto reguły `.gymv2-block*`.

**Commity (1):**

- (hash po commicie) 2026-10-31 — Trening: Rozgrzewka i Rozciąganie jako kafle w siatce

### 4.106.5 · PATCH · 2026-10-31

Trening: po wybraniu treningu (slider, Plany, „Powtórz ostatni”), dopóki nic nie zalogowano, lewy górny przycisk to strzałka wstecz zamiast X i wraca do wyboru treningu (czyści `repeatMode`, bez okna „Przerwać trening?”). Belka „Dotknij, żeby wrócić do planu” w tym stanie jest ukryta. Po pierwszej zalogowanej serii wraca X (przerwanie z pytaniem) i belka. Logika w `updateGymV2RepeatBtn()` (`backMode`) i na początku `gymAbortV2()`; przycisk `#gymV2XBtn` ma dwie ikony (`.gy-x-ico`, `.gy-back-ico`).

**Commity (1):**

- (hash po commicie) 2026-10-31 — Trening: strzałka wstecz zamiast X po wyborze treningu, bez belki powrotu

### 4.106.4 · PATCH · 2026-10-31

Trening: po wybraniu treningu ze slidera (np. Push / Pull / Legs) tytuł u góry pokazywał nazwę planu oznaczonego gwiazdką (np. „Fullbody M.”). `renderGymV2()` brał nazwę tylko z `todayPlanId()`. Teraz, gdy trwa trening z `repeatMode.planId`, tytuł to nazwa tego planu.

**Commity (1):**

- (hash po commicie) 2026-10-31 — Trening: tytuł pokazuje plan wybranego treningu, nie plan z gwiazdką

### 4.107.1 · PATCH · 2026-10-31

Generator planów: dla celu **Siła** do puli wchodzą też ćwiczenia z `day:'E'` (`GYM_PLAN_EXTRA_V2`): Overhead Press, Romanian Deadlift, T-Bar Row, Close-Grip Bench Press, Front Squat. Decyzja Macieja 2026-10-31: serie i powtórzenia i tak ustawia cel, więc „szacunkowe serie” z komentarza nie mają znaczenia; pozostałe cele bez zmian. Plan na Siłę ma pełny rdzeń sztangowy (przysiad, wyciskanie, martwy ciąg, OHP, RDL). Do przeglądu trenera: Upright Row bywa wybierany w trudnym planie na Siłę.

**Commity (1):**

- (hash po commicie) 2026-10-31 — Siła: ćwiczenia z day E w automatycznych planach

### 4.107.0 · MINOR · 2026-10-31

**Dla użytkownika (wpis „Co nowego”):** brak osobnego wpisu.

Cel treningowy wpływa teraz na **dobór ćwiczeń** w generatorze planów, nie tylko na serie i powtórzenia (research: `docs/research-cwiczenia-a-cel-treningowy.md`).

- `planv2GoalTier()` ocenia ćwiczenie względem celu (reguły po sprzęcie, wielostawowe/izolacja, statyczne + wyjątki z nazw: `GOAL_EXOTIC`, `GOAL_HEAVY_BARBELL`, `GOAL_HARD_TECH`, listy `GOAL_TOP`). W partii wybierane jest najlepsze; poziom 0 („unikać”) tylko, gdy nic innego nie ma. Siła: ćwiczenia ze sztangą i wielostawowe, kolejność partii z wielkimi mięśniami na początku. Wytrzymałość i Sprawność: masa ciała, kettlebell, gumy, maszyny.
- Wytrzymałość i Sprawność dostają jedno kardio na sesję (`planv2PickCardio`, poza liczbą ćwiczeń z poziomu; bez pasującego sprzętu nic nie dodaje).
- Nowy cel **Sprawność** (`general`: 3×10–15, przerwa 60 s): chip w „Dostosuj” i mapowanie z Profilu (`PROFILE_GOAL_TO_PLAN.ogolna`).
- Popup po zmianie celu w Profilu ma trzy przyciski dla planów z generatora: „Serie i powtórzenia”, „Nowy plan pod cel” (`planv2RegenerateForGoal`: poziom, sprzęt i dni z planu, ćwiczenia od nowa), „Zostaw plan”. Plany ułożone ręcznie mają dwa przyciski, jak w 4.106.0. `mConfirm` dostał opcjonalny trzeci przycisk `alt`.
- Ćwiczenia z `day:'E'` nadal poza automatycznymi planami (do decyzji).

**Commity (1):**

- (hash po commicie) 2026-10-31 — Cel wpływa na dobór ćwiczeń, Sprawność, popup z wyborem

### 4.106.3 · PATCH · 2026-10-31

Plany → szczegół własnego planu: zniknęło jasne tło pod całym ekranem (pod pastylkami, nazwą i kartami). `#pdtBody` dostaje klasę tonu `tn--own` (własny/import), a ta ma szklane tło z `!important` (blok szkła kart), więc cały ekran był jedną szklaną kartą. Reguła `#pdtBody.tn--own` zdejmuje tło i rozmycie; kolory zmiennych `--plc-*` zostają.

**Commity (1):**

- (hash po commicie) 2026-10-31 — Szczegół własnego planu: bez szklanego tła pod całym ekranem

### 4.106.2 · PATCH · 2026-10-31

Plany: kafle „Nowy plan” i „Importuj” mają połowę szerokości zwykłej karty (132 zamiast 264 px, mniejszy odstęp i ikona 32 px). „Importuj” ma pełne tło `--m-orange-tint` bez ramki (klasa `plc--import`, `!important`, bo grupa `.plc--new` w bloku szkła nadpisuje tło), „Nowy plan” zostaje przerywany.

**Commity (1):**

- (hash po commicie) 2026-10-31 — Plany: Nowy plan i Importuj o 50% mniejsze, różny wygląd

### 4.106.1 · PATCH · 2026-10-31

Plany: „Importuj” nie stoi już w nagłówku sekcji „Moje plany” obok „Wszystkie”. Jest kafelkiem w rzędzie, zaraz za „Nowy plan” (ten sam przerywany kafelek `plc--new`, ikona `download-simple`). Akcja `data-pa="import"` bez zmian.

**Commity (1):**

- (hash po commicie) 2026-10-31 — Plany: Importuj jako kafelek obok Nowy plan

### 4.106.0 · MINOR · 2026-10-30

Profil → „Cel treningowy”: po zmianie celu (Masa, Siła, Wytrzymałość) aplikacja pyta w oknie „Zmienić też plan?”, czy dostosować aktywny plan. „Dostosuj plan” zmienia tylko serie, powtórzenia i przerwy (`planv2ApplyProfileGoal`, ta sama logika co lekkie „Dostosuj”); ćwiczenia i dni zostają, plan Mekkio zostaje nietknięty (powstaje kopia). W planie z generatora zmienia się tylko pole `goal`, poziom, sprzęt i dni zostają. „Sprawność” nie ma odpowiednika w planach, więc okna nie ma. Okno pojawia się tylko po zapisie celu zalogowanego usera.

**Commity (1):**

- (hash po commicie) 2026-10-30 — Profil: zmiana celu proponuje dostosowanie aktywnego planu

### 4.105.2 · PATCH · 2026-10-30

Plany: „Dostosuj” (zmiana celu: serie, powtórzenia, przerwy) jest dostępne także w planie zmodyfikowanym w edytorze i w planie własnym. Wcześniej pierwsza edycja planu Mekkio tworzyła kopię bez `customizationV2`, więc `planCustomizeKind()` zwracał `null` i pozycja znikała z menu. Plany bez dni (treningi) nadal jej nie mają. Podpis pozycji w wersji lekkiej: „Cel treningowy”.

**Commity (1):**

- (hash po commicie) 2026-10-30 — Plany: Dostosuj w planach zmodyfikowanych i własnych

### 4.105.1 · PATCH · 2026-10-30

Profil: wiersz „Cel treningowy” znów jest widoczny przy wyłączonym Trenerze AI (wcześniej cała sekcja „CELE I TRENER” chowała się z flagą `AI_COACH_ENABLED`). Bez Trenera AI sekcja nazywa się „CEL” i ma jeden wiersz; „Czego unikać”, „Trener AI” i podpis o poradzie medycznej wracają razem z flagą. Okno celu bez Trenera AI pokazuje tylko wybór celu, a zapis nie rusza pola „Czego unikać”.

**Commity (1):**

- (hash po commicie) 2026-10-30 — Profil: cel treningowy niezależnie od Trenera AI

### 4.105.0 · MINOR · 2026-10-30

**Dla użytkownika (wpis „Co nowego”):** brak osobnego wpisu (rozszerza „Trening bez planu na dziś”).

Plan i trening: plan ma zaznaczone dni tygodnia, **trening to plan bez zaznaczonych dni** (jedna lista ćwiczeń, bez gwiazdki, wybierana, kiedy chcesz). Edytor planu bez zmian wizualnych: gdy żaden dzień nie jest zaznaczony, lista ćwiczeń jest wolna (`editingPlan.free`, zamiast zablokowanej) z podpowiedzią pod chipami dni; zapis bez dni pyta w popupie „Nie zaznaczono dni” i zapisuje trening (`savePlanEditorCommit(true)`): `schedule` puste, lista w `plan.meta.sessions` (jeden element; bez zmiany schematu chmury). Zapisany trening otwiera się w edytorze (bez pustego szczegółu z dniami), na ekranie Plany ma osobną sekcję „Moje treningi”, a na ekranie Trening trafia do „Moje treningi”. Plan z gwiazdką zapisany jako trening traci gwiazdkę. `planFacts` liczy ćwiczenia i czas treningu.

**Commity (1):**

- (hash po commicie) 2026-10-30 — plan bez dni = trening (edytor, popup, sekcja w Planach)

### 4.104.3 · PATCH · 2026-10-30

Ekran Trening w stanie pustym: przycisk „Rozpocznij pusty trening” zamieniony na „Zbuduj trening” w stylu głównych przycisków aplikacji (pomarańczowa pastylka `.gymv2-save`, jak „Zakończ trening”). Usunięty własny wygląd z przerywaną ramką.

**Commity (1):**

- (hash po commicie) 2026-10-30 — przycisk „Zbuduj trening”

### 4.104.2 · PATCH · 2026-10-30

Ekran Trening w stanie pustym: usunięty rząd „Trenuj dzisiaj” (chipy partii + TRENUJ). Ścieżka „dziś nogi” idzie przez „Rozpocznij pusty trening” i okno wyboru ćwiczeń, które jest pogrupowane po partiach.

**Commity (1):**

- (hash po commicie) 2026-10-30 — bez rzędu partii na ekranie Trening

### 4.104.1 · PATCH · 2026-10-30

„Trenuj dzisiaj”: chipy partii to teraz `.onb-goal-chip` (szkło, aktywny = pomarańczowy, jak „cel” w onboardingu) zamiast szarych `pal-chip` z filtra Planów; wielokrotny wybór partii; pomarańczowy przycisk TRENUJ (`.gymv2-save`) pojawia się po wybraniu partii i układa trening z wszystkich wybranych (5 / 3 / 2 ćwiczenia na partię).

**Commity (1):**

- (hash po commicie) 2026-10-30 — wielokrotny wybór partii, chipy jak w onboardingu

### 4.104.0 · MINOR · 2026-10-30

**Dla użytkownika (wpis „Co nowego”):** brak osobnego wpisu (rozszerza „Trening bez planu na dziś”).

Ekran Trening w stanie pustym, cztery ścieżki: kafel planu + Start; „Moje treningi” (sesje elastyczne + karta „Ostatni trening”); nowy rząd „Trenuj dzisiaj” z partiami (Nogi, Klatka, Plecy, Barki, Ręce, Brzuch): dotknięcie układa gotowy trening do 5 ćwiczeń (`startGymQuickV2`, wielostawowe najpierw, kolejność jak w BUILDER) i go startuje; „Treningi z planów” schowane pod przyciskiem Pokaż/Ukryj (`gymWsToggleV2`); pusty trening z kreatorem. Chipy partii to istniejące `pal-chip`.

**Commity (1):**

- (hash po commicie) 2026-10-30 — Trenuj dzisiaj (partie), treningi z planów pod przyciskiem

### 4.103.6 · PATCH · 2026-10-30

Ekran Trening w stanie pustym: „Powtórz ostatni trening” wraca jako zwykła karta „Ostatni trening” na początku pierwszego widocznego rzędu slidera (styl `plc` + `tn--own`, nazwa, partie po przecinku, liczba ćwiczeń). Dotknięcie = ta sama ścieżka startu `startGymEntryV2` z ostatnimi ciężarami; działa też dla treningu spoza planów.

**Commity (1):**

- (hash po commicie) 2026-10-30 — karta „Ostatni trening” w sliderze

### 4.103.5 · PATCH · 2026-10-30

Ekran Trening w stanie pustym: bez wiersza „Powtórz ostatni trening” (karty treningów robią to samo, a wiersz miał własny wygląd). „Powtórz ostatni” zostaje na Pulpicie (`dashCta('last-repeat')`) i jako przełącznik „wróć do planu” po wczytaniu treningu.

**Commity (1):**

- (hash po commicie) 2026-10-30 — bez „Powtórz ostatni” w stanie pustym

### 4.103.4 · PATCH · 2026-10-30

Karta w sliderze treningów: bez podpisu „ostatnio: X dni temu”. Sortowanie po ostatnim wykonaniu zostaje, ale bez tekstu na karcie.

**Commity (1):**

- (hash po commicie) 2026-10-30 — bez „ostatnio” na karcie

### 4.103.3 · PATCH · 2026-10-30

Slider treningów na ekranie Trening: bez limitu 6 kart, pokazuje wszystkie treningi ze wszystkich planów (w każdej sekcji najdawniej robiony pierwszy).

**Commity (1):**

- (hash po commicie) 2026-10-30 — slider bez limitu kart

### 4.103.2 · PATCH · 2026-10-30

Karta w sliderze treningów: partie mięśni jako tekst po przecinku („Klatka, plecy, nogi”), ten sam zapis co w szczegółach planu (`pdtDayTitle`), zamiast pastylek.

**Commity (1):**

- (hash po commicie) 2026-10-30 — partie po przecinku na karcie treningu

### 4.103.1 · PATCH · 2026-10-30

Ekran Trening bez treningu na dziś: pierwszym kafelkiem jest wybrany (z gwiazdką) plan, kafel „Twój plan” jak w Planach (`dash-hero`: nazwa, dni, ćwiczenia, czas, przycisk Start → `startPlanWorkoutV2`). Bez planu z gwiazdką kafla nie ma. Pod nim Powtórz ostatni, treningi i pusty trening.

**Commity (1):**

- (hash po commicie) 2026-10-30 — kafel wybranego planu na ekranie Trening

### 4.103.0 · MINOR · 2026-10-30

**Dla użytkownika (wpis „Co nowego”):** brak osobnego wpisu (rozszerza „Trening bez planu na dziś” z 4.102.0).

„Start” w Planach (karta aktywnego planu i szczegół planu) uruchamia trening tego planu także w dzień, w którym nie ma go w kalendarzu: `startPlanWorkoutV2` → `startGymEntryV2` (ta sama ścieżka co karty slidera, z ostatnimi ciężarami, `planId` zapisanego treningu = plan z karty). Wybiera trening planu robiony najdawniej. Trwający trening albo dzień treningowy aktywnego planu: po prostu ekran Trening, jak dotąd.

**Commity (1):**

- (hash po commicie) 2026-10-30 — Start w Planach uruchamia trening

### 4.102.5 · PATCH · 2026-10-30

Karta w sliderze treningów: bez znaczka „Proponowany” i bez pastylki poziomu; kolejność: nazwa, partie mięśni w pastylkach (`.pal-tags` / `.pal-tag` jak w kartach planów), liczba ćwiczeń, ewentualnie „ostatnio”. Sortowanie bez zmian (najdawniej robiony pierwszy).

**Commity (1):**

- (hash po commicie) 2026-10-30 — układ karty slidera treningów

### 4.102.4 · PATCH · 2026-10-30

Slider treningów: karta niewykonanego dotąd treningu nie ma podpisu „jeszcze nie robiony”; „ostatnio: X dni temu” zostaje tylko tam, gdzie trening był już robiony. Hierarchia karty: nazwa planu (największa), partie (mała etykieta), liczba ćwiczeń.

**Commity (1):**

- (hash po commicie) 2026-10-30 — bez podpisu „jeszcze nie robiony”

### 4.102.3 · PATCH · 2026-10-30

Slider treningów na ekranie Trening: bez dni tygodnia. Identyczne treningi z różnych dni planu (np. Fullbody pn/śr/pt) to jedna karta; mała etykieta nad nazwą planu pokazuje partie (do 3, np. „Klatka · Barki · Triceps”), a nie dzień.

**Commity (1):**

- (hash po commicie) 2026-10-30 — slider treningów bez dni tygodnia

### 4.102.2 · PATCH · 2026-10-30

Ekran Trening bez treningu na dziś, hierarchia jak na ekranie Plany (Figma 542:15828): treningi użytkownika (sesje planów elastycznych) w sekcji „Moje treningi” wyżej, na pełnych kartach 264 px; dni z planów w sekcji „Treningi z planów” niżej, na węższych 218 px. Nazwa jest największa (dla dnia z planu: nazwa planu), dzień tylko małą etykietą nad nią. „Proponowany” (najdawniej robiony) dostaje pastylkę w tej sekcji, w której wypadnie.

**Commity (1):**

- (hash po commicie) 2026-10-30 — hierarchia slidera treningów jak w Planach

### 4.102.1 · PATCH · 2026-10-30

Slider „Twoje treningi” na ekranie Trening używa istniejących elementów z Planów: sekcja `.plansv2-sec` + rząd `.plansv2-row` + karty `.plc` w kolorze planu (`planTone`), pastylka `.plc-lvl` „Proponowany” na pierwszej karcie (reszta ma pastylkę poziomu planu), bez własnych kropek i kart. Znaczek „Elastyczny” na karcie planu to ta sama pastylka `.plc-lvl`. Usunięty własny CSS slidera.

**Commity (1):**

- (hash po commicie) 2026-10-30 — slider treningów z komponentów Planów

### 4.102.0 · MINOR · 2026-10-30

**Dla użytkownika (wpis „Co nowego”):**

> Gdy na dziś nic nie masz zaplanowane, ekran Trening pokazuje Twoje treningi ze wszystkich planów (najdawniej robiony na początku), powtórzenie ostatniego treningu i pusty trening. W oknie wyboru ćwiczeń możesz dodać własne ćwiczenie i od razu je zaznaczyć. Plan bez dni tygodnia jest elastyczny: treningi wybierasz, kiedy chcesz.

Stan pusty ekranu Trening (`gymEmptyStateV2`, `renderGymEmptyV2`): Powtórz ostatni, slider „Twoje treningi” (`gymWorkoutCatalogV2`: dni planów + sesje planów elastycznych, „ostatnio” z historii po wspólnych ćwiczeniach, najdawniej wykonany pierwszy z „Proponowany”, limit 6), „Rozpocznij pusty trening”. Jedna ścieżka startu `startGymWorkoutFromList` dla „Powtórz ostatni” i kart slidera (`repeatMode` dostał `label` i `planId`; zapisany trening dostaje `planId` planu karty). Picker ćwiczeń: kafel „Dodaj ćwiczenie” w każdej sekcji (`addContext:'gym'`), nowe własne ćwiczenie wraca zaznaczone do pickera. Plan elastyczny = plan bez dni; sesje w `plan.meta.sessions` (bez zmiany schematu chmury, `cleanPlanSessions`), odczyt przez `planSessions`; plan elastyczny nie dostaje gwiazdki, karta ma znaczek „Elastyczny”.

**Commity (1):**

- (hash po commicie) 2026-10-30 — stan pusty ekranu Trening, slider treningów, plan elastyczny (dane)

### 4.101.0 · MINOR · 2026-10-30

Logowanie serii: podpis pod listą serii zależy od dostępnej akcji i rotuje co 4 s (płynne przejście, `--m-dur-fade`). Nowa seria: „Dotknij ptaszka, żeby dodać serię”, „Dotknij serii, żeby ją poprawić”, „Przesuń serię w lewo, żeby ją usunąć”. Edycja: „Zmień wartości i zatwierdź ptaszkiem”, „Dotknij serii ponownie, żeby wyjść bez zmian”. Odliczanie: „Seria zapisze się sama, ptaszek zapisze ją od razu”. Przed pierwszą serią: „Ustaw ciężar i powtórzenia, a seria zapisze się sama”.

**Commity (1):**

- (hash po commicie) 2026-10-30 — rotujące podpisy pod seriami zależne od akcji

### 4.100.5 · PATCH · 2026-10-30

Logowanie serii, haptyka: zapis serii po odliczaniu (bez dotyku) daje wyraźne „sukces”, zapis tapem w ptaszek średnie uderzenie, także przy zatwierdzeniu edycji (wcześniej edycja dawała tylko lekkie, ledwo wyczuwalne).

**Commity (1):**

- (hash po commicie) 2026-10-30 — haptyka zapisu serii: sukces po odliczaniu, medium przy tapie i edycji

### 4.100.4 · PATCH · 2026-10-30

Wiersze serii: przestała przebijać pomarańczowa warstwa kosza (usuwanie przesunięciem). Przygaszenie serii w edycji i przy dotknięciu dotyczy teraz tylko zawartości wiersza, a tło zostaje pełne.

**Commity (1):**

- (hash po commicie) 2026-10-30 — przygaszenie treści zamiast całego wiersza, brak przebijania kosza

### 4.100.3 · PATCH · 2026-10-30

Edycja serii: pozostałe serie mają 70% krycia (było 50%), a ich obwódka i ptaszek są szare. Poprzednia wersja dawała różową poświatę, bo przezroczysta pomarańczowa obwódka prześwitywała.

**Commity (1):**

- (hash po commicie) 2026-10-30 — przygaszone serie: 70% krycia, szara obwódka i ptaszek

### 4.100.2 · PATCH · 2026-10-30

Edycja serii: pozostałe serie są lekko wyszarzone (krycie 50%), żeby edytowana była wyraźnie widoczna.

**Commity (1):**

- (hash po commicie) 2026-10-30 — przygaszenie pozostałych serii podczas edycji

### 4.100.1 · PATCH · 2026-10-30

Wiersze serii: kolory odwrócone. Zapisana seria jest biała z pomarańczową obwódką i pomarańczowym ptaszkiem, a seria w edycji pełna pomarańczowa (pasek odliczania biały). Dotknięcie i przytrzymanie wiersza już go nie skaluje, tylko lekko przygasza; skala zostaje wyłącznie na samym ptaszku.

**Commity (1):**

- (hash po commicie) 2026-10-30 — odwrócone kolory zapisanej i edytowanej serii, bez skalowania wiersza przy przytrzymaniu

### 4.100.0 · MINOR · 2026-10-30

Logowanie serii: w wierszu serii jest ptaszek. Tap zapisuje serię od razu, także samą sugestię z poprzedniego treningu. Zapisana seria jest cała pomarańczowa z białym ptaszkiem. Zapis automatyczny rusza po 3 s (było 2 s) dopiero, gdy użytkownik zmienił obie wartości (ciężar i powtórzenia), a pasek pod wierszem pokazuje odliczanie. Edycja zapisanej serii: biały wiersz z pomarańczową ramką, wystarczy zmiana jednej wartości. Przycisk „Dodatkowa seria” nazywa się teraz „+ Seria ponad plan”. Nowy token `--m-dur-auto` (3 s).

**Commity (1):**

- (hash po commicie) 2026-10-30 — ptaszek w wierszu serii, odliczanie 3 s, nowy wygląd edycji

### 4.99.15 · PATCH · 2026-10-30

Ikony informacyjne na jasnym tle (karta dnia, statystyki, rodzaj treningu, „+” w kaflach, panel zgody AI) znów pomarańczowe; sterowanie zostaje w kolorze tekstu, na pełnych kolorach ikony są białe.

**Commity (1):**

- (hash po commicie) 2026-10-30 — ikony informacyjne na jasnym tle pomarańczowe

### 4.99.14 · PATCH · 2026-10-30

Jedna zasada koloru ikon: sterowanie i ikony informacyjne w kolorze tekstu (`--m-ink`), pomarańcz tylko dla wyróżnień (puchar, rekord, trend, aktywny element). Zmienione: ikony w kaflach planów i szczegółach planu (`.plc--own`, `.plc--new`, `.pdt-day-m`, `.pdt-chev`), w Historii (`.histv2-card-kind`, `.histv2-ex-ico`, `.histv2-row-ico`, pusty stan), chipy w oknie ćwiczenia (`.lg-chip`), kafel własnego ćwiczenia, ikony w panelu konta (`.ac-ico`) i filtr w Postępach (`.stv2-cust`). Reguła w `CLAUDE.md`.

**Commity (1):**

- (hash po commicie)

### 4.99.13 · PATCH · 2026-10-30

Jedna grubość i kolor obrysu okrągłych przycisków: 1 px pełny pomarańcz. Dotąd filtr w Postępach (`.stv2-cust`) i „…” w Planach (`.pdt-more`) miały .5 px w bladym kolorze `--m-orange-tint`, a białe ✕ na zdjęciu (`.wn-close`, `.rl-x`, `.ai-popup-close`) .5 px. Reguła w `CLAUDE.md`.

**Commity (1):**

- (hash po commicie)

### 4.99.12 · PATCH · 2026-10-30

Ikony po lewej w nagłówkach (← i ✕) to same znaki bez obrysu i w jednym rozmiarze (pole 40 px, glif ok. 22 px): `.profil-back`, `.v2-hdr-back`, `.ob-back`, `.gy-circ.gy-x`, `.opk-x`, `.lg-circ` (✕ w oknach ćwiczenia, notatki, cardio, bloków). Koła zostają po prawej (✕ w tytule okna, zębatka, ✓, udostępnij). Reguła w `CLAUDE.md` poprawiona.

**Commity (1):**

- (hash po commicie)

### 4.99.11 · PATCH · 2026-10-30

Koło wokół ✕ i zębatki było za słabo widoczne (ramka .5 px na zdjęciu tła): ramka 1 px w pomarańczu i białe tło 60% dla `.x-ring`, `.gy-circ.gy-x`, `.m2-x`, `.opk-x`, `.profil-gear`. Reguła w `CLAUDE.md` poprawiona.

**Commity (1):**

- (hash po commicie)

### 4.99.10 · PATCH · 2026-10-30

Strzałka wstecz ← wraca do samego znaku bez koła (`.profil-back`, `.v2-hdr-back`, `.ob-back`); koło z ramką zostaje przy ✕, zębatce, ✓ i udostępnij. Reguła w `CLAUDE.md` poprawiona.

**Commity (1):**

- (hash po commicie)

### 4.99.9 · PATCH · 2026-10-30

Spójny styl przycisków ikon w nagłówkach: koło 40 px w dwóch wersjach. Drugorzędne (✕, ←, zębatka): ramka .5 px w pomarańczu, bez wypełnienia (`.m2-x`, `.profil-back`, `.v2-hdr-back`, `.ob-back`, `.profil-gear`, `.opk-x`). Główne (✓, udostępnij): pełne pomarańczowe koło (`.gymfin-share`, `.gy-ok`, `.histv2-open-sharebtn`). Na zdjęciu i ciemnym tle ramka biała (`.wn-close`, `.rl-x`, `.ai-popup-close`). Reguła dopisana do `CLAUDE.md`.

**Commity (1):**

- (hash po commicie)

### 4.99.8 · PATCH · 2026-10-30

Historia → okno treningu: ikona udostępniania w prawym górnym rogu ma pomarańczowe kółko 40 px z białą ikoną (`.histv2-open-sharebtn`), tak jak inne przyciski w nagłówku. Wcześniej była bez tła.

**Commity (1):**

- (hash po commicie)

### 4.99.7 · PATCH · 2026-10-30

Okno ćwiczenia nie pokazuje już zapisanego tekstu „Trener AI” z dawnej analizy, gdy Trener AI jest wyłączony (`getAiActionFor` zwraca `null` przy `AI_COACH_ENABLED=false`): tekst („dobić do 15 powtórzeń”) przeczył celowi z reguł (57,5 kg × 10 przy zakresie 8–10). Cel w przypadku serii z różnymi ciężarami (`suggestUpMixed`), gdy wszystkie serie były na górze zakresu, to teraz cięższy ciężar × dolna granica zakresu, a nie krok wstecz do górnej granicy.

**Commity (1):**

- (hash po commicie)

### 4.99.6 · PATCH · 2026-10-30

Podpowiedź „Cel na dziś” przy ćwiczeniu z historią tylko z innej wersji periodyzacji nie cofa już użytkownika. Gdy ostatni wynik mieści się w dzisiejszym zakresie powtórzeń (np. 10 kg × 15 przy zakresie 10–20), zostaje ten sam ciężar i cel to o jedno powtórzenie więcej; przy górze zakresu podpowiedź dokłada ciężar. Wcześniej wyliczała ciężar z szacowanego maksa (powt. > limit Epleya są pomijane) i proponowała 10 kg × 10.

**Commity (1):**

- (hash po commicie)

### 4.99.5 · PATCH · 2026-10-30

Automatyczne dodawanie serii w oknie ćwiczenia wraca do 2 s po ustawieniu ciężaru i powtórzeń (`LG_COMMIT_MS` 450 → 2000 ms, jak przed 4.93.8).

**Commity (1):**

- (hash po commicie)


### 4.99.4 · PATCH · 2026-10-27

Karta „Podpowiedź” na Pulpicie (Trener AI wyłączony) ma ten sam wygląd co „Wskazówka treningowa” w GYM: ciemny box z pomarańczowym tytułem, bez gradientu AI (klasa `dash-coach--tip`). Nie jest w buildzie 71; trafi do następnego.


### 4.99.3 · PATCH · 2026-10-27

Trener AI wyłączony w 1.0 flagą `AI_COACH_ENABLED = false` (każde wywołanie kosztuje, wróci razem z Mekkio+): `callAI`, okno zgody i okno analizy nie działają, ukryte są podsumowanie miesiąca w Historii i sekcja „Cele i trener” w panelu konta. Karta na Pulpicie zostaje jako reguła-podpowiedź z napisem „Podpowiedź” (bez ikony AI).

**Commity (1):**

- (hash po commicie) 2026-10-27 — 4.99.3: Trener AI wyłączony flagą

### 4.99.2 · PATCH · 2026-10-26

Karta udostępniania: trzy tła zdjęciowe z sekcji „gym” (gym-1, gym-3, gym-5) zastąpione nowymi bez twarzy (talerz 20 KG, kettlebell na niebieskim, czarny kettlebell na pomarańczowym). Jasne tła mają większe przyciemnienie pod białym tekstem (0.35 i 0.45, oszacowane, nie zmierzone).

**Commity (1):**

- (hash po commicie) 2026-10-26 — 4.99.2: nowe tła karty udostępniania bez twarzy

### 4.99.1 · PATCH · 2026-10-26

Angielskie tłumaczenia brakujących tekstów: Plany (lista, szczegóły, edytor, filtry), wyszukiwarka ćwiczeń, podsumowanie miesiąca, zmiana planu na dziś, okno instalacji. Bez zmian w polskiej wersji.

**Commity (1):**

- `8fca286` 2026-10-26 — 4.99.1: brakujące tłumaczenia EN

### 4.99.0 · MINOR · 2026-10-26

Pulpit: tap w nazwę planu (ze strzałką) otwiera okno „Twój plan” z planami w ich kolorach i zapisem „dni · ćwiczenia · czas” jak w Planach. Wybór **zmienia plan tylko na dziś** (`fitlog_plan_today_v1`, lokalnie, wygasa o północy; jutro wraca plan z gwiazdką): hero Pulpitu („Plan na dziś”), GYM i `planId` zapisanego treningu. Postęp tygodniowy, kalendarz i ekran Plany liczą się dalej z planu głównego. Toast z „COFNIJ”; w oknie „Wszystkie plany” i „Stwórz plan”. Strzałka tylko w stanie „Start” (nie w trakcie treningu).

**Commity (1):**

- (hash po commicie) 2026-10-26 — 4.99.0: plan na dziś z Pulpitu

### 4.98.0 · MINOR · 2026-10-26

Pulpit: kafel „Zeszły tydzień” / „Ten tydzień” jest klikalny i prowadzi do Postępów (z „Ten tydzień” od razu okres Tydzień). Wcześniej tapnięcie nic nie robiło.

**Commity (1):**

- (hash po commicie) 2026-10-26 — 4.98.0: kafel tygodnia na Pulpicie otwiera Postępy

### 4.97.2 · PATCH · 2026-10-26

Nowa ikona aplikacji (litery „KK” na czerwonym tle) z Apple Icon Composer: plik `native/ios/App/App/AppIcon.icon` podpięty w projekcie Xcode (wejdzie z kolejnym buildem iOS) oraz odświeżone ikony PWA (`apple-touch-icon.png`, `icon-192.png`, `icon-512.png`, `favicon.png`) jako pełny kwadrat bez przezroczystości.

**Commity (1):**

- `8e0db70` 2026-10-26 — Nowa ikona aplikacji (Icon Composer) + ikony PWA

### 4.97.1 · PATCH · 2026-10-26

Trening kalisteniczny (same serie bez ciężaru) pokazuje w podsumowaniu po zapisie i w szczegółach Historii **Objętość** liczoną z masą ciała, a nie same powtórzenia. Powtórzenia zostają tylko wtedy, gdy nie znamy wagi (objętość = 0). Karta do udostępnienia już tak działała.

**Commity (1):**

- `8afadac` 2026-10-26 — 4.97.1: objętość w podsumowaniu treningu z masą własną

### 4.97.0 · MINOR · 2026-10-26

Własna nazwa treningu: ołówek obok tytułu na ekranie treningu w Historii otwiera okno „Nazwa treningu”. Nazwa (`workout.name`) wygrywa z nazwą planu w Historii, na Pulpicie („Ostatni trening”) i na karcie do udostępnienia; puste pole = dotychczasowa nazwa automatyczna (plan aktywny przy zapisie). Synchronizacja: kolumna `workouts.name` (migracja `supabase/migrations/20261026_workouts_name.sql`, do uruchomienia raz w SQL Editor; do tego czasu klient działa bez niej dzięki `_cloudNewColsOk`).

**Commity (1):**

- (hash po commicie) 2026-10-26 — 4.97.0: edycja nazwy treningu

### 4.96.5 · PATCH · 2026-10-26

Postępy: objętość okresu (kafel i wykres) liczy też serie z masą własną, tak jak Pulpit (`setVolumeKg`). Wcześniej tylko serie z ciężarem, więc miesiąc pokazywał 11,8 t, a „Zeszły tydzień” na Pulpicie 22,7 t.

**Commity (1):**

- (hash po commicie) 2026-10-26 — 4.96.5: objętość w Postępach z masą własną

### 4.96.4 · PATCH · 2026-10-26

„apka” → „aplikacja” wszędzie, z odmianą (aplikacji, aplikację, aplikacją): przypomnienie o treningu, komunikat o nowej wersji, tekst udostępniania planu, okno instalacji w przeglądarce, starsze wpisy „Co nowego”, pole platformy w opinii, komentarze; polityka prywatności (aplikacja i landing, treść bez zmian merytorycznych), panel statystyk `stats.html`, landing mekkio.app (strona główna, Pomoc i kontakt).

**Commity (1):**

- (hash po commicie) 2026-10-26 — 4.96.4: „apka” → „aplikacja”

### 4.96.3 · PATCH · 2026-10-25

Ołówek edycji na żółtym kaflu Kalorie ma kolor etykiety (ciemny, `rgba(52,57,65,.82)`), a nie białą jak na Czasie.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.96.3: kolor ołówka na kaflu Kalorie

### 4.96.2 · PATCH · 2026-10-25

Historia treningu: ołówek edycji (`.gymfin-stat-edit`) w prawym górnym rogu kafli Czas i Kalorie, tak jak w podsumowaniu zaraz po treningu.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.96.2: ikona edycji na kaflach Czas i Kalorie w Historii

### 4.96.1 · PATCH · 2026-10-25

Przygotowanie do review App Store (guideline 2.1 / 3.1.1): karta „Mekkio AI / Mekkio+” (kłódka, „Wkrótce”) i zakładka „AI” w Wszystkich planach są ukryte za flagą `PLANS_AI_CARD_ENABLED = false` (helper `plansV2AiSectionHtml`, `palAiHtml`, `PAL_SEGS` bez `ai`). Włączyć razem z bramką `isPremium()` i zakupem w aplikacji. Polityka prywatności (3 pliki: `polityka-prywatnosci.html`, `landing/polityka-prywatnosci.html`, `landing/en/privacy.html`): dopisany punkt „Import z innej aplikacji” (plik CSV czytany lokalnie), data aktualizacji 25.10.2026. W `CLAUDE.md` nowa sekcja „App Store: wydania, review i zasady Apple” z listą kontrolną.

**Commity (1):**

- (hash po commicie)

### 4.96.0 · MINOR · 2026-10-25

**Dla użytkownika (wpis „Co nowego”):**

> Masa ciała z obciążeniem: przy podciąganiu, pompkach i innych ćwiczeniach z masą ciała ustawisz suwakiem dodatkowy ciężar albo wspomaganie (guma, maszyna). Liczy się do objętości, kalorii i rekordów, a rekordy są osobno dla każdego wariantu.

Masa własna, etap E3: trzy osobne rekordy na ćwiczenie z masą własną (silnik rekordów, `recAnalyze` / `recBuildIndex`): czyste serie (najwięcej powtórzeń, jak dotąd, ale bez serii z dodatkiem i wspomaganiem), dodatkowy ciężar (zdarzenie `kind:'weight'` z `extra:'load'`, wartość dodatnia, zasady jak przy ciężarze sztangi) i wspomaganie (`extra:'assist'`, wartość ze znakiem, np. −15, rekordem jest mniejsze wspomaganie, więc `delta` poprawy jest dodatnia). `exerciseRecords` zwraca też `extra` i `assist`. Rekord pokazują Gratulacje, Historia, karta, Profil i okno szczegółu rekordu (`+12,5 kg`, `−15 kg`, „o 5 kg mniej wspomagania niż poprzednio”). Podpowiedzi progresji (`buildSuggestion`) dla serii z dodatkiem lub wspomaganiem mówią w kilogramach: dołóż / zmniejsz wspomaganie o krok linijki. Pierwsze wykonanie wariantu niczego nie bije. Rekord objętości treningu zostaje po powtórzeniach (zatwierdzona definicja z 2026-10-13); „Vs poprzedni” liczy objętość z masą ciała (E2).

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.96.0: masa własna E3, rekordy dodatku i wspomagania, podpowiedzi progresji

### 4.95.0 · MINOR · 2026-10-25

Masa własna, etap E2: objętość i kalorie liczą ćwiczenia z masą własną wspólnie. Tabela `BW_FACTOR` (ile masy ciała pracuje w ćwiczeniu: podciągnięcie 1,0, pompka 0,64, przysiad 0,7 itd.; domyślnie 0,5 jak dawna stała) i jeden zestaw funkcji: `setEffKg` / `setVolumeKg` / `workoutVolumeKg` (efektywny ciężar = masa ciała × współczynnik + `extraKg`; masa to **aktualna** waga). Przepięte na nie: objętość w podsumowaniu treningu i Historii, kafel „Vs poprzedni” (trening wyłącznie z masą własną porównuje objętość, a bez wagi powtórzenia), miesięczne sumy, kafle Pulpitu, odznaka tonażu, karta udostępniania, podsumowanie dla Trenera AI i kalorie (`workoutTonnage`, tam z wagą z dnia treningu; `KCAL_MODEL_VERSION` 3, więc stare treningi przeliczają się same). `dashboardAllSets()` dostał pola `extraKg` i `vol`; pole `weight` zostaje czyste (e1RM, rekordy ciężaru). Pod kaflami podsumowania (Historia i ekran po treningu) jest linijka „Liczone z masą ciała X kg”, gdy trening ma ćwiczenia z masą własną i znamy wagę. `KCAL_TONNAGE_K` bez zmian (83). Rekordy i podpowiedzi progresji: E3.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.95.0: masa własna E2, objętość i kalorie z masą ciała

### 4.94.0 · MINOR · 2026-10-25

Masa własna, etap E1 (plan: `docs/plan-masa-wlasna.md`): w popupie serii ćwiczeń „masa ciała” (nie czasowych) jest linijka ze znakiem, od −60 do +60 kg: powyżej zera „Dodatkowy ciężar”, poniżej „Wspomaganie” (guma, maszyna). Wartość zapisuje się na serii jako opcjonalne `extraKg` (kg, ze znakiem; brak pola = 0, więc stare treningi bez zmian), przechodzi na kolejne serie sesji, a z historii tylko podpowiada się blado. Klawiatura liczbowa ma klawisz +/−. Seria w popupie i w Historii: `+10 kg` / `−20 kg` (pastylka „8 x +10 kg”). `lgBuildRuler` dostał zakres ujemny (`opts.min`, pełne kreski od zera do wartości). Kalorie, rekordy i objętość jeszcze nie uwzględniają `extraKg` (E2, E3).

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.94.0: masa własna E1, linijka dodatkowego ciężaru / wspomagania

### 4.93.9 · PATCH · 2026-10-25

Podsumowanie treningu: mała ikona ołówka w prawym górnym rogu kafli, które można edytować (Czas, Kalorie; `.gymfin-stat-edit`), żeby było widać, co da się zmienić, ten sam ołówek co w menu planu (`PDT_ICON_EDIT`); ujednolicony też w oknie „Zmień zdjęcie” (`.nm-ico`), więc w aplikacji jest jeden ołówek.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.93.9: ikona edycji na kaflach Czas i Kalorie

### 4.93.8 · PATCH · 2026-10-25

Popup serii: automatyczne dodanie serii po 450 ms zamiast 2 s (`LG_COMMIT_MS`), bo użytkownicy szukali przycisku „Dodaj serię”. Timer nadal czeka na puszczenie linijki i zeruje się przy każdej zmianie wagi lub powtórzeń.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.93.8: szybsze automatyczne dodawanie serii

### 4.93.7 · PATCH · 2026-10-25

Podsumowanie miesiąca: koniec twardych odcięć przy nagłówku i przycisku. Szkło pasków (`.m2-head`, `.m2-actions`) ma kolor tła okna (`rgba(255,244,241,.85)` = `--m-orange-wash`) zamiast białego, a treść wygasza się przy obu paskach gradientem 22 px (`::after` / `::before`), więc kafle i karty nie kończą się ostrą linią.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.93.7: podsumowanie miesiąca, miękkie krawędzie pasków

### 4.93.6 · PATCH · 2026-10-25

Karta „Trener AI” na Pulpicie (`.dash-coach--title`) i baner podsumowania miesiąca w Historii (`.ms-banner`): strzałka przy prawej krawędzi karty, jak na innych boxach (`.dash-coach-hd` na 100% szerokości, tytuł z `margin-right:auto`).

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.93.6: strzałka banerów po prawej

### 4.93.5 · PATCH · 2026-10-25

Pulpit: karta „Trener AI” (`dashCoachHtml`) w wariantach otwieranych (analiza AI, prośba o zgodę, ładowanie) pokazuje sam tytuł ze strzałką, bez linijki tekstu (`.dash-coach--title`, `min-height:0`), tak jak baner podsumowania miesiąca w Historii. Treść jest w oknie po tapnięciu. Wariant bez AI (podpowiedź reguły) zostaje z tekstem.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.93.5: Pulpit, Trener AI jako sam tytuł

### 4.93.4 · PATCH · 2026-10-25

Podsumowanie miesiąca: rezygnacja ze strzałki ↗ przy cyfrach. Zmiana względem poprzedniego miesiąca ma standardowy zapis aplikacji (jak w Postępach i na Pulpicie): pionowa strzałka `DASH_SVG_ARROW` (w dół obrócona o 180°), liczba i „vs sie”, pod liczbą kafla (`.ms-d`). Usunięte `.ms-arr*` i pastylka na kaflu objętości.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.93.4: podsumowanie miesiąca, standardowy zapis zmiany

### 4.93.3 · PATCH · 2026-10-25

Polska typografia w tekstach AI i podsumowaniu miesiąca: nowa funkcja `plTypo()` skleja twardą spacją jednoliterowe spójniki i przyimki (a, i, o, u, w, z) z następnym słowem oraz liczbę z jednostką („60 kg”, „9 treningów”), więc żaden wiersz nie kończy się sierotką. Użyta w oknie podsumowania miesiąca (nagłówek, listy, etykiety) i w odpowiedziach Trenera AI po treningu (`dashAiFetch`; nazwy ćwiczeń bez zmian, bo służą do dopasowania). Do tego `text-wrap:balance` dla nagłówka i `pretty` dla list.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.93.3: plTypo, brak sierotek w tekstach AI

### 4.93.2 · PATCH · 2026-10-25

Podsumowanie miesiąca: strzałka ↗/↘ stoi obok liczby (w jednym rzędzie z cyfrą, `.ms-hero-nr` / `.ms-mini-vr`), a nie w rogu kafla.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.93.2: podsumowanie miesiąca, strzałka obok cyfry

### 4.93.1 · PATCH · 2026-10-25

Podsumowanie miesiąca: największym kaflem jest objętość, a liczba treningów schodzi do rzędu mini kafli (treningi, rekordy, średni trening). Na kaflach strzałka z Figmy (`arrow-up-right` z `PH`, w dół obrócona o 90°) z porównaniem do poprzedniego miesiąca; `msModel()` liczy teraz też `recordsDelta` i `avgDurationDelta` (tylko gdy poprzedni miesiąc ma min. 3 treningi). Baner w Historii pokazuje sam tytuł „Podsumowanie miesiąca”, bez linijki tekstu (`min-height:0`). Eyebrow w czarnej karcie to sam „WRZESIEŃ 2026”.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.93.1: podsumowanie miesiąca, objętość jako główny kafel, strzałki

### 4.93.0 · MINOR · 2026-10-25

Podsumowanie miesiąca przebudowane na język ekranu Postępy (Figma 657:19118), z kolorem, bo to podsumowanie: czarna karta z nagłówkiem AI (jak „Postęp tygodniowy”), kafle jak karta „Udostępnij postępy” (pomarańczowy z liczbą treningów + mini: objętość `--m-metric-volume`, rekordy `--m-sky`, średni czas `--m-amber`), białe karty z liniami `--m-orange-tint` na tle `--m-orange-wash`, małe szare nazwy sekcji nad kartami (`--m-fs-2xs`, jak „Rekordy”), „Stoi w miejscu” jak „Bez postępu” (bursztynowe kółko ze strzałką, pastylka z ciężarem), nowa sekcja „Rozkład partii” z czerwonymi paskami z `muscleShare` i bursztynowy baner „Najmniej trenowane” z `untrainedGroups`. Wskazówki zostają w fioletowej karcie Trenera AI. Prompt `month_summary`: rozkład partii i partie bez serii pokazuje aplikacja, AI ma o nich najwyżej jedno zdanie z wnioskiem.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.93.0: podsumowanie miesiąca w języku Postępów

### 4.92.2 · PATCH · 2026-10-25

Podsumowanie miesiąca: bez ikon w sekcjach, nazwa sekcji (`.ms-sec-lbl`, ta sama specyfikacja co „Treningi” w Historii: 14 px, 500, uppercase, `--m-ink`) stoi nad kartą, nie w niej. Usunięte inline SVG `MS_ICONS`.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.92.2: podsumowanie miesiąca, nazwy sekcji nad kartami

### 4.92.1 · PATCH · 2026-10-25

Okno „Podsumowanie miesiąca” ostylowane zgodnie z systemem: kafle w kolorach metryk jak w Historii (liczba = niebo, objętość = czerwień, czas = śliwka), sekcje z ikoną w kółku w kolorze znaczenia (dobrze = mięta, słabiej = czerwień, progres = niebo, zastój = bursztyn), wiersze progresu i zastoju z liniami `--m-line`, a „Na czym się skupić” w fioletowej karcie Trenera AI z `.dash-coach` (te same tokeny `--m-ai-*`) i numerowanymi punktami. Wejście elementów przez `.m-rise` z `--i` (60 ms) i `--m-delay` 220 ms, po wjeździe sheetu. Brakujące w `PH` ikony (strzałka w dół, pauza, cel) są inline SVG z jawnym `width`/`height` (Safari), `MS_ICONS`.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.92.1: podsumowanie miesiąca, stylizacja

### 4.92.0 · MINOR · 2026-10-25

Podsumowanie miesiąca, nowy układ pod pytania użytkownika: co było dobre, co słabsze, gdzie jest progres, co stoi w miejscu i na czym się skupić. Kod liczy „Progres” (`topGains`, do 4) i „Stoi w miejscu” (`stalled`: ćwiczenie z min. 3 sesjami w miesiącu, szacowana siła bez zmiany ±2% przez 3 ostatnie sesje; `msModel()`), a AI (`month_summary` w `ai-proxy`, odpowiedź `headline` / `good[]` / `bad[]` / `focus[]`) pisze tylko „Co poszło dobrze”, „Co poszło słabiej” i 2-3 wskazówki „Na czym się skupić”. Pola `story` / `watch` / `goal` zniknęły, `MS_VERSION` m2 unieważnia stary cache. W payloadzie `biggestDrop` zastąpiono listą `drops`. Poprawka odmiany „9 sesji”.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.92.0: podsumowanie miesiąca w 5 częściach

### 4.91.1 · PATCH · 2026-10-25

Podsumowanie miesiąca: porównanie z poprzednim miesiącem (`vsPrevMonth` w `msModel()`) liczy się dopiero, gdy poprzedni miesiąc miał min. 3 treningi. Wcześniej po 1 treningu w poprzednim miesiącu kafle pokazywały „+8” i „+927%”.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.91.1: podsumowanie miesiąca, próg porównania

### 4.91.0 · MINOR · 2026-10-25

Baner „Podsumowanie miesiąca” w Historii. Pod paskiem miesiąca (treningi / czas / objętość, `renderHistSumV2`) pojawia się karta w stylu `.dash-coach` (`msBannerHtml()`), gdy w kalendarzu nie ma wybranego dnia, miesiąc jest zakończony i ma min. 4 treningi. Tap otwiera `#monthSumSheet` (`msBannerTap()`): z cache od razu, bez cache woła AI (w banerze „Piszę podsumowanie…”, przy błędzie toast). Dzięki temu okno można otworzyć ponownie po zamknięciu i dla starszych miesięcy. Po wygenerowaniu baner pokazuje nagłówek AI. Cache `fitlog_month_summary_v1` jest teraz mapą miesięcy (max 12). Brak zgody na AI: tap otwiera okno zgody.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.91.0: baner podsumowania miesiąca w Historii

### 4.90.0 · MINOR · 2026-10-25

Podsumowanie miesiąca (Trener AI). Okno `#monthSumSheet` (szkielet `.m-sheet2`, `mSheetDrag`) pojawia się raz w miesiącu, przy pierwszym otwarciu Pulpitu w nowym miesiącu kalendarzowym, i opisuje miesiąc, który się skończył (`msMaybeShow()` wołane z `renderDashboardInner()`). Liczby liczy kod (`msModel()`: treningi, objętość, średni czas, zmiana vs poprzedni miesiąc, najlepszy tydzień, najdłuższa przerwa, skoki szacowanej siły z `statsV2Epley`, udział partii, partie bez serii, push/pull, zmiana wagi), kafle i listę skoków rysuje klient, a nowa funkcja `month_summary` w `ai-proxy` pisze tylko `headline` / `story` / `watch` / `goal`. Warunki: konto w chmurze, zgoda na AI, minimum 4 treningi w miesiącu. Cache: `fitlog_month_summary_v1` (jeden miesiąc = jedno wywołanie, `MS_VERSION`), znacznik pokazania `fitlog_month_summary_seen_v1`. Test w konsoli: `msOpen('2026-10')`. Wymaga wdrożenia `ai-proxy`.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.90.0: podsumowanie miesiąca AI

### 4.89.0 · MINOR · 2026-10-25

Trener AI, podsumowanie treningu v11 (`AI_SUMMARY_PROMPT_VERSION`). Kod liczy, model opowiada: w `renderDashboardInner()` powstają e1RM i `status` ćwiczenia (new/record/progress/steady/stall/drop), `vsLast` (zmiana objętości, serii i czasu względem poprzedniej sesji tego samego planu), `nextTarget` (ta sama reguła podwójnej progresji co „Wskazówka treningowa”, zakres z biblioteki ćwiczeń), `sessionsThisWeek` i posortowana lista `highlights`. Z payloadu zniknęły `neglectedGroups`, `pushPullBalance` i `muscleGroupsThisWorkout` (zostają dla podsumowania miesiąca). Prompt `last_workout_summary` w `ai-proxy` jest krótszy, ma przykład dobrej i złej odpowiedzi, kazał wybrać jedną historię i nie powtarzać danych z Historii. Odpowiedź to `headline` / `insight` / `next[{exercise,target}]`, klient mapuje ją na dotychczasowy kształt cache (`summary`/`analysis`/`actions`), więc karta, popup i wskazówka przy serii działają bez zmian. Wymaga wdrożenia funkcji `ai-proxy`.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.89.0: podsumowanie treningu AI v11

### 4.88.0 · MINOR · 2026-10-25

Ręczna korekta czasu treningu, jedno okno (`#editTimeSheet`, szkielet `.m-sheet2` jak okno kalorii, klawiatura `mkPad`, 1–600 min) z trzema wejściami: (1) pastylka czasu w trakcie treningu (`openLiveTime`): wpisana wartość ustawia `gymLive.manualMin`, zegar przestaje liczyć (`liveActivity`/`liveTick` pomijają, `liveElapsedMs` zwraca wpisane minuty), pastylka pokazuje „N min”, a `computeGymSessionDurationMin()` oddaje tę wartość; link „Wróć do zegara” wznawia liczenie od wpisanej wartości; (2) kafel „Czas” na ekranie podsumowania (`gymFinEditTime`); (3) kafel „Czas” w widoku treningu z Historii (`openWorkoutTime`). W (2) i (3) zmiana `durationMin` przelicza szacunek kalorii (`recomputeWorkoutCalories`) i odświeża kafle (`refreshHistOpenV2`, także po edycji kalorii). Czas z `manualMin` ustawia też `startedAt`/`endedAt` (okno kończy się w chwili zapisu). Kafle „Czas” są teraz przyciskami. Działa też dla treningów dopisanych wstecz (4.87.0), które nie mają czasu.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.88.0: ręczna korekta czasu treningu

### 4.87.0 · MINOR · 2026-10-25

Dodawanie treningu wstecz: w Historii przycisk „Dodaj trening” → wybór dnia z przeszłości → ekran GYM w trybie `backfillDate` (plan z dnia tygodnia tej daty, baner „Trening z dnia…”, bez licznika czasu). Zapis z `date`/`startDate` = wybrany dzień, `durationMin`/`startedAt`/`endedAt` = null, flaga `backfilled`. „Vs poprzedni” liczy się względem treningu sprzed tej daty.

**Commity (1):**

- (hash po commicie) 2026-10-25 — 4.87.0: dodawanie treningu wstecz z Historii

### 4.86.4 · PATCH · 2026-10-23

**Zakres techniczny:** wykres w szczególe ćwiczenia (Postępy) ma oś wartości z lewej strony: najwyższa, środkowa (gdy różni się po sformatowaniu) i najniższa wartość zakresu, w skali linii. Format wg segmentu: ciężar i prognoza w kg, objętość w kg lub powtórzeniach, powtórzenia, czas jako m:ss. Kropka na każdej sesji (`.stf-dot`, istniejący mechanizm `statsv2-chart-dot`: pojawiają się od lewej za rysującą się linią); przy gęstej serii (> 24 punkty) mniejsze, bez obwódki. Nowe klasy `.stf-plot`, `.stf-plotmain`, `.stf-yax`, `.stf-dot`; `statsFChartHtml(pts, yfmt)`.

**Commity (1):**

- `(ten commit)` 2026-10-23 — oś wartości z lewej strony i kropki na sesjach wykresu ćwiczenia



### 4.86.3 · PATCH · 2026-10-23

- **Naprawa Historii (szczegół treningu):** serie (pastylki z ciężarem × powtórzenia) były niewidoczne: wersja 4.84.7 usunęła jako „martwe” klasy `.histv2-p0`, `.histv2-p1`, `.histv2-p2`, które JS składa w locie (`'histv2-p' + indeks` w `histExBlockV2`). Przywrócone, z komentarzem w CSS. Sprawdzone: 19 pastylek i 6 pucharów rysuje się poprawnie, 0 błędów w konsoli.
- Dlaczego test z 4.84.7 tego nie wykrył: porównanie stylów nie obejmowało szczegółu treningu, a skaner „martwych klas” chronił tylko przedrostki kończące się myślnikiem. Przeskanowane ponownie wszystkie 378 usuniętych reguł pod kątem klas składanych z dowolnego przedrostka: to były jedyne trzy.

**Commity (0):**


### 4.86.2 · PATCH · 2026-10-23

**Zakres techniczny:** okno „Udostępnij postępy” w aplikacji na iPhonie unosiło się w środku ekranu, a jego karta była ucięta przez dolny pasek z przyciskami. Przyczyna: `syncSheetsToVisualViewport()` uznawał okno za „podniesione przez klawiaturę” (`m-kb`, odstęp od dołu), gdy odczyt `visualViewport` był mniejszy niż okno o ponad 80 px, także gdy w oknie nie było żadnego pola tekstowego. Teraz klawiatura podnosi okno tylko wtedy, gdy pole tekstowe TEGO okna ma fokus; bez fokusu okno stoi przy dolnej krawędzi. Dodatkowo `acctSheetOpen()` synchronizuje okno przy otwarciu, a utrata fokusu w polu przywraca okno na dół.

**Commity (1):**

- `(ten commit)` 2026-10-23 — okna bez pola tekstowego nie reagują na odczyt klawiatury (Udostępnij postępy)



### 4.86.1 · PATCH · 2026-10-23

- **Podpisy kafli ćwiczeń (Trening):** waga 300 → 500. Po teście na iPhonie 11 px wersalikami w 300 było za cienkie (zmiana z 4.84.1). Reguła wag nazw ćwiczeń: od 24 px 200, 12–14 px 300, 11 px wersaliki 500.

**Commity (0):**


### 4.86.0 · MINOR · 2026-10-22

**Dla użytkownika (wpis „Co nowego”):** zamiast listy zmian jednorazowa karta wydania „Mekkio 4 jest gotowe” (Figma 667:19119): zdjęcie z maskotką, „CO NOWEGO”, tytuł i krótki tekst od autora.

- **Karta wydania:** `#releaseOverlay` / `openRelease()`; pokazuje się przy starcie, gdy któraś oczekująca wersja w `CHANGELOG` ma pole `release` ({pl, en}: title, text); zamknięcie (✕, tło, przeciągnięcie) zapisuje wersję jako widzianą. Zdjęcie `icons/whatsnew/v4-hero.webp`, `sw.js` v32. Kolejne wydania pokazują zwykłą listę Co nowego (bez pola `release`).
- Build natywny 60.

### 4.85.0 · MINOR · 2026-10-22

- **Import treningów ze Strong i Hevy (CSV/TSV):** nowy wiersz „Importuj z innej aplikacji” w Ustawieniach (Dane i prywatność) i okno `#importAppSheet` (`.m-sheet2`): wybór pliku, podgląd (źródło, liczba treningów, okres, serie, ćwiczenia znane i nowe, pominięte wiersze), gotowe z opcją „Cofnij import” i przyciskiem „Pokaż w Postępach” (ustawia okres „Wszystko”).
- **Rdzeń bez DOM** (`impParseCsv`, `impDetect`, `impParseDate`, `impBuildSessions`, `impPlan`, `impToWorkouts`): format po nagłówku (Strong: `Exercise Name` + `Set Order`; Hevy: `exercise_title` + `start_time`), separator `,` `;` tab, BOM, cudzysłowy, daty ISO / „15 Mar 2024” (też polskie miesiące) / `dd.mm.rrrr` / `m/d/rrrr`. 174 aliasy nazw → biblioteka Mekkio, nieznane ćwiczenia trafiają do własnych (grupa zgadywana po słowach).
- **Jednostki:** Hevy niesie jednostkę w nagłówku (`weight_kg` / `weight_lbs`), Strong nie, więc podgląd pyta (domyślnie wg ustawienia apki). Zapis zawsze w kg (zaokrąglenie 0,01), więc 135 lb wraca jako 135,0.
- **Bezpieczeństwo danych:** id treningu liczone z treści (`imp_<źródło>_<hash>`), ten sam plik drugi raz nic nie dubluje; cofnięcie usuwa dokładnie te treningi i nowe własne ćwiczenia, których nic innego nie używa (`mekkio_import_last_v1`). Plik czytany lokalnie, nie wysyłany. Pomijane: serie rozgrzewkowe Hevy, wiersze bez daty, serie z dystansem (kardio osobno).
- Nazwa treningu z pliku („Push”) jest tytułem w Historii (`histWorkoutNameV2`), komunikat błędu w `.m2-err`.
- Bez wpisu „Co nowego”. Nagłówki Strong/Hevy zweryfikowane tylko z opisów publicznych, nie z prawdziwych plików. Build natywny 59.

**Commity (0):**

### 4.84.8 · PATCH · 2026-10-22

- **Skala typów (opcja A, bez zmiany wyglądu):** 39 literałów `font-size` w px zamienione na tokeny. Istniejące: 16 → `--m-fs-md`, 20 → `--m-fs-lg`, 24 → `--m-fs-xl`, 28 → `--m-fs-stat`, 30 → `--m-fs-2xl`, 40 → `--m-fs-hero`, 100 → `--m-fs-display-md`. Nowe tokeny (powtarzające się rozmiary z Figmy): `--m-fs-subtitle` 18, `--m-fs-num` 26, `--m-fs-headline` 32, `--m-fs-title` 36, `--m-fs-num-lg` 52, `--m-fs-num-xl` 80.
- **Wyjątki z Figmy** zostają jako literały z komentarzem przy skali: 42, 48, 54, 56, 72, 108 px, małoekranowe 21 / 22 px, 11,83 / 34,43 px i `clamp()` hero Pulpitu.
- Weryfikacja: porównanie obliczonych stylów (kolor, rozmiar, waga, line-height, padding, radius i inne) wszystkich elementów przed i po: 0 różnic na 10 stanach (6 ekranów, szczegół Historii, okno ćwiczenia, logowanie serii, odznaki). Mockupy wyboru A/B: `mockups/audyt-finalny/12-14`.

**Commity (0):**


### 4.84.7 · PATCH · 2026-10-22

- **Martwy CSS starego motywu usunięty (378 reguł, ok. 37 KB):** `.topbar*`, `.section-label`, `.date-pill`, `.ex-popup-box`, `.ex-bar`, `.set-row`, `.run-stat-*`, `.cal-*`, `.dp-*`, `.hist-*`, `.acct-photo-*` / `.acct-oauth-*`, `.exp-*`, `.exv2-*`, `.newex-v2-*`, `.fbv2-*`, `.statsv2-kcard*` / `scard*` / `ytd*` / `caro*`, `.gymv2-plan-*` / `done-row*`, `.plan-modal*`, `.bk-step*` i inne. Kryterium: żadna z klas selektora nie występuje w HTML ani JS (z zabezpieczeniem na klasy składane z przedrostka).
- Weryfikacja: porównanie obliczonych stylów (kolor, tło, rozmiar, padding, margines, radius, cień, position) wszystkich elementów przed i po: 0 różnic na 9 stanach (6 ekranów, okno ćwiczenia, logowanie serii, odznaki).
- Zostawione: reguły wieloliniowe, w `@media` i z klasami używanymi choć w jednym miejscu.

**Commity (0):**


### 4.84.6 · PATCH · 2026-10-22

- **Kolory okna Trening / GYM na tokeny (opcja A, bez zmiany wyglądu):** 44 ręczne hexy w żywych regułach zamienione na tokeny. Nowa neutralna skala `--m-grey-50 … --m-grey-700` (13 wartości, dokładnie te, które były: `#ededed`, `#cfcfcf`, `#b8b8b8`, `#a3a3a3`, `#5b5555` i inne) oraz `--m-orange-wash`, `--m-orange-wash-2`, `--m-orange-light`, `--m-orange-light-2`, `--m-lilac-wash`, `--m-blue-wash`.
- 9 hexów to dokładne odpowiedniki istniejących tokenów (`--m-plan-easy`, `--m-orange-soft`, `--m-plan-c-easy`, `--m-ai-fill-*`, `--m-page-bot`, `--m-panel`, `--m-switch-off`); 6 to zlanie z najbliższym tokenem o różnicy ≤ 7/255 na kanał (`#d8d5e2`, `#edecf1`, `#e4e1ea`, `#e3e1e6`, `#ddd8e6`, `#ffe6dc`).
- Zostawione celowo: `html.modal-lock` `#4a4e56` (zgodny z `capacitor.config.json`), `.wn-hero`, `.gymfin-wash`, `.ob-bgl`; martwe reguły starego motywu (`.ex-popup-box`, `.run-stat-tile`, `.exv2-note*`, `.acct-oauth-btn`) bez zmian.
- Mockupy wyboru A/B: `mockups/audyt-finalny/10-11`.

**Commity (0):**


### 4.84.5 · PATCH · 2026-10-22

- **Odznaki (Profil → Odznaki):** odstęp kart 4 / 5 px → `var(--m-gap-card)` (8 px).
- **Cele dotyku ≥ 44 px, wygląd bez zmian:** `::after` powiększa obszar kliknięcia dla `.gy-circ`, `.v2-hdr-back`, przycisków czatu i konta (`.gymv2-/.histv2-/.plansv2-/.statsv2-`), ikon dolnego menu (37,5 → ok. 45 px) oraz strzałek miesiąca i roku w kalendarzu Historii (24 / 16 px → ok. 44 / 40 px). Ikona zamiany ćwiczenia na kaflu: przycisk 26 → 32 px przy tym samym środku ikony, plus `::after` w głąb kafla (razem 44 × 44 px).
- Weryfikacja testem trafień (`elementFromPoint`) na 6 ekranach: wszystkie małe przyciski mają ≥ 42 px, środki strzałek nadal trafiają we własny element. Wiele przycisków (`.profil-back`, `.profil-gear`, `.stv2-seg-b`, `.dash-acct-btn`) miało już obszar 44 px wcześniej.
- Paddingi i radiusy poza skalą celowo bez zmian: wartości z Figmy (pola, chipy, tagi).

**Commity (0):**


### 4.84.4 · PATCH · 2026-10-22

- **Animacje zgodne z zasadami (audyt):** `.ob-progress-dot` nie animuje już `width` (kropki są odtwarzane przy każdym kroku, więc przejście i tak nie działało); pięć animacji Postępów (`statsv2-ring-seg`, `ring-head`, `comet-seg`, `chart-head`, `chart-dot/pr-tag`) z fill-mode `backwards` zamiast `both`.
- **Czasy z tokenów w JS:** `MOTION.dur` (`quick`, `fade`, `exit`, `snap`, `in`, `pop`, `tile`, `draw`, w ms, czytane z `--m-dur-*`); snapback gestu `260` → `MOTION.dur.snap` (300 ms), przesunięcie karty ze swipe `.2s ease` → `var(--m-dur-fade) var(--m-ease)`, dwa fade'y wykresu na tokeny (wartości bez zmian: .24 s, .3 s + .7 s).
- `.gymv2-tile-swap:hover` tylko w `@media (hover:hover) and (pointer:fine)`.
- Zostawione celowo: ok. 50 `animation-delay` w sekundach to bazy staggerów (kolejność wejścia), nie czasy trwania.

**Commity (0):**


### 4.84.3 · PATCH · 2026-10-22

- **Jeden ciemny tekst:** stary `#2c2727` (i `rgba(44,39,39,…)`, 25 + 18 miejsc) zamieniony na `--m-ink` `#343941`: podpisy kafli ćwiczeń w GYM, tekst dialogów, podpisy w podsumowaniu. Różnica minimalna (chłodniejszy odcień).
- **Stara paleta:** `--orange` i `--text-dark` w `:root` wskazują teraz na `--m-orange` i `--m-ink`. Dotyka tylko `.plan-pill` i `.add-pill`, które nie są widoczne w żywej apce.
- Weryfikacja: porównanie kolorów obliczonych (2655 elementów, 6 ekranów) przed i po: różnice tylko na elementach z tych dwóch zmian. Mockupy w `mockups/audyt-finalny/05-06`.

**Commity (0):**


### 4.84.2 · PATCH · 2026-10-22

- **Kolory na tokeny:** 270 surowych kolorów hex w CSS zamienione na istniejące tokeny (`#fff` → `--m-white` ×165, `#000` → `--m-black` ×27, `#f1d7cb` → `--m-orange-tint` ×16, `#343941` → `--m-ink`, `#2642a4` → `--m-plan-hard`, `#cd1200` → `--m-danger` i inne). Bez zmiany wyglądu: porównanie wszystkich kolorów obliczonych (2655 elementów, 6 ekranów + szczegół Historii) przed i po daje 0 różnic.
- Zostają jeszcze kolory bez tokenu (`#2c2727`, stara paleta `--orange #f15a23`): wymagają decyzji wizualnej, osobno.

**Commity (0):**


### 4.84.1 · PATCH · 2026-10-22

- **Nazwy ćwiczeń:** jedna reguła wagi: od 24 px extra light (200: nazwa w oknie serii `.lg-name`, tytuł szczegółu ćwiczenia `.exv2-title`), mniejsze 300 (kafle Treningu, Historia, Postępy, Profil, Pulpit, rekordy, wybór ćwiczeń). Wcześniej 400–600 zależnie od ekranu.
- **Postępy:** kafle okresu mają kolory metryk: Objętość `--m-metric-volume`, Serie `--m-metric-sets` (klasy `pf-stat--vol`, `pf-stat--sets`); Profil bierze ten sam token zamiast `--m-danger`.
- **Sprzątanie:** usunięty martwy kod starej karty Historii (`buildHistCardV2`, `histWorkoutCardInner`, `histRunCardInner`, CSS `histv2-wtile/wkcal/wprogress/wrecord/run-tile`); żywy szczegół to `histOpenHtmlV2`.
- Audyt: `docs/audyt-finalny-ui-ux.md`, mockupy w `mockups/audyt-finalny/`.

**Commity (1):**

- `929a272` 2026-10-22 — Sprzątanie: usunięty martwy kod starej karty Historii

### 4.84.0 · MINOR · 2026-10-22

- **Jednostki:** wybór systemu metrycznego (kg, cm, km) lub imperialnego (lb, ft/in, mi). Nowe okno w Ustawieniach („Jednostki”, jak okno Języka, zmiana przeładowuje apkę) i nowy krok „Jakich jednostek używasz?” w onboardingu (po wieku). Domyślnie wg regionu telefonu (imperialne dla en-US, en-LR, my-MM). Nowy klucz localStorage `mekkio_units_v1` (lokalny, nie idzie do chmury).
- **Dane bez zmian:** wszystko nadal zapisane w kg / cm / m; przeliczanie tylko przy wyświetlaniu (`kgToDisp`, `dispToKg`, `fmtW`, `wUnit`) i przy zapisie wpisanej liczby. Waga ciała zapisywana z dokładnością 0,01 kg (wcześniej 0,1), żeby wpis w lb wracał do tej samej liczby.
- **Wpisywanie:** okno serii (linijka w lb, kroki 2,5 / 5 lb), okno wagi, „Dane ciała” (wzrost cyframi: 59 = 5′9″), onboarding (waga w lb, wzrost w calach), kardio (mi, mph, cele nadal zapisane w km).
- **Wyświetlanie:** Pulpit, Historia, Postępy, Profil, rekordy, odznaki, wskazówki treningowe, gratulacje, karta do udostępnienia.
- Build natywny 57.

### 4.83.0 · MINOR · 2026-10-22

**Dla użytkownika (wpis „Co nowego”):**

> Nowe ćwiczenie, import kopii, instalacja i inne okna mają ten sam wygląd i przyciski co reszta aplikacji, a Trener AI kolory i literę karty Mekkio AI.

- **Dialogi:** klasa `.m-dialog` (323 px, padding 30, przyciski 55 px, główny pomarańcz, drugorzędny z obrysem, odstęp 12 px) dla instalacji, „Powtórzyć ostatni trening?”, importu kopii, „Plan dodany, ale tutaj”, „Twoja wiadomość do wysłania”, „Nie ma co zapisać”; przycisk „Usuń” w potwierdzeniach bez czerwieni (Figma 14).
- **Nowe ćwiczenie:** okno na `.m-sheet2` (pola 56 px / 16 px, segmenty `ai-seg` z `segGlide`, karta liczb, DODAJ na dolnym pasku); logika `saveNewExerciseV2` bez zmian.
- **Trener AI:** gradient, ramka i poświata jak `.plc--ai`, typografia z karty Mekkio AI (etykieta 11/600, tytuł fs-lg/200, opisy fs-xs/400).
- Build natywny 56.

### 4.82.2 · PATCH · 2026-10-22

**Zakres techniczny:** tło Historii przestaje „chwiać się” przy przewijaniu i odbiciu iOS. Przyczyna: Historia była jedynym głównym ekranem bez trybu `lock + scrollable`, więc przewijał się cały dokument, a z nim ruszała się też stała warstwa tła `.pg-bg`. Dodane `html.histv2-lock` / `histv2-scrollable` (jak `plansv2-*` i `dashboard-*`), włączane w `goRoute()`, a `histRefreshScrollV2()` po każdym renderze przyznaje przewijanie tylko wtedy, gdy treść się nie mieści (`scrollHeight`). Otwarte okno szczegółu nadal blokuje stronę pod spodem (`modal-lock`).

**Commity (1):**

- `(ten commit)` 2026-10-22 — Historia: tryb lock + scrollable (tło stoi, odbija się treść)

### 4.82.1 · PATCH · 2026-10-22

**Zakres techniczny:** angielskie tłumaczenie nowej Historii (4.82.0). Wszystkie teksty ekranu listy i szczegółu treningu idą przez `t()` z nowymi kluczami `hist*` w `T_EN` (etykiety, stany puste, „Usuń trening”, „Udostępnij kartę”), kafle i etykiety szczegółu używają istniejących kluczy `gymFin*`. Dzień tygodnia i data w szczególe: „Friday, October 16” (EN) zamiast „piątek, 16 października”, skróty dni w wierszach SU–SA, odmiana „workout/workouts”, „record/records”, „set/sets”. Sprawdzone w symulatorze po ustawieniu języka na English.

**Commity (1):**

- `(ten commit)` 2026-10-22 — Historia: tłumaczenie EN

### 4.82.0 · MINOR · 2026-10-22

**Zakres techniczny:** nowa Historia (układ A: kalendarz z listą treningów miesiąca). Pod kalendarzem karta podsumowania miesiąca (treningi, czas, objętość), pastylka liczby rekordów (`--m-amber`) i lista wierszy z pastylkami w kolorach kafli podsumowania treningu (czas `--m-plum-*`, ćwiczenia `--m-sky-*`, objętość `--m-red-wash`). Tap w dzień kalendarza filtruje listę (pastylka z ✕), dzisiejszy dzień ma kropkę zamiast automatycznego zaznaczenia. Szczegół treningu to osobny ekran wjeżdżający z prawej (`#histOpenV2`, nakładka, nie trasa w `goRoute`), w stylu ekranu gratulacji (klasy `gymfin-*`: karta rekordu, kafle Czas / Ćwiczenia / Kalorie / Objętość / Vs poprzedni) z listą ćwiczeń jak „Historia serii” w Postępach (serie w 3 kolumnach, odcienie przez `statsFShades`, MAX + puchar, gdy padł najcięższy ciężar ćwiczenia). Gest cofania od lewej krawędzi (WAAPI + `setTimeout`), bez podwójnego ruchu, cele dotyku 44 px. Stany puste: brak treningów w ogóle i pusty miesiąc ze skrótem do najbliższego. Usunięte: przesuwanie kart do usuwania i udostępniania na liście (akcje są w szczególe). Bez nowych pól w localStorage ani w bazie. Teksty tylko po polsku (EN do zrobienia); stary kod rozwijanych kart (`buildHistCardV2`, `histWorkoutCardInner`) zostaje nieużywany do wycięcia.

**Commity (1):**

- `(ten commit)` 2026-10-22 — Historia v2: lista miesiąca, szczegół treningu w stylu gratulacji, pastylki wg metryki

### 4.81.2 · PATCH · 2026-10-22

**Zakres techniczny:** słupki wykresów w Postępach (Treningi i czas w karuzeli, Kardio) mają zaokrąglone tylko górne rogi na 4 px we wszystkich zakresach (tydzień, miesiąc, rok, wszystko). Nowy token `--m-r-bar:4px` zamiast `--m-r-md`/`--m-r-sm` (12–16 px, które przy wąskich słupkach w zakresie Rok i Wszystko zaokrąglały górę do półkola, a niskie słupki do pigułek). Zerowe wartości to płaska, 4-pikselowa kreska.

**Commity (1):**

- `(ten commit)` 2026-10-22 — Postępy: słupki wykresów 4 px (token --m-r-bar)



### 4.81.1 · PATCH · 2026-10-22

**Zakres techniczny:** poprawka Postępów w PWA na iPhonie: przewijanie nie działało, gdy palec zaczynał w środku ekranu (działało na dole), a tło było zasłonięte własną nakładką gradientu. Przyczyna: w 4.81.0 korzeń `.statsv2-root` dostał `position:relative`, `isolation:isolate`, `min-height:100dvh` i pseudoelement `::before` z gradientem. Przywrócony prosty korzeń `.statsv2-root{background:transparent}`; tło rysuje, jak na Pulpicie i w Historii, stała warstwa `.pg-bg`. Gradient z Figmy 01 (od y=214) świadomie nie jest odtwarzany osobną nakładką.

**Commity (1):**

- `(ten commit)` 2026-10-22 — Postępy: przywrócony prosty korzeń ekranu, naprawa przewijania i tła w PWA



### 4.81.0 · MINOR · 2026-10-22

**Dla użytkownika (wpis „Co nowego”):**

> Postępy w nowym wydaniu: Siła, objętość i rekordy w karuzeli, rozkład mięśni, ćwiczenia bez postępu oraz osobne strony Wagi, Kardio i listy ćwiczeń. Ukryj sekcje, zmień kolejność, przypnij do pięciu ćwiczeń. Karta z postępami do udostępnienia.

**Zakres techniczny:** przebudowa ekranu Postępy (`stats-v2`) wg Figmy 657:19118 w etapach A–H: czyste obliczenia (`statsV2Window`, `statsV2PeriodStats`, `statsV2NewRecords`, `statsV2Stalled`, `statsV2WeeklyGoalHistory`, `statsV2StrengthSeries`, `statsV2MuscleDistribution`, `statsV2SessionsSeries`), przegląd, strony Waga/Wszystkie ćwiczenia/Kardio (route `stats-weight-v2`, `stats-ex-v2`, `stats-cardio-v2`), arkusze Dostosuj ekran i Przypnij ćwiczenia (nowe klucze localStorage `mekkio_stats_layout_v1`, `mekkio_stats_pins_v1`, bez synca), karta Udostępnij postępy, szczegół ćwiczenia, ruch wykresów (`.stg-*`), poprawki po audytach QA. Nowe tokeny: `--m-gap-card`, `--m-ring-rest`, `--m-switch-off`, `--m-ctl-edge`, `--m-glass-ctl-blur`, `--m-fs-stat`, `--m-fs-display-md`. Audyty: `docs/audyt-postepy-figma.md`, `docs/qa-postepy-v3-*.md`. Plan: `docs/plan-postepy-v3.md`.

**Commity (12, bez scaleń):**

- `4087490` 2026-10-22 — Postepy v3: korekta tekstow PL po przegladzie (Maksymalnie 5, Metryka wykresu, Porownanie zobaczysz)
- `625f614` 2026-10-22 — Postepy v3, etap H: poprawki po audytach QA (wiernosc, DS, regresja)
- `83b9843` 2026-10-22 — Postepy etap F: szczegol cwiczenia wg Figmy 06 (rekord, wykres z segmentem i chipami zakresu, historia serii, gwiazdka przypiecia)
- `3a7a977` 2026-10-22 — Postepy etap G: ruch wykresow (kometa po wylodowaniu karty, sparki, slupki, paski, count-up, fade przy zmianie okresu)
- `a6c496a` 2026-10-22 — Postepy etap D: arkusze Dostosuj ekran i Przypnij cwiczenia, uklad sekcji i przypiete rekordy (localStorage)
- `34e9d65` 2026-10-22 — Postepy etap E: arkusz Udostepnij postepy z karta PNG (tydzien/miesiac/rok), lokalnie, bez wagi
- `61b9a45` 2026-10-22 — Postepy v3: rozdzielenie klas CSS etapu C (stc-) od etapu B (stv2-), naprawa kolizji delt i kafli
- `2c6a228` 2026-10-22 — Postepy etap C: strony Waga, Wszystkie cwiczenia, Kardio (push/pop, szklo iOS, puste stany)
- `e692f67` 2026-10-22 — Postepy v3: pierscien tygodnia z oryginalnym rysowaniem (kometa, poswiata), bez nowego gradientu z Figmy
- `38ea7ce` 2026-10-22 — Postepy v3 etap B: poprawki po przegladzie (etykiety kafli na gorze, tlo wg Figmy, sortowanie rekordow, rozklad miesni, baner, podpisy osi w Ciele, dol strony)
- `4d6aa27` 2026-10-22 — Postepy v3 etap B: przeglad wg Figmy (pierscien + cel tygodniowy, okres, kafle z deltami, karuzela Sila/Objetosc/Treningi i czas, rekordy, bez postepu, rozklad miesni, cialo, kardio), stany pusty i 1-2 treningi
- `71bb842` 2026-10-22 — Postepy v3, etap A: czyste obliczenia statsV2 (okna, delty, rekordy, bez postepu, cel tygodniowy, sila, rozklad miesni, serie sesji)



### 4.80.1 · PATCH · 2026-10-21

- **Pulpit:** kafel Konsystencja wraca do pełnego granatowego tła (`.dash-card:not(.dash-cons)` w liście szkła z 4.80.0). Build natywny 53.

### 4.80.0 · MINOR · 2026-10-21

- **Szkło iOS na białych kaflach w całej apce:** jedna lista selektorów na końcu `<style>` i trzy tokeny w `:root` (`--m-glass-fill` 42% bieli, `--m-glass-blur` blur 22 px + saturate 190%, `--m-glass-edge` obrys 0,5 px + rozbłysk). Pulpit, Plany, Trening, Historia, Postępy, Profil, ustawienia. Okna (sheety) i paski bez zmian. Sprawdzone skanem computed style: żaden biały kafel na tych ekranach nie został bez szkła.

### 4.79.1 · PATCH · 2026-10-21

- **Dolne menu:** efekt szkła jak w iOS: tło 38% bieli, rozmycie 26 px, nasycenie 200%, cień z miękkim rozbłyskiem u góry. Obrys 1 px → 0,5 px (`::before` i wewnętrzne linie). Kafle pulpitu bez zmian (na jasnym tle szkła nie widać). Sprawdzone na symulatorze iPhone 17 i telefonie.

### 4.79.0 · MINOR · 2026-10-21

**Dla użytkownika (wpis „Co nowego”):**

> Ćwiczenia każdego dnia widzisz jako kafelki, sprzęt jako ikony, a dni treningowe na karcie w kolorze planu.

- **Szczegół planu wg Figmy 638:9253 (E8):** pastylka poziomu w odcieniu palety planu i pomarańczowa pastylka źródła, wszystkie ikony sprzętu zamiast „3 + N”, dni jako ciemne (treningowe, z kropką) i jasne (wolne) kółka, akordeon dni z siatką kafli ćwiczeń po 3 w rzędzie zamiast listy „serie × powtórzenia”; plan własny w głównym pomarańczu.

### 4.78.0 · MINOR · 2026-10-21

**Dla użytkownika (wpis „Co nowego”):**

> Pulpit i pozostałe ekrany mają teraz tło zależne od płci z Danych ciała, a onboarding własny, jaśniejszy wzór.
>
> Po wyborze celu zobaczysz ekran Plany z dużą kartą polecanego planu, dobranego do Twoich odpowiedzi.
>
> Lista ćwiczeń zawęża się od pierwszej litery, rozumie potoczne nazwy („martwy ciąg”, „wyciskanie leżąc”) i działa bez polskich znaków.

- **Tła:** `icons/backgrounds/bg_male|bg_female|bg_onboarding.webp` (z PNG od Macieja, 17–40 KB); `applyBgPhoto()` ustawia `--bg-photo` i kolory brzegów wg `bodyData.sex` (`f`/`m`, brak = wzór z onboardingu); `.pg-bg` bez nakładki 144° (poświata jest w obrazie); `.ob-bgl` = `bg_onboarding`; `sw.js` v31; `build-web.sh` pomija PNG-i źródłowe.
- **Onboarding:** po kroku „cel” `onbFinish` → `onbLeaveToPlans()` (ekran Plany, stan bez planu); `planOnbScore`/`plansV2OnbOrder` układają plany Mekkio pod odpowiedzi; duża karta „Polecany dla Ciebie” (`plansV2RecCardHtml`) na ekranie Plany i na Pulpicie bez planu; „Wybierz” zapisuje plan z generatora już dopasowany do odpowiedzi (`onbChoosePlan`). Przejściowy ekran `onbPickStart` nie jest wywoływany.
- **Edytor planu:** etykieta „WYBIERZ SPRZĘT”, podpowiedź nazwy „Fullbody”.
- **Wyszukiwarka ćwiczeń:** `exMatchesSearch` (1 litera = początek słowa, od 3 liter fragment też zapisany razem), polskie nazwy potoczne `EX_SEARCH_PL` (z `scripts/exercise-names-pl.json`), nowe aliasy, brak polskich znaków i słów łączących.
- Build natywny 51.

### 4.77.0 · MINOR · 2026-10-21

**Dla użytkownika (wpis „Co nowego”):**

> W ćwiczeniach z czasem możesz zacząć od nowa, wstrzymać i wznowić licznik, a prędkość, nachylenie i poziom zmieniasz w trakcie. „Zakończ” jest teraz pod spodem.

- **Kardio (Figma 620:18188 / 620:18588):** sterowanie zegarem ćwiczenia z czasem: „od nowa” z Cofnij, Start/Pauza, suwaki jako parametry na żywo (prędkość z segmentami, nachylenie, poziom), „Zakończ” pod spodem (commit `1d41315`).
- **EN:** do tej wersji dołączone zmiany 4.74.2 (angielskie napisy w Postępach, Historii i na Pulpicie; poniżej).

### 4.76.0 · MINOR · 2026-10-21

**Dla użytkownika (wpis „Co nowego”):**

> Karty planów mają kolory, rzędy przewijasz w bok, a każdy plan ma własny ekran ze szczegółami. Aktywny plan zmienisz jednym dotknięciem i w każdej chwili cofniesz. / Dni w edytorze zaznaczasz dotknięciem, trening skopiujesz na inne dni z menu „…”, a ćwiczenia znajdziesz wyszukiwarką.

**Redesign ekranów Plany (Figma 629:21262, edytor 630:21301), decyzje P12–P23 w `docs/plan-redesign-ekrany-v2.md`, etapy w `docs/plan-wdrozenie-plany-v2.md`:**

- **E1 dane:** `planFacts(plan)` (poziom, cel, sprzęt, dni, czas, źródło), plany Mekkio na stałe (`ensureBuiltinPlans`, migracja `restoreDeletedBuiltinPlansOnce`, usunięty zbiór `deletedBuiltinPlans`), usuwanie własnego planu z toastem „Cofnij” (naprawa podpisu chmury `forgetCloudPlanSig`), dialog tylko dla planu aktywnego.
- **E2–E3 ekran Plany:** hero aktywnego planu, poziome rzędy (scroll-snap) „Moje plany”, „Plany Mekkio”, „Mekkio AI”, stan bez aktywnego planu; usunięty swipe z kart.
- **E4 „Wszystkie plany”:** trasa `plans-all-v2`, segmenty, filtry Poziom/Cel/Dni/Sprzęt, kółko wyboru po lewej, stany puste.
- **P23:** zmiana planu aktywnego od razu, z toastem „Cofnij” (bez arkusza potwierdzenia).
- **E5 szczegół planu:** trasa `plan-detail-v2`, wspólny popover `mPopover`, menu „…” (Edytuj, Powiel, Udostępnij, Dostosuj, Usuń), „Cykl intensywności” T1–T4 z modelu aplikacji, nagłówek wg wzorca Profilu (E5c).
- **E5b / P22:** kolor karty = stały kolor planu z palety (`planColorCat`, `planTone`, tokeny `--m-cat-*`, `--plc-*`), poziom tylko w pastylce; karty 264 px z wierszem dni · ćwiczenia · czas (ikona `calendar-dots`).
- **E6:** okna Udostępnij plan, Importuj plan (stany błędu, pole 16 px, zasady okien z klawiaturą), Zaimportować plan?, Dostosuj plan na szkielecie `.m-sheet2`; przycisk „Edytuj” dla planu własnego.
- **E7 + C3 + E7b:** edytor planu na istniejącym mechanizmie: kółka dni (tap nigdy nie kasuje listy), menu „…” (Kopiuj na inne dni, Usuń trening), arkusz „Kopiuj na”, wyszukiwarka z polskimi aliasami, wspólny akordeon `renderExAccordion` w edytorze, oknie wyboru ćwiczenia i arkuszu zamiany ćwiczenia.
- **QA:** naprawiony `ReferenceError` w imporcie kopii zapasowej (`saveDeletedBuiltinPlans`), sync z chmurą nie powtarza animacji ekranów Plany, slide `plans-all-v2` → edytor, wciśnięcie kółek dni i ✓. Raporty: `docs/qa-statyczne-plany-v2.md`, `docs/qa-runtime-plany-v2.md`.
- **Tło i nagłówki:** Pulpit, Plany, GYM, Historia i Postępy mają to samo tło (surowe zdjęcie z Figmy z gradientem 144° .83; stare wyblakłe zdjęcie zostaje jako `dashboard-soft.webp` dla onboardingu, cache SW v30); Historia i Postępy mają nagłówek wg nowego standardu (`.profil-header`). Plan własny: zaznaczenia w pomarańczu.
- Wersja 4.75.0 (ćwiczenia czasowe, natywne kopiowanie karty) wymaga nowego builda natywnego (wtyczka Clipboard).

**Commity (31):** `864fa63`…`69b1594` (lista: `git log --oneline 9d63ab8..HEAD`).

### 4.75.0 · MINOR · 2026-10-20

- **Ćwiczenia czasowe:** ✓ albo ✕ w oknie ćwiczenia przy działającym liczniku zapisuje to, co już zostało zrobione (`tmCommitPending`, tryb `quiet` w `tmCommit`: bez odpoczynku i okna wyników kardio), zamiast po cichu wyrzucać wynik (bieżnia 10 min znikała z oknem).
- **Karta treningu (iOS natywny):** kopiowanie obrazka przez wtyczkę `@capacitor/clipboard` (WKWebView nie ma `navigator.clipboard`), zapis obrazu przez Filesystem + Share (`scSaveBlob`, `blobToDataUrl`). Wymaga nowego builda natywnego (`native/package.json`, `Package.swift`).
- **Toast:** `z-index` 9800 (nad oknem udostępniania 9700, które przykrywało toast).

### 4.74.2 · PATCH · 2026-10-20

- **Wersja angielska (EN):** usunięte polskie napisy na ekranach Postępy, Historia i Pulpit. Nagłówek POSTĘPY → PROGRESS (`data-i18n="stV2Title"`); kafle Kalorie / Masa ciała / Kardio / Dystans / Sesje (tytuły i podpisy) przez `t()`; zakres wykresu ćwiczenia „1r / Cały czas” → „1y / All time”; „N ĆWICZEŃ” w karcie Historii → „N EXERCISES” (`plExercisesWord` zna EN); „łączny czas” w treningu tylko na czas; skróty dni na Pulpicie (`DASH_DAY_ABBR_*`: „MON–TUE”, „Tue, 20 October”); etykieta „Na następny trening” w oknie Trenera AI. W EN liczby z kropką dziesiętną (`fmtKg`, `fmtNum1`) i separator tysięcy w „kg volume”; opisy kardio (poziom, piętra, skoki) po angielsku. Polski bez zmian. Sprawdzone renderem w headless Chrome (`mekkio_lang_v1='en'`): Pulpit, Trening, zapis serii, Gratulacje, Historia, Postępy + szczegóły ćwiczenia.

### 4.74.1 · PATCH · 2026-10-18

- **Okna:** boczny odstęp treści w szkielecie `.m-sheet2` z 16 na 20 px (token `--m-sheet-px`): treść, nagłówek, dolny pasek; okna Rekordy i Odznaki w Profilu przepięte na ten sam token. Dialogi 323 px i `#shareBox` bez zmian. Build natywny 48.

### 4.74.0 · MINOR · 2026-10-18

**Dla użytkownika (wpis „Co nowego”):**

> Kafel odznaki otwiera jej szczegóły, a kafel rekordu pokazuje kartę tego rekordu.

- **Pulpit:** kafel odznaki to przycisk (`dashCta('badge')` → `openBadgeDetail`), kafel rekordu otwiera `openRecordDetail` przez `dashOpenRecord()` (fallback: Postępy). `sw.js` cache v29 (grafiki odznak offline).

### 4.73.0 · MINOR · 2026-10-18

**Dla użytkownika (wpis „Co nowego”):**

> Zanim Trener AI przeanalizuje trening, dowiesz się, co wysyłamy i do kogo, i sam się na to zgadzasz. Zgodę możesz cofnąć w Profilu w każdej chwili.
>
> Wszystkie dziesięć odznak ma własną grafikę: od Chrztu Żelaza po Gryf Mocy.

**Szczegóły:** okno zgody `#aiConsentSheet` (Apple 5.1.2(i)); `callAI` bez zgody zwraca `no_consent`; zgoda w `fitlog_ai_consent_v1` (per konto, per urządzenie); karta Trenera AI na Dashboardzie prosi o zgodę; wiersz „Trener AI” w Profilu otwiera okno (włączony / wycofaj).

- **Grafiki odznak:** `icons/badges/<id>.webp` (512 px, tło usunięte z szachownicy wygenerowanej przez narzędzie), `BADGE_OWN_ICONS` ma wszystkie 10 id; okna szczegółu i „Nowa odznaka” bez szkła na pasku (brak odcięcia na srebrnym gradiencie). Build natywny 45 i 46 (46 = wspólny).

**Commity (0):** zostanie dopisany po commicie.

### 4.72.0 · MINOR · 2026-10-18

**Dla użytkownika (wpis „Co nowego”):**

> Po przewodniku dostajesz gotowy plan dobrany do Twoich dni i sprzętu. Możesz go od razu dostosować albo wybrać inny.
>
> Przeciągnięcie ekranu w dół lub w górę pokazuje to samo tło, bez szwu.
>
> Zaznaczenie w oknach z wyborem przesuwa się pod napisami, zamiast zapalać się w miejscu.

- **Gumka (bounce):** natywny `MekkioBridgeViewController` włącza `scrollView.bounces` (Capacitor domyślnie wyłącza), bez `alwaysBounceVertical`. Tło ekranów na stałej warstwie `.pg-bg` (Pulpit/Profil: zdjęcie + gradient, Stats/Historia/Plany: kolor panelu), token `--m-page-edge`.
- **Pigułka:** `segGlide()` (FLIP, transform) w oknach Cel treningowy i Opinia.
- **Onboarding, etap B:** wybór planu z generatora, zapis jako aktywny; rekomendacja 3 dni = Fullbody.
- Build natywny 44.

### 4.71.0 · MINOR · 2026-10-17

**Dla użytkownika (wpis „Co nowego”):**

> Zaczynasz od nowego, pełnoekranowego przewodnika: imię, płeć, wiek, waga, wzrost i cel. Zajmuje minutę i od razu dobiera sprzęt oraz plan.
>
> Filtr sprzętu ma teraz osobne ikony dla hantli i sztangi, a „Kalistenika” nazywa się „Bez sprzętu”.
>
> W Ustawieniach możesz wybrać Polski, English albo język telefonu.

- **Onboarding, etap A** (kroki imię, płeć, wiek, waga, wzrost, cel w `#onbFlow`, `onbAnswers`, podkład `#onbUnder` pod klawiaturą); stary `#onboardOverlay` usunięty. Krok wyboru planu i edytor planu: kolejne etapy.
- **Generator planów, kroki 1–3:** `EXERCISE_META` (151 ćwiczeń), nowy klucz sprzętu `sztanga` (23 ćwiczenia z `hantle`), filtr sprzętu z 7 chipami i ikonami 3D z Figmy (`icons/equip/`), etykieta „Bez sprzętu”, `planv2EquipSet()` (sprzęt jako zbiór, stary string `'hantle'` = `['hantle','sztanga']`). `customizationV2` nie jedzie do chmury (istniejący brak, do osobnej decyzji).
- **Język:** `mekkio_lang_v1` ('pl'|'en', brak = automatycznie), wiersz w Ustawieniach, zapis przeładowuje apkę; klucz lokalny.
- **Szkło** 70% bieli + rozmycie w oknie wyboru ćwiczeń (reguła w `CLAUDE.md`), okna z klawiaturą: zaokrąglone rogi, przyklejony nagłówek, tło `#4A4E56` także natywne, większy odstęp tytułu od góry.
- Odznaka „Pierwsza Krew” → „Rekordzista”. `sw.js`: cache v28 z ikonami sprzętu.

### 4.70.0 · MINOR · 2026-10-16

**Dla użytkownika (wpis „Co nowego”):**

> Odznaki są teraz na miesiące, nie na tygodnie: np. 100 treningów, 8 pełnych tygodni z planu z rzędu albo 1000 t podniesionej objętości. Zdobyte wcześniej mogą się przeliczyć. Po treningu zobaczysz też okno z nową odznaką.
>
> Okna Postępów, logowania, kalorii, przypomnienia i opinii mają nowy, spójny wygląd. W Postępach przycisk „Wszystkie” otwiera listę ćwiczeń z wyszukiwarką.

**Odznaki, wyższe progi (decyzja Macieja 2026-10-16, wzorzec Apple Fitness / Strava):** Chrzest Żelaza 5 treningów, Pierwsza Krew 3 rekordy ciężaru, Gryf Mocy 100 treningów, Pełny Etat 8 pełnych tygodni z planu z rzędu, Rakieta 8 tygodni wzrostu objętości, Nokaut Tygodnia = najlepszy tydzień w historii (min. 8 tygodni danych), Waga Ciężka 1,5× waga ciała, Ściana Chwały 100 rekordów, Człowiek orkiestra 15 ćwiczeń, Wagon Towarowy 1000 t. Odznaki liczone z historii, więc przeliczają się wstecz.

**Popupy v2, etapy 4–6 (karta: `docs/popupy-spec.md`):**

- **Etap 4:** Cel treningowy (`#aiPrefsSheet`), nowe okna Wybierz ćwiczenie (`#statsExPickSheet`) i Sortuj (`#statsExSortSheet`); „WSZYSTKIE” w Postępach otwiera okno, ikona listy tylko w szczególe ćwiczenia; kafle zostają.
- **Etap 5:** okno Nowa odznaka po treningu (`#newBadgeSheet`, różnica odznak przed/po zapisem, bez zapisu stanu), toast wyrównany do Figmy (12 px, 36 px wysokości), okno Język (`#langSheet`, bez wejścia: czeka na decyzję o zapamiętywaniu języka).
- **Etap 6:** Przypomnienie, Apple Zdrowie, Zaloguj się (linki „Nie pamiętam hasła” i „Załóż konto”), Nowe hasło, Opinia (martwy `#feedbackOverlay` zostaje), Spalone kalorie (`mkPad`, 0–3000), dialog „Nie zgub swoich treningów” w wariancie GYM.
- **EN:** nazwy i opisy odznak (`bdg_<id>_*`), toasty zdjęcia profilu, naprawiony `hydrateI18n()` (teksty z późniejszych bloków T_EN). Poza zakresem 34 klucze starszych ekranów bez EN.
- Do sprawdzenia na iPhonie: `input[type=time]` jako nakładka w Przypomnieniu, okno odznaki po prawdziwym treningu, przepływy Apple/Google.

**Commity:** wiele (etapy 4–6, progi odznak, EN); patrz `git log 789a404..HEAD`.

### 4.69.0 · MINOR · 2026-10-14

**Dla użytkownika (wpis „Co nowego”):**

> Dotknij odznaki albo rekordu w Profilu, a zobaczysz jego szczegóły: kiedy go zdobyłeś albo ile brakuje, i skrót do wykresu lub treningu. Okna z danymi ciała i imieniem mają nowy wygląd.

**Popupy v2, etap 3 (Figma POPUPS 06, 07, 08, 09, 10, 14; karta: `docs/popupy-spec.md`):**

- **Dane ciała** i **Imię i zdjęcie** w szkielecie `.m-sheet2` (klawiatura `mkPad` bez separatora; walidacje i kontrakty funkcji bez zmian).
- **Nowe okna:** szczegół odznaki (`#badgeDetailSheet`, jedna wartość postępu dla pierścienia, paska i tekstu) i szczegół rekordu (`#recordDetailSheet`: sam ciężar, przyrost, Prognoza maxa osobno, największa objętość; „Zobacz wykres” / „Zobacz trening”). Dotknięcie rekordu otwiera teraz okno, a nie od razu trening.
- **Dialog „Usuń konto”:** wariant `gym:true` wspólnego `mConfirm`, 323 px; przepływ usuwania bez zmian.
- Silnik rekordów: tylko odczytowe pole `volume` w `exerciseRecords`. Nowy token `--m-badge-sheen`. Bez nowych kluczy localStorage ani kolumn Supabase.
- Powrót: strzałka wstecz w Postępach i Historii po „Zobacz wykres/trening” wraca do Profilu (`profileDetailReturn`, tylko w pamięci, czyszczone przy wyjściu inną drogą). Dialog „Usuń konto” mówi też o danych na telefonie. Znane: nazwy odznak w oknie tylko PL.

**Commity (2):**

- `7ac9426` 2026-10-14 — Popupy v2 etap 3: Dane ciała i Imię i zdjęcie (oraz kod okien odznaki, rekordu, dialogu)
- `bbf53a2` 2026-10-14 — Popupy v2 etap 3: szczegół odznaki i rekordu, dialog Usuń konto, poprawki z testów

### 4.68.0 · MINOR · 2026-10-14

**Dla użytkownika (wpis „Co nowego”):**

> Wagę wpisujesz teraz na własnej klawiaturze Mekkio, z datą pomiaru i podpowiedzią, ile zmieniło się od ostatniego razu. Pomiar możesz poprawić albo usunąć, a „Cofnij” przywróci go po usunięciu. Wszystkie pomiary znajdziesz w Profilu, w sekcji Ciało.

**Popupy v2, etapy 1 i 2 (Figma POPUPS 564:11343, karta: `docs/popupy-spec.md`):**

- **Szkielet okna `.m-sheet2`** (włączany klasą, istniejące okna bez zmian): białe tło, 355 px, rogi 34, uchwyt 53×3,5, ✕ 40 pt, przycisk 55 px 32 px od dołu.
- **Klawiatura Mekkio `mkPad`** (przecinek PL / kropka EN, opcja bez separatora); klawiatura logowania serii w GYM (`lg-key`) bez zmian.
- **Toast:** pastylka, wariant z „Cofnij” (6 s) i wariant błędu `#CD1200`; zmiana wyglądu w całej apce, API `toast(msg)` bez zmian, nowe `toast(msg,{undo,error})`.
- **Okno wagi w 5 stanach:** dodaj, pierwszy pomiar, błąd (30–300 kg, ZAPISZ nieaktywny), edytuj z „Usuń pomiar” i „Cofnij”, podgląd pomiaru z Apple Zdrowie (tylko odczyt). Kontrakt `openWeightSheet`/`closeWeightSheet`/`saveWeightSheet` i ID `weightSheet`/`acctWeightV` bez zmian.
- **TYMCZASOWA lista „Pomiary wagi”** (Profil → Ciało → „WSZYSTKIE”) do czasu ekranu Waga w Postępach.
- **Sync:** `weight_log` scalany wpis po wpisie (bez zmian w kodzie sync); usunięcie nie wraca z chmury. Ryzyka: pierwsza synchronizacja urządzenia bez bazy może przywrócić usunięty wpis; usunięcie ręcznego pomiaru z dnia z odczytem Zdrowia wywoła ponowny import tego odczytu.
- **Nowe tokeny kolorów:** `--m-orange-soft` (#ff9b82), `--m-grab` (#ccc), `--m-black` (#000). Bez nowych kluczy localStorage ani kolumn Supabase.

**Commity (2):**

- `3703f3a` 2026-10-14 — Popupy v2, etap 1: szkielet arkusza .m-sheet2, klawiatura Mekkio mkPad, toast pastylka z COFNIJ i wariantem błędu
- `4508f1f` 2026-10-14 — Popupy v2, etap 2: okno wagi w szkielecie .m-sheet2 + TYMCZASOWA lista pomiarów z Profilu

### 4.67.0 · MINOR · 2026-10-14

**Dla użytkownika (wpis „Co nowego”):**

> Profil to teraz osobny ekran: najnowsze rekordy, odznaki, waga, dane ciała i ustawienia konta w jednym miejscu. Rekordy przejrzysz miesiąc po miesiącu, a wszystkie odznaki zobaczysz na jednej liście.

**Profil v2 (etapy K0–K6, wg Figmy 560:10329, karta: `docs/profil-spec.md`):**

- **Trasy:** `profile-v2` i `profile-settings-v2` (push/pop w `goRoute`, wejście z awatara na pięciu ekranach, powrót na ekran źródłowy przez `profileReturnRoute` w pamięci), menu dolne ukryte. Gestu od lewej krawędzi nie ma, tylko strzałka.
- **Ekran Profil:** tożsamość, karta logowania, statystyki, 3 ostatnie rekordy, Odznaki (3 ostatnie zdobyte + 2 najbliższe), Ciało, Cele i trener, Połączenia (natywnie), stan nowego gościa. Tylko odczyt, zero nowych pól i kluczy localStorage.
- **Arkusze:** Rekordy (Miesiące / Ćwiczenia, karuzela miesięcy ze swipe, tap otwiera trening w Historii) i Odznaki (siatka kart), oba na `.m-sheet` + `mSheetDrag`.
- **Silnik odznak wspólny** z dashboardem (`dashBadgesCore`, `badgesModel`, `dashWithCleanData`); hash `dashboardModel` identyczny przed i po. Rekordy wyłącznie przez silnik rekordów z 4.66.0.
- **Ustawienia:** osobny podekran (dźwięki, dane i kopia, konto, polityka prywatności, usuń konto, wyloguj bez dialogu z toastem). Bez wierszy „Język”, „Jednostki” i MEKKIO+.
- **Stary panel konta usunięty** (`#accountOverlay`, `closeAccountPanel`); `openAccountPanel()` otwiera Profil, kontrakt `acctSheetOpen`/`openWeightSheet` i ID `acct*` bez zmian. Przywrócony komunikat „Trener AI… To nie porada medyczna” pod sekcją Cele i trener.
- **Awatar:** jedna wysokość nagłówka `max(14px, inset−8)` na Planach, Edytorze, Historii i Postępach (jak Dashboard i GYM).
- **Sync z chmurą** na bieżącym ekranie nie odgrywa ponownie wejścia Profilu i Ustawień ani nie skacze scrollem.
- Odchylenia od Figmy (rekord bez „× powt.”, 10 → 11 px, kolory przez tokeny, tytuły arkuszy 20 px) opisane w karcie specyfikacji. Do sprawdzenia na iPhonie: gesty push/pop i swipe, logowanie SIWA/Google, usuwanie konta, HealthKit i powiadomienia.

**Commity (10):**

- `18ab32e` 2026-10-14 — Profil K6E: audyt końcowy (11 px, 44 pt, tokeny ruchu, kontrasty, ID, martwy kod)
- `7d44de3` 2026-10-14 — Profil K6D: copy po przeglądzie, klucze EN
- `f968252` 2026-10-14 — Profil K6B/C: brak ponownego wejścia przy syncu, komunikat Trenera AI
- `9eeea1b` 2026-10-14 — Profil K6A: jedna wysokość awatara w nagłówkach
- `5abd68d` 2026-10-14 — Profil K5b: usunięcie dawnego panelu konta
- `5b4be08` 2026-10-14 — Profil K5a: Ustawienia, sekcje Profilu, przepięcia
- `6285b08` 2026-10-14 — Profil K4: arkusz Rekordy
- `b9a583b` 2026-10-14 — Profil K3: wspólny silnik odznak, arkusz Odznaki
- `b26c179` 2026-10-14 — Profil K2: ekran Profil (zalogowany i nowy gość)
- `86d1c15` 2026-10-14 — Profil K0+K1: zrzuty przed, trasa i szkielet

### 4.66.0 · MINOR · 2026-10-14

**Dla użytkownika (wpis „Co nowego”):**

> Rekord oznacza teraz zawsze najcięższy ciężar, jaki udało Ci się podnieść. Prognoza maxa to osobna liczba i tylko prognoza. Dziennik nazywa się teraz Historia.

**Fundament pod nowe ekrany (etapy F1, F3 i poprawki F4):**

- **Jeden silnik rekordów** (`exerciseRecords`, `workoutRecordsFor`, `recordTimeline`, `projectedMax`) zamiast czterech osobnych implementacji. Rekord = najcięższy faktycznie podniesiony ciężar (ćwiczenia z masą ciała: najwięcej powtórzeń, czasowe: najdłuższy czas), pokazywany sam ciężar bez serii („22 kg”; powtórzenia zostają w danych); osobno rekord objętości całego treningu. Osobno rekord objętości ćwiczenia w treningu (plakietki CIĘŻAR / SERIA / OBJĘTOŚĆ w historii serii ćwiczenia; SIŁA, czyli szacowany max, nie jest rekordem i nie ma plakietki; nie liczy się do odznak). Remis i pierwsze wykonanie nie są rekordem, seria „ciężar × 0 powtórzeń” się nie liczy. Używają go dashboard, Historia, Postępy, Gratulacje, karta udostępniania i odznaki. Przetestowany na 650 losowych historiach względem niezależnej implementacji (0 rozbieżności).
- **Nazwy:** „SZACOWANY MAX” → „PROGNOZA MAXA” (EN „PROJECTED MAX”), ekran „DZIENNIK” → „HISTORIA” (EN „HISTORY”). Prognoza maxa (e1RM) zawsze jako prognoza, osobny wiersz w Postępach.
- **Odznaki:** reguły na nowym silniku. Zmieniają się tylko „Ściana Chwały” i „Człowiek orkiestra” u osób, które zbierały „rekordy” samą objętością; u łączących progres ciężaru i objętości data „Ściany Chwały” przesuwa się później. Zestawienie: `docs/f1-zestawienie-odznak.md`.
- **Odporność:** Historia i Postępy czyszczą dane (zła data, `null`, uszkodzone serie) i mają stan błędu z przyciskiem „Spróbuj ponownie” (`role="alert"`); dashboard używa tego samego czyszczenia. Zapis treningów w trakcie renderu na kopii jest odkładany, nie gubiony.
- **Nowe pola danych (F3):** przy treningu `startDate` (dzień startu) i `planId` (plan aktywny w chwili zapisu), przy planie `meta` (źródło, cel, poziom, sprzęt, opis); kod udostępnienia planu rozszerzony wstecznie zgodnie (opcjonalne `m`). Stare treningi i plany działają jak dotąd. Kalendarz Historii i seria tygodniowa liczą plan tygodnia z `planId` treningów, więc zmiana planu nie przepisuje przeszłości; tygodnie bez znanego planu są neutralne (bez „opuszczone”). Jedna funkcja odczytu planu `planExercisesFor(plan, iso)`.
- **Migracja bazy (do uruchomienia ręcznie w Supabase):** `supabase/migrations/20261013_workouts_plan_meta.sql` (`workouts.start_date`, `workouts.plan_id`, `plans.meta`), instrukcja w `docs/f3-migracja.md`. Do czasu migracji klient zapisuje lokalnie i wysyła bez nowych pól, bez błędów.
- Reguła trenera przy rekordzie neutralna dla ciężaru, czasu i powtórzeń; walidacja `startDate` przy imporcie kopii; usunięty martwy kod i osierocone klucze tłumaczeń.
- Pozostawione świadomie: karta udostępniania bez „× powt.”, nazwy ćwiczeń rozróżniają wielkość liter, GYM bez straży na uszkodzone dane (zachowanie sprzed zmian).

**Commity (z wersji 4.65.0):** zobacz `git log 553fdf6..` (etapy F1, F3, F4).

### 4.65.0 · MINOR · 2026-10-13

**Dla użytkownika:** 14 nowych ćwiczeń z gumą oporową z ikonami (męskimi i żeńskimi) i opisami „Jak ćwiczyć” PL/EN (wpis „Co nowego” do napisania osobno).

- **Nowe ćwiczenia (14, sprzęt `gumy`):** Band Chest Press, Band Chest Fly, Band Row, Band Pulldown, Band Shoulder Press, Band Lateral Raise, Band Biceps Curl, Band Triceps Pushdown, Band Overhead Triceps Extension, Band Squat, Band Romanian Deadlift, Band Glute Bridge, Band Pallof Press, Band Woodchopper. Wpisane w `GYM_PLAN_EXTRA_V2` (`day:'E'`), więc jak dotąd nie trafiają do automatycznie generowanych planów; wszystkie 3 × 10–20 powtórzeń (Pallof Press i Woodchopper na stronę), przerwy 45–60 s.
- **Ikony:** 14 męskich PNG 360×360 w `icons/exercises/` i 14 żeńskich w `icons/exercises/female/` (z paczek `mekkio_ikony_paczka_15_gumy_360.zip` i `mekkio_ikony_gumy_zenskie_360.zip`; z żeńskich usunięty przyrostek `_female`, bo mechanizm 4.57.0 wybiera ten sam slug w osobnym folderze). Slugi w `EXERCISE_ICON_PNG_SLUGS` i `EXERCISE_ICON_PNG_SLUGS_F`, `ICON_VER` 7 → 8. Stare ćwiczenia z gumą (np. `band_pull_apart`) bez zmian.
- **Opisy „Jak ćwiczyć”:** 14 wpisów w `EXERCISE_HOWTO` i `EXERCISE_HOWTO_EN` (po 198 kluczy, identyczny zestaw).
- Plany, w tym „Dom: hantle i gumy”, bez zmian.

**Commity:** wpis dopisany w commicie tej zmiany.


### 4.64.0 · MINOR · 2026-10-13

**Dla użytkownika (wpis „Co nowego”):**

> Ekran główny przewija się i pokazuje więcej: plan na dziś, tydzień na tle poprzedniego, rekord, odznakę, serię tygodni, ostatni trening i wskazówkę trenera. W dni wolne podpowiada, jak potrenować po swojemu.

- **Dashboard v2.1 według Figmy 542:12608 (8 stanów):** dzień treningowy, trening w toku, trening zrobiony, dzień wolny (wariant „Dziś / Jutro”), początek tygodnia, plan gotowy bez treningów, brak planu (nowy) i brak planu z historią. Ekran przewija się swobodnie; usunięte `fitDashboardToScreen` i klasa `dash-compact`, scroll-lock wg wzorca z CLAUDE.md (`dashboard-lock` + `dashboard-scrollable`).
- **Warstwa danych:** czysta funkcja `dashboardModel(now)` (wrapper z filtrem złych dat + `dashboardModelCore`), `isPremium()` (jedyny szew bramki płatnej, dziś `true`; bramkuje też samo wywołanie AI), `recommendedPlanFor(profile)` (stały Fullbody 3x do czasu onboardingu). Delty tygodnia do ostatniego zakończonego dnia, seria tygodniowa wobec planu, bez nowych kluczy localStorage ani pól w chmurze.
- **Karty:** Ten / Zeszły tydzień + Rekord + Odznaka, Konsystencja (heatmapa 3 mies. + seria), Ostatni trening (+ „Powtórz ten trening”), Trener AI w jednej karcie (linijka z reguł dla wszystkich, warstwa AI za `isPremium()`), Plan tygodnia, Waga i Kalorie (delty neutralne, osie ze skrótami miesięcy).
- **Odznaki:** prosty silnik z 10 odznak liczonych z historii: Chrzest Żelaza, Pełny Etat, Pierwsza Krew, Ściana Chwały, Nokaut Tygodnia, Wagon Towarowy, Waga Ciężka, Rakieta, Człowiek orkiestra, Gryf Mocy (= 10 zapisanych treningów, reguła robocza). Każda nazwa mieści się w 2 liniach kafelka. „Wagon Towarowy” wymaga 100 t łącznej objętości (próg 1000 kg był osiągany już w pierwszym treningu). Jedna grafika (`icons/badges/medal-barbell.svg`) do czasu etapu Profil.
- **Avatar konta** na dashboardzie na tej samej wysokości co X i ✓ w GYM (`max(14px, safe-area − 8px)`, było `16px + safe-area`, czyli ok. 24 pt niżej na iPhonie 17). Plany, Historia i Statystyki nadal mają `16px + safe-area`.
- **Tło nagłówka:** `icons/backgrounds/dashboard.webp` (39 KB); `sw.js` v27 (nowe pliki w cache).
- **Tokeny:** `--m-page-top/-bot`, `--m-glass`, `--m-white`, `--m-navy-tile`, `--m-red-wash`, `--m-on-dark-1/-2/-3`, `--m-ai-fill-from/-mid/-to`, `--m-ai-inset/-inset-2`.
- **Znany wyjątek kontrastu (decyzja według Figmy):** białe i jasne teksty na pomarańczu `#FF3300` mają 2,7–3,7:1 („Powtórz ten trening”, „Kontynuuj”, eyebrow i staty hero, pill „Plan”, badge zakresu dni).
- **Czeka na test na iPhonie (PWA):** rubber-band i `100dvh`, `:active` na dotyku, `mask-image` i `color-mix` w Safari. Karty planów w stanie 7 bez tekstur z Figmy (świadomie, płaskie kolory).

**Commity (16):**

- `99e6146` 2026-10-13 — Dashboard v2.1: copy po przeglądzie /człowiek (opisy odznak w formie bezosobowej, Dokończ!)
- `4f14278` 2026-10-13 — faza 4: poprawki po QA (bramka isPremium dla AI, model odporny na złe dane, scroll i modal-lock, ruch dziecka po rodzicu, wierność wg Figmy, tokeny, tłumaczenia EN)
- `b7f3e80`, `2f85ace`, `35f5549` 2026-10-13 — faza 4 (WIP)
- `1d782a9` 2026-10-13 — faza 3: karty pod hero, Trener AI w jednej karcie, tokeny
- `13aea9a`, `0486223`, `c396f89`, `f093bf5` 2026-10-13 — faza 3: korekty wg Figmy
- `eced429` 2026-10-13 — faza 3B–G: karty pod hero, odznaka Gryf Mocy
- `7b571cb` 2026-10-13 — faza 3A: dashPlanShortName, tło nagłówka, tokeny
- `a1e33c9` 2026-10-12 — faza 2: powłoka ekranu + hero w 7 stanach, swobodny scroll
- `e9b2557` 2026-10-12 — merge main (4.63.5) do gałęzi dashboardu
- `cae9ae0` 2026-10-12 — faza 1: `dashboardModel()`, `isPremium()`, `recommendedPlanFor()`

### 4.63.5 · PATCH · 2026-10-12

- **Paleta Mekkio: tokeny i bezdyskusyjne scalenia** (audyt `docs/audyt-kolorow.md`, Figma „Mekkio / Colors”). Do `:root` doszła pełna paleta (`--m-orange-ink/-tint/-tint-2`, `--m-navy-tint/-ink`, `--m-sky-ink/-tint`, `--m-mint/-ink/-tint`, `--m-plum/-ink/-tint`, `--m-amber/-2/-tint`, `--m-line`, `--m-border`, `--m-muted-text`, `--m-danger`, `--m-ai-from/-to`) oraz stałe kolory metryk `--m-metric-*` (volume, sets, reps, exercises, time, kcal).
- **Scalone literały:** `#C00`, `#F00`, `#E5484D` → `#CD1200` (błąd); `#2C3FAE` → `#2642A4`; `#FF7458`, `#FF8843` → `#FF6343`; `#FFB608`, `#F5B942`, `#FFC542` → `#FFBB00`; `#A4BDFF` → `#B7C0E1`, `#0E267B` → `#0D1637`; `#869EDC` → `#708FE1`; `#3ECF8E` → `#2CDA9D`. Gradient ramki Trenera AI korzysta z `--m-ai-from/-to`.
- **Czas treningu = śliwka** także w liczniku na ekranie Trening i w pastylce czasu arkuszy.
- **Świadomie bez zmian (czekają na decyzje):** `#2C2727` (36×), `#5B5555`, stary `--orange` `#F15A23`, ciepłe szare tła GYM, fiolet karty AI w GYM, jasne granaty, `#FBECE3`, rampy gradientów Statystyk, Przerwa (nadal pomarańcz).

**Commity (1):**

- `82b3c21` 2026-10-12 — 4.63.5: paleta: tokeny i scalenie literalow

### 4.63.4 · PATCH · 2026-10-12

- **Ekran Gratulacje: stałe kolory metryk** (Figma 528:7547). Czas `#8E0045` (śliwka, dawniej mięta), Kalorie `#FFBB00` z ciemnym tekstem (dawniej granat), Objętość `#CD1200` (dawniej pomarańcz akcentu), „Vs poprzedni” grafit `#343941` (dawniej śliwka), Ćwiczenia bez zmian `#5DA9E9`. Nowe tokeny `--m-metric-time/-kcal/-volume` i `--m-muted-text` w `:root`; klasy kafli zmienione na semantyczne (`--time`, `--kcal`, `--volume`, `--vs`). Reszta aplikacji jeszcze nie przepięta na kolory metryk.

**Commity (1):**

- `04bc4ec` 2026-10-12 — 4.63.4: Gratulacje: stale kolory metryk

### 4.63.3 · PATCH · 2026-10-12

**Dla użytkownika:** na karcie startowej ćwiczenia prognoza ciężaru nazywa się „Szacowany max” (z podpisem, z jakiego zestawu wynika), a „Powtórzenia” mają czytelniejszy zielony kolor.

- **Szacowany max zamiast „Rekord e1RM”** w karcie startowej ćwiczenia: etykieta „SZACOWANY MAX” (EN: „ESTIMATED MAX”) i podpis z prawdziwym zestawem, z którego wynika prognoza, np. „z 140 kg × 12”. Statystyki i Gratulacje bez zmian (tam rekord to realny zestaw).
- **Kolor „Powtórzeń” zielony** `--m-reps: #1f996e` (kontrast na bieli 3,6:1; dawny błękit `#5da9e9` miał 2,5:1) w karcie Serie/Powt./Przerwa i pastylce powtórzeń na ekranie Trening. `--m-sky` zostaje tylko dla kafla „Ćwiczenia” na Gratulacjach.

**Commity (1):**

- `eb2366f` 2026-10-12 — 4.63.3: szacowany max zamiast rekordu e1RM, zielony kolor powtorzen

### 4.63.2 · PATCH · 2026-10-11

**Dla użytkownika:** drobne poprawki wyglądu karty ćwiczenia i arkuszy rozgrzewki i rozciągania.

- **Przycisk notatki** (ikona obok nazwy ćwiczenia) w standardowym rozmiarze okrągłego przycisku ikony: 40×40 px z ikoną 20 px (było 28 i 15), kropka „jest notatka” 10 px.
- **Pastylki w arkuszu rozgrzewki i rozciągania** w kolorach jak przy ćwiczeniach: liczba ćwiczeń granatowa (jak Serie), czas pomarańczowy (jak Przerwa, nowa klasa `.lg-chip.c-time`); kolejność jak przy ćwiczeniu (najpierw liczba, potem czas).
- **Arkusze „Rozgrzewka” i „Rozciąganie”:** przycisk START 32 px od dolnej krawędzi arkusza (jak w „Udostępnij” i przeglądzie ćwiczenia); padding arkusza 0, 32 px na dole przewijanej treści, więc arkusz jest niższy (zmierzone dla obu widoków: lista i bieg).
- **Karta startowa ćwiczenia: Serie / Powtórzenia / Przerwa** w jednej białej karcie z trzema kolumnami (ramka `#f1d7cb` 0,91 px jak „Rekord” na Gratulacjach, cienkie przegrody). Etykieta grafitowa z małą kolorową ikoną, duża cyfra w kolorze pastylek (granat, błękit, pomarańcz), jednostka „s” mała. Trzy równe kolumny (`repeat(3, minmax(0, 1fr))`), karta niższa (76 px zamiast 86); cyfry 26 px, 24 px poniżej 390 pt, 21 px poniżej 366 pt, „90-120s” mieści się na 393 i 375 pt. Karta wchodzi jako jeden kafel (`m-rise-tile`). Etykieta „Powt.” zamiast „Powtórzenia”.

- **iOS:** Build 38 (4.63.2), archiwum zbudowane i wysłane na TestFlight 2026-10-11. `version.json` zostaje na 22 do końca przetwarzania buildu w TestFlight.

**Commity (9):**

- `fbf15d5` 2026-10-10 — 4.63.1: przycisk notatki w standardowym rozmiarze 40 px
- `bbd9c57` 2026-10-10 — 4.63.1: pastylki w rozgrzewce i rozciaganiu w kolorach jak przy cwiczeniach
- `c88be75` 2026-10-10 — 4.63.1: pasek Rozgrzewka/Rozciaganie: przezroczyste ikony, 2 px wiekszy odstep
- `847706c` 2026-10-10 — 4.63.1: nowy projekt banerow Rozgrzewka/Rozciaganie (nazwa light, pastylki, ikony osobno)
- `ee5a364` 2026-10-10 — 4.63.1: banery Rozgrzewka/Rozciaganie: tytul, 3 ikony w odstepie 14 px, pastylki
- `0b57321` 2026-10-10 — 4.63.1: banery z powrotem w pierwotnym wygladzie (pastylki w arkuszu zostaja)
- `98736de` 2026-10-10 — 4.63.1: arkusze Rozgrzewka/Rozciaganie: START 32 px od dolu, nizszy arkusz
- `d7e4283` 2026-10-10 — 4.63.1: karta startowa cwiczenia: Serie/Powtorzenia/Przerwa w jednej bialej karcie
- `3d5559e` 2026-10-11 — 4.63.1: karta Serie/Powt./Przerwa: rowny podzial na trzy kolumny

### 4.63.1 · PATCH · 2026-10-10

**Dla użytkownika:** poprawki po teście 4.63.0 na iPhonie: odstęp przycisków od dołu (32 px), większy podgląd karty do udostępnienia, nowe przyciski w oknie „Przerwać trening?”.

- **Arkusz „Udostępnij”:** dolne przyciski mają 32 px do dolnej krawędzi arkusza (wartość wybrana na telefonie, odsuwa je od zaokrąglonych rogów ekranu; wcześniej ok. 90 pt: 28 px, safe-area, padding arkusza i pusty wiersz statusu). Podgląd karty nie ma już limitu 208×371 z Figmy i zajmuje całe wolne miejsce (np. 292×519 na 440 pt). Miniatury teł mniejsze (34×54 zamiast 40×64, niższe wiersze), żeby zyskać miejsce u góry.
- **Przegląd ćwiczenia:** przycisk START 32 px od dołu arkusza, tak samo jak przyciski w arkuszu udostępniania.
- **Animacje (feeling iOS) w nowych ekranach:** arkusz „Udostępnij”: zawartość wchodzi po kolei (`m-rise`, krok 60 ms), pomarańczowe zaznaczenie przełącznika formatu przesuwa się do wybranego segmentu (FLIP: przesunięcie + `scaleX`), nowa karta w podglądzie wchodzi płynnie (fade 0,45 → 1) po zmianie formatu, tła lub koloru. Okno potwierdzenia: wejście fade + skala 0,96 → 1 z 8 px przesunięcia (`--m-dur-in`), wyjście fade (`--m-dur-exit`); pod `prefers-reduced-motion` zostają same fade'y.
- **Karta startowa ćwiczenia (bento):** kafle (Serie, Powtórzenia, Przerwa, wskazówka lub Trener AI, Ostatnio, Rekord) wchodzą jako duże kafle (`m-rise-tile`, 18 px, `--m-dur-tile`), co 60 ms jeden po drugim, z 120 ms zwłoki po starcie arkusza; liczby (cel na dziś, ostatni wynik, rekord e1RM) liczą się od 0 do wartości (700 ms, easing wyjścia; timer zapasowy ustawia wartości, gdy apka jest w tle), a linia trendu rekordu rysuje się od lewej (`--m-dur-draw`). Przy `prefers-reduced-motion` zostają gotowe liczby i sam fade.
- **Haptyka w „Udostępnij”:** lekkie stuknięcie przy zmianie formatu, koloru, tła (dotyk) i układu karty (po zatrzymaniu się na innym), „tyknięcie” selekcji dla każdego zdjęcia mijającego środek podczas przewijania slidera (`haptic('tick')`, bez dźwięku linijki), sukces po zapisie i skopiowaniu, ostrzeżenie przy błędzie, lekkie stuknięcie na przycisku udostępniania na Gratulacjach.
- **Notatka na karcie startowej:** brzoskwiniowe tło `#ffe6dc`, etykieta `#cd1200`, tekst `#5a1a0c`, mniejszy padding (12/16, odstęp 8), żeby nie była drugą ciemną kartą obok wskazówki treningowej. Po START elementy strony Trening wchodzą po kolei (`m-rise`, 140 ms zwłoki, gdy strona wsuwa się pod palec), a gwiazdka Trenera AI robi jeden delikatny „pulsik” (skala 1,28 i 14°, `--m-dur-pop`) po wejściu karty.
- **Pastylki na ekranie Trening** (serie, powtórzenia, przerwa) w kolorach kafli z karty startowej, żeby użytkownik uczył się, co jest czym: Serie granatowe (`--m-plan-hard`), Powtórzenia błękitne (nowy token `--m-sky: #5da9e9`, używany też na kaflu karty startowej i na ekranie Gratulacje), Przerwa pomarańczowa (jak dotąd); biały tekst i ikony.
- **Okno potwierdzenia** (`gymConfirmV2`: „Przerwać trening?”, „Zakończyć trening?” i pozostałe) wg Figmy 519:23635: karta 323 px, padding 30, 12 px promienia i cień, tytuł 20/400 wersalikami (`letter-spacing .04em`), tekst 12 px, 41 px odstępu do przycisków. Przyciski 55 px, 14/500, `letter-spacing .12em`, wersaliki: potwierdzenie pomarańczowe, „Wróć” z pomarańczową obwódką, 14 px między nimi, jeden pod drugim.

- **iOS:** Build 37 (4.63.1), archiwum zbudowane i wysłane na TestFlight 2026-10-10; obejmuje poprawki z tego wpisu. `version.json` zostaje na 22 do końca przetwarzania buildu w TestFlight.

**Commity (1):**

- (hash dopisać przy następnej wersji) 2026-10-10 — 4.63.1: poprawki po teście na iPhonie

### 4.63.0 · MINOR · 2026-10-10

**Dla użytkownika (wpis „Co nowego”):**

> Karta treningu ma teraz trzy układy i trzy formaty: Stories, 4:5 i 1:1. Wybierz tło (przezroczyste albo zdjęcie) i kolor tekstu. Udostępnisz ją, zapiszesz albo skopiujesz, także prosto z ekranu Gratulacje.

- **Arkusz „Udostępnij”** (Figma 514:23219): dolny arkusz `#shareOverlay` (`openShareSheet(id)`, `closeShareSheet`, `mSheetDrag`): przełącznik formatu, karuzela układów (Klasyczny, Rekord, Rząd; Rekord tylko gdy był rekord) ze swipe'em jak w Stats, rząd TŁO (slider ze snapem: przezroczyste + 5 zdjęć hero + 5 z siłowni; wybiera kafelek na środku, tap centruje), rząd TEKST (biały, pomarańczowy, grafitowy; tylko przy tle przezroczystym, bo na każdym zdjęciu dozwolony jest sam biały, więc rząd jest wtedy ukryty). Rząd znika i wraca płynnie (fade + przesunięcie 10 px, `--m-dur-fade` / `--m-dur-in`, wejście z 60 ms opóźnienia), a karta w podglądzie płynnie dopasowuje rozmiar do zwolnionego miejsca (FLIP: skala `transform`); przy `prefers-reduced-motion` tylko fade, przyciski Zapisz / Udostępnij / Kopiuj. Wybór pamięta `localStorage` (`mekkio_share_state_v1`: format, układ, tło, kolor).
- **Renderer:** `renderWorkoutCard(canvas, w, state)` rysuje i podgląd, i eksport 1080 px. Stan domyślny (9:16, Klasyczny, przezroczyste, biały) daje **ten sam PNG co przed zmianą, poza logo** (porównanie pikseli: różni się tylko napis „Mekkio” na dole). Układy Rekord (Figma 4:5) i Rząd (Figma 1:1) rysowane wg zmierzonych współrzędnych eksportu Figmy; pozostałe sześć kombinacji układ × format wyprowadzone z trzech zaprojektowanych (Rekord: logo u góry po lewej, blok na dole po lewej, w 9:16 300 px nad dołem; Rząd i Klasyczny wyśrodkowane, Klasyczny skalowany w dół, gdy się nie mieści). Przy 0 kg w miejscu objętości są serie.
- **Logo na kartach:** aktualny wordmark „Mekkio” z połączonym „kk” (Figma, 236×58; te same ścieżki co logo na ekranie ładowania, `SC_WORDMARK_D`). Wcześniej karta rysowała starszą wersję napisu (`SC_LOGO_D`, usunięta). W domyślnym PNG zmienił się przez to tylko napis na dole (wiersze 1697–1748); reszta bez różnic w pikselach.
- **Wspólny rekord:** `workoutRecord(w)` (priorytet: ciężar, objętość, powtórzenia, czas) zasila teraz i ekran Gratulacje (`gymFinRecordFrom`), i kartę. Zniknęły rozbieżności między nimi.
- **Tła:** `SHARE_BG_IMAGES` (`icons/share/hero-1..5.jpg` i `gym-1..5.jpg`, 1080×1920, ok. 230–250 KB; oryginały PNG w `assets-src/share-originals/`, poza repo). Przyciemnienie 16% i tylko biały tekst: pomiar kontrastu ≥ 4,5:1 pod tekstem (≥ 92% pikseli) daje biały od przyciemnienia 0,16; pomarańczowy i grafitowy nie przechodzą na żadnym zdjęciu. Zdjęcia z siłowni `gym-1..5.jpg` (te same wymiary i limit rozmiaru; `gym-1` jaśniejsze, więc przyciemnienie 20%): białe od przyciemnienia 0,10–0,35 zależnie od zdjęcia (`gym-4` najjaśniejsze, 35%); pomarańczowy wymagałby 65%+ i nie przechodzi na żadnym, grafitowy nigdy. Oryginały w `assets-src/share-originals/` (też dwa pliki, które nie weszły do puli).
- **Wejścia:** przycisk udostępniania na ekranie Gratulacje (po rekordzie arkusz otwiera się na układzie Rekord) i `shareHistCard('workout', id)` w Historii. Usunięta `shareWorkoutById`.
- **Service worker:** cache v26, zdjęcia hero i gym w `URLS_TO_CACHE` (działają offline od pierwszego uruchomienia). `native/www` powstaje z `scripts/build-web.sh`, który kopiuje cały `icons/`, więc nic więcej do synchronizacji.

- **iOS:** Build 36 (4.63.0), archiwum zbudowane i wysłane na TestFlight 2026-10-10; obejmuje 4.61.0, 4.62.0 i 4.63.0 (popup logowania serii w 3 stronach, nowy ekran Gratulacje, udostępnianie). `version.json` zostaje na 22 do końca przetwarzania buildu w TestFlight.

**Commity (1):**

- (hash dopisać przy następnej wersji) 2026-10-10 — 4.63.0: udostępnianie treningu (arkusz, układy, tła, kolory)

### 4.62.0 · MINOR · 2026-10-09

**Dla użytkownika (wpis „Co nowego”):**

> Po zapisaniu treningu zobaczysz nowy ekran Gratulacje: rekord w dużym kadrze, kafle z czasem, kaloriami i objętością oraz porównanie z poprzednim treningiem. Nagłówek i hasło zmieniają się w zależności od tego, jak poszło.

- **Układ z Figmy (505:19279):** zdjęcie z `icons/backgrounds/gym.jpg` wyblakłe do bieli i przechodzące w brzoskwinię, kicker „GRATULACJE”, hasło „Karnet na siłowni należy Ci się dożywotnio.”, szklana karta „Nowy rekord” z dużą liczbą (ćwiczenie, wartość, jednostka, „+x względem poprzedniego”), pięć kafli: Czas, Ćwiczenia, Kalorie, Objętość i nowy „Vs poprzedni”.
- **„Vs poprzedni”:** objętość (przy masie ciała: powtórzenia) tego treningu względem poprzedniego, w procentach; funkcja `workoutSumStats()`. Gdy nie ma poprzedniego treningu, kafel znika, a pozostałe zajmują jego miejsce (rozpiętości kolumn ustawia JS).
- **Usunięte z ekranu:** pasek „GYM”, karta „Twój postęp”, kafel „Serie”, wiersz kalorii z „Edytuj” (kafel „Kalorie” sam jest przyciskiem edycji), podpis „Porównanie…” i link „Zobacz trening w historii”. `buildProgressCard()` zostaje, używa go Historia.
- **Dane rekordu:** `saveWorkoutV2()` zwraca rekord jako `{name, value, unit, sub, icon}` (wcześniej jeden tekst); przy rekordzie ciężaru, objętości, powtórzeń i czasu.
- **Etykieta i hasło zależą od treningu** (`gymFinPickMessage()`, tabela `GYMFIN_MSGS`): pierwszy pasujący stan wygrywa, w kolejności rekord → powrót po przerwie → spadek → wzrost → długi → zwykły. Etykiety: Rekord, Witaj z powrotem, Zapisane, Progres, Szacunek, Gratulacje. Hasło to losowa linia ze stanu, a w stanach pozytywnych także z puli humoru. Progi (stałe `GYMFIN_*`): przerwa ≥ 14 dni, długi ≥ 75 min, wzrost/spadek ≥ 5% względem poprzedniego treningu. Stany „Zapisane” i „Witaj z powrotem” nie dostają humoru. Polska typografia: jednoliterowe spójniki i przyimki (i, a, o, u, w, z) oraz liczba z rzeczownikiem („82 minuty”) są sklejone twardą spacją, więc nie zostają na końcu linii.
- **Tło:** zdjęcie zawsze na całą szerokość ekranu (jednostki `vw`, wcześniej stałe 458 px nie sięgało prawej krawędzi na szerszych telefonach).
- **Menu:** prawdziwe dolne menu zostaje nad ekranem (`html.gymfin-open`), a dotknięcie zakładki zamyka ekran i przechodzi tam (`gymFinDismissFn` w `navTap()`).
- **Przyciski:** „Zakończ” i okrągły przycisk udostępniania (na razie woła istniejącą kartę treningu `shareHistCard('workout', id)`; docelowy ekran udostępniania dojdzie osobno).

**Commity (1):**

- (hash dopisać przy następnej wersji) 2026-10-09 — 4.62.0: nowy ekran Gratulacje

### 4.61.0 · MINOR · 2026-10-09

**Dla użytkownika (wpis „Co nowego”):**

> Ćwiczenie otwiera się teraz od przeglądu: serie, powtórzenia, przerwa, podpowiedź trenera i cel na dziś. Start przenosi do logowania serii. Przesuń palcem w lewo, a zobaczysz, jak ćwiczyć, z ilustracją, ustawieniem, ruchem i typowym błędem.

- **Przegląd (strona 1):** rozmiary, odstępy i kolory z Figmy (513:21437). Tagi, kafelki Serie / Powtórzenia / Przerwa, karta Trenera AI (gdy jest akcja z analizy treningu) albo ciemna wskazówka treningowa (jak dotąd), obie z celem na dziś, notatka użytkownika, kafelki „Ostatnio” (z datą) i „Rekord e1RM” (z trendem 4 tyg. i wykresem), przycisk Start.
- **Bramka:** do Startu brak kropek i swipe'a w przód. Po Starcie, a także gdy ćwiczenie ma już zalogowane serie, popup otwiera się na Treningu z kropkami, a strony przesuwają się swobodnie w obie strony.
- **Trening (strona 2):** dotychczasowy ekran logowania, bez tagów i karty Trenera. Ćwiczenia na czas / kardio nie mają Przeglądu (mają własny Start).
- **Jak ćwiczyć (strona 3):** zastępuje osobny arkusz z żarówki (usunięty razem z `exHowtoOverlayV2`); ilustracja to 3D ikona ćwiczenia (`iconPngUrl()`, zestaw męski lub żeński wg płci z Konto → Dane ciała; line-art SVG tylko jako zapas), Ustawienie, Ruch (kroki jako jeden akapit) i czarna karta Typowy błąd, rozmiary z Figmy.
- **Gest:** swipe stron wg wzoru z karuzeli Stats (oś, rzut z prędkością); wyłączony na linijce ciężaru i liście serii (`data-nopage`).
- **Dane:** `buildSuggestion()` zwraca teraz też `goal:{w,reps}`; nowe funkcje `lgOverviewData`, `lgOverviewHtml`, `lgHowHtml`, `lgGo`, `lgStart`, `lgWirePager`.

**Commity (1):**

- (hash dopisać przy następnej wersji) 2026-10-09 — 4.61.0: popup logowania serii w 3 stronach

### 4.60.1 · PATCH · 2026-10-09

**Dla użytkownika:** z konta znika wiersz „Dźwięk tyknięcia (test)”.

- **Przyczyna:** wiersz był chowany atrybutem `hidden` (flaga `SOUND_TEST_ROW = false`), ale reguła `.acct-rows{display:flex}` go przesłaniała, więc w aplikacji iOS nadal było go widać. Ta sama przyczyna sprawiała, że wiersze „Powiadomienia” i „Apple Zdrowie” (ukrywane poza aplikacją natywną) widać było w wersji web.
- **Poprawka:** `.acct-rows[hidden]{display:none}`; test dźwięku usunięty w całości (wiersz, arkusz `soundTestSheet`, funkcje `soundTest*`, flaga). Tyknięcie suwaka na iOS zostaje na stałe na dźwięku klawiatury (1104), stare zapisane nadpisanie (`thryve_tick_sys`) jest czyszczone.

- **iOS:** Build 35 (4.60.1), archiwum zbudowane i wysłane na TestFlight 2026-10-09. `version.json` zostaje na 22 do końca przetwarzania buildu w TestFlight.

**Commity:** wpis dopisany w commicie tej zmiany.


### 4.60.0 · MINOR · 2026-10-09

**Dla użytkownika:** w ćwiczeniach kardio możesz przed startem wybrać cel (czas albo dystans) i wpisać parametry; po osiągnięciu celu zegar liczy dalej (wpis „Co nowego” do napisania osobno).

- **Cel na dziś:** nad zegarem karta z wyborem „Czas / Dystans / Bez celu” i suwakiem-linijką (ten sam komponent co ciężar w ćwiczeniach siłowych, `lgBuildRuler` z opcjami `max`, `labelEvery`, `fmt`): czas 5–120 min, dystans 0,5–30 km (bieżnia, rower, orbitrek, Air Bike) albo 250–10 000 m (wioślarz, Ski Erg). Dotyczy ćwiczeń kardio z metrykami, bez skakanki i HIIT. Wybór pamiętany dla każdego ćwiczenia (`mekkio_cardio_goal_v1`).
- **Parametry przed startem:** prędkość (tylko do szacowania; z poprzedniego razu), nachylenie i poziom (podpowiedziane z historii). Przy celu dystansowym z prędkością zegar odlicza oszacowany czas, bez prędkości liczy w górę.
- **Zegar:** odlicza do celu, po jego osiągnięciu haptyka, dźwięk i (przy zgaszonym ekranie) jedno powiadomienie lokalne, potem liczy dalej jako „+2:15” aż do „Zakończ”; zapisuje się faktyczny czas. Pasek postępu i wybrane parametry pod zegarem; bez celu stoper. Timestampowy zegar, Keep Awake i pauza jak dotąd.
- **Nie do zapomnienia:** parametry z karty trafiają do zapisanej serii od razu (nachylenie, poziom), arkusz Wyniki otwiera się po „Zakończ” z chipem celu i czasem ponad cel, brakujący dystans jest podświetlony („do uzupełnienia”), a jego podpowiedź to dystans z prędkości i czasu albo cel dystansowy.
- **Etykiety parametrów w EN** (`cardioMetricLabel`): Distance / Incline / Level / Floors / Jumps także w arkuszu Wyniki.

- **iOS:** Build 34 (4.60.0), archiwum zbudowane i wysłane na TestFlight 2026-10-09; obejmuje wersje od 4.56.0 do 4.60.0 (lekkie Dostosuj plan, ikony żeńskie, podpowiedzi treningowe, nowy popup Co nowego, kardio z celem). `version.json` zostaje na 22 do końca przetwarzania buildu w TestFlight.

**Commity:** wpis dopisany w commicie tej zmiany.


### 4.59.2 · PATCH · 2026-10-09

**Dla użytkownika:** w „Historii zmian” duży napis „HISTORIA ZMIAN” jest teraz pierwszy, pod nim mały opis.

- Kolejność w `.wn-hero` arkusza `#changelogHistorySheet` zamieniona (nagłówek nad podpisem).

**Commity:** wpis dopisany w commicie tej zmiany.

### 4.59.1 · PATCH · 2026-10-08

**Dla użytkownika:** popup „Co nowego” jest niższy (nie wchodzi już na pasek z blurem), a „Historia zmian” w profilu ma ten sam nagłówek ze zdjęciem.

- **Wysokość:** `--wn-top-extra: 24px` w `:root` obniża górną krawędź obu arkuszy z hero (jedna zmienna do regulacji; nie weryfikowane na urządzeniu).
- **Historia zmian:** `#changelogHistorySheet` używa `.wn-hero` (losowe zdjęcie z `WHATSNEW_IMAGES`, mały napis „Co się zmieniło w Mekkio, wersja po wersji.”, duży „HISTORIA ZMIAN”, pomarańczowy X) i przewijanej listy `.wn-scroll`; lista numerowana bez zmian.

**Commity:** wpis dopisany w commicie tej zmiany.

### 4.59.0 · MINOR · 2026-10-08

**Dla użytkownika (wpis „Co nowego”):**

> **Rozgrzewka i rozciąganie** — Na ekranie Trening masz teraz kartę rozgrzewki na górze i rozciągania na dole. Ćwiczenia dobierają się same do partii, które dziś robisz, a zegar prowadzi krok po kroku. Doszło też 17 nowych ćwiczeń z ikonami i opisami.
>
> **Trzy nowe plany** — Fullbody 2× Minimum, Kalistenika Start i Powrót do formy czekają w wyborze planu. Każdy dopasujesz do celu: siły, masy albo wytrzymałości.
>
> **Ikony dla kobiet** — Wybierz w profilu płeć Kobieta, a ćwiczenia dostaną ikony z kobiecą postacią. Zmienia się od razu.
>
> **Jaśniejsze podpowiedzi** — Trener podaje ostatni wynik i cel na dziś, a proponowany ciężar rośnie najwyżej o 5%. Etykiety wersji treningu mówią wprost, o co chodzi, np. „Maksymalny ciężar”.

- Pierwszy wpis „Co nowego” dla nowego popupu: zbiorczy, za wersje 4.53–4.57.1 (te nie miały własnych wpisów). Klucz 4.59.0, bo użytkownicy z 4.58.1 mają już zapisaną ostatnio widzianą wersję i starszy klucz byłby dla nich niewidoczny. Hero pokazuje tytuł pierwszego wpisu: „Rozgrzewka i rozciąganie”. Wpisy PL + EN.

**Commity:** wpis dopisany w commicie tej zmiany.

### 4.58.1 · PATCH · 2026-10-08

**Dla użytkownika:** popup „Co nowego” losuje tło z 10 zdjęć.

- `WHATSNEW_IMAGES` = 10 teł (`icons/whatsnew/wn-{1,3,4,7,9,11,14,16,17,19}.jpg`, JPEG q82, ~100–150 KB każde), wybranych z 19 propozycji: kadr pasa hero zasłania twarze i zostawia tułów, dłonie na sztandze i nogi, tło ciemne pod białym tekstem. Oryginalne PNG (608×1088) leżą w `assets-src/whatsnew-originals/`, poza `icons/`, żeby `build-web.sh` nie kopiował ich do `dist/`.

**Commity:** wpis dopisany w commicie tej zmiany.

### 4.58.0 · MINOR · 2026-10-08

**Dla użytkownika:** nowy wygląd popupu „Co nowego” (bez osobnego wpisu „Co nowego”).

- **Popup „Co nowego” (Figma 500:19077):** bottom sheet (`.m-sheet`) ze stałym hero: losowe zdjęcie z `WHATSNEW_IMAGES` (`icons/whatsnew/`), etykieta „CO NOWEGO” i duży napis = tytuł głównej nowości (pierwszy wpis `featured` najnowszej niewidzianej wersji, fallback „Nowości w Mekkio”). Pod spodem przewijana lista wersji („wersja mekkio v.X”, tytuł + opis); scroll chowa się pod zdjęciem. X zamyka i zapisuje `LS_LAST_SEEN_VERSION`; sheet da się też zamknąć ściągnięciem w dół (`mSheetDrag`).
- Usunięty stary kod popupu (`wnv2-*`, `renderWhatsNewCard`) oraz czarne karty dla wpisów `ai:true` (nowy projekt ma jedną białą listę).
- Na razie jedno zdjęcie (`wn-1.jpg`); reszta biblioteki 6–10 do dodania.

**Commity:** wpis dopisany w commicie tej zmiany.

### 4.57.1 · PATCH · 2026-10-08

**Dla użytkownika:** podpowiedzi treningowe są jaśniejsze i bezpieczniejsze, a etykiety wersji treningu opisują, co robisz (wpis „Co nowego” do napisania osobno).

- **Zwykły trener (`buildSuggestion`):** koniec z „Pierwszy raz na tym poziomie intensywności”, gdy ćwiczenie ma historię z innej wersji lub sprzed „Zmiennej intensywności”. Teraz podaje ostatni wynik i cel: „Ostatnio: 140 kg × 12. Przy 10–20 powtórzeniach spróbuj 145 kg, z zapasem 1–2 powtórzeń.”
- **Estymacja z ostatnich sesji:** `recentE1rm()` bierze najlepszy szacowany 1RM z dwóch ostatnich sesji (wcześniej najlepszy w historii: `estimateStartingWeight`, usunięte).
- **Limit 5%:** sugerowany ciężar nie przekracza ostatniego o więcej niż 5%, zaokrąglany w dół do 2,5 kg (`tipCapWeight`); gdy limit obcina estymację, tekst mówi „zacznij od … i dokładaj, jeśli poczujesz zapas”. Jedna reguła progresji we wszystkich gałęziach: wszystkie serie na górze zakresu → +2,5 kg, ale nie więcej niż 5% i co najmniej krok 1,25 kg (`tipStepUpKg`); wersja z pamięcią korzysta z tej samej logiki co zwykła.
- **Język:** przecinek dziesiętny (`fmtKgLocal`), bez „RPE” i bez „poziomu intensywności” („z zapasem 1–2 powtórzeń”); brakujące teksty EN dodane (także dla ćwiczeń z masą ciała).
- **Etykiety wersji (żeton w oknie ćwiczenia):** Max → „Maksymalny ciężar”, Siła → „Duży ciężar”, Objętość → „Średnia liczba powtórzeń”, Gęstość → „Dużo powtórzeń” (EN: Maximum weight, Heavy weight, Medium reps, High reps). Trener AI bez zmian (osobny krok).

**Commity:** wpis dopisany w commicie tej zmiany.


### 4.57.0 · MINOR · 2026-10-08

**Dla użytkowników:** użytkowniczki, które w profilu wybrały płeć „Kobieta”, widzą ikony ćwiczeń z postacią kobiecą (wpis „Co nowego” do napisania osobno).

- **Żeński zestaw ikon:** 185 PNG 360×360 w `icons/exercises/female/` (te same slugi co męskie; ikony męskie bez zmian). Z paczki `zenskie_apka_360.zip`; jedyna zmiana nazwy to `incline_bench_press_a.png` → `female/incline_bench_press.png` (wariant `a` jest identyczny bajt w bajt z męską `incline_bench_press.png` w aplikacji).
- **Wybór zestawu:** `iconPngUrl()` korzysta z istniejącego pola `bodyData.sex`; tylko `'f'` daje `icons/exercises/female/<slug>.png`, każda inna wartość (`'m'`, niewybrana, brak danych) zostawia dotychczasowy wygląd. Brak pliku w zestawie żeńskim (np. `band_pull_apart_warmup`) → ikona męska, brak obu → dotychczasowy fallback. Lista `EXERCISE_ICON_PNG_SLUGS_F`, `ICON_VER` 6 → 7.
- **Natychmiastowa zmiana:** `refreshExerciseIcons()` przerysowuje otwarty ekran (Trening, edytor planu, Historia, Postępy) po zapisaniu danych ciała, po pobraniu profilu z chmury i po imporcie kopii zapasowej, bez przeładowania. Nowe pole ani ustawienie nie powstało; migracja niepotrzebna (płeć jest już w profilu, w chmurze i w kopii).
- **Cache i waga:** `sw.js` bez zmian (ikony nie są w precache, zapisują się przy pierwszym użyciu; cache unieważnia `?v=ICON_VER`). Folder `icons/exercises/female` ma 12 MB, trafia do `dist/` i do paczki iOS (offline od razu).
- **Test:** `scripts/check-icon-sets.js` (`node scripts/check-icon-sets.js`) sprawdza, że każdy slug z obu list ma plik w swoim zestawie, a żeński zestaw jest podzbiorem męskiego; wypisuje ćwiczenia bez żeńskiej ikony (obecnie `band_pull_apart_warmup`).

**Commity:** wpis dopisany w commicie tej zmiany.


### 4.56.0 · MINOR · 2026-10-07

**Dla użytkownika:** gotowe plany można dostosować do celu (siła, masa, wytrzymałość) (wpis „Co nowego” do napisania osobno).

- **Lekkie „Dostosuj plan” dla 13 nowych planów** (także gdy flaga `PLANS_PLUS_ENABLED` je odsłoni): ikona suwaków na karcie otwiera uproszczony arkusz tylko z polem „Cel treningowy” (bez trudności, dni i sprzętu), z jednym zdaniem wyjaśnienia (PL/EN). Pełny generator nadal działa tylko dla `plan_a/b/ppl/ul` i ich forków, bez zmian.
- **Co zmienia cel:** w kopii planu tylko `sets`, `repLow`, `repHigh`, `rest` wg `PLANSV2_GOAL_PARAMS` (`planv2ApplyGoalToSchedule`); ćwiczenia, dni, kolejność i reszta pól wpisu zostają. Ćwiczenie z masą ciała (`equipment:'masa ciała'`, ten sam test co `lgBw()`) bierze z celu tylko serie i przerwę, zakres powtórzeń zostaje z planu. Ćwiczenie czasowe zachowuje serie i czas, bierze z celu tylko przerwę, o ile już ją ma (Plank, Dead Hang…); kardio i rozgrzewki bez zmian.
- **Fork:** jak w pełnym Dostosuj: oryginał automatyczny nietknięty, wynik w „Twoich planach” z `customizationV2 = {goal, goalOnly:true, sourceId, difficulty}`; ponowne uruchomienie na forku aktualizuje go w miejscu. `goalOnly` (`planCustomizeKind`: `'full'` / `'goal'`) sprawia, że fork nowego planu nie otwiera pełnego generatora, który zniszczyłby ręcznie ułożone ćwiczenia. `periodized` i „Zmienna intensywność” w edytorze działają na forku.
- **Poprawka CSS:** `.plansv2-customize-section.hidden` i `.plansv2-customize-freq-hint.hidden` (wcześniej ukrywało się tylko `.plansv2-customize-boxed`).

**Commity:** wpis dopisany w commicie tej zmiany.


### 4.55.0 · MINOR · 2026-10-07

**Dla użytkownika:** 3 nowe darmowe plany gotowe do wyboru (Fullbody 2× Minimum, Kalistenika Start, Powrót do formy) (wpis „Co nowego” do napisania osobno).

- **13 nowych planów wbudowanych** (`NEW_BUILTIN_PLAN_DEFS`, dane z `mekkio_nowe_plany.json`): 3 `free` widoczne od razu, 10 `plus` ukrytych za flagą `PLANS_PLUS_ENABLED = false` (obok `canUsePeriodization()`, hook pod przyszły paywall). Istniejące 3 plany dostają `tier:'free'`, poza tym bez zmian.
- **Dodawanie istniejącym użytkownikom:** bez zmian mechanizmu: `loadTrainingPlans()` dopisuje brakujące plany domyślne po `id` (bez duplikatów, bez nadpisania zmian, usunięte pozostają usunięte). Plany `plus` nie są dopisywane ani wysyłane do chmury, dopóki flaga jest `false`; plany `plus` już zapisane na urządzeniu zostają w danych, ale znikają z list, wyboru planu i edytora (`isPlanHidden`, `visiblePlans`, `toggleStarredPlan`, `openPlanEditorV2`). Rozpoznawanie planów wbudowanych przy pobraniu z chmury (`allBuiltinPlans()`) obejmuje wszystkie 16.
- **Ćwiczenia:** `libEx()` czyta z całej biblioteki (`defEx` zna tylko GYM_PLAN A/B/C); kopie ćwiczeń jak w `defEx`; stare kafelki rozgrzewki/rozciągania nie są dodawane (bloki liczą się na bieżąco).
- **Nazwy i poziom:** nazwy PL i EN w metadanych, wyświetlane wg języka (`planDisplayName`) o ile użytkownik nie zmienił nazwy; poziom z pola `level` (Łatwy/Średni/Trudny; „Średni–Trudny” → Trudny, „Łatwy–Średni” → Średni) steruje kolorem i etykietą karty (`planLevelKey`). Etykiety dni, `goal`, `equipment` i `notes` (PL/EN) są tylko w metadanych, bez miejsca w UI.

- **iOS:** Build 33 (4.55.0), archiwum zbudowane i wysłane na TestFlight 2026-10-07. `version.json` zostaje na 22 do końca przetwarzania buildu w TestFlight.

**Commity:** wpis dopisany w commicie tej zmiany.


### 4.54.0 · MINOR · 2026-10-06

**Dla użytkownika:** 17 nowych ćwiczeń rozgrzewki i rozciągania z ikonami i opisami PL/EN (wpis „Co nowego” do napisania osobno).

- **Nowe ćwiczenia (17):** rozciąganie: Biceps Wall Stretch, Cobra Stretch, Standing Side Bend, Figure-Four Stretch, Seated Glute Stretch, Wrist Flexor Stretch, Wrist Extensor Stretch, Neck Side Stretch; rozgrzewka: Arm Swings (Chest Opener), Band Pull-Apart (Light), Elbow Circles, Wrist Circles, Torso Twists, Dead Bug, Glute Bridge Hold, Bodyweight Good Morning, Shoulder Dislocates. W `GYM_PLAN_TIME_V3` (`day:'F'`, czasowe, „na stronę” tam, gdzie ruch jest jednostronny: Biceps Wall Stretch, Standing Side Bend, Figure-Four, Seated Glute, Wrist Flexor/Extensor, Neck Side).
- **Ikony:** 17 PNG 360×360 w `icons/exercises/`, slugi dopisane do `EXERCISE_ICON_PNG_SLUGS` (170 → 187), `ICON_VER` 5 → 6. „Band Pull-Apart (Light)” ma osobny slug `band_pull_apart_warmup`; stare ćwiczenie siłowe Band Pull-Apart i jego ikona bez zmian.
- **Znaczniki partii** (`WARMUP_MUSCLES` / `STRETCH_MUSCLES`): pośladki → Nogi, przedramiona → Biceps, kark → Plecy, brzuch → Brzuch. Luki z 4.53.0 uzupełnione, dobór bloków korzysta z nowych wpisów.
- **Opisy „Jak ćwiczyć”:** 17 wpisów PL (`EXERCISE_HOWTO`) i EN (`EXERCISE_HOWTO_EN`), dosłownie z plików autora; obie mapy po 184 klucze o identycznym zestawie, stare wpisy bez zmian.

- **iOS:** Build 32 (4.54.0), archiwum zbudowane i wysłane na TestFlight 2026-10-06. `version.json` zostaje na 22 do końca przetwarzania buildu w TestFlight.

**Commity:** wpis dopisany w commicie tej zmiany.


### 4.53.0 · MINOR · 2026-10-06

**Dla użytkownika:** rozgrzewka i rozciąganie dobierają się same do ćwiczeń na ekranie Trening (wpis „Co nowego” do napisania osobno).

- **Bloki zamiast kafelków:** na górze dnia karta „Rozgrzewka”, na dole „Rozciąganie”. Stare kafelki `Warm-up` / `Stretching` nie są już wstawiane do planów ani do trybu „Powtórz”; wpisy w zapisanych planach są pomijane przy wyświetlaniu (bez migracji danych).
- **Dobór:** `buildWarmupBlock` / `buildStretchBlock` z ćwiczeń na ekranie (plan, ręcznie dodane, „Powtórz”, z uwzględnieniem „Zamień na dziś”). Znaczniki partii `WARMUP_MUSCLES` / `STRETCH_MUSCLES`. 5–7 ćwiczeń, budżet ok. 5,5 min; fullbody (4+ partie) dostaje ruchy na całe ciało; rozciąganie tylko partii, które pracowały, po jednym ćwiczeniu na partię kolejno. Luki: Biceps, Brzuch, Pośladki, przedramiona (do uzupełnienia nowymi ćwiczeniami).
- **Sheet i zegar:** lista kroków jako kafelki jak ćwiczenia główne; jedna oś czasu dla całej sekwencji (timestamp, działa w tle), 5 s „Przygotuj się” z opisem PL/EN przed każdym ćwiczeniem, zmiana strony, pauza, pomiń krok, przerwij; Keep Awake i powiadomienia lokalne (ids 91100+). Zaliczenie (wpis `Warm-up`/`Stretching` w sesji) tylko po dojściu do końca zegara.
- **Czas planu:** „~N min” na karcie planu wlicza oba bloki (z 5 s przygotowania na ćwiczenie).
- **Układ Trening:** „Wybierz inne ćwiczenie” i „Dodaj ćwiczenie” kończą sekcję ćwiczeń, przed kartą rozciągania.
- **iOS:** Build 31 (4.53.0), archiwum zbudowane 2026-10-06; wysyłka na TestFlight po zalogowaniu w Xcode. `version.json` zostaje na 22 do końca przetwarzania buildu w TestFlight.

**Commity:** wpis dopisany w commicie tej zmiany.


### 4.52.2 · PATCH · 2026-10-06

**Dla użytkownika:** poprawione opisy „Jak ćwiczyć” dla 10 ćwiczeń (PL) i 2 (EN).

- **Poprawki opisów (PL, 10 wpisów):** Close-Grip Bench Press, Upright Row, Dumbbell Rear Delt Fly, Cable Rear Delt Fly, Hip Adduction, Smith Machine Squat, Kettlebell Snatch (literówka „z zbyt”), Band External Rotation, Wall Slides, HIIT (opis zgodny z timerem 8 minut bez rund). **EN (2 wpisy):** HIIT i Close-Grip Bench Press. Reszta bez zmian; oba słowniki dalej mają po 167 kluczy, a `EXERCISE_HOWTO_EN` jest zgodny z `EXERCISE_HOWTO_EN.json`.
- **iOS:** Build 30 (4.52.2), archiwum zbudowane 2026-10-06 (`npm run sync`, `xcodebuild archive`); wysyłka na TestFlight ręcznie po zalogowaniu w Xcode. `version.json` zostaje na 22 do końca przetwarzania buildu w TestFlight.

**Commity:** wpis dopisany w commicie tej zmiany.


### 4.52.1 · PATCH · 2026-10-06

**Dla użytkownika:** okno „Jak ćwiczyć” działa teraz dla wszystkich ćwiczeń z biblioteki (167) i po polsku, i po angielsku.

- **Opisy „Jak ćwiczyć”:** `EXERCISE_HOWTO` rozszerzone z 64 do 167 wpisów (103 nowych ćwiczeń: ustawienie, ruch, typowy błąd), dotychczasowe wpisy bez zmian. Dla 4 ćwiczeń, których nazwa w danych roboczych była inna, wpisy dopisane pod nazwami z aplikacji: Incline Bench Press, Assisted Pull-Up Machine, Step-Up, 90/90 Hip Stretch.
- **Angielski:** nowa stała `EXERCISE_HOWTO_EN` (167 wpisów, te same klucze co `EXERCISE_HOWTO`). Żarówka „Jak ćwiczyć” jest teraz widoczna także dla `LANG === 'en'` (wcześniej ukryta warunkiem `LANG !== 'en'`); słownik wybierany wg języka w ekranie logowania ćwiczenia i w `openExHowtoV2`. Ćwiczenie bez wpisu w danym języku nie ma żarówki (bez zastępowania polskim tekstem). Napisy okna (HOW TO DO IT, SETUP, MOVEMENT, COMMON MISTAKE) już miały tłumaczenia.
- Treści opisów nie były edytowane.
- **iOS:** Build 29 (4.52.1) wysłany na TestFlight 2026-10-06 (`npm run sync`, archiwum i wysyłka). Zawiera opisy „Jak ćwiczyć” PL i EN. `version.json` zostaje na 22 do końca przetwarzania buildu w TestFlight.

**Commity:** wpis dopisany w commicie tej zmiany.


### 4.52.0 · MINOR · 2026-10-06

(Zawiera całość 4.51.0, która nie była wydana.)

**Dla użytkownika:** ćwiczenia na czas z zegarem (plank, wall sit, spacer farmera, rozciąganie, mobilność, kardio, HIIT jako 8-minutowy timer), 31 nowych ćwiczeń z paczek 8–11 i nowe grupy Kardio, Rozgrzewka, Rozciąganie; kardio z wynikami (dystans, nachylenie, poziom, piętra, skoki) i szacunkiem kalorii całego treningu; nowe ikony (Incline Bench Press, Treadmill, Wall Sit); w podsumowaniu blok „Na czas”.

- **Tryb czasowy** (`mode:'time'`, `durationSec`, `perSide`): odliczanie liczone od znacznika czasu (przeżywa tło i zgaszony ekran), pauza, Zakończ (zapisuje faktycznie wykonany czas), Pomiń (nic nie zapisuje), przy `perSide` pierwsza strona, 5 s „Zmień stronę”, druga strona. Seria czasowa w zapisie to `{weight:0, reps:0, durationSec, perSide?}`, więc stary klient pokaże pustą serię, ale nie policzy objętości ani rekordów. Brak lub zły `durationSec` daje 30 s. Statystyki, PR i payload Trenera AI pomijają serie czasowe. Brak migracji danych.
- **Dane i ćwiczenia:** wartości 65 ćwiczeń siłowych z `docs/mekkio_domyslne_wartosci.md` (stare vs nowe: `docs/exercise-defaults-review.md`); Farmer's Walk, Side Plank, Hollow Body Hold, Mountain Climbers, Plank (3 × 45 s), Dead Hang (3 × 30 s, grupa Plecy) i Wall Sit (3 × 30 s) w trybie czasowym; 32 ćwiczenia `GYM_PLAN_TIME_V3` (`day:'F'`, w tym Treadmill); Incline Bench Press. Stara historia Planka i Dead Hanga (sekundy w `reps`) czytana jako czas przez `exSetsView()`, bez zapisu; plany dostają `mode`/`durationSec`/`metrics` z biblioteki w czasie działania.
- **Grupy** Kardio / Rozgrzewka / Rozciąganie w `PLAN_EX_GROUPS` z `strength:false`: poza generatorem planów i listą „zaniedbanych partii” Trenera AI, bez kafelka „dodaj własne”. Układ dnia: rozgrzewka na początku, kardio i rozciąganie na końcu. Kafelki Warm-up i Stretching zostają bez zmian. Czas planu na karcie liczy ćwiczenia czasowe jako serie × czas (+ przerwy).
- **Wyniki kardio:** po serii kardio arkusz „Wyniki” (też przy dotknięciu serii). Pola zależą od ćwiczenia (`metrics` w danych biblioteki): bieżnia (dystans, nachylenie), rower i Air Bike (dystans, poziom), orbitrek (poziom, dystans), stair climber (poziom, piętra), wioślarz i Ski Erg (dystans w m), skakanka (skoki). Seria: `{weight:0, reps:0, durationSec, distanceM?, inclinePct?, level?, floors?, jumps?}`. Dystans zawsze w metrach. **Kalorii na serii nie ma** (ani szacunku, ani odczytu z maszyny: maszyna nie zna masy ciała, a ręczny wpis wygrywałby z Apple Health); ewentualne stare `kcal` na serii jest ignorowane przy odczycie. Stary klient ignoruje nowe pola. `sanitizeImportedExercise` przepuszcza `metrics` po białej liście. Bez migracji (Supabase: JSONB).
- **Historia, podsumowanie, statystyki:** wiersz kardio „20:00 · 3,2 km · 2%”. Blok „Na czas” w podsumowaniu tylko gdy są ćwiczenia czasowe; czwarty kafel „Łączny czas” tylko dla treningu wyłącznie czasowego (karta historii tak samo). Karta „Kardio · 7 dni” w statystykach (czas, dystans, sesje; bez kalorii), kardio poza rekordami i listą ćwiczeń w Postępach.
- **Kalorie** istnieją tylko na poziomie całego treningu: szacunek „ok. N kcal”, potem Apple Health, potem edycja użytkownika (bez zmian). Bieżnia: równanie ACSM (marsz do 6,4 km/h, bieg od 8 km/h, a w strefie 6,4–8 km/h interpolacja liniowa VO2, nasza decyzja zamiast skoku na progu); reszta: MET z Compendium (kody w komentarzu przy `CARDIO_MET`, Air Bike jako przybliżenie). Minuty kardio liczone osobno wychodzą z członu bazowego treningu, bieżnia bez dystansu zostaje w bazie. Osobisty mnożnik na całej sumie. Bez zmiany `KCAL_MODEL_VERSION`, więc istniejące treningi się nie przeliczają.
- **Przerwa** `rest:"0s"` = bez timera; po powrocie z tła przerwa liczy się od końca serii (`restStart(ex, startedAt)`).
- **Ekran włączony i powiadomienia:** `KeepAwake` (wtyczka, fallback Wake Lock API), powiadomienia lokalne `91000` (zmiana strony) i `91001` (koniec serii), zgoda przy pierwszej serii czasowej (klucz `mekkio_tm_notif_asked_v1`). `scheduleWorkoutReminders()` anuluje tylko id 90000–90999.
- **Poprawka startu:** `LEGACY_TIME_EX` zadeklarowane wcześnie (`b5fa7f3`); wcześniej aplikacja wywalała się przy ładowaniu, gdy w zapisie był trening z kardio.
- **Makiety:** `mockups/kardio.html` (statyczne stany, CSS z `index.html`).
- **iOS:** Build 28 wysłany na TestFlight 2026-10-06 (`npm install`, `npm run sync`, archiwum i wysyłka wykonane; w buildzie wtyczka Keep Awake, bez `UIBackgroundModes`). `version.json` zostaje na 22 do końca przetwarzania buildu w TestFlight. Zgaszony ekran, dźwięk powiadomień, Keep Awake i klawiaturę w arkuszu „Wyniki” sprawdzić ręcznie na iPhonie.

**Commity (19):**

- `297e8c8` Etap 1: wartości domyślne 65 ćwiczeń
- `54ab17e` Etap 2: tryb czasowy
- `76b44c2` przerwa po serii czasowej od końca serii; rest 0s = brak timera
- `be99a5d` Etap 3: 31 ćwiczeń czasowych, grupy poza siłowymi, czas planu
- `f73746f` Etap 2b: Keep Awake, powiadomienia lokalne, zgoda
- `c7ecb88` bump i wpis dla pierwotnej wersji 4.51.0
- `d897839` teksty ćwiczeń czasowych, podpowiedź Kardio
- `c1bcde4` Plank i Dead Hang na czas, odczyt starej historii, nakładka z biblioteki
- `9e7a566` Dead Hang w grupie Plecy
- `afa6797` ikony i wpisy Incline Bench Press i Treadmill
- `1cf7092` Wall Sit
- `cb46143` makiety kardio
- `73806a2` kardio C(a): metrics i pola serii
- `ffd744f` kardio C(b): arkusz Wyniki, historia, podsumowanie, statystyki
- `aa28ae8` kardio C(c): kalorie kardio
- `d0c897a` bump 4.52.0 (pierwotny wpis)
- `b5fa7f3` poprawka startu (LEGACY_TIME_EX)
- `1805edf` usunięte kalorie z maszyny z serii kardio
- `f3cfb28` strefa przejściowa 6,4–8 km/h dla bieżni


### 4.50.0 · MINOR · 2026-10-06

101 nowych ikon ćwiczeń 3D (`icons/exercises/`, `ICON_VER` 2 → 3, slugi w `EXERCISE_ICON_PNG_SLUGS`).

- Paczki 1–7: 69 nowych ćwiczeń w `GYM_PLAN_EXTRA_V2` (`day:'E'`). **Serie, powtórzenia i przerwy są szacunkowe**, lista do przeglądu: `docs/exercise-defaults-review.md`. Ćwiczenia czasowe (Farmer's Walk, Side Plank, Hollow Body Hold, Mountain Climbers) mają sekundy w polach powtórzeń, bo nie ma jeszcze trybu czasowego.
- `seated_leg_curl`: tylko ikona, bo istniejący Leg Curl to ta sama maszyna siedząca.
- Paczki 8–11 (rozciąganie, mobilność, cardio, HIIT, 31 ikon): tylko ikony i słowa kluczowe w `CUSTOM_EXERCISE_ICON_SUGGEST`, bez wpisów w bazie.
- Nowy sprzęt `gumy` (4 ćwiczenia `band_*`) i chip „Gumy” w filtrze sprzętu; chipy skalują się (`flex:0 1 52px` + `aspect-ratio`), żeby 6 mieściło się na 375 px. W `EX_EQUIP_RANK` klucz `guma` zamieniony na `gumy`.
- Generator planów (`planv2PickExercises`) pomija `day:'E'`, więc auto-plany nie losują nowych ćwiczeń do czasu przeglądu.
- Bez `EXERCISE_HOWTO` i bez nazw PL (osobne zadania).


### 4.49.4 · PATCH · 2026-10-06

Native: tyknięcie suwaka to domyślnie dźwięk klawiatury iOS (SystemSoundID 1104, `SYS_TICK_DEFAULT`) przez wtyczkę `mekkio-sound`. Web/PWA zostaje przy syntezowanym tyknięciu.


### 4.49.3 · PATCH · 2026-10-05

Wiersz „Dźwięk tyknięcia (test)” schowany za flagą `SOUND_TEST_ROW` (domyślnie false). Wtyczka `mekkio-sound` zostaje w buildzie.


### 4.49.2 · PATCH · 2026-10-05

Native: lokalna wtyczka Capacitor `mekkio-sound` (`native/plugins/mekkio-sound`, `AudioServicesPlaySystemSound` po SystemSoundID). W panelu konta (tylko natywnie) arkusz „Dźwięk tyknięcia (test)”: odsłuch numerów systemowych i wybór jednego jako tyknięcia suwaka (`thryve_tick_sys`). Bez wyboru gra własne tyknięcie.


### 4.49.1 · PATCH · 2026-10-05

Dźwięki: nowy rodzaj `done` (dwa rosnące tony) przy zakończeniu ćwiczenia w oknie logowania, `rest` (miękki dzwonek) na koniec przerwy zamiast `success`, tyknięcie suwaka jako krótki szum pasmowy zamiast sinusa.


### 4.49.0 · MINOR · 2026-10-05

Dźwięki interfejsu (synteza Web Audio, bez plików) podpięte pod `haptic()`: tyknięcie suwaka (`select`), sukces, rekord, ostrzeżenie. Sesja audio `ambient` (miesza się z muzyką), przełącznik „Dźwięki” w panelu konta (`thryve_sound`, domyślnie włączone).


### 4.48.8 · PATCH · 2026-10-05

Bez wpisu „Co nowego”.

- **Każdy przycisk X to okrąg 40 px z pomarańczowym obrysem i glifem 28 px**, jak w oknie logowania serii (wcześniej: samo X 24 px bez okręgu, w Treningu bez okręgu obok wypełnionego ✓). Jedna wspólna reguła na końcu `<style>` obejmuje `.plansv2-customize-close` (12 popupów), `.newex-v2-close`, `.wnv2-close`, `.exv2-close`, `.swapv2-close`, `.plansv2-close`, `.histv2-card-close` i nową klasę `.x-ring`; `.gy-x` w Treningu dostał obrys, a X w oknie Trenera AI (`.ai-popup-close`) 36 px z białym obrysem na fioletowym tle. Nagłówki nie rosną (przy tytule jest już ikona 40 px), a obszar dotyku X wzrósł z 24 do 40 px. Stan wciśnięcia (scale .94) dopisany do zbiorczej listy `:active`.

**Commity:**

- `9aaf119` 2026-10-05 — Popup logowania wg Figmy 479:12000: nowy suwak ciężaru, żarówka w pasku, mniejsza notatka (4.48.7)
- `257e09e` 2026-10-05 — Suwak ciężaru: jedna kreska = jeden krok, liczby co 4 kreski (4.48.7)
- X w okręgu wszędzie (hash w kolejnej wersji)

### 4.48.7 · PATCH · 2026-10-05

Bez wpisu „Co nowego”.

- **Nowy suwak ciężaru wg Figmy 479:12000.** Układ: liczby u góry, pod nimi kreski (1,9 × 22,65 px, zaokrąglone), pod spodem mały trójkąt wskazujący środek zamiast pionowej kreski. Kreski do aktualnej wartości pomarańczowe, za nią `#FFC2B2`; liczby za wartością na 70%. Każda kreska to wartość do wybrania (sztanga co 1,25 kg, reszta co 2,5 kg), więc kreska pod trójkątem zawsze odpowiada dużej liczbie; liczba co 4 kreski (5 kg / 10 kg) = 47,2 px, widać 7 wartości. Pierwsza wersja rysowała kreski co 1,25 kg dla wszystkich i przy kroku 2,5 kg co druga kreska była nie do wybrania. Skrajne ~3–4 kreski i liczby z obu stron zanikają i lekko się rozmywają (maska + `backdrop-filter`), jak suwak timera w iOS. Kolorowanie przelicza tylko zmieniony odcinek kresek.
- **Popup logowania:** ikona „Jak ćwiczyć” przeniesiona do górnego paska obok ✓ (koło 38,76 px, `#DCDCDC`, ikona 20,74 px, odstęp 8 px); tytuł paska zwęża się, żeby jej nie najechać. Przycisk notatki 28 px z ikoną 15 px (było 32/16). X w pomarańczowym kółku ma ciemną ikonę, jak w Treningu.

**Commity:**

- `28f3a84` 2026-10-05 — Popupy 10 px nad dołem z koncentrycznymi rogami 45 px na iPhone'ach z Face ID (4.48.6)
- `24b2fd0` 2026-10-05 — Popupy: dolny promień = promień rogu ekranu − 10 px, według modelu iPhone'a (4.48.6)
- `57194b8` 2026-10-05 — Popupy: mnożnik 1,13 na kształt rogów iPhone'a, 60 px na 17 Pro dobrane na oko (4.48.6)
- nowy suwak i pasek popupu (hash w kolejnej wersji)

### 4.48.6 · PATCH · 2026-10-05

Bez wpisu „Co nowego”.

- **Popupy unoszą się nad dołem ekranu z koncentrycznymi rogami.** Na iPhone'ach z Face ID popup (`.m-sheet` i `.plansv2-customize-stack`, czyli wszystkie bottom sheety v2) ma 10 px odstępu od dołu, jak po bokach, a dolne rogi to promień rogu ekranu × 1,13 minus odstęp (iPhone 17 Pro: 62 × 1,13 − 10 = 60 px). Mnożnik `--m-screen-r-k` bierze się z tego, że rogi ekranu iPhone'a to płynna krzywa („squircle”), a CSS rysuje łuk koła; 60 px Maciek dobrał na oko regulatorem na swoim 17 Pro. Promień ekranu ustawia skrypt na starcie według rozmiaru ekranu (tabela modeli → `--m-screen-r`, domyślnie 55 px). Pierwsza wersja miała stałe 45 px i na 17 Pro szczelina w rogu zwężała się do ~7 px. Tokeny w `:root`: `--m-sheet-gap: min(10px, env(safe-area-inset-bottom))`, `--m-screen-r`, `--m-screen-r-k: 1.13`, `--m-sheet-r-bottom: min(--m-screen-r × k − gap, env(safe-area-inset-bottom) × 2)`. Bez paska Home (iPhone SE, Safari z dolnym paskiem, komputer) oba wychodzą 0 i popup leży przy dolnej krawędzi jak wcześniej. Przy otwartej klawiaturze popup przylega do niej bez odstępu i bez dolnych rogów. Wjazd, zamknięcie i rzut palcem wyjeżdżają teraz o wysokość + odstęp, żeby na dole nie został pasek popupu. Dolny padding popupu i klawiatury liczbowej pomniejszony o odstęp.

**Commity:**

- `1d3dae7` 2026-10-05 — Menu: wszystkie ikony Phosphor Light z komponentów Figmy, jedna skala (4.48.5)
- `b6b7423` 2026-10-05 — Menu: ikony Phosphor Regular zamiast Light, wybór po porównaniu (4.48.5)
- `3767a78` 2026-10-05 — Build 26 (4.48.5)
- `670cea2` 2026-10-05 — Komentarz: Figma menu już w Phosphor Regular
- koncentryczne popupy (hash w kolejnej wersji)

### 4.48.5 · PATCH · 2026-10-05

Bez wpisu „Co nowego”.

- **Ikony dolnego menu z jednej biblioteki.** Dom, kalendarz i wykres były Phosphor Regular, a Plany z eksportu Figmy w Phosphor Light, więc pasek wyglądał na zbiór z dwóch bibliotek. Po porównaniu obu wariantów Maciek wybrał Regular: wszystkie cztery to teraz oficjalne Phosphor Regular (`@phosphor-icons/core`, siatka 256 = ramka 32), osobne klucze `nav-house` / `nav-plans` / `nav-calendar` / `nav-chart` (ikony `house` / `calendar-dots` / `chart-line-up` w innych miejscach apki bez zmian). Pole ikony 23,09 px zamiast 24, czyli skala komponentu 52 → 37,52 z Figmy. Figma (479:11951) wciąż pokazuje Light, do aktualizacji.

**Commity:**

- `605e7c8` 2026-10-01 — iOS: zgoda na zapis do Zdjęć, wraca „Zapisz obraz” przy udostępnianiu treningu
- `07a2ca8` 2026-10-01 — Build 25 (4.48.4)
- ikony menu z Figmy (hash w kolejnej wersji)

### 4.48.4 · PATCH · 2026-10-01

Bez wpisu „Co nowego”.

- **X i ✓ na górze popupu logowania serii mają 40×40, jak w nagłówku Treningu** (Figma 461:7667 / 461:7673). Było 34×34 z ikonami 18/20 px; teraz `.lg-circ` ma 40 px, ikona X 28 px (ten sam rysunek co `.gy-x`), ptaszek 24 px (jak `.gy-ok`). Dotyczy też podokien „Notatka” i „Jak ćwiczyć”, które używają tych samych przycisków.

**Commity:**

- `380300d` 2026-10-01 — Menu: ikona Plany w ramce 32x32, tej samej wielkości co reszta (4.48.3)
- poprawka przycisków popupu (hash w kolejnej wersji)

### 4.48.3 · PATCH · 2026-10-01

Bez wpisu „Co nowego”.

- **Ikona „Plany” w dolnym menu nie jest już większa od reszty.** Eksport z Figmy był przycięty do samego rysunku (`viewBox 0 0 21.5 26.5`), więc w polu 24 px rysunek zajmował całą wysokość (~24 px), a ikony Phosphor obok mają margines siatki 256 (~18–19 px). `viewBox` to teraz `-5.25 -2.75 32 32`, czyli rysunek wyśrodkowany w ramce 32×32 jak warstwa ClipboardText w Figmie. Po zmianie: Plany 16×20 px, pozostałe 18×19 px.

**Commity:**

- `4744140` 2026-10-01 — Napraw odliczanie przerwy przy periodyzacji (kończyło się po 1-2 s)
- `05d7618` 2026-10-01 — Build 24: wysłany do App Store Connect (zawiera poprawkę timera przerwy)
- poprawka ikony Plany (hash w kolejnej wersji)

### 4.48.2 · PATCH · 2026-10-01

Bez wpisu „Co nowego” (poprawka).

- **Odliczanie przerwy przy periodyzacji kończyło się po 1-2 s.** `parseRestSeconds()` brał same cyfry z pola `rest` i traktował je jako sekundy — działało dla wbudowanych ćwiczeń ("90-120s"), ale poziomy periodyzacji w `EXECUTION_VERSIONS` mają ten czas zapisany jako "2-3 min" / "1-2 min" / "1 min", więc "2-3 min" wychodziło jako 3 sekundy. Funkcja rozpoznaje teraz "min" w tekście i mnoży przez 60.

**Commity:**

- poprawka `parseRestSeconds()` — odliczanie przerwy przy periodyzacji (hash w kolejnej wersji)

### 4.48.1 · PATCH · 2026-09-30

Bez wpisu „Co nowego”.

- **Bez zaznaczania tekstu i menu obrazków w całej apce** (PWA i natywna): `html{user-select:none;-webkit-touch-callout:none}`, obrazki i SVG bez przeciągania; zaznaczanie zostaje tylko w `input`, `textarea` i `[contenteditable]`. Wcześniej przytrzymanie palca w WKWebView zaznaczało tekst i pokazywało menu „Kopiuj / Zapisz obrazek”.
- **Elementy nie zmieniają układu przy wciśnięciu (regresja z 4.48.0):** blok stylów kafli „Wybierz inne ćwiczenie” / „Dodaj ćwiczenie” został wklejony w środek zbiorczej listy `…:active{transition-duration:var(--m-dur-press-in)}` na końcu `<style>`. Lista straciła swoje zamknięcie, więc każdy element z niej (karty planów, przyciski, kafle, chipy) na czas wciśnięcia dostawał `flex-direction:column`, wyśrodkowanie i `padding:4.5px 0 0`, a szybkie wciśnięcie przestało działać. Najbardziej widać to było na kartach planów: nazwa i ptaszek wskakiwały na środek. Lista jest znowu zamknięta i ma w niej `.lg-num:active`. Przy okazji karta planu jest teraz `<div role="button" tabindex="0">` z obsługą Enter/Spacji zamiast `<button>`.
**Commity:**

- `ed2f0e5` 2026-09-30 — Build 22 (4.48.0)
- `18ff47c` 2026-09-30 — version.json: build 22 w TestFlight
- `f06d9e6` 2026-09-30 — Bez zaznaczania tekstu i menu obrazków w całej apce, poza polami tekstowymi (4.48.1)
- `ce581f1` 2026-09-30 — Plany: karta jako div role=button, bez przeskoku układu przy dotknięciu na iOS (4.48.1)
- poprawka zbiorczej reguły `:active` (hash w kolejnej wersji)

### 4.48.0 · MINOR · 2026-09-30

**Dla użytkownika (wpis „Co nowego”):**

> Nowy ekran treningu. Trening wygląda inaczej. U góry masz liczbę zrobionych ćwiczeń, podniesione kilogramy i zegar. Ciężar ustawiasz suwakiem (co 1,25 kg przy sztandze, co 2,5 kg przy reszcie) albo wpisujesz z klawiatury. Seria dodaje się sama, potem rusza odliczanie przerwy, a na końcu telefon zawibruje. Pod żarówką przy ćwiczeniu jest krótka instrukcja, jak je wykonać.

- **Ekran Trening wg Figmy 459:6092.** Górny pasek: X (przerwij trening, z oknem potwierdzenia, gdy jest co stracić) i ✓ (zakończ; przy pustym treningu okno „Trening jest pusty” z przejściem do wyboru ćwiczenia). Nazwa planu, trzy pastylki: `zrobione/wszystkie ćwiczenia`, suma kg z zalogowanych serii, żywy zegar. Zegar startuje po pierwszym dotknięciu kafla; po `GYM_LIVE_IDLE_MS` (12 min) bez aktywności zatrzymuje się na ostatniej aktywności i pokazuje „Wstrzymano”, następny kafel lub seria go wznawia (stan w `fitlog_gym_live_timer_v1`, osobny od silnika `markGymActivity`, który dalej liczy czas do historii). Lista „Ćwiczenia zrobione” zniknęła: zrobione ćwiczenie zostaje w siatce jako wyszarzony kafel z ptaszkiem, a ćwiczenie z częściowo zalogowanymi seriami (wyjście X z popupu) ma znaczek `2/4` i pomarańczową ramkę. Przyciski „ZAKOŃCZ TRENING” i ✓ robią to samo (`gymFinishTapV2`), przy okazji dołączając do treningu serie z niezatwierdzonych ćwiczeń (`gymAdoptDrafts`). Tło ekranu z Figmy (zdjęcie `icons/backgrounds/gym.jpg` + rozmyta elipsa + brzoskwiniowy gradient, warstwa `.gy-bg` na `body`, widoczna tylko na trasie Trening). Górny pasek wyżej w apce natywnej (`max(14px, var(--top-inset) - 8px)`), 16 px między pastylkami a „Powtórz ostatni trening”, przycisk „Edytuj plan” usunięty (zmiana i dodanie ćwiczeń modyfikują plan), kafle w dotychczasowym rozmiarze. ✓ i „ZAKOŃCZ TRENING” zawsze pytają: „Zakończyć trening?” z podsumowaniem (liczba ćwiczeń, kg, uwaga o niepełnych seriach), dopiero „Zakończ i zapisz” zmienia stan.
- **Popup logowania serii wg Figmy 461:7553** (stała wysokość od góry, 10 px marginesu, tło `rgba(65,65,65,.85)` + blur 2 px, bez przeciągania i zamykania tłem; X, tytuł i ✓ zawsze widoczne, treść przewija się pod nimi) (`renderExercisePopupV2` przepisany, klasy `lg-*`). Ciężar: linijka scroll-snap (mechanizm z onboardingu, `lgBuildRuler`) z krokiem 1,25 kg dla `BARBELL_EXERCISES` i 2,5 kg dla reszty albo wpis z klawiatury po dotknięciu liczby; powtórzenia: −/+ albo wpis. Seria dodaje się sama po `LG_COMMIT_MS` (2 s) od ostatniego ruchu, ale dopiero gdy użytkownik sam ustawił ciężar i powtórzenia (podpowiedź z poprzedniego treningu jest jaśniejsza i sama nic nie dodaje; dotknięcie liczby i wyjście z pola też liczy się jako ustawienie). Ćwiczenie z mniejszą liczbą serii niż zaplanowano po ✓ nie jest „zrobione”: zostaje szkicem, a kafel pokazuje `2/3` (`planned` w szkicu). Dotknięcie zalogowanej serii = edycja (pomarańczowa ramka), przesunięcie w lewo = usunięcie. Po nowej serii rusza odliczanie przerwy w pastylce (`restStart`, górna granica z pola `rest`), na końcu haptyka `success`. ✓ dodaje ćwiczenie do treningu, X wychodzi z zapisem szkicu. Żarówka otwiera „Jak ćwiczyć” (`EXERCISE_HOWTO`, 64 teksty wygenerowane jednorazowo), ikona notatki otwiera osobny panel (`exerciseNotes` bez zmian). Karta Trenera AI w nowym stylu, bez pastylki „plan wykonany”.
- **Własna klawiatura liczbowa** w popupie (`lgPadOpen` / `lgPadKey` / `lgPadClose`, przyciski `.lg-key`) zamiast systemowej: bez paska z podpowiedziami i bez dziwnego tła pod klawiaturą; liczby ciężaru i powtórzeń to przyciski, nie pola tekstowe. Linijka śledzi palec także wtedy, gdy zatrzyma się w miejscu bez odrywania (stan `down` z `touchstart`/`touchend`, wcześniej po 220 ms bez ruchu przestawała reagować), ma 14 px dodatkowego marginesu z każdej strony, a X i ✓ mają więcej powietrza od górnej krawędzi.
- **Wymiary arkuszy w całej apce:** `.m-sheet` i `.plansv2-customize-stack` mają teraz szerokość `calc(100% - 20px)` (10 px marginesu), zaokrąglenie 34 px i górny odstęp `--m-sheet-top` = `max(30px, var(--top-inset) + 4px)`, żeby góra nie wchodziła pod rozmyty pasek statusu iOS.
- **Kafle „Wybierz inne ćwiczenie” / „Dodaj ćwiczenie” na Treningu wg Figmy 461:7507 / 461:7528:** szklane tło `rgba(255,255,255,.6)` + blur, ikona lupy (`#FF3300`) i plusa (`#FF7458`), żywy podpis, kafel dodawania z przerywaną ramką `#CD1200`; rozmiar bez zmian. Zamiast wypalonych SVG (`EX_TILE_*_SVG`, zostają w Kreatorze) składają je `GY_SEARCH_TILE_HTML()` / `GY_ADD_TILE_HTML()`.
- **Poprawki po przeglądzie kodu:** X w popupie zrobionego już ćwiczenia z niezapisanymi zmianami pokazuje okno „Zmiany nie są zapisane” (`closeExercisePopupX`, porównanie z migawką `_saved`; zapis tylko przez ✓); linijka nie przesuwa się i nie zapisuje serii, dopóki palec jej dotyka (`isDown()`); zegar treningu zeruje się nowego dnia (`gymLive.day`, `liveDayCheck`) i zatrzymuje swój interwał po resecie; „Zakończ” zapisuje też serie ćwiczeń spoza bazy (np. usunięte własne w „Powtórz”); przerwane przesunięcie serii nie zjada już następnego tapnięcia; klawiatura przewija do właściwego pola i chowa się animacją wyjścia (`--m-dur-exit`); nasłuchiwanie `mouseup` linijki tylko na czas przeciągania; efekt wciśnięcia na liczbach ciężaru i powtórzeń.
- **Haptyka.** Nowe rodzaje w `haptic()`: `select-start` / `select` / `select-end` (tyknięcia linijki, przez `Haptics.selectionChanged`, z ograniczeniem częstości). Reszta z istniejącego słownika: `light` (edycja, +/−), `medium` (nowa seria), `warning` (usunięcie serii, okna potwierdzeń), `success` (koniec przerwy).
- **Menu dolne wg Figmy 461:7220:** pigułka 336×62 (padding 12/24, odstęp 20 px od boków i dołu), przezroczyste nieaktywne ikony 37,5 px bez szarych kółek w kolorze `rgba(52,57,65,.77)` (Maciej wrócił do 77% krycia po próbie z pełnym `#343941`), Trening 49,78 px (glif z dodanym obrysem `stroke-width:.9`, bo wypełniony kontur miał ~1 px i wyglądał cieniej niż pozostałe ikony ~1,5 px), tło `rgba(255,255,255,.8)`, `NAV_BLOB_BASE` = 49,78. Szerokość stała 336 (`min(336px, 100% - 40px)`), żeby odstępy między ikonami (22 px) nie rosły na szerszych telefonach. **Ikony ćwiczeń:** 67 przezroczystych PNG z `icons - 4 (3d)/PNG - TRANSPARENT` w `icons/exercises/` (dwie nazwy poprawione: `pec_deck`, `turkish_get_up`), adres z `?v=${ICON_VER}` do przebijania cache'u przy kolejnej wymianie. **Geist:** `vendor/geist/geist.css` deklaruje teraz zakres wag 100–900 (pliki woff2 i tak były zmiennymi 100–900), dzięki czemu działa ExtraLight 200 z Figmy.
- Nowe stałe i klucze: `BARBELL_EXERCISES` (Barbell Deadlift/Curl/Bench Press/Back Squat, Hip Thrust), tokeny `--m-fs-display` / `--m-fs-display-sm`, `fitlog_gym_live_timer_v1`. Bez zmian po stronie chmury i Supabase.

**Commity (8):**

- `8d59e4a` 2026-09-30 — Nowy ekran Trening i popup logowania serii wg Figmy: linijka ciężaru, seria dodaje się sama, timer przerwy, żywy zegar (4.48.0)
- `6c95e34` 2026-09-30 — Trening: menu dolne wg Figmy, tło ze zdjęciem, potwierdzenie zakończenia, seria dodaje się dopiero po ruchu użytkownika, 2/3 przy niepełnych seriach, stały popup (4.48.0)
- `67b2fed` 2026-09-30 — Trening: własna klawiatura liczbowa, poprawka linijki, wymiary arkuszy w całej apce, nagłówek Twoje ćwiczenia (4.48.0)
- `280208b` 2026-09-30 — Menu dolne wg Figmy 461:7220 (336x62, padding 24), przezroczyste ikony ćwiczeń (4.48.0)
- `5a77f1c` 2026-09-30 — Menu dolne: stała szerokość 336 (odstępy 22 px), grubszy glif Treningu (4.48.0)
- `805b2b3` 2026-09-30 — Menu dolne: przywrócone 77% krycia nieaktywnych ikon (4.48.0)
- `9133740` 2026-09-30 — Trening: kafle „Wybierz inne ćwiczenie” i „Dodaj ćwiczenie” wg Figmy (4.48.0)
- `8bfaac3` 2026-09-30 — Trening: poprawki po przeglądzie kodu — ostrzeżenie o niezapisanych zmianach, linijka pod palcem, zegar od nowa każdego dnia, drobne błędy (4.48.0)
- wpis z listą commitów dodany w commicie tuż przed pushem (hash w kolejnej wersji)

### 4.47.21 · PATCH · 2026-09-29

Bez wpisu „Co nowego” (funkcja natywna).

- **Okno „Nowa wersja Mekkio” w apce natywnej.** Nowy plik `version.json` (w `dist/` przez `build-web.sh`) trzyma numer najnowszego buildu iOS i link (`itms-beta://testflight.apple.com/join/HUNzwchQ`, po premierze link do App Store). `checkNativeUpdate()` przy starcie (3 s, po ekranie ładowania) i przy powrocie do apki (co najmniej 5 min odstępu) porównuje go z `App.getInfo().build`; plik pobiera przez `CapacitorHttp` (brak CORS dla `capacitor://localhost`). Systemowy alert z `@capacitor/dialog`: „Aktualizuj” otwiera TestFlight, „Później” wycisza ten build na 12 h (`fitlog_update_snooze_v1`). **Zasada:** `version.json` podbijać w pushu PO wgraniu i przetworzeniu buildu, nie wcześniej.

**Commity:**

- `f624075` 2026-09-29 — „Periodyzacja falująca” → „Zmienna intensywność” (4.47.20)
- `310da49` 2026-09-29 — Build 20 (4.47.20)
- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)

### 4.47.20 · PATCH · 2026-09-29

Bez wpisu „Co nowego” (zmiana nazwy).

- Przełącznik „Periodyzacja falująca” w Kreatorze nazywa się teraz **„Zmienna intensywność”** (EN: „Variable intensity”), z prostszym opisem. W kodzie bez zmian (`plan.periodized`, klasy `pev2-periodize-*`). Stare wpisy w „Historii zmian” zostają z dawną nazwą.

**Commity:**

- `442f64f` 2026-09-29 — Periodyzacja falująca synchronizuje się z chmurą (kolumna plans.periodized) (4.47.19, build 19)
- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)

### 4.47.19 · PATCH · 2026-09-29

Bez wpisu „Co nowego” (poprawka).

- **Periodyzacja falująca sama się wyłączała.** Flaga `plan.periodized` nigdy nie trafiała do chmury: `cloudPlanRow()` jej nie wysyłał, tabela `plans` nie miała kolumny, a pull budował plan z wiersza bez niej. Na tym samym urządzeniu ratował ją spread lokalnego planu, ale po wylogowaniu i zalogowaniu albo na drugim urządzeniu (PWA ↔ apka natywna mają osobne dane) plan wracał bez periodyzacji. Nowa kolumna `plans.periodized boolean not null default false` (migracja na produkcji + `supabase-schema.sql`), wysyłana w `cloudPlanRow()` (więc wchodzi też do `planSig` i sam przełącznik oznacza plan do wysłania) i czytana przy pullu. Starsze wersje apki wysyłają upsert bez tej kolumny, więc jej nie zerują.

**Commity:**

- `cd50200` 2026-09-29 — Dymki według Figmy, „Pobierz moje dane” dla zalogowanych, eksport przez arkusz udostępniania, PrivacyInfo, Geist lokalnie (4.47.18, build 18)
- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)

### 4.47.18 · PATCH · 2026-09-29

Bez wpisu „Co nowego” (poprawki wyglądu i apki natywnej).

- **Dymek `toast()` według Figmy 448:5703:** czarne tło, tekst #fdfbff Geist 12 px do lewej, promień 8,65 px, szerokość `min(349px, 100% − 40px)`. Interlinia 1,35 zamiast figmowych 12,12 px, żeby dłuższy komunikat w dwóch liniach był czytelny.
- **Kopia zapasowa zależna od konta:** zalogowany widzi sekcję „Twoje dane” z „Pobierz moje dane” (eksport, RODO art. 20), bez importu; gość bez zmian (kopia + import). `.acct-row[hidden]` naprawione (display:flex nadpisywał `hidden`). Polityka prywatności zaktualizowana.
- **Eksport w apce natywnej:** WKWebView ignorował `<a download>`, a apka i tak pokazywała „Kopia zapasowa pobrana”. Teraz plik idzie przez `@capacitor/filesystem` (katalog cache) do systemowego arkusza udostępniania (`@capacitor/share`).
- **`PrivacyInfo.xcprivacy`** w targecie App: brak śledzenia, FileTimestamp C617.1 (Filesystem nie ma własnego manifestu), zbierane dane zgodne z App Privacy (e-mail, imię, ID, zdrowie, fitness, treści użytkownika; wszystko App Functionality).
- **Geist lokalnie** (`vendor/geist/`, latin + latin-ext, font zmienny 300–900) zamiast Google Fonts: poprawna czcionka offline i w apce natywnej bez żądania sieciowego.

**Commity:**

- `2ff1e40` 2026-09-29 — Kalorie z zegarka: ikona zegarka i etykieta „z zegarka” zamiast „szacunek” (4.47.17, build 17)
- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)

### 4.47.17 · PATCH · 2026-09-29

Bez wpisu „Co nowego” (funkcja natywna).

- **Kalorie z zegarka nie są już podpisane „szacunek”.** Karta treningu w Historii pokazuje ikonę zegarka (nowa ikona `watch` z Phosphora w `PH`) i „z zegarka”; przy ręcznej poprawce przekreślona wartość bazowa to „zegarek N” zamiast „szac. N”. Ekran gratulacji (`refreshGymFinKcal`) po dopasowaniu: „Kalorie · z zegarka” z ikoną. Okno edycji kalorii zmienia podtytuł i zastrzeżenie, gdy trening ma `kcalWatch`.

**Commity:**

- `9f612db` 2026-09-29 — Apple Zdrowie: waga czytana zawsze z 90 dni, wpisy oznaczone src:health (4.47.16, build 16)
- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)

### 4.47.16 · PATCH · 2026-09-29

Bez wpisu „Co nowego” (poprawka funkcji natywnej).

- **Waga ze Zdrowia nie trafiała do dziennika** (test na iPhonie z wagą Xiaomi): kursor `weightSince` przesuwał się do przodu także wtedy, gdy pierwsze zapytanie nic nie zwróciło, więc pomiary z 15/22/24.09 zostały pominięte na stałe. Do tego Xiaomi dosyła pomiary późno i ze starym znacznikiem czasu, czego kursor też nie łapał. Teraz każdy sync czyta całe ostatnie 90 dni; wpisy dodane ze Zdrowia mają `src:"health"` i aktualizują się nowszym pomiarem z tego dnia, a ręczna edycja (`logWeight`) zdejmuje znacznik, więc ręczny wpis dalej wygrywa. `weightSince` usunięte.
- `saveHealthSheet`: błąd przy syncu albo odświeżaniu ekranu nie blokuje już komunikatu po „Zapisz” (wcześniej nie pojawiał się żaden).

**Commity:**

- `c81a38c` 2026-09-29 — Build 15 (4.47.15)
- `2c85091` 2026-09-29 — Linki do polityki w apce natywnej przez in-app Safari; opinie z tematem i Reply-To (4.47.15)
- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)

### 4.47.15 · PATCH · 2026-09-29

Bez wpisu „Co nowego” (poprawki).

- **Linki `target="_blank"` w apce natywnej nic nie robiły** (WKWebView nie otwiera nowych okien) — dotyczyło „Polityka Prywatności” w panelu konta i w oknie logowania. Globalny handler kliknięć (tylko `IS_NATIVE`) otwiera takie linki w in-app Safari (`@capacitor/browser`), adres rozwiązywany względem `https://app.mekkio.app/`.
- **Opinie → support@mekkio.app:** wspólny `feedbackPayload()` dla obu formularzy; `_subject` „Mekkio · {Błąd|Pomysł|Inne} · v{wersja}”, nowe pole `platforma`, a u zalogowanego `email` (Formspree używa go jako Reply-To, więc odpowiedź z Gmaila idzie wprost do użytkownika). Adres docelowy ustawia się w panelu Formspree (formularz `xkjwaqpo`), nie w kodzie.
- Polityka Prywatności: Formspree dopisany do podmiotów przetwarzających.

**Commity:**

- `b546057` 2026-09-29 — Apple Zdrowie: waga i kalorie z zegarka (4.47.14, build 14)
- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)

### 4.47.14 · PATCH · 2026-09-29

Bez wpisu „Co nowego” (funkcja tylko w apce natywnej, w wersji web nic się nie zmienia).

**Apple Zdrowie (HealthKit, tylko odczyt).** Wtyczka `capacitor-health` 8.4.0 (`capPlugin('HealthPlugin')`), entitlement `com.apple.developer.healthkit`, `NSHealthShareUsageDescription` (+ `NSHealthUpdateUsageDescription` „nic nie zapisuje”, na wypadek walidacji binarki). Panel konta → sekcja „Apple Zdrowie” (tylko `IS_NATIVE`) → `#healthSheet` (przełącznik + opis danych, zgoda RODO art. 9, podpowiedź o Garminie/Polarze). `syncHealthData()`:
1. **Waga** → `weightLog`: najnowszy pomiar z każdego dnia, dni wpisane ręcznie wygrywają; przy każdym syncu całe ostatnie 90 dni (od 4.47.16; wpisy ze Zdrowia oznaczone `src:"health"` aktualizują się, ręczne nie). Przez `weight_log` trafia do chmury.
2. **Kalorie z zegarka** → nowe pole `kcalWatch` (+ `kcalWatchSrc`) na treningu z ostatnich 14 dni, dopasowanie po nakładaniu się czasu (≥ 50% krótszego z dwóch) z DOWOLNEGO źródła w Zdrowiu (Apple Watch, Garmin Connect, Polar Flow…). Okno czasowe: nowe `startedAt`/`endedAt` zapisywane w `saveWorkout()`, dla starszych treningów fallback: czas zapisu z `id` minus `durationMin`. Priorytet wyświetlania: `kcalUser` > `kcalWatch` > szacunek; `kcalWatch` uczy też osobisty mnożnik kalorii (`kcalEditRatios`). „Wróć do…” w arkuszu kalorii wraca do odczytu z zegarka, jeśli jest. Pola lokalne, nie w `cloudWorkoutRow`.
3. Uruchamiane: przy starcie, przy powrocie do apki (`visibilitychange`, throttle 60 s) i 10 s po zapisaniu treningu — bo Garmin/Polar docierają do Zdrowia z opóźnieniem. Brak danych = normalny stan (iOS nie mówi, czy odmówiono odczytu).
4. **Nic z tego nie idzie do Trenera AI** (payload `last_workout_summary` nie zawiera kcal ani wagi ciała) — wymóg 5.1.3.

Polityka Prywatności zaktualizowana (29.09): sekcja Apple Zdrowie, podstawa art. 9 ust. 2 lit. a RODO, Apple jako podmiot (logowanie + cofnięcie autoryzacji), Google Workspace do maili. Logika dopasowania sprawdzona w przeglądarce na atrapie wtyczki (Apple Watch, Garmin, brak dopasowania, waga vs wpis ręczny). **Do zrobienia w App Store Connect:** zmienić w notatkach dla recenzenta zdanie „No HealthKit access is requested”.

**Commity:**

- `5b5b280` 2026-09-29 — Usunięcie tymczasowej diagnostyki Apple (4.47.13)
- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)

### 4.47.13 · PATCH · 2026-09-29

Bez wpisu „Co nowego” (sprzątanie po diagnostyce).

**5.1.1(v) potwierdzone na żywo (build 13):** logowanie Apple → wiersz w `apple_tokens` → „Usuń konto” → `delete-account` unieważnił token u Apple (mail od Apple „Aplikacja Mekkio odrzuciła funkcję Zaloguj się, używając konta Apple”, Mekkio zniknęło z „Aplikacje korzystające z Apple ID”), w bazie zero wierszy w `auth.users`/`apple_tokens`/`plans` dla tego konta. Usunięte tymczasowe `appleDebugLog()`, `showAppleDebugLog()` i wiersz „🐞 Debug Apple” z 4.47.10–4.47.11; `storeAppleToken()` przy nieudanym zapisie loguje teraz do konsoli treść odpowiedzi (`{ok:false, reason}`), `await` przed `closeAuthSheet()` zostaje. Klucz `fitlog_apple_debug_v1` może zostać w localStorage testerów builda 12–13 (nieszkodliwy).

**Commity:**

- `4aad8ac` 2026-09-29 — Dialog „Usunąć konto?” nad panelem konta (4.47.12)
- `255044c` 2026-09-29 — Build 13
- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)

### 4.47.12 · PATCH · 2026-09-29

Bez wpisu „Co nowego” (poprawka warstw).

„Usuń konto” w panelu konta „nic nie robiło”: `mConfirm()` otwierał `#mConfirmOverlay` (`.onboard-overlay`, `z-index:90`) **pod** panelem konta (`.acct-overlay`, `z-index:95`), więc dialog „Usunąć konto?” był niewidoczny. Ten sam rodzaj błędu co toast w 4.47.6. `#mConfirmOverlay{z-index:9650}` — nad arkuszami konta (9600), pod toastem (9700). Przy okazji potwierdzona przyczyna pustego `apple_tokens`: log diagnostyczny z 4.47.11 pokazał `db_upsert_failed` — projekt nie nadaje automatycznie uprawnień DML nowym tabelom, `service_role` nie miał `SELECT/INSERT/UPDATE/DELETE` na `apple_tokens`. Naprawione `GRANT` w bazie i w `supabase-schema.sql` (`b8b550f`); zapis tokenu potwierdzony na żywo (`{"ok":true}`, wiersz w bazie). Tymczasowy „🐞 Debug Apple” zostaje do końca testu usuwania konta.

**Commity:**

- `b8b550f` 2026-09-29 — apple_tokens: GRANT dla service_role
- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)

### 4.47.11 · PATCH · 2026-09-29

Bez wpisu „Co nowego” (build diagnostyczny, do usunięcia po znalezieniu przyczyny).

Toasty z 4.47.10 nie zadziałały — użytkownik nie zobaczył żadnego, mimo potwierdzonego świeżego logowania (Edge Function logi pokazują zero wywołań `apple-store-token`, ale sam system logów Supabase też nie pokazywał ŻADNEJ aktywności z ostatniej godziny, więc podejrzenie o opóźnienie w logach, nie tylko o brakujące żądanie). Toast mógł zniknąć pod pełnoekranowym dialogiem „Dane innego konta” albo zostać ucięty przez `location.reload()` zanim zdążył się pokazać. Zamiana na trwalszy mechanizm: `appleDebugLog(step, extra)` zapisuje każdy krok (`authorize_ok` z długością `authorizationCode`/`identityToken`, `signin_ok`, `store_start`, `store_no_session`, `store_fetch_done` ze statusem HTTP i treścią odpowiedzi, `store_fetch_threw`, `outer_catch`) do `localStorage` (`fitlog_apple_debug_v1`, ostatnie 12 wpisów) — zapis jest synchroniczny, więc przeżywa reload. Nowy tymczasowy wiersz „🐞 Debug Apple” w panelu konta (`showAppleDebugLog()`) pokazuje log przez `alert()` — blokujący, nie znika sam, nie da się go przegapić ani ubić reloadem.

**Commity:**

- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)
- poprzedni wpis (4.47.10): `02a1f52` 2026-09-29 — Build diagnostyczny: toast pokazujący status zapisu tokenu Apple

### 4.47.10 · PATCH · 2026-09-29

Bez wpisu „Co nowego” (build diagnostyczny, do usunięcia po znalezieniu przyczyny).

`await` z 4.47.9 nie pomógł — logi Edge Functions pokazują **zero** żądań do `apple-store-token` mimo potwierdzonego, świeżego logowania Apple (dialog „Dane innego konta” + `last_sign_in_at` zgodny co do sekundy). Skoro żądanie nigdy nie wychodzi z klienta, podejrzenie pada na `response.authorizationCode` — być może puste przy ponownym uwierzytelnieniu tym samym Apple ID, którego apka już wcześniej używała. Dodane tymczasowe `toast()` (oznaczone `// TYMCZASOWE` w kodzie): brak kodu → komunikat od razu; obecny kod → wynik zapisu (status HTTP + treść odpowiedzi) 2,4 s po zamknięciu arkusza logowania, żeby nie nadpisał się z innym komunikatem. **Do usunięcia w następnej wersji, gdy przyczyna się potwierdzi.**

**Commity:**

- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)
- poprzedni wpis (4.47.9): `682ac1b` 2026-09-29 — Napraw ucinany zapis tokenu Apple przy przeładowaniu

### 4.47.9 · PATCH · 2026-09-29

Bez wpisu „Co nowego” (poprawka niewidocznego błędu z 4.47.7).

Testowe logowanie na buildzie 8 wykazało, że `apple_tokens` zostawało puste mimo poprawnie działającego logowania Apple — `storeAppleToken()` był wywołany jako fire-and-forget (bez `await`), a `signInWithIdToken()`'s zdarzenie `SIGNED_IN` potrafi natychmiast doprowadzić do dialogu „Dane innego konta” (`syncCloudData()`) i `location.reload()` w reakcji na „Zastąp” — przeładowanie strony ucina każde niedokończone żądanie sieciowe, w tym wysyłkę tokenu do `apple-store-token`. `nativeSignInWithApple()` teraz robi `await storeAppleToken(...)` przed `closeAuthSheet()`, więc zapis tokenu (albo jego udokumentowana porażka w logach) kończy się, zanim cokolwiek innego może przeładować stronę. `storeAppleToken()` nadal połyka własne błędy, więc `await` niczego nie blokuje poza opóźnieniem zamknięcia arkusza o czas jednej wymiany z Apple.

**Commity:**

- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)
- poprzedni wpis (4.47.8): `fb44c05` 2026-09-28 — Przypomnienie o treningu — lokalne powiadomienia (guideline 4.2)

### 4.47.8 · PATCH · 2026-09-28

Bez wpisu „Co nowego” (w wersji web nic się nie zmienia — funkcja tylko w apce natywnej).

Druga funkcja natywna pod guideline 4.2 (po haptyce): **przypomnienie o treningu**, lokalne powiadomienie przez `@capacitor/local-notifications`. Panel konta → nowa sekcja „Powiadomienia” (widoczna tylko gdy `IS_NATIVE`, ukryta na web/PWA) → `#reminderSheet` (wzorzec `editKcalSheet`): przełącznik + godzina. Dni bierze z `planActiveDays()` aktywnego planu, mapowane na konwencję iOS (`weekday`, 1 = niedziela). `scheduleWorkoutReminders()` przelicza wszystko od zera (cancel-all + reschedule) przy starcie apki i przy zapisie arkusza — celowo NIE na żywo przy każdej zmianie planu (dużo miejsc mutuje `starredPlanId`/`schedule`; hint w arkuszu mówi, że dni są z obecnego planu). Zgoda systemowa proszona dopiero przy włączeniu przełącznika (`requestPermissions()`); odmowa → toast z odesłaniem do Ustawień. Nowy toggle CSS (`.acct-toggle*`) zgodny z tokenami ruchu: kolor przez `ease`, pozycja gałki przez `var(--m-dur-quick) var(--m-ease)`.

**Commity:**

- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)
- poprzedni wpis (4.47.7): `fbb5177` 2026-09-28 — Unieważnianie Sign in with Apple przy usuwaniu konta (5.1.1(v))

### 4.47.7 · PATCH · 2026-09-28

Bez wpisu „Co nowego” (wymóg App Store, niewidoczny dla użytkownika).

Guideline 5.1.1(v): usuwanie konta musi też unieważniać autoryzację Sign in with Apple, inaczej Mekkio zostaje widoczne w „Apps Using Your Apple ID” mimo skasowanego konta. Nowa tabela `apple_tokens` (`supabase-schema.sql`) — refresh token Apple, bez żadnej policy dla `anon`/`authenticated`, czyta/pisze go wyłącznie `service_role`. `supabase/functions/_shared/apple.ts`: podpisuje świeży ES256 `client_secret` (JWT) do endpointów Apple przy każdym wywołaniu — bez 6-miesięcznej rotacji, w przeciwieństwie do sekretu Supabase; wymaga sekretów `APPLE_TEAM_ID`/`APPLE_KEY_ID`/`APPLE_PRIVATE_KEY` (ten sam klucz `.p8` co provider Apple w Supabase). Nowa funkcja `apple-store-token`: po natywnym logowaniu Apple `nativeSignInWithApple()` wysyła jednorazowy `authorizationCode` (wcześniej odrzucany), funkcja wymienia go u Apple na `refresh_token` i zapisuje w `apple_tokens`. `delete-account`: przed skasowaniem konta odczytuje ten token i woła `POST /auth/revoke` u Apple; błąd niekrytyczny — usunięcie konta (RODO) i tak przechodzi dalej. Całość bez wpływu na konta logujące się e-mailem albo Google. **Wymaga ręcznej konfiguracji w Supabase (sekrety Edge Functions) i weryfikacji na prawdziwym Apple ID przed wysłaniem do App Review — patrz notatka w pamięci projektu.**

**Commity:**

- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)
- poprzedni wpis (4.47.6): `6dba7c3` 2026-09-28 — Napraw niewidoczny toast pod arkuszami konta

### 4.47.6 · PATCH · 2026-09-28

Bez wpisu „Co nowego” (poprawka widoczności).

Toast (`.toast`, potwierdzenia typu „Wysłaliśmy link do resetu hasła”) miał `z-index:50`, a arkusze panelu konta (`#authSheet`, `#weightSheet` itd.) są celowo podniesione na `z-index:9600`. Każdy toast wywołany przy otwartym arkuszu konta renderował się pod nim, więc był niewidoczny — złapane przy teście resetu hasła (4.47.5): po kliknięciu „Zapomniałeś hasła?” nic nie było widać, mimo że mail poszedł. `.toast` → `z-index:9700`. Przy okazji `#newPasswordSheet` (nowy w 4.47.5) dopisany do listy arkuszy z `z-index:9600` — wcześniej pominięty.

**Commity:**

- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)
- poprzedni wpis (4.47.5): `f2ec4a8` 2026-09-28 — Reset hasła: ekran „Nowe hasło” po powrocie z linku, redirectTo

### 4.47.5 · PATCH · 2026-09-28

Bez wpisu „Co nowego” (naprawa resetu hasła).

Reset hasła nigdy nie działał do końca: `requestPasswordReset()` tylko wysyłał maila, a po powrocie z linku nie było żadnego miejsca na nowe hasło. Teraz: `onAuthStateChange` łapie `PASSWORD_RECOVERY` i otwiera `#newPasswordSheet` („NOWE HASŁO”, dwa pola, `submitNewPassword()` → `auth.updateUser({password})`, walidacja min. 6 znaków i zgodności, komunikaty PL, w tym wygasły link). `resetPasswordForEmail` dostaje `redirectTo`: w apce natywnej deep link `app.mekkio://auth-callback` (kod PKCE wymienia istniejący listener `appUrlOpen`), w przeglądarce adres bieżącej strony. Sheet dopisany do `ACCT_SHEETS` i `mSheetDrag`. Wymaga w Supabase: Site URL `https://app.mekkio.app`, w Redirect URLs `https://app.mekkio.app/**` i `app.mekkio://auth-callback`, własny SMTP (od tego zależą też szablony maili z `supabase/email-templates/`).

**Commity:**

- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)
- poprzedni wpis (4.47.4): `4f65903` 2026-09-28 — Szablony maili Supabase w barwach Mekkio + logo do maili, `8a000f6` — Zastrzeżenia zdrowotne przy kaloriach i Trenerze AI

### 4.47.4 · PATCH · 2026-09-28

Bez wpisu „Co nowego” (drobny druk).

Zastrzeżenia zdrowotne pod wymagania App Store (kalorie i porady AI): `.ai-popup-note` pod analizą w oknie Trenera AI, `.acct-hint` pod sekcją „Trener AI” w panelu konta i pod polem kalorii w `#editKcalSheet`. Teksty PL, bez wersji EN (te ekrany jeszcze bez `T_EN`). TestFlight build **1.0 (5)** poszedł bez tych zmian, następny build (6) je zawiera.

**Commity:**

- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)
- poprzedni wpis (4.47.3): `ff14f75` 2026-09-28 — Haptyka: nowy rekord osobno od zwykłego końca, ostrzeżenie przy usuwaniu (build 5)

### 4.47.3 · PATCH · 2026-09-28

Bez wpisu „Co nowego” (drobne poprawki).

- `mConfirm({title,text,ok,cancel,danger})`: własne okno tak/nie (`#mConfirmOverlay`, wzór `.onboard-box`) zamiast `confirm()` przy zmianie konta i usuwaniu konta. W apce natywnej iOS `confirm()` pokazywało angielskie „Cancel/Ok”. Pozostałe `confirm()` (usuwanie planu, wpisu, czyszczenie dni) jeszcze systemowe.
- Nieaktualne teksty „dane tylko na tym urządzeniu”: `onboardNote` (PL+EN) zachęca do konta; `#acctBackupHint` zależy od `cloudSession`.
- supabase-js 2.117.2 w `vendor/` (bajt w bajt jak z jsDelivr, sha384 zgodny z poprzednim SRI), ładowany lokalnie; `build-web.sh` kopiuje `vendor/`.
- `haptic(kind)` przez `@capacitor/haptics` (tylko apka natywna): medium przy pierwszym zapisie ćwiczenia, light przy edycji, success na ekranie końca treningu. TestFlight build **1.0 (4)**.

**Commity:**

- `52a7322` 2026-09-28 — Natywne logowanie Apple i Google w repo (4.47.2)
- `7ca46a1` 2026-09-28 — Polskie okna potwierdzenia konta, aktualne teksty o chmurze, supabase-js lokalnie
- `2e1e6bf` 2026-09-28 — Haptyki w apce natywnej (build 4)
- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)

### 4.47.2 · PATCH · 2026-09-28

Bez wpisu „Co nowego” (w wersji web nic się nie zmienia).

Natywne logowanie w apce iOS (TestFlight build **1.0 (3)**, przetestowane na iPhonie). Apple: systemowe okno przez `@capacitor-community/apple-sign-in`, nonce SHA-256, `signInWithIdToken` (client ID `app.mekkio`). Google: in-app Safari (`@capacitor/browser`) + deep link `app.mekkio://auth-callback` (dodany w Supabase Redirect URLs), klient Supabase w trybie PKCE tylko w apce natywnej, `exchangeCodeForSession` w listenerze `appUrlOpen`. Pluginy przez `Capacitor.Plugins` (`capPlugin()`), bo bez bundlera nie ma `Capacitor.registerPlugin`. Entitlement Sign in with Apple, schemat URL `app.mekkio`. Build 2 miał tymczasowo ukryte przyciski OAuth w apce natywnej (`917518f`), build 3 je przywraca. Do poprawy: okno „dane innego konta” (`confirm()`) ma w apce natywnej angielskie „Cancel/Ok”.

**Commity:**

- `98716d6` 2026-09-28 — Powłoka natywna iOS w repo (4.47.1)
- `917518f` 2026-09-28 — Natywna apka: ukryte logowanie Apple/Google do czasu wersji natywnej (build 2)
- `46364db` 2026-09-28 — Natywne logowanie Apple i Google w apce iOS (build 3)
- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)

### 4.47.1 · PATCH · 2026-09-28

Bez wpisu „Co nowego” (w wersji web nic się nie zmienia).

Powłoka natywna iOS (Capacitor 8, SPM) w `native/`, bundle `app.mekkio`, team `RRFD32759F`. `npm run sync` (w `native/`) buduje `dist/`, kopiuje do `native/www` i synchronizuje projekt Xcode. `IS_NATIVE` (`window.Capacitor`) w `index.html` wyłącza service worker i prompt instalacji (`isStandaloneApp()` zwraca true). Ikona 1024 z `icon-512.png`, splash #FF3300 z wordmarkiem, tło webview #FF3300, tylko iPhone w pionie, `ITSAppUsesNonExemptEncryption=false`. Pierwszy build **1.0 (1)** wysłany do App Store Connect (TestFlight). W apce natywnej działa na razie tylko logowanie e-mailem.

**Commity:**

- `ce7e720` 2026-09-28 — Logowanie przez Apple (4.47.0)
- `0663aca` 2026-09-28 — Powłoka Capacitor 8 (iOS, app.mekkio) w native/
- `93846d4` 2026-09-28 — Natywna apka: ikona, pomarańczowy ekran startowy, podpisywanie
- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)

### 4.47.0 · MINOR · 2026-09-28

**Dla użytkownika (wpis „Co nowego”):**

> **Logowanie przez Apple.** Zalogujesz się teraz przez Apple: jedno dotknięcie i Face ID. Możesz też ukryć swój e-mail. Apple poda nam wtedy losowy adres, a treningi i tak zobaczysz na każdym swoim urządzeniu.

Czarny przycisk „Kontynuuj z Apple” nad Google w `#authSheet` (Apple wymaga co najmniej równej widoczności). `signInWithGoogle()` → `signInWithOAuthProvider(provider)`. Adres przekaźnikowy `@privaterelay.appleid.com` pokazany w panelu konta jako „Ukryty e-mail (Apple)”. Konfiguracja: Services ID `app.mekkio.web` (domena i callback Supabase), klucz `CYPKZ2CHPZ` (.p8 poza repo, `*.p8` w `.gitignore`), Team `RRFD32759F`, Supabase Apple provider z Client IDs `app.mekkio.web,app.mekkio`. **Client secret (JWT z .p8) wygasa 2027-03-30**, trzeba go wygenerować ponownie i podmienić w Supabase. Unieważnianie tokenu Apple przy usuwaniu konta (5.1.1(v)) jeszcze niezrobione, potrzebne przed App Store.

Przy okazji (bez zmiany wersji): hosting przeniesiony na Cloudflare Workers, **app.mekkio.app** (repo `mekkio`, `wrangler.jsonc`, `scripts/build-web.sh`); `mekkio.app` i `www` przekierowują tam 302; `github.io/thryve` zostaje lustrem dla starych ikon; meta tagi podglądu linków wskazują na app.mekkio.app.

**Commity:**

- `32d7823` 2026-09-28 — Skrypt budujący dla Cloudflare Pages (app.mekkio.app)
- `3ebe639` 2026-09-28 — Konfiguracja Cloudflare Workers (static assets) dla app.mekkio.app
- `ab5f1b8` 2026-09-28 — CHANGELOG: hosting na app.mekkio.app + lustro github.io/thryve
- `1827be4` 2026-09-28 — Meta tagi podglądu linków wskazują na app.mekkio.app
- `bdbcbb2` 2026-09-28 — Logowanie przez Apple w arkuszu logowania
- `a920b9f` 2026-09-28 — Zrobione ćwiczenie: ptaszek w rogu + mocniejsze wyszarzenie (4.46.0)
- wpis dodany w commicie z podbiciem wersji (hash w kolejnej wersji)

### 4.46.0 · MINOR · 2026-09-28

**Dla użytkownika (wpis „Co nowego”):**

> **Ptaszek przy zrobionym ćwiczeniu.** Na ekranie GYM zrobione ćwiczenie ma teraz pomarańczowy ptaszek w rogu kafla, a jego ikona i nazwa są mocniej wyszarzone. Od razu widać, co masz już za sobą.

Stan `added` w `buildExerciseTileV2()` (jedyne źródło: siatka GYM, ćwiczenie w bieżącej sesji) nie przyciemnia już całego kafla (`grayscale` + `opacity:.5`), tylko ikonę i etykietę (`opacity:.28`). Białe tło kafla zostaje, więc nie zlewa się z lawendowym panelem. W rogu `.gymv2-tile-done` z `PLAN_EX_CHECK_SVG` (22 px), wybrany wariant D z symulacji. Przy okazji 12 ikon z testu `PNG_ORANGE` wróciło do szarych.

**Commity:**

- `c6f204a` 2026-09-28 — Przywróć szare ikony zamiast testowych pomarańczowych
- wpis dodany w tym samym commicie co zmiana stanu „zrobione” (hash w kolejnej wersji)

### 4.45.2 · PATCH · 2026-09-25

Bez wpisu „Co nowego” (dokończenie podmiany ikon z 4.43.0).

Statystyki (kafle „Progres ćwiczeń”, 40 px) i lista ćwiczeń w Historii (30 px) pokazywały jeszcze stare płaskie SVG. `statsV2ExerciseIconSvg()` → `statsV2ExerciseIconHtml()`: ta sama kolejność co `buildExerciseTileV2()` (PNG z `icons/exercises/`, potem stare SVG, własne ćwiczenie → `own_excercise.png` zamiast `PH.barbell`), plus jawne wymiary `<img>` w obu kontenerach. Zmiana funkcji trafiła przypadkiem już do `f9a9892` (commit z 4.45.1 zrobiony z równoległej sesji), CSS rozmiarów dopiero tutaj.

**Commity (1):**

- `eb63741` 2026-09-25 — Nowe ikony PNG także w Statystykach i Historii (4.45.2)

### 4.45.1 · PATCH · 2026-09-25

**Dla użytkownika (wpis „Co nowego”):**

> Zdjęcie profilowe zapisuje się teraz na koncie, więc po zalogowaniu na innym telefonie zobaczysz je od razu.

Zdjęcie jest trzymane w nowej kolumnie `profiles.avatar` (data URL JPEG 160×160, ~10 KB, limit 200 KB w bazie) i działa jak imię: ostatnia zmiana wygrywa, usunięcie zdjęcia na jednym telefonie usuwa je też na drugim. Apka zapamiętuje, jakie kolumny ma profil w chmurze (`profileCols` w stanie synchronizacji), więc pole dodane w nowszej wersji apki, zanim uruchomiono migrację SQL, zostaje tylko lokalnie zamiast blokować synchronizację wagi i reszty profilu.

**Commity (1):**

- `f9a9892` 2026-09-25 — Synchronizacja zdjęcia profilowego z chmurą (4.45.1) — zawiera też funkcję ikon Statystyk/Historii z 4.45.2

### 4.45.0 · MINOR · 2026-09-25

**Dla użytkownika (wpis „Co nowego”):**

> **Nowa ikona aplikacji i ekran startowy.** Ikona na ekranie głównym i w Safari to teraz znak Mekkio na pomarańczowym tle. Ekran startowy po uruchomieniu dostał ten sam branding — pełny logotyp zamiast starego znaku, bez hasła pod spodem.

**Commity (2):**

- `6238172` 2026-09-25 — Nowa ikona aplikacji + przeprojektowany ekran startowy (Figma 379:8548)
- `9f88790` 2026-09-25 — Test: 12 ikon z akcentem pomarańczowym (PNG_ORANGE)

### 4.44.1 · PATCH · 2026-09-25

Bez wpisu „Co nowego” (zmiana niewidoczna dla użytkownika).

**Commity (2):**

- `b2fef0b` 2026-09-25 — Dodaj dziennik techniczny docs/CHANGELOG.md (wszystkie wersje od 2.1.1) + zasada w CLAUDE.md
- `ecfe0c2` 2026-09-25 — Usuń martwy kod ulubionych ćwiczeń (4.44.1)

### 4.44.0 · MINOR · 2026-09-25

**Dla użytkownika (wpis „Co nowego”):**

> **Ćwiczenia i notatki na koncie.** Własne ćwiczenia i notatki do ćwiczeń zapisują się teraz na koncie, więc zobaczysz je na każdym telefonie, na którym się zalogujesz. Jeśli wcześniej używałeś apki bez konta, po zalogowaniu nic nie przepada: ćwiczenia, notatki, waga i własne plany dołączą do konta.

**Commity (1):**

- `bdaa94e` 2026-09-25 — Sync własnych ćwiczeń i notatek + scalanie przy logowaniu gościa (4.44.0)

### 4.43.1 · PATCH · 2026-09-25

**Dla użytkownika (wpis „Co nowego”):**

> Edycje planów, nowe wpisy wagi, zmiany w profilu i ręczne korekty kalorii zapisują się teraz w chmurze. Wcześniej po ponownym otwarciu apki potrafiły wrócić do starszej wersji.

**Commity (2):**

- `f8691ea` 2026-09-25 — Pierwsze logowanie gościa: scalanie wagi z chmurą po datach zamiast pomijania
- `4b0796a` 2026-09-25 — Poprawki po audycie: sync edycji z chmurą, XSS, SW, limit AI (4.43.1)

### 4.43.0 · MINOR · 2026-09-24

**Dla użytkownika (wpis „Co nowego”):**

> **Nowe ikony ćwiczeń.** Ikony ćwiczeń w BUILDERZE i GYM to teraz renderowane grafiki 3D, nie płaskie linie jak wcześniej — zmiana obejmuje całą bibliotekę, ok. 60 ćwiczeń.

**Commity (4):**

- `ec84824` 2026-09-24 — Odśwież render reverse_pec_deck.png
- `e41ad07` 2026-09-24 — Dopasuj wysokość kafli search/add + napraw wypalone SVG do nowej proporcji
- `4f88387` 2026-09-24 — Ikona 3D dla własnych ćwiczeń (fallback zamiast ph('barbell'))
- `2e659c2` 2026-09-24 — Nowe ikony ćwiczeń: renderowane 3D zamiast płaskich SVG

### 4.42.6 · PATCH · 2026-09-24

**Commity (1):**

- `bbea395` 2026-09-24 — Sheety nad klawiaturą iOS: przypięcie do widocznego obszaru zamiast limitu wysokości

### 4.42.5 · PATCH · 2026-09-23

**Commity (1):**

- `969c4d8` 2026-09-23 — Bump wersji do 4.42.5 (PATCH, bez wpisu w CHANGELOG)

### 4.42.4 · PATCH · 2026-09-23

**Commity (4):**

- `1180383` 2026-09-23 — CLAUDE.md: link do sekcji Motion w Mekkio Design Guide
- `c090fb9` 2026-09-23 — Mekkio motion system: jedno źródło krzywych i czasów animacji
- `e1537ee` 2026-09-23 — Dodaj CLAUDE.md: obowiązkowy wzorzec animacji dla nowych ekranów
- `923b0c2` 2026-09-23 — Bump wersji do 4.42.4 (PATCH, bez wpisu w CHANGELOG)

### 4.42.3 · PATCH · 2026-09-23

**Commity (2):**

- `ff5216f` 2026-09-23 — Sheety: ściąganie w dół za dowolne miejsce panelu, nie tylko za uchwyt
- `5080a66` 2026-09-23 — Bump wersji do 4.42.3 (PATCH, bez wpisu w CHANGELOG)

### 4.42.2 · PATCH · 2026-09-23

**Commity (2):**

- `deabc14` 2026-09-23 — Natywny feeling: działający press na iOS i kaflach, płynne sheety, kulka menu na GPU
- `b6b974f` 2026-09-23 — Bump wersji do 4.42.2 (PATCH, bez wpisu w CHANGELOG)

### 4.42.1 · PATCH · 2026-09-22 → 2026-09-23

**Commity (3):**

- `f281913` 2026-09-23 — Zakładki bez slide'u, tańsze przejścia toastu/kropek/suwaka
- `112bbf8` 2026-09-22 — Dobieraj dynamicznie który wariant zakresu powtórzeń z e-booka pasuje
- `2805917` 2026-09-22 — Bump wersji do 4.42.1 (PATCH, bez wpisu w CHANGELOG)

### 4.42.0 · MINOR · 2026-09-22

**Dla użytkownika (wpis „Co nowego”):**

> **Periodyzacja falująca w Kreatorze.** Nowy przełącznik przy nazwie planu — „Periodyzacja falująca”. Włączony, każde ćwiczenie w dniu rotuje między czterema poziomami intensywności (Max / Objętość / Siła / Gęstość) zamiast trzymać jeden stały zakres powtórzeń. Ćwiczenia złożone w tym samym dniu startują cykl z innego miejsca, więc nie wszystkie wypadają ciężko naraz. W oknie logowania zobaczysz etykietę dzisiejszego poziomu i dopasowaną do niego podpowiedź ciężaru — pierwszy raz na danym poziomie appka szacuje ciężar startowy na podstawie Twoich wyników na innych poziomach.

**Commity (6):**

- `b9025f2` 2026-09-22 — Usuń liczby powtórzeń z czarnej wskazówki periodyzacji
- `5e36f22` 2026-09-22 — Doprecyzuj "1-2 powtórzeń w zapasie" -> "przed upadkiem mięśniowym"
- `c45cd69` 2026-09-22 — Sortuj ad-hoc dodane ćwiczenia w GYM tą samą kolejnością co BUILDER
- `c42bf5d` 2026-09-22 — Ułóż auto-porządkowanie BUILDERA metodą antagonistyczną
- `b57c2a5` 2026-09-22 — Dodaj szacowany ciężar startowy dla nowego poziomu periodyzacji
- `c39ccf9` 2026-09-22 — Dodaj periodyzację falującą (wersje wykonania) do BUILDERA

### 4.41.11 · PATCH · 2026-09-22

**Commity (1):**

- `f7224ef` 2026-09-22 — Rozszerz naprawę powrotu-z-tła: notatka ćwiczenia i przycisk ZAPISZ PLAN

### 4.41.10 · PATCH · 2026-09-22

**Commity (1):**

- `1c80b72` 2026-09-22 — Napraw menu i popup GYM po powrocie z tła, dodaj szkic niezakończonej serii

### 4.41.9 · PATCH · 2026-09-21

**Commity (1):**

- `86518f5` 2026-09-21 — Górny odstęp +5 px pod paskiem statusu (zmienna --top-inset)

### 4.41.8 · PATCH · 2026-09-21

**Commity (1):**

- `629a5c6` 2026-09-21 — Cofnij eksperyment z usunięciem black-translucent (nie usunął paska iOS 27)

### 4.41.7 · PATCH · 2026-09-21

**Commity (1):**

- `b654806` 2026-09-21 — Eksperyment: usuń black-translucent, żeby iOS 27 nie rysował blura nad górą PWA

### 4.41.6 · PATCH · 2026-09-21

**Commity (1):**

- `35fe87b` 2026-09-21 — Usuń skrypt podmieniający theme-color (nie pomógł na jasny pasek iOS 27)

### 4.41.5 · PATCH · 2026-09-21

**Commity (1):**

- `f5851c4` 2026-09-21 — PWA iOS 27: pomarańczowy theme-color na splashu, żeby nie było jasnego paska u góry

### 4.41.4 · PATCH · 2026-09-21

**Commity (1):**

- `17e0354` 2026-09-21 — PWA iOS 27: ciemny theme-color przy otwartym popupie, żeby nie było jasnego paska u góry

### 4.41.3 · PATCH · 2026-09-21

**Commity (1):**

- `5aa5ebc` 2026-09-21 — Postęp tygodniowy: ponad plan liczy się jako np. 3/2, ring robi drugie okrążenie

### 4.41.2 · PATCH · 2026-09-19

**Commity (1):**

- `506c522` 2026-09-19 — Powtórz trening: rozgrzewka na początku i rozciąganie na końcu zawsze

### 4.41.1 · PATCH · 2026-09-19

**Commity (1):**

- `26d368b` 2026-09-19 — Powtórz trening: puste pola serii z podpowiedzią zamiast wpisanych wartości

### 4.41.0 · MINOR · 2026-09-18

**Dla użytkownika (wpis „Co nowego”):**

> Sekcje mają nowe nazwy: GYM to teraz Trening, HISTORY to Dziennik, BUILDER to Kreator, a STATS to Postępy.

**Commity (1):**

- `dc32f21` 2026-09-18 — Zmień nazwy sekcji na czytelniejsze: GYM/HISTORY/BUILDER/STATS -> Trening/Dziennik/Kreator/Postępy

### 4.40.0 · MINOR · 2026-09-17

**Dla użytkownika (wpis „Co nowego”):**

> W panelu konta jest teraz opcja usunięcia konta — kasuje Twoje dane w chmurze (treningi, plany, profil) bezpowrotnie, na wszystkich urządzeniach.

**Commity (2):**

- `62b8e9a` 2026-09-17 — RODO: dodaj Politykę Prywatności
- `31daedf` 2026-09-17 — RODO: dodaj samodzielne usuwanie konta

### 4.39.1 · PATCH · 2026-09-17

**Commity (1):**

- `3950c8a` 2026-09-17 — Napraw zamianę ćwiczenia w Powtórz, zegar treningu i tagi kalisteniki

### 4.39.0 · MINOR · 2026-09-17

**Dla użytkownika (wpis „Co nowego”):**

> **Sugestie Trenera AI przy ćwiczeniach w GYM.** Jeśli Trener AI wskazał dla danego ćwiczenia konkretną wskazówkę na następny trening, zobaczysz ją teraz od razu w oknie logowania serii — fioletowa etykieta „Sugestia Trenera AI” zamiast zwykłej wskazówki. Dla pozostałych ćwiczeń bez zmian.

**Commity (3):**

- `de37e9c` 2026-09-17 — Trener AI popup: usuń tło-kółko za przyciskiem zamknięcia
- `f2036f9` 2026-09-17 — "Co nowego": AI-owe wpisy zawsze na czarnym boxie, rozbite od reszty
- `cd879a2` 2026-09-17 — Bump APP_VERSION to 4.39.0, changelog: sugestie AI w GYM

### 4.38.0 · MINOR · 2026-09-17

**Dla użytkownika (wpis „Co nowego”):**

> **Trener AI: pełny widok i głębsza analiza.** Karta „Trener AI” otwiera teraz pełny widok zamiast rozwijania w miejscu — krótkie podsumowanie treningu, komentarz o ćwiczeniach ze spadkiem sił lub realnym postępem, i czytelna lista konkretnych wskazówek na następny trening, jedna pod drugą. W panelu konta możesz ustawić swój cel treningowy i czego unikać (np. kontuzje) — Trener AI dopasuje sugestie do tego.

**Commity (5):**

- `0c89c01` 2026-09-17 — Dodaj odstęp 14px między ikonką a tekstem "Sugestia Trenera AI"
- `7ddfcce` 2026-09-17 — Wskazówka treningowa: reużyj sugestii Trenera AI, bez nowych wywołań
- `d218f2a` 2026-09-17 — Zwiększ dzienny limit AI z 20 do 25 wywołań
- `1e21958` 2026-09-17 — Napraw: panel Konto przeświecał zza sheeta "Preferencje Trenera AI"
- `2f4078a` 2026-09-17 — Bump APP_VERSION to 4.38.0, changelog: Trener AI update

### 4.37.0 · MINOR · 2026-09-16 → 2026-09-17

**Dla użytkownika (wpis „Co nowego”):**

> **Trener AI na Dashboardzie.** Nowa czarna karta „Trener AI”, zaraz pod podsumowaniem tygodnia. Rozwiń ją, żeby zobaczyć krótkie podsumowanie ostatniego treningu i konkretną sugestię na następny — na przykład ile dorzucić do konkretnego ćwiczenia. Widoczna tylko po zalogowaniu.

**Commity (13):**

- `d38b9e7` 2026-09-17 — Napraw zbędną linię między "Na następny trening" a pierwszym ćwiczeniem
- `55a0f17` 2026-09-17 — Trener AI popup: dopasowanie 1:1 do zaktualizowanego Figma (320:16638)
- `9f0fd93` 2026-09-16 — Trener AI: strukturalny popup — podsumowanie / analiza / lista akcji
- `c2a53b9` 2026-09-16 — Trener AI: 1px ramka wszędzie, poświata -30%, czarna sekcja w koncie
- `28e66e1` 2026-09-16 — Trener AI: rozbudowa pkt 1+2 — trend per ćwiczenie, cele/ograniczenia usera
- `dd78330` 2026-09-16 — Trener AI: przełącz z Haiku na Sonnet 5
- `4efe359` 2026-09-16 — Trener AI popup: usuń kafelki (duplikat Historii), większy font, prostszy język
- `74a6b3c` 2026-09-16 — Trener AI: "pro tip"-owa analiza — balans partii, RPE, fade, 7-dniowy kontekst
- `ff49393` 2026-09-16 — Trener AI: popup zamiast rozwijania w miejscu (mockup)
- `f9b0be1` 2026-09-16 — Zaktualizuj opis w "Co nowego" — ostatni trening, nie ostatni tydzień
- `8862a4d` 2026-09-16 — Trener AI: analiza ostatniego treningu zamiast całego tygodnia
- `a4bdbf5` 2026-09-16 — "Co nowego": karta 4.37.0 w stylu boxa Trener AI, jednorazowo
- `d664300` 2026-09-16 — Bump APP_VERSION to 4.37.0, changelog: Trener AI

### 4.36.3 · PATCH · 2026-09-15 → 2026-09-16

**Commity (9):**

- `abc9e38` 2026-09-16 — Trener AI: 16px padding zawsze, nawet na krótkich telefonach
- `3cb37a6` 2026-09-16 — Fix: zwinięty "Trener AI" czasem blokował scroll do Postępu tygodniowego
- `d1bb6e0` 2026-09-16 — Dashboard scroll: twardy stop bez rubber-bounce, 20px nad menu
- `d38b22e` 2026-09-16 — AI asystent: "Trener AI" akordeon 1:1 z Figmy (node 320:16638)
- `ba7d081` 2026-09-16 — AI asystent: wplecione zasady poprawnej polszczyzny w prompt
- `18b18e7` 2026-09-16 — AI asystent: przenieś kartę wyżej, zmień ton na sugestię treningu
- `7c8ca93` 2026-09-16 — AI asystent Krok 1: czarna karta z narracyjnym podsumowaniem tygodnia
- `5e92cb0` 2026-09-16 — Add AI asystent Krok 0: Edge Function proxy do Anthropic API
- `921133e` 2026-09-15 — Exercise popup: 30px from sheet top to the muscle-group pill

### 4.36.2 · PATCH · 2026-09-15

**Commity (1):**

- `875fcf1` 2026-09-15 — GYM/BUILDER: ZAPISZ TRENING + ZAPISZ PLAN buttons orange, flat

### 4.36.1 · PATCH · 2026-09-15

**Commity (1):**

- `8bd9601` 2026-09-15 — GYM: match plan-card title and EDYTUJ PLAN button to Figma 1:1

### 4.36.0 · MINOR · 2026-09-15

**Dla użytkownika (wpis „Co nowego”):**

> Ekran GYM i kreator planu (BUILDER) nie mają już czerwonego tła pod panelem — teraz są w tym samym liliowym kolorze co reszta apki.

**Commity (2):**

- `d9408bb` 2026-09-15 — BUILDER: drop the red page-bed too, match GYM's lilac panel
- `b78d2c4` 2026-09-15 — GYM: drop the red page-bed, match the app's usual lilac panel color

### 4.35.7 · PATCH · 2026-09-15

**Commity (1):**

- `6aae862` 2026-09-15 — History summary tiles: big numbers to Regular weight

### 4.35.6 · PATCH · 2026-09-15

**Commity (1):**

- `8d7da04` 2026-09-15 — Center the focused Seria card between the top of the screen and the keyboard

### 4.35.5 · PATCH · 2026-09-15

**Commity (1):**

- `e07b9bc` 2026-09-15 — Exercise popup: wider muscle-group pill padding, regular-weight title

### 4.35.4 · PATCH · 2026-09-15

**Commity (1):**

- `a24b00a` 2026-09-15 — Center "Dodaj do treningu" inside .exv2-card — it was hugging the left edge

### 4.35.3 · PATCH · 2026-09-15

**Commity (1):**

- `1b690ec` 2026-09-15 — Fix "Dodaj do treningu" going missing for a beat after closing the keyboard

### 4.35.2 · PATCH · 2026-09-15

**Commity (1):**

- `30afd26` 2026-09-15 — Exercise-logging popup: ride higher, #71747A placeholders, submit button in-flow

### 4.35.1 · PATCH · 2026-09-15

**Commity (2):**

- `0518cd6` 2026-09-15 — Add "Kontynuuj przez Google" sign-in to the auth sheet
- `2695be7` 2026-09-15 — Bump to 4.35.1 (patch — today's cloud-account bug fixes)

### 4.35.0 · MINOR · 2026-09-14 → 2026-09-15

**Dla użytkownika (wpis „Co nowego”):**

> Możesz teraz założyć konto (e-mail + hasło) w panelu konta — Twoje plany, treningi, waga i dane profilu synchronizują się w chmurze. Tryb gościa zostaje, logowanie jest opcjonalne.

**Commity (6):**

- `b0aa4a1` 2026-09-15 — Stop pinning bottom sheets' top to visualViewport — was dragging them upward on Seria 2/3
- `ee9c2e1` 2026-09-15 — Hide the exercise-popup submit button while the iOS keyboard is open
- `b613136` 2026-09-14 — Fix delete not propagating to cloud + a data-loss bug found while testing it
- `6155ba8` 2026-09-15 — Keep bottom sheets from overflowing under the iOS keyboard (needs your phone to confirm)
- `4673bae` 2026-09-14 — Fix: cloud sync was dropping the builtin flag, merging custom plans into "Automatyczne"
- `9067491` 2026-09-14 — Bump to 4.35.0 for the cloud-accounts release

### 4.34.0 · MINOR · 2026-09-11 → 2026-09-14

**Dla użytkownika (wpis „Co nowego”):**

> **Filtr sprzętu to teraz ikony, z animacją menu.** W wyborze ćwiczenia, w BUILDERZE i przy zamianie ćwiczenia w GYM filtr sprzętu pokazuje teraz ikony zamiast napisów — Wszystkie / Hantle / Maszyny / Kettlebell / Kalistenika. Zaznaczenie przesuwa się między nimi tym samym pomarańczowym kółkiem co dolne menu, a nowo wybrana ikonka wskakuje na miejsce z małym obrotem.

**Commity (28):**

- `811235a` 2026-09-14 — Account panel: reflect cloud-sync state in the subtitle/footer copy
- `8d7000d` 2026-09-14 — Cloud account polish: fix login button style, add reminder popup, sync profile data
- `6425faf` 2026-09-14 — Replace one-way migration with real cloud sync (push-unsynced + pull)
- `527e9cd` 2026-09-14 — Add one-time localStorage -> Supabase migration on first cloud login
- `5764d1c` 2026-09-14 — Fix supabase-schema.sql: drop-policy name typo broke re-run idempotency
- `05d8d42` 2026-09-14 — Add Supabase Auth (E0, cloud accounts) — login/signup UI, tested live
- `1321a6e` 2026-09-14 — Onboarding preview: fix text colors to solid #343941 (were muted grey)
- `fe72e76` 2026-09-14 — Onboarding preview: exact gender-chip geometry from Figma (imie/plec/wiek/waga/wzrost now all 1:1)
- `df7b6c3` 2026-09-14 — Onboarding preview: exact ruler/number geometry from the Figma REST API
- `a6aa6e1` 2026-09-12 — Wiek: change age ruler range to 14-80 (was 16-90)
- `6911a87` 2026-09-12 — Fix wzrost overflow + kill Safari's data-detector underline
- `4236034` 2026-09-12 — Bump gym-nav icon size again (46px -> 52px)
- `8c11a42` 2026-09-12 — Bump gym-nav icon size further (36px -> 46px) per Maciej's feedback
- `65d3e38` 2026-09-12 — Bump gym-nav icon size back up; fix ruler snap drift on iOS Safari
- `f52cffa` 2026-09-12 — Fix ruler indicator drift on real devices (all 3 sliders)
- `3f64f26` 2026-09-12 — Onboarding preview: center the progress dots in the topbar
- `e699f74` 2026-09-12 — Onboarding preview: center the wzrost ruler horizontally
- `fd72ed9` 2026-09-12 — Onboarding preview: wzrost ruler rotated 90° from wiek/waga's fixed version
- `c6103e5` 2026-09-12 — Onboarding preview: fix ruler (wiek/waga) per Maciej's screenshot
- `7e09dcd` 2026-09-12 — Onboarding preview: exact typography from Figma (centered, lighter weights)
- `3754350` 2026-09-12 — Add standalone onboarding preview page (imię/płeć/wiek/waga/wzrost)
- `af44fe7` 2026-09-11 — Bottom nav: new GYM icon (Maciej's own SVG)
- `a6a6ee5` 2026-09-11 — Stats: glowing area fill under the YTD volume curve
- `080166b` 2026-09-11 — App icon: new orange mirrored-K mark (favicon, apple-touch-icon, manifest icons)
- `676d12f` 2026-09-11 — Equipment filter: drop the sliding blob, back to a plain color-fade chip
- `11de9da` 2026-09-11 — Equipment filter: tone down the icon animation to a small scale-in
- `5741172` 2026-09-11 — Equipment filter chips: 44px -> 52px, icons 22px -> 26px, matching bottom nav
- `b1616cc` 2026-09-11 — Equipment filter: icon chips with the bottom nav's blob-glide + spin animation (4.34.0)

### 4.33.0 · MINOR · 2026-09-11

**Dla użytkownika (wpis „Co nowego”):**

> **Kalendarz i postęp tygodniowy pokazują zaległości.** Kalendarz w Historii nie kończy się już na dzisiaj — widać cały bieżący miesiąc. Dzień treningowy z planu ma pełny biały obrys, jeśli jest przed nami, i przerywany niebieski, jeśli minął bez wpisu. Zrealizowany trening wypełnia kółko na niebiesko. Ten sam układ dostał widget "Postęp tygodniowy" na Dashboardzie.

**Commity (1):**

- `3596772` 2026-09-11 — Calendar + weekly progress: show missed plan days, not just done/future (4.33.0)

### 4.32.0 · MINOR · 2026-09-11

**Dla użytkownika (wpis „Co nowego”):**

> **Kalistenika w bibliotece ćwiczeń.** 16 nowych ćwiczeń z masą ciała — pompki, podciąganie, przysiady, deska i więcej — z własnymi ikonami. Logowanie serii pokazuje teraz same powtórzenia, bez pola na kilogramy, a Statystyki i ekran podsumowania liczą rekordy i postęp po powtórzeniach zamiast ciężaru.
>
> Filtr sprzętu przy dodawaniu ćwiczenia ma teraz zakładkę „Kalistenika".

**Commity (2):**

- `63f046c` 2026-09-11 — Add "Historia zmian" account panel screen + unify changelog icon
- `2172379` 2026-09-11 — Calisthenics: 16 bodyweight exercises with reps-only logging + stats (4.32.0)

### 4.31.1 · PATCH · 2026-09-10

**Commity (1):**

- `57a088c` 2026-09-10 — Bottom nav: newly-selected icon spins into place alongside the blob glide (4.31.1)

### 4.31.0 · MINOR · 2026-09-10

**Dla użytkownika (wpis „Co nowego”):**

> **Menu na dole płynnie przesuwa zaznaczenie.** Po stuknięciu w zakładkę pomarańczowe kółko nie pojawia się od razu w nowym miejscu — przejeżdża tam z poprzedniej zakładki i dopasowuje rozmiar (kółko GYM jest większe).

**Commity (1):**

- `3623cc6` 2026-09-10 — Bottom nav: one orange indicator that glides + resizes between tabs (4.31.0)

### 4.30.6 · PATCH · 2026-09-10

**Commity (1):**

- `40c0814` 2026-09-10 — Stats carousel: prime the incoming slide before it flies in, no flash-then-replay (4.30.6)

### 4.30.5 · PATCH · 2026-09-10

**Commity (1):**

- `43fbb22` 2026-09-10 — Stats weekly ring: keep the grey comet tail out of the drop shadow (4.30.5)

### 4.30.4 · PATCH · 2026-09-10

**Commity (1):**

- `f0a3a39` 2026-09-10 — Stats weekly ring: head dot lands after the last arc segment, not a fixed 1.1s (4.30.4)

### 4.30.3 · PATCH · 2026-09-10

**Commity (1):**

- `47cd39e` 2026-09-10 — GYM set-logging tick: solid green disc + white check, 22px, centred on the input (4.30.3)

### 4.30.2 · PATCH · 2026-09-10

**Commity (1):**

- `8642cf5` 2026-09-10 — GYM set-logging: dim the placeholder hint + right-side tick per filled set (4.30.2)

### 4.30.1 · PATCH · 2026-09-10

**Commity (1):**

- `603c472` 2026-09-10 — Stats carousel: two-phase accel/decel throw, matching the History calendar (4.30.1)

### 4.30.0 · MINOR · 2026-09-10

**Dla użytkownika (wpis „Co nowego”):**

> **Ikona Historii wraca do dzisiaj.** Kliknięcie ikony Historii w menu zawsze otwiera bieżący miesiąc z zaznaczonym dzisiejszym dniem, nawet gdy wcześniej przewinąłeś kalendarz do innego miesiąca albo roku.
>
> Karuzela wykresów w Statystykach przesuwa się teraz tak jak kalendarz w Historii: karta jedzie za palcem i miękko wyhamowuje na miejscu.

**Commity (1):**

- `1317238` 2026-09-10 — Stats carousel: transform-track drag throw; History icon returns to today (4.30.0)

### 4.29.3 · PATCH · 2026-09-10

**Commity (1):**

- `2055ca1` 2026-09-10 — History: smoother month-change animation — velocity throw, not a fixed cut-off (4.29.3)

### 4.29.2 · PATCH · 2026-09-10

**Commity (1):**

- `79eb89a` 2026-09-10 — History: drag the whole blue calendar card, not just its body (4.29.2)

### 4.29.1 · PATCH · 2026-09-10

**Commity (1):**

- `aee009c` 2026-09-10 — History: the calendar body drags with the finger, not just a post-hoc slide (4.29.1)

### 4.29.0 · MINOR · 2026-09-10

**Dla użytkownika (wpis „Co nowego”):**

> **Przesuwanie miesięcy w Historii.** W Historii zmienisz miesiąc, przesuwając palcem po kalendarzu w lewo lub w prawo. Przewijanie w górę i w dół zostaje bez zmian. Strzałki ‹ › też działają.

**Commity (1):**

- `679e6aa` 2026-09-10 — History: swipe left/right on the calendar to change month (4.29.0)

### 4.28.1 · PATCH · 2026-09-10

**Commity (1):**

- `23cf878` 2026-09-10 — Stats weekly ring: legend "Zrobione" dot uses the comet head colour (4.28.1)

### 4.28.0 · MINOR · 2026-09-10

**Dla użytkownika (wpis „Co nowego”):**

> **Świecąca linia na wykresach.** „Objętość od początku roku” i „Progres ciężaru” w wybranym ćwiczeniu rysują się teraz jak kometa: ogon wtapia się w tło karty, a głowa na ostatnim punkcie jaśnieje do żółci z poświatą. Kropki sesji zostają, każda z cienką obwódką w kolorze karty. Linia rysuje się od ogona do głowy, potem pojawiają się kropki, na końcu wskakują etykiety rekordów.

**Commity (1):**

- `6f27ba2` 2026-09-10 — Stats: comet glowing line on the YTD volume + per-exercise progress charts (4.28.0)

### 4.27.4 · PATCH · 2026-09-10

**Commity (1):**

- `af0db35` 2026-09-10 — Stats weekly ring: over-plan comet flies on continuously past 360° (4.27.4)

### 4.27.3 · PATCH · 2026-09-10

**Commity (1):**

- `db4a6c3` 2026-09-10 — Stats weekly ring: comet starts at 12 o'clock, shadow under the whole comet (4.27.3)

### 4.27.2 · PATCH · 2026-09-10

**Commity (1):**

- `82a04d6` 2026-09-10 — Stats weekly ring: smooth comet gradient, start dot, no mid-ring blob (4.27.2)

### 4.27.1 · PATCH · 2026-09-10

**Commity (1):**

- `8b66948` 2026-09-10 — Stats weekly ring: true angular gradient via arc segments (4.27.1)

### 4.27.0 · MINOR · 2026-09-10

**Dla użytkownika (wpis „Co nowego”):**

> **Pierścień tygodnia jak w zegarku sportowym.** Kiedy nie domykasz planu, pierścień „Postęp tygodniowy” pokazuje kolorowy łuk z przejściem od szarości w pomarańcz i żółć. Kiedy przekroczysz zaplanowaną liczbę treningów, pętla idzie dalej i nachodzi na początek, z delikatnym cieniem. W legendzie zamiast „Zostało” jest wtedy „Ponad plan +N”.

**Commity (1):**

- `3054da4` 2026-09-10 — Stats weekly ring: sports-watch look — gradient arc + overshoot loop (4.27.0)

### 4.26.0 · MINOR · 2026-09-10

**Dla użytkownika (wpis „Co nowego”):**

> **Kalorie uczą się z Twoich poprawek.** Po trzech poprawkach spalonych kalorii aplikacja liczy medianę Twoich korekt i dostraja tym mnożnikiem wszystkie pozostałe szacunki. Cofnięcie poprawek albo zejście poniżej trzech wyłącza dostrajanie. Na ekranie edycji widać, ile poprawek już zebrano i jaki jest mnożnik.
>
> Wykres „Progres ciężaru” rysuje się teraz po kolei: najpierw linia, potem kropki od lewej do prawej, na końcu wskakują etykiety rekordów.

**Commity (1):**

- `1f86998` 2026-09-10 — Calories learn from edits; carousel vertical scroll; chart draw sequence (4.26.0)

### 4.25.1 · PATCH · 2026-09-10

**Commity (1):**

- `30e49e7` 2026-09-10 — Stats carousel: orange YTD panel first, kill the neighbour-card bleed (4.25.1)

### 4.25.0 · MINOR · 2026-09-10

**Dla użytkownika (wpis „Co nowego”):**

> **Statystyki z karuzelą wykresów.** Ekran Statystyki ma teraz karuzelę. Przesuwasz palcem w lewo i prawo między trzema panelami: objętość miesiąc po miesiącu, objętość od początku roku i liczba treningów w miesiącu. Kalorie i masa ciała siedzą nad karuzelą jako dwa stałe kafle ze strzałką trendu w górę albo w dół. Wykresy wjeżdżają z animacją: linia się rysuje, słupki rosną po kolei, kropki pojawiają się na końcu.

**Commity (1):**

- `ae06bb7` 2026-09-10 — Stats: chart carousel + pinned kcards with trend arrows (4.25.0)

### 4.24.2 · PATCH · 2026-09-10

**Commity (1):**

- `812512f` 2026-09-10 — Stats polish: trophy on any record row, dark pills, side-by-side kcards (4.24.2)

### 4.24.1 · PATCH · 2026-09-10

**Commity (1):**

- `8e88964` 2026-09-10 — Stats: yellow dot on every point of the "Progres ciężaru" chart (4.24.1)

### 4.24.0 · MINOR · 2026-09-10

**Dla użytkownika (wpis „Co nowego”):**

> **Nowy sposób liczenia rekordów.** Rekord ćwiczenia liczy się teraz przez szacowany ciężar na jedno powtórzenie (e1RM). Dzięki temu dołożone powtórzenia przy tym samym ciężarze też są progresem, nie tylko wejście na wyższy ciężar. W detalu ćwiczenia w Statystykach masz cztery rekordy: siła, najcięższy ciężar, największa objętość sesji i najdłuższa seria. W historii serii każda sesja pokazuje, który rekord tym razem pobiła.

**Commity (1):**

- `b1e96e9` 2026-09-10 — Stats: exercise records via estimated 1RM + four record types (4.24.0)

### 4.23.2 · PATCH · 2026-09-09

**Commity (1):**

- `e0c5825` 2026-09-09 — GYM: don't start the session clock when loading a repeat (4.23.2)

### 4.23.1 · PATCH · 2026-09-10

**Commity (1):**

- `5aa2964` 2026-09-10 — Plans/History: swipe-left then tap now deletes, not shares (4.23.1)

### 4.23.0 · MINOR · 2026-09-09

**Dla użytkownika (wpis „Co nowego”):**

> **Kopia zapasowa obejmuje całą apkę.** Kopia zapasowa zapisuje teraz też log wagi, dane do kalorii, zdjęcie profilowe, notatki do ćwiczeń i ukryte plany. Wcześniej zostawały tylko na jednym urządzeniu. Zrób świeżą kopię, żeby mieć w niej wszystko.
>
> Poprawka: na krótszych ekranach panel konta bywał ścięty na sekcji „Dane do kalorii”, a wiersze rozjeżdżały się względem karty. Panel przewija się teraz do końca.

**Commity (2):**

- `cf2015f` 2026-09-09 — Account panel: stop flexbox clipping the cards on short screens (4.23.0)
- `8d9ad68` 2026-09-09 — Backup: include weight log, body data, avatar, notes, hidden plans (4.23.0)

### 4.22.1 · PATCH · 2026-09-09

**Commity (1):**

- `86c1bfd` 2026-09-09 — Account panel: clearer backup labels (4.22.1)

### 4.22.0 · MINOR · 2026-09-09

**Dla użytkownika (wpis „Co nowego”):**

> **Kopia zapasowa w panelu konta.** Pobieranie i wgrywanie kopii zapasowej przeniosło się z Historii do panelu konta, do sekcji „Kopia zapasowa”. Nagłówek Historii jest teraz czystszy.

**Commity (1):**

- `e66fd0a` 2026-09-09 — Move backup download/import from History into the account panel (4.22.0)

### 4.21.0 · MINOR · 2026-09-09

**Dla użytkownika (wpis „Co nowego”):**

> **Zdjęcie na avatar.** W panelu konta, w profilu, wgrasz własne zdjęcie. Pokaże się w panelu i na ikonie konta w rogu ekranu. Zdjęcie zostaje na tym urządzeniu, nigdzie go nie wysyłamy. Sam panel dostał też nagłówek jak reszta apki: strzałka wstecz i ikona zamiast krzyżyka.

**Commity (2):**

- `90d5511` 2026-09-09 — Account panel: match the app's motion + polish consistency (4.21.0)
- `2e15522` 2026-09-09 — Account panel: tab-style header + avatar photo upload (4.21.0)

### 4.20.0 · MINOR · 2026-09-09

**Dla użytkownika (wpis „Co nowego”):**

> **Plan układa się sam w dobrej kolejności.** BUILDER pokazuje partie mięśniowe od największych do najmniejszych, a każde dodane ćwiczenie wskakuje na swoje miejsce w dniu: najpierw ciężkie ruchy wielostawowe, potem izolacja, brzuch na końcu. Nie musisz nic sortować, plan wychodzi poukładany w trakcie budowania. Kolejność dalej przestawisz ręcznie w GYM. Plany generowane wychodzą tak samo.

**Commity (9):**

- `e2b041e` 2026-09-09 — Exercise ordering: build in order, drop the sort button (4.20.0)
- `b94f153` 2026-09-09 — Plan editor: title "BUILDER" (English, matches the other topbars) (4.20.0)
- `a31ac5b` 2026-09-09 — Plan editor: title "EDYTOR PLANU" instead of "PLANS" (4.20.0)
- `97cc066` 2026-09-09 — Plan editor topbar: back-arrow + account, matching the tab screens (4.20.0)
- `2b4edb5` 2026-09-09 — Plan editor: drop the account icon from its topbar (4.20.0)
- `f750fa3` 2026-09-09 — Exercise ordering: changelog entry (4.20.0)
- `7a50095` 2026-09-09 — Exercise ordering P4: "Uporządkuj" button in the plan editor (4.20.0)
- `b55a455` 2026-09-09 — Exercise ordering P2+P3: custom-exercise type toggle + generator sort (4.20.0)
- `fa49ff8` 2026-09-09 — Exercise ordering P1: library tags + sort key (4.20.0)

### 4.19.5 · PATCH · 2026-09-09

**Commity (1):**

- `d309eab` 2026-09-09 — Account sub-sheets: more room above the first line (4.19.5)

### 4.19.4 · PATCH · 2026-09-09

**Commity (1):**

- `18ce438` 2026-09-09 — Account sub-sheets: taller and airier (4.19.4)

### 4.19.3 · PATCH · 2026-09-09

**Commity (1):**

- `cce8d82` 2026-09-09 — Account sub-sheets: use the shared bottom-sheet, drop the ad-hoc modal (4.19.3)

### 4.19.2 · PATCH · 2026-09-09

**Commity (1):**

- `1a75eda` 2026-09-09 — Calories flame icon + account entry on every subpage header (4.19.2)

### 4.19.1 · PATCH · 2026-09-09

**Commity (1):**

- `e2e4d1e` 2026-09-09 — Dashboard account icon: +20% (40 -> 48px) (4.19.1)

### 4.19.0 · MINOR · 2026-09-09

**Dla użytkownika (wpis „Co nowego”):**

> **Spalone kalorie na treningu.** Po zapisaniu treningu ekran „Gratulacje” pokazuje szacunek spalonych kalorii, liczony z Twojej masy ciała, objętości i czasu treningu. Jeśli masz dokładniejszy odczyt z zegarka, możesz go poprawić. Masę ciała podajesz w panelu konta, z datą pomiaru. Dzięki temu Statystyki pokazują jej trend, a od teraz mają też nowy kafel z kaloriami.

**Commity (3):**

- `fc60b41` 2026-09-09 — Changelog copy pass (4.18.0 / 4.19.0): human edit + Polish-usage fixes
- `3719f4a` 2026-09-09 — Calorie model v2: tonnage + baseline instead of density-bucketed METs (4.19.0)
- `dbff5a9` 2026-09-09 — Body data + calories (F2–F4): weight log, kcal per workout, Stats tiles (4.19.0)

### 4.18.0 · MINOR · 2026-09-09

**Dla użytkownika (wpis „Co nowego”):**

> **Panel konta.** Ikona w prawym górnym rogu ekranu głównego otwiera nowy panel konta. Logowania jeszcze nie ma, więc działasz jako „Gość”, a kiedy podasz imię, aplikacja przywita Cię nim. W panelu ustawisz albo zmienisz imię, pobierzesz kopię zapasową treningów i wyślesz opinię. Konto w chmurze i synchronizacja między urządzeniami to plany na później.

**Commity (1):**

- `57984fc` 2026-09-09 — Account panel (F1): guest-mode panel behind a new dashboard account icon (4.18.0)

### 4.17.3 · PATCH · 2026-09-09

**Commity (1):**

- `a8614f1` 2026-09-09 — History: disable card swipe-to-delete/share while a workout is expanded (4.17.3)

### 4.17.2 · PATCH · 2026-09-09

**Commity (1):**

- `4498402` 2026-09-09 — GYM rest day: drop the misleading "Ćwiczenia w planie" header + stale draft (4.17.2)

### 4.17.1 · PATCH · 2026-09-08

**Commity (1):**

- `9b5a27c` 2026-09-08 — GYM (#1): "Powtórz" loads the exercise set, not a pre-done workout (4.17.1)

### 4.17.0 · MINOR · 2026-09-08

**Dla użytkownika (wpis „Co nowego”):**

> **Powtórz ostatni trening.** W GYM jest teraz przycisk „Powtórz ostatni trening", nad listą ćwiczeń. Wczytuje ćwiczenia z ostatniego zapisanego treningu z ciężarami i powtórzeniami z tamtego razu — z jednorazowymi zamianami włącznie. Zmieniasz tylko to, co dziś inaczej, i zapisujesz.

**Commity (1):**

- `600fc0f` 2026-09-08 — GYM (#1): "Powtórz ostatni trening" — prefill the session from the last saved workout (4.17.0)

### 4.16.2 · PATCH · 2026-09-08

**Commity (1):**

- `f79a57b` 2026-09-08 — GYM "Zamień ćwiczenie" sheet: tile grid, consistent with "Wybierz ćwiczenie" (4.16.2)

### 4.16.1 · PATCH · 2026-09-08

**Commity (1):**

- `adca522` 2026-09-08 — GYM tile swap icon: drop the white circle, enlarge the glyph (4.16.1)

### 4.16.0 · MINOR · 2026-09-08

**Dla użytkownika (wpis „Co nowego”):**

> **Podsumowanie w historii jak po treningu.** Rozwiń trening w Historii i zobaczysz to samo, co na ekranie „Gratulacje": kartę „Twój postęp", kafle czas / ćwiczenia / serie / objętość i rekord (też objętości). Wszystko policzone tak, jak było w dniu tego treningu.

**Commity (1):**

- `e5a9b39` 2026-09-08 — History: expanded workout card matches the finish screen (4.16.0)

### 4.15.0 · MINOR · 2026-09-08

**Dla użytkownika (wpis „Co nowego”):**

> **Notatki, które wracają.** W GYM możesz zapisać notatkę przy dowolnym ćwiczeniu — ustawienia maszyny, chwyt, cokolwiek chcesz pamiętać. Wróci w panelu logowania serii, gdy następnym razem otworzysz to ćwiczenie.

**Commity (1):**

- `153195f` 2026-09-08 — GYM (#6): sticky per-exercise note in the set-logging sheet (4.15.0)

### 4.14.0 · MINOR · 2026-09-08

**Dla użytkownika (wpis „Co nowego”):**

> **Widać, o ile się poprawiłeś.** Po zapisaniu treningu ekran „Gratulacje" pokazuje kartę z Twoją największą zmianą od ostatniego razu — na przykład +2 powtórzenia w Chest Press przy 40 kg. Doszedł też kafelek „Serie" i rekord objętości ćwiczenia. Z ekranu przeskoczysz od razu do tego treningu w historii.

**Commity (1):**

- `38e7b87` 2026-09-08 — GYM finish screen (#7): "Twój postęp" card + volume record + history link (4.14.0)

### 4.13.0 · MINOR · 2026-09-08

**Dla użytkownika (wpis „Co nowego”):**

> **Trening już nie przepada.** Zamkniesz apkę w trakcie treningu albo ją odświeżysz — wpisane serie czekają na miejscu, kiedy wrócisz do GYM. A serie, których nie wypełnisz, nie trafiają już do historii jako zera.
>
> Zamień ćwiczenie na dziś: przy kaflu w GYM jest ikonka, która pokaże zamienniki na tę samą partię. Zmiana łapie się tylko na dzisiejszy trening, plan zostaje jaki był.
>
> Panele — logowanie serii, dostosowanie planu, dodawanie ćwiczenia, opinia — wjeżdżają teraz od dołu ekranu. Żeby zamknąć, zsuń je palcem w dół.
>
> Import kopii zapasowej pyta wprost: Połącz, Zastąp wszystko albo Anuluj. Wcześniej „Anuluj" i tak nadpisywał dane.
>
> Na pierwszym uruchomieniu okna pokazują się po kolei, nie jedno na drugim. I pierwszy zapisany wynik w statystykach nie udaje już wzrostu.

**Commity (1):**

- `afd7007` 2026-09-08 — GYM: "Zamień ćwiczenie" — swap a plan exercise for today (4.13.0)

### 4.12.7 · PATCH · 2026-09-08

**Commity (3):**

- `bc5fc53` 2026-09-08 — GYM sheet refactor stage 2: fold the plansv2-customize-* family onto .m-sheet
- `a84bf00` 2026-09-08 — GYM sheet refactor stage 1: set-logging popup -> shared .m-sheet bottom sheet
- `b7b0ca7` 2026-09-08 — Fix 6 reported issues: autosave, import cancel, empty sets, first-run dialogs, stats delta, nav a11y (4.12.7)

### 4.12.6 · PATCH · 2026-09-08

**Commity (1):**

- `8856b65` 2026-09-08 — Dashboard: compact only when content really overflows, not by viewport MQ (4.12.6)

### 4.12.5 · PATCH · 2026-09-07

**Commity (1):**

- `422b5ba` 2026-09-07 — Dashboard: fit on short phones (13 mini / SE) so it stops scrolling (4.12.5)

### 4.12.4 · PATCH · 2026-09-03

**Commity (1):**

- `54b92b5` 2026-09-03 — Revert the Ab Crunch photo-tile test (4.12.4)

### 4.12.3 · PATCH · 2026-09-03

**Commity (1):**

- `559473e` 2026-09-03 — TEST: full-bleed photo tile for Ab Crunch (4.12.3)

### 4.12.2 · PATCH · 2026-09-03

**Commity (1):**

- `cdad21e` 2026-09-03 — Share card: fix NOWY REKORD number colliding with the exercise name (4.12.2)

### 4.12.1 · PATCH · 2026-09-03

**Commity (1):**

- `4fc6189` 2026-09-03 — Workout share card: Figma "Instagram story" design, transparent PNG (4.12.1)

### 4.12.0 · MINOR · 2026-09-03

**Dla użytkownika (wpis „Co nowego”):**

> **Podsumowanie w historii.** Rozwijasz trening w Historii i widzisz podsumowanie jak po świeżo zapisanym: objętość, liczba ćwiczeń, powtórzeń, czas. Jak w którymś ćwiczeniu pobiłeś rekord ciężaru, od razu to widać. Każde ćwiczenie na liście ma teraz swoją ikonę.

**Commity (2):**

- `212c0f9` 2026-09-03 — History summary: changelog entry (4.12.0)
- `32e89a3` 2026-09-03 — History: expanded workout card gets the session summary (4.12.0)

### 4.11.7 · PATCH · 2026-09-03

**Commity (1):**

- `ebb295a` 2026-09-03 — Dashboard: "rekord" tile rotates through per-exercise bests (4.11.7)

### 4.11.6 · PATCH · 2026-09-02

**Commity (1):**

- `d047805` 2026-09-02 — Stats v2: exercise-detail progress line draws in too (4.11.6)

### 4.11.5 · PATCH · 2026-09-02

**Commity (1):**

- `1508d26` 2026-09-02 — Stats v2: only the chart line defers to scroll, not the whole card (4.11.5)

### 4.11.4 · PATCH · 2026-09-02

**Commity (1):**

- `ce89b17` 2026-09-02 — Stats v2: reveal trigger later, so below-fold cards don't draw on entry (4.11.4)

### 4.11.3 · PATCH · 2026-09-02

**Commity (1):**

- `d7540b1` 2026-09-02 — Stats v2: entrance animations play on scroll-into-view, once (4.11.3)

### 4.11.2 · PATCH · 2026-09-02

**Commity (1):**

- `5fd5dc8` 2026-09-02 — Stats v2: weekly-progress ring draws in on entry (4.11.2)

### 4.11.1 · PATCH · 2026-09-02

**Commity (1):**

- `0874f1d` 2026-09-02 — History v2: tapping a card shared instead of expanding (4.11.1)

### 4.11.0 · MINOR · 2026-09-02

**Dla użytkownika (wpis „Co nowego”):**

> **Podsumowanie po treningu.** Zapisujesz trening w GYM, a ekran „Gratulacje" pokazuje teraz animację i podsumowanie: czas, objętość, liczbę ćwiczeń i powtórzeń. Jak pobijesz swój rekord w ciężarze, od razu to widać. Na ekran główny wracasz przyciskiem, sam decydujesz kiedy.

**Commity (2):**

- `24283b2` 2026-09-02 — GYM finish: changelog entry + drop dead confetti SVG (4.11.0)
- `86a6d2c` 2026-09-02 — GYM finish: Lottie "success" + session summary (4.11.0)

### 4.10.40 · PATCH · 2026-09-02

**Commity (1):**

- `3dc1b22` 2026-09-02 — Dashboard: anchor the last tile 24px above the menu, more air up top (4.10.40)

### 4.10.39 · PATCH · 2026-09-02

**Commity (1):**

- `856b377` 2026-09-02 — Dashboard bento: equalize tile gaps to 8px, more air under the headline (4.10.39)

### 4.10.38 · PATCH · 2026-09-02

**Commity (1):**

- `1992f02` 2026-09-02 — Dashboard: lift the greeting to sit level with the feedback button (4.10.38)

### 4.10.37 · PATCH · 2026-09-02

**Commity (1):**

- `7ab5572` 2026-09-02 — Subpage back arrow: bigger for thumbs — 40px target, 26px glyph (4.10.37)

### 4.10.36 · PATCH · 2026-09-02

**Commity (1):**

- `1a52095` 2026-09-02 — Stats detail: drop the X, back arrow returns to the overview (4.10.36)

### 4.10.35 · PATCH · 2026-09-02

**Commity (1):**

- `478045b` 2026-09-02 — Subpage headers: feedback button now inline on the top-bar row (4.10.35)

### 4.10.34 · PATCH · 2026-09-02

**Commity (1):**

- `e369f79` 2026-09-02 — Subpage top bars: back arrow + smaller title icon/label (4.10.34)

### 4.10.33 · PATCH · 2026-09-02

**Commity (1):**

- `8af632a` 2026-09-02 — History v2: swipe a workout/run card — left deletes, right shares (4.10.33)

### 4.10.32 · PATCH · 2026-09-02

**Commity (1):**

- `60cc6a1` 2026-09-02 — History v2: month summary never showed; year didn't roll over (4.10.32)

### 4.10.31 · PATCH · 2026-09-02

**Commity (1):**

- `dfa174a` 2026-09-02 — U2 (3/3): i18n for v2 JS renderers (4.10.31)

### 4.10.30 · PATCH · 2026-09-02

**Commity (1):**

- `318b2c8` 2026-09-02 — U2 (2/3): i18n keys for v2 markup — Plans / plan editor / customize (4.10.30)

### 4.10.29 · PATCH · 2026-09-02

**Commity (1):**

- `d3ef111` 2026-09-02 — U2 (1/3): i18n keys for v2 markup — Dashboard / GYM / History (4.10.29)

### 4.10.28 · PATCH · 2026-09-02

**Commity (1):**

- `8b83aa2` 2026-09-02 — L5 step 4h: sweep orphaned CSS + dead #pickExerciseOverlay markup (4.10.28)

### 4.10.27 · PATCH · 2026-09-02

**Commity (1):**

- `2b36b7e` 2026-09-02 — L5 step 4g: drop NAV_ITEMS_PRODUCTION + ROUTE_ORDER, fix static nav (4.10.27)

### 4.10.26 · PATCH · 2026-09-02

**Commity (1):**

- `5d856dd` 2026-09-02 — L5 step 4f: delete #view-gym + old GYM grid/picker/drag/popup/datepicker (4.10.26)

### 4.10.25 · PATCH · 2026-09-02

**Commity (1):**

- `3fc5ce4` 2026-09-02 — L5 step 4e: delete #view-plans/#view-planEditor/#planModal + migrate onboarding (4.10.25)

### 4.10.24 · PATCH · 2026-09-02

**Commity (1):**

- `7fff976` 2026-09-02 — L5 step 4d: delete dead #view-history + old calendar/detail code (4.10.24)

### 4.10.23 · PATCH · 2026-09-02

**Commity (1):**

- `661749b` 2026-09-02 — L5 step 4c: delete dead #view-stats + old Chart.js stats block (4.10.23)

### 4.10.22 · PATCH · 2026-09-02

**Commity (1):**

- `441b06c` 2026-09-02 — L5 step 4b: delete dead #view-running + run-entry code (4.10.22)

### 4.10.21 · PATCH · 2026-09-02

**Commity (1):**

- `43a385c` 2026-09-02 — L5 step 4a: delete dead #view-welcome (4.10.21)

### 4.10.20 · PATCH · 2026-09-02

**Commity (1):**

- `9eb5120` 2026-09-02 — L5 step 3 (History/Stats): guard renderCalendar, fix stale v2 after import (4.10.20)

### 4.10.19 · PATCH · 2026-09-02

**Commity (1):**

- `156b92e` 2026-09-02 — L5 step 2 (Plans): stop rebuilding dead #view-plans DOM on every change (4.10.19)

### 4.10.18 · PATCH · 2026-09-02

**Commity (1):**

- `83be816` 2026-09-02 — L5 step 1 (GYM): stop rebuilding dead #view-gym DOM on every session change (4.10.18)

### 4.10.17 · PATCH · 2026-09-02

**Commity (1):**

- `c4f225f` 2026-09-02 — L3: slide direction between v2 tabs now follows the nav bar (4.10.17)

### 4.10.16 · PATCH · 2026-09-02

**Commity (1):**

- `696a421` 2026-09-02 — L2: remove the dead swipe-between-tabs nav (4.10.16)

### 4.10.15 · PATCH · 2026-09-02

**Commity (1):**

- `bb34672` 2026-09-02 — W8+W9: unify empty-state cards and the lone overshoot easing (4.10.15)

### 4.10.14 · PATCH · 2026-09-02

**Commity (1):**

- `441a00a` 2026-09-02 — Add / "choose other exercise" tiles: match the taller exercise tiles (4.10.14)

### 4.10.13 · PATCH · 2026-09-02

**Commity (1):**

- `2ac0f69` 2026-09-02 — Exercise tiles: taller so 2-3 line names get room, not the icon (4.10.13)

### 4.10.12 · PATCH · 2026-09-02

**Commity (1):**

- `eeeeeae` 2026-09-02 — Dashboard: trim ~32px more so it fits one screen on notched devices (4.10.12)

### 4.10.11 · PATCH · 2026-09-02

**Commity (1):**

- `ce8c949` 2026-09-02 — Dashboard: bigger plan name, reclaim vertical space so it fits one screen (4.10.11)

### 4.10.10 · PATCH · 2026-09-02

**Commity (1):**

- `e4e7987` 2026-09-02 — W3: type scale as tokens — map every font-size to --m-fs-* (4.10.10)

### 4.10.9 · PATCH · 2026-09-02

**Commity (1):**

- `cd11ca0` 2026-09-02 — Make Geist the whole-app font (4.10.9)

### 4.10.8 · PATCH · 2026-09-02

**Commity (1):**

- `40caf21` 2026-09-02 — W5: de-duplicate the copy-pasted per-screen v2 CSS (4.10.8)

### 4.10.7 · PATCH · 2026-09-02

**Commity (1):**

- `c4321e5` 2026-09-02 — W4: one spec for section labels and card eyebrows (4.10.7)

### 4.10.6 · PATCH · 2026-09-02

**Commity (1):**

- `3fd3aa6` 2026-09-02 — W7: three radius tokens (4.10.6)

### 4.10.5 · PATCH · 2026-09-02

**Commity (1):**

- `5e14150` 2026-09-02 — W1: Mekkio design tokens for colour (4.10.5)

### 4.10.4 · PATCH · 2026-09-02

**Commity (1):**

- `fe66f27` 2026-09-02 — Install prompt: tell in-app-browser users to open in a real browser (4.10.4)

### 4.10.3 · PATCH · 2026-09-02

**Commity (1):**

- `2aa1d07` 2026-09-02 — Fix Plans v2 scroll-lock measured mid-animation (4.10.3)

### 4.10.2 · PATCH · 2026-09-01

**Commity (1):**

- `d9e5c9e` 2026-09-01 — Remove the dead triple-tap-logo gesture (4.10.2)

### 4.10.1 · PATCH · 2026-09-01

**Commity (1):**

- `8575d86` 2026-09-01 — Finish the Thryve -> Mekkio rename across every user-facing string (4.10.1)

### 4.10.0 · MINOR · 2026-09-01

**Dla użytkownika (wpis „Co nowego”):**

> **Ekran po zapisanym treningu.** Zapisujesz trening w GYM i na chwilę pokazuje się ekran „Gratulacje – trening zapisany", zanim wrócisz na ekran główny.

**Commity (1):**

- `a2082ac` 2026-09-01 — GYM finish screen after a saved workout, 1.5s then Dashboard (4.10.0)

### 4.9.2 · PATCH · 2026-09-01

**Commity (1):**

- `447ce96` 2026-09-01 — v2 cleanup: gym edit-plan -> v2 editor, drop Plans X, fix History import/export icons (4.9.2)

### 4.9.1 · PATCH · 2026-09-01

**Commity (1):**

- `1e11093` 2026-09-01 — Fix dashboard scroll-lock flicker + weekly progress ignoring today's workout (4.9.1)

### 4.9.0 · MINOR · 2026-09-01

**Dla użytkownika (wpis „Co nowego”):**

> **Nowy wygląd Mekkio.** Cała aplikacja ma nowy wygląd — inne kolory, inna czcionka, przerobiony ekran główny, GYM, plany, historia i statystyki. Przy każdym otwarciu na chwilę pokaże się ekran startowy z logo. Twoje treningi, plany i historia zostają bez zmian.

**Commity (1):**

- `3693bd3` 2026-09-01 — Bump APP_VERSION 4.8.0 -> 4.9.0 + "Co nowego" entry for the new look

### 4.8.0 · MINOR · 2026-09-01

**Dla użytkownika (wpis „Co nowego”):**

> **Zmieniamy nazwę na Mekkio.** Thryve staje się Mekkio. Ikona na ekranie głównym zaktualizuje się sama, ale z opóźnieniem — telefony trzymają stare ikony w pamięci nawet kilka dni po aktualizacji. Jeśli przez chwilę zobaczysz jeszcze stare logo, nic się nie psuje — po prostu jeszcze się nie podmieniło.

**Commity (7):**

- `2365433` 2026-09-01 — Animate the Mekkio splash: logo slides up + fades in, tagline/footer follow
- `f551063` 2026-09-01 — Show the Mekkio load screen on every launch (~1.5s), drop Dashboard version label
- `c98e0f9` 2026-09-01 — Version label: bottom-right corner, name-based ("Mekkio v4.8.0")
- `fd916b9` 2026-09-01 — Make the v3 "Mekkio" layout the main app layout (build 131)
- `f915aab` 2026-09-01 — Swap app icon to new Mekkio design from Figma (node 185:13910)
- `82cc641` 2026-09-01 — Redesign "Co nowego" popup from Figma, 2s pause before Dashboard after save (build 130)
- `c9f8062` 2026-09-01 — Safari orange fallback, icon-change notice, load screen coverage, Stats animations (build 129)

### 4.7.1 · PATCH · 2026-08-26 → 2026-09-01

**Commity (144):**

- `bd5ec17` 2026-09-01 — Add v3 load screen from Figma, shown every preview entry for 2s (build 128)
- `4299a03` 2026-09-01 — Fix invisible chart lines on real iOS Safari + delta text color (build 127)
- `f373ec1` 2026-09-01 — Add month summary card to History v2 when no day is selected (build 126)
- `9e7a24e` 2026-09-01 — Fix PR/record chart dots rendering as ovals, not circles (build 125)
- `4a2efc0` 2026-09-01 — Match Progres ciężaru chart spacing to Figma reference (build 124)
- `6d45138` 2026-09-01 — Fix blank weight-progress chart for exercises with no recent sessions (build 123)
- `d9a9443` 2026-09-01 — Stats v2 spacing pass: 24px around exercise row, tighten chart-to-label (build 122)
- `bb70e5f` 2026-09-01 — Default Stats v2 weight-progress chart to the 1-month view (build 121)
- `e422e62` 2026-09-01 — Fill in missing exercise icons, merge Leg Press duplicate, white tiles (build 120)
- `29b51e0` 2026-09-01 — Add rolling 1-month range to Stats v2 weight-progress chart (build 119)
- `8e20052` 2026-09-01 — Fix 5 Stats v2 issues: bg color, icons, centering, arrow, chart (build 118)
- `948e1e4` 2026-09-01 — Add Stats v2 detail close button + consistency pass (build 117)
- `d31bbc7` 2026-09-01 — Fix oversized trophy/arrow icons in Stats v2 detail (build 116)
- `0e94b81` 2026-09-01 — Add Stats v2 from Figma nodes 182:12264 + 183:13393 (build 115)
- `232c56d` 2026-09-01 — Fix workout duration collapsing to 1 minute (build 114)
- `befd508` 2026-09-01 — Fix History header proportions + correct nav opacity direction (build 113)
- `a966d18` 2026-09-01 — Fix History v2 close-X and nav transparency (build 112)
- `b1037fa` 2026-09-01 — Add History v2 from Figma node 177:10060 (build 111)
- `e21e740` 2026-09-01 — Fix Plans nav icon rendering stretched/oversized (build 110)
- `c620af7` 2026-09-01 — Match v3 bottom nav exactly to Maciej's SVG spec (build 109)
- `13262b2` 2026-09-01 — New dashboard hero metric + v3-only nav (Running out, Plans in) — build 108
- `f6626b3` 2026-09-01 — Add v2 "Podziel się opinią" popup from Figma node 175:9818 (build 107)
- `4a4cd10` 2026-09-01 — Unify the close (X) icon to 24px across all v3 popups (build 106)
- `712c220` 2026-09-01 — Bring the exercise set-logging popup's margins/motion in line with v3 (build 105)
- `96c9134` 2026-09-01 — Restore the picker's top margin — reserve fab space from the card's budget (build 104)
- `ecce447` 2026-09-01 — Fix DODAJ overlapping the card in the exercise picker (build 103)
- `a9f1700` 2026-09-01 — Move floating DODAJ to the exercise picker, not the add-exercise popup (build 102)
- `41372b1` 2026-09-01 — "DODAJ" floats outside the card in the new-exercise popup (build 101)
- `53a4013` 2026-09-01 — Revert top squeeze, fix real side margins on wider phones (build 100)
- `aaf75c2` 2026-09-01 — 10px popup margins on all 3 v3 modals (build 99)
- `4c9f13b` 2026-09-01 — Shrink picker icons further for 3-line labels (build 98)
- `4000520` 2026-09-01 — Fix oversized exercise icons in the search picker (build 97)
- `97fa946` 2026-09-01 — Rebuild exercise picker from Figma, verify full library coverage (build 96)
- `77039b0` 2026-09-01 — GYM v2's own "Dodaj ćwiczenie" tile now uses the exact baked SVG too (build 95)
- `92f9999` 2026-09-01 — Use Maciej's exact "Wybierz inne ćwiczenie" tile SVG (build 94)
- `880a7c0` 2026-09-01 — "Wybierz inne ćwiczenie" tile + picker in GYM v2 (build 93)
- `4c95deb` 2026-09-01 — Fix icon overlap, drop spinner arrows, remove Własne, all-caps (build 92)
- `181f50c` 2026-09-01 — Rebuild "Dodaj ćwiczenie" from Maciej's own Figma design (build 91)
- `b931a3e` 2026-09-01 — v3-styled "Dodaj własne ćwiczenie" popup + a real GYM v2 bug fix (build 90)
- `23565df` 2026-08-31 — GYM v2's "Zapisz trening" now matches "Zapisz plan" (build 89)
- `78452ce` 2026-08-31 — Drop border on collapsed muscle-group sections (build 88)
- `0de8e4e` 2026-08-31 — Drop redundant top save pill, add entrance animation (build 87)
- `fd59dfe` 2026-08-31 — Cut the red gap under plan editor v2's card further (build 86)
- `1eb0740` 2026-08-31 — Plain ring for picked days, "Zaznacz dni" moved inline (build 85)
- `91bef85` 2026-08-31 — Contain the day-select toolbar as one card in plan editor v2 (build 84)
- `483df52` 2026-08-31 — Shrink red gap under plan editor v2's card (build 83)
- `f351394` 2026-08-31 — Red page background behind plan editor v2's card (build 82)
- `5f2ea0a` 2026-08-31 — Fix collapsed section color + scroll lockup in plan editor v2 (build 81)
- `b1f08a9` 2026-08-31 — New Plan Editor v2 screen + typography unification pass (build 80)
- `4e84bf8` 2026-08-31 — Allow Dostosuj on PPL / Upper-Lower split plans (build 79)
- `190b443` 2026-08-31 — Brighten swipe-to-delete color so it doesn't blend with hard-difficulty cards (build 78)
- `c56d3e1` 2026-08-31 — Rebuild "Dostosuj plan" modal to match Figma node 153:701 (build 77)
- `ea5b0b7` 2026-08-31 — Remove the redundant share icon from Plans v2 cards (build 76)
- `3561618` 2026-08-31 — Swap the "Dostosuj plan" icon for Maciej's new equalizer design (build 75)
- `72a8aec` 2026-08-31 — Add per-section "add your own exercise" tile to the old grouped grid (build 74)
- `90542de` 2026-08-31 — Show the full plan name on the Dashboard's plan tile (build 73)
- `0469803` 2026-08-30 — Replace Trudność/Dni w tygodniu chips with sliders (build 72)
- `2c0445a` 2026-08-30 — Star checkmark now matches its own card color, not always navy blue (build 71)
- `2b15c25` 2026-08-29 — Simplify copy button to a plain static "Kopiuj dni" (build 70)
- `b9916d0` 2026-08-29 — Fix wrong grammatical case on "Kopiuj ... tu" button (build 69)
- `942aeed` 2026-08-29 — Fix copy source silently picking an empty day on a fresh editor visit (build 68)
- `3986be9` 2026-08-29 — Replace copy/clear-days modals with one inline selection mode (build 67)
- `658accc` 2026-08-29 — Add "Usuń z dni" — bulk-clear training days in the plan editor (build 66)
- `9a8cfd2` 2026-08-29 — Remove rest-day concept entirely — plan content decides, nothing else (build 65)
- `80d88a4` 2026-08-29 — Fix DASH_BUILD counter — got dropped from the build 63 commit (build 64)
- `4a277c9` 2026-08-29 — Revert build 62 — restore rest-day message + explicit train button (build 63)
- `55dfc38` 2026-08-29 — Drop rest-day gating entirely — just show the grid (build 62)
- `ff37af2` 2026-08-29 — Add "Trenuj dziś mimo to" — train on a rest day (build 61)
- `aec636d` 2026-08-29 — Fix confusing "0 exercises" on GYM v2 rest days (build 60)
- `f4d5191` 2026-08-29 — Add swipe-right-to-share on plan cards (build 59)
- `315903c` 2026-08-29 — Redesign "Dostosuj plan" popup to match the exercise-logging popup (build 58)
- `411ae39` 2026-08-29 — Fork automatic plans on edit instead of mutating them in place (build 57)
- `a54e1e2` 2026-08-29 — Permanently protect hand-edited builtin plans from future resets (build 56)
- `9771c67` 2026-08-29 — Consolidate Fullbody 1/2 into one plan (build 55)
- `3fbd7b4` 2026-08-29 — Add weekly-frequency option to plan customization (build 54)
- `852f93b` 2026-08-29 — Add per-plan customization to PLANS v2 (build 53)
- `08fdaf0` 2026-08-28 — Swap plan-star icons to Maciej's own consistent pair (build 52)
- `b458d7d` 2026-08-28 — Full swipe deletes the plan outright, two-stage like iOS Mail (build 51)
- `9714206` 2026-08-28 — Allow deleting builtin plans too; swap delete label for a large trash icon (build 50)
- `e40bf14` 2026-08-28 — Fix swipe-to-delete not working on iOS — use touch events (build 49)
- `69a8ea3` 2026-08-28 — Add swipe-to-delete for custom/imported plans in Plans v2 (build 48)
- `2f3df01` 2026-08-28 — Plan card exercise count/duration/difficulty per session, not per week (build 47)
- `1d5087d` 2026-08-28 — Apply Dashboard's scroll-lock/rubber-band/light-bg pattern to Plans v2 (build 46)
- `fb30b54` 2026-08-28 — Dashboard's plan tile now opens Plans v2 too, matching GYM v2 (build 45)
- `23a6b0e` 2026-08-28 — Plan card color now keyed by difficulty, not list position (build 44)
- `15b9b26` 2026-08-28 — Make GYM v2's plan card a persistent entry point into Plans v2 (build 43)
- `27c0407` 2026-08-28 — Build PLANS v2 screen (build 42, Figma node 116:2502)
- `f6da456` 2026-08-28 — Swap in Maciej's own wording for congrats line #5 (build 41)
- `933fada` 2026-08-28 — Fix awkward-sounding congrats line #5 (build 40)
- `0469adf` 2026-08-28 — Only grant dashboard scroll/bounce capability when content actually overflows (build 39)
- `a2d253d` 2026-08-28 — Dashboard overscroll: rubber-band bounce instead of persisting scroll, light bg everywhere (build 38)
- `d014a02` 2026-08-28 — Swap flame icon for clock-countdown on the activity-minutes badge (build 37)
- `c46a603` 2026-08-27 — Shorten dashboard headline copy to fit 2 lines instead of 3 (build 36)
- `b06fa4a` 2026-08-27 — Widen dashboard headline text block, tighten gap before hero card (build 35)
- `c12e198` 2026-08-27 — Fix week-progress card getting permanently clipped behind the nav (build 34)
- `cd5ad58` 2026-08-27 — Fold real GYM workout duration into weekly 'min aktywności' (build 33)
- `11e125c` 2026-08-27 — Add cascading entrance animation inside the set-logging popup (build 32)
- `8a778e8` 2026-08-27 — Series-card label moved beside fields per new Figma (build 31)
- `41b261f` 2026-08-27 — Match set-logging popup to updated Figma spec 1:1 (build 30)
- `6cda352` 2026-08-27 — Tighten set-logging popup so 4-5 series fit without much scroll (build 29)
- `f3c487f` 2026-08-27 — Fix duration inflation from a tap after a long gap (build 28)
- `8690f0a` 2026-08-27 — Measure real workout duration instead of guessing (build 27)
- `3b57787` 2026-08-27 — Add variety pools for the other two dashboard headline states (build 26)
- `d01e1ed` 2026-08-27 — Congratulate the user on the dashboard after today's workout (build 25)
- `15e4937` 2026-08-27 — Bring the Dashboard's entrance motion to GYM v2 (build 24)
- `dd1e0c0` 2026-08-27 — Make the day-circle slide-up more noticeable (build 23)
- `281ab81` 2026-08-27 — Weekly-progress day circles fade in one after another (build 22)
- `a4f998d` 2026-08-27 — Lengthen dashboard tile fade-in with a stronger tail ease-out (build 21)
- `2fd7503` 2026-08-27 — Randomized fade-in stagger per dashboard tile (build 20)
- `728efdc` 2026-08-27 — GYM v2 popup: slide-up/fade entrance and exit animation (build 19)
- `3e75c1d` 2026-08-27 — GYM v2 popup: lock background scroll while open (build 18)
- `e04da09` 2026-08-27 — GYM v2 popup: fix 3 fidelity bugs vs Figma (build 17)
- `20dff41` 2026-08-27 — GYM v2: redesign the set-logging popup to match Figma (build 16, node 112:1872)
- `ba49f98` 2026-08-27 — GYM v2: green-check save animation, redirect to Dashboard (build 15)
- `86fe7b2` 2026-08-27 — GYM v2 icon tweaks: orange warmup/stretching tiles, updated ab crunch + leg extension, bigger icons (build 14)
- `dd06461` 2026-08-27 — Add new v3 exercise icon library to GYM v2 (build 13)
- `0fd67ef` 2026-08-27 — Disable Safari's rubber-band bounce at the top of GYM v2 (build 12)
- `356208c` 2026-08-27 — Paint body red on GYM v2 so the shared nav-clearance gap isn't a black stripe (build 11)
- `c7713a3` 2026-08-27 — Fix double bottom padding on GYM v2, matching the real GYM screen (build 10)
- `98896fd` 2026-08-27 — Match GYM v2's "Twój plan" eyebrow to Dashboard's 11px (build 9)
- `bd7d5f6` 2026-08-27 — Dial in exact GYM v2 spacing/sizing, fix a real hidden-state bug (build 8)
- `ce16d32` 2026-08-27 — Fix GYM v2 fidelity gaps: icon colors, missing label, save button placement (build 7)
- `82a3bd6` 2026-08-27 — Build GYM v2 — second screen of the v3 Figma redesign (build 6)
- `b0acfd1` 2026-08-27 — Align trophy icon's bottom edge to the exercise-name baseline (build 5)
- `6bb75d2` 2026-08-27 — Fix trophy icon size, bump plan name to spec, harden other dashboard icons (build 4)
- `f64e7ae` 2026-08-27 — Fix checkmark not rendering on real iOS Safari (build 3)
- `2447b18` 2026-08-27 — Use Maciej's own 4-state icon set for weekly-progress (build 2)
- `330c13e` 2026-08-27 — Add a small build counter to the Dashboard preview
- `a8d263a` 2026-08-27 — Rebuild weekly-progress day states from Maciej's own redesigned SVG
- `b2fede5` 2026-08-27 — Make the weekly-progress checkmark bolder and drop its pop-in animation
- `c060304` 2026-08-27 — Force a service-worker update check on every launch/foreground
- `ec3c729` 2026-08-27 — Fix illegible weekly-progress checkmarks (12px, no backing plate)
- `9dae4c2` 2026-08-27 — Use the exact Figma checkmark for weekly-progress, fix a real done-day bug
- `427f350` 2026-08-27 — Match weekly-progress day states to History's calendar logic
- `9ab84fb` 2026-08-27 — Add subtle motion to the Dashboard preview
- `0a23747` 2026-08-27 — Bump Dashboard eyebrow label size to 11px and fix a size mismatch
- `a9b3377` 2026-08-27 — Fix Dashboard icon sizing by using Figma's exact vectors, not generic ones
- `dc6eb32` 2026-08-27 — Lock vertical scroll on the Dashboard preview
- `9ebd79e` 2026-08-27 — Dial in exact Dashboard spacing values
- `82975e2` 2026-08-27 — Reuse the real bottom nav on Dashboard instead of a duplicate one
- `38561da` 2026-08-27 — Fix Dashboard chat icon color/position and add the decorative background
- `a8df954` 2026-08-27 — Fix Dashboard header layout: chat icon inline with greeting, 8px rhythm
- `00bdd4d` 2026-08-27 — Add hidden Dashboard preview matching new Figma v3 redesign
- `966f9c9` 2026-08-26 — Match placeholder contrast in the new-exercise form to the set-logging popup

### 4.7.0 · MINOR · 2026-08-26

**Dla użytkownika (wpis „Co nowego”):**

> Odświeżony wygląd przycisków — wszystkie w pełni zaokrąglone (pigułki) zamiast lekko zaokrąglonych rogów

**Commity (1):**

- `a3710c8` 2026-08-26 — Make all buttons fully rounded (pill-shaped)

### 4.6.3 · PATCH · 2026-08-26

**Commity (1):**

- `123a336` 2026-08-26 — Warn instead of silently no-op when confirming an empty exercise popup

### 4.6.2 · PATCH · 2026-08-26

**Commity (1):**

- `6fbedec` 2026-08-26 — Center popups vertically and darken the backdrop

### 4.6.1 · PATCH · 2026-08-26

**Commity (1):**

- `1b36369` 2026-08-26 — Change the exercise popup button label to "Zapisz" when editing

### 4.6.0 · MINOR · 2026-08-26

**Dla użytkownika (wpis „Co nowego”):**

> **Logowanie serii w popupie.** Wpisywanie ciężaru i powtórzeń otwiera się teraz na środku ekranu, zamiast wjeżdżać na dole listy — łatwiej znaleźć przy dłuższych treningach, mniejsza szansa, że coś przeoczysz przewijając. Potwierdzasz przyciskiem "Dodaj do treningu".

**Commity (1):**

- `481a4c7` 2026-08-26 — Move exercise set logging from an inline panel to a centered popup

### 4.5.6 · PATCH · 2026-08-26

**Commity (1):**

- `40d7179` 2026-08-26 — Remove the calendar's multi-log dot indicator

### 4.5.5 · PATCH · 2026-08-26

**Commity (1):**

- `7841842` 2026-08-26 — Fix History showing only the first workout/run when a day has more than one

### 4.5.4 · PATCH · 2026-08-25

**Commity (1):**

- `5f01c76` 2026-08-25 — Swap Leg Press icon and rename to Leg Press Machine

### 4.5.3 · PATCH · 2026-08-25

**Commity (1):**

- `c60efe0` 2026-08-25 — Fix keyboard not appearing on iOS by removing the readonly-until-focus hack

### 4.5.2 · PATCH · 2026-08-25

**Commity (1):**

- `87e191f` 2026-08-25 — Remove the duplicate "Bicep Curl" exercise, standardize on Barbell Curl

### 4.5.1 · PATCH · 2026-08-25

**Commity (1):**

- `5e9309d` 2026-08-25 — Fix mismatched exercise icons: Barbell Curl and Bicep Curl (Alt Grip)

### 4.5.0 · MINOR · 2026-08-25

**Dla użytkownika (wpis „Co nowego”):**

> **Rozgrzewka i rozciąganie.** Każdy dzień planu treningowego zaczyna się teraz od rozgrzewki i kończy rozciąganiem — automatycznie, także w planach, które już masz. Zaznaczasz jednym stuknięciem, bez wpisywania serii.

**Commity (6):**

- `47a5ea4` 2026-08-25 — Swap the Stretching exercise icon for the updated Figma artwork
- `63b64d0` 2026-08-25 — Swap the plan-editor checkmark badge for the exact Figma artwork
- `5ab8540` 2026-08-25 — Drop the white outline ring around the plan-editor checkmark badge
- `9ab925c` 2026-08-25 — Make the plan-editor "selected exercise" checkmark more prominent
- `49ff17c` 2026-08-25 — Restyle the GYM "today's plan" banner: dark box, gray label
- `1b6eee9` 2026-08-25 — Auto-add Warm-up/Stretching to every plan day, with a checklist-style logging UI

### 4.4.0 · MINOR · 2026-08-25

**Dla użytkownika (wpis „Co nowego”):**

> GYM: nowa kategoria sprzętu Kettlebell i 6 nowych ćwiczeń w bibliotece — swing, goblet squat, martwy ciąg, wiosłowanie, halo i turkish get-up

**Commity (1):**

- `b523d92` 2026-08-25 — Add Kettlebell equipment category with 6 new exercises

### 4.3.0 · MINOR · 2026-08-25

**Dla użytkownika (wpis „Co nowego”):**

> GYM: 2 nowe ćwiczenia w bibliotece — Barbell Bench Press (klatka) i Captain's Chair Raise (brzuch)

**Commity (1):**

- `35c2bb0` 2026-08-25 — Add Barbell Bench Press and Captain's Chair Raise, remove footer mode label

### 4.2.4 · PATCH · 2026-08-25

**Commity (1):**

- `0ee2255` 2026-08-25 — Nudge browser-tab users to install, so data doesn't get split

### 4.2.3 · PATCH · 2026-08-25

**Commity (1):**

- `3743acb` 2026-08-25 — Show Browser vs installed-app mode in the footer

### 4.2.2 · PATCH · 2026-08-25

**Commity (1):**

- `f0cf6b9` 2026-08-25 — Extract apple-touch-icon, favicon, and manifest icons to real files too

### 4.2.1 · PATCH · 2026-08-25

**Commity (1):**

- `830055c` 2026-08-25 — Bump to 4.2.1 (PATCH) so the footer reflects what's actually live

### 4.2.0 · MINOR · 2026-08-25

**Dla użytkownika (wpis „Co nowego”):**

> **Udostępnij plan.** Udostępnij plan treningowy jako link — wyślij SMS-em albo na WhatsApp, druga osoba klika i ma go od razu u siebie, bez zakładania konta.

**Commity (11):**

- `b92d862` 2026-08-25 — Move the web app manifest to a real file, not an inline data: URI
- `34967c1` 2026-08-25 — Move the plan create/import buttons above the list, side by side
- `dc2f3f9` 2026-08-25 — Share plans as a paste-able code instead of a clickable link
- `31e2ebd` 2026-08-25 — Surface the Safari/PWA storage split right when it bites plan imports
- `27537f6` 2026-08-25 — Expand backup export/import to cover plans, custom exercises, favorites
- `4b3d9fd` 2026-08-25 — Lock the app to portrait orientation
- `a7e92b9` 2026-08-25 — Fix WhatsApp link truncation and add a rich link preview
- `383616c` 2026-08-25 — Shrink plan links further with an adaptive exercise dictionary
- `f8795ae` 2026-08-25 — Add a guaranteed fallback when clipboard copy fails for plan links
- `758da16` 2026-08-25 — Move plan sharing to the Plans list, use the custom export icon
- `f582c47` 2026-08-25 — Add shareable plan links (import/export via URL, no backend)

### 4.1.1 · PATCH · 2026-08-25

**Commity (1):**

- `6f58279` 2026-08-25 — Re-classify the last UX batch as PATCH (4.2.0 -> 4.1.1)

### 4.2.0 · MINOR · 2026-08-25

**Dla użytkownika (wpis „Co nowego”):**

> **Udostępnij plan.** Udostępnij plan treningowy jako link — wyślij SMS-em albo na WhatsApp, druga osoba klika i ma go od razu u siebie, bez zakładania konta.

**Commity (1):**

- `2d0f369` 2026-08-25 — Bump to 4.2.0 and log the last three UX fixes

### 4.1.0 · MINOR · 2026-08-24 → 2026-08-25

**Dla użytkownika (wpis „Co nowego”):**

> **GYM po nowemu.** Siatka ćwiczeń w GYM podzielona na partie mięśniowe, plus ulubione (serduszko) i filtr sprzętu (hantle/maszyny) — łatwiej znaleźć to, czego szukasz.
>
> GYM: bez wybranego planu apka najpierw zaproponuje Ci jego stworzenie, zamiast pokazywać od razu wszystkie 40 ikon — pełną listę wciąż zobaczysz jednym kliknięciem
>
> Plany treningowe: 2 nowe gotowe warianty (Push/Pull/Legs, Upper/Lower Split) i kopiowanie dnia do innych dni jednym kliknięciem
>
> Pierwsze uruchomienie: wybór planu można teraz pominąć i zdecydować się później
>
> Nowa ikona aplikacji
>
> GYM: przytrzymaj i przeciągnij kafelek, żeby zmienić kolejność — znów działa, gdy masz aktywny plan treningowy

**Commity (6):**

- `d815940` 2026-08-25 — Darken the set-row placeholder text for gym readability
- `2757b26` 2026-08-25 — Replace the per-row set delete with a +/- stepper on the last row
- `65525ef` 2026-08-25 — Let default reps/sets act as placeholders, and add per-set delete
- `e0a34e8` 2026-08-24 — Bump the footer feedback icon size (20px -> 28px)
- `f619988` 2026-08-24 — Left-align the welcome-screen footer and give the feedback icon a home
- `aa4fc4f` 2026-08-24 — Bump to 4.1.0 and add the missing changelog entry

### 4.0.0 · MAJOR · 2026-08-24

**Dla użytkownika (wpis „Co nowego”):**

> **Plany treningowe.** Twórz własne plany treningowe i przypisuj różne ćwiczenia do każdego dnia tygodnia — poniedziałek klatka, wtorek nogi, jak wolisz. Oznacz gwiazdką aktywny plan, a GYM sam pokaże, co dziś robisz; dostęp masz teraz z pigułki obok ikonki wiadomości na górze.
>
> GYM: dwa gotowe plany startowe (Trening A / B) czekają od razu, gdy zaczniesz korzystać z planów

**Commity (13):**

- `8a550d3` 2026-08-24 — Fix Polish plural grammar, re-enable drag-reorder in filtered GYM view, redesign plan-selection UI
- `c2d971b` 2026-08-24 — Let first-time users skip the mandatory plan choice
- `5a4f06a` 2026-08-24 — Match the equipment filter pills to the favorites filter style
- `00b424c` 2026-08-24 — Restyle the Wszystkie/Ulubione filter as small orange pills
- `af8a53b` 2026-08-24 — Group the GYM home grid by muscle, add favorites and an equipment filter
- `daa0ac6` 2026-08-24 — Update the Back Extension exercise icon to the new Figma design
- `3a40e7f` 2026-08-24 — Update app icon to the new Figma design (orange square, white T)
- `cea2224` 2026-08-24 — Add "copy to other days" in the plan editor
- `35da6ac` 2026-08-24 — Drop the caret from the plans pill — plain button, not a dropdown
- `5e46ec5` 2026-08-24 — Drop feedback icon from topbar, enlarge and right-align the plans pill
- `114f294` 2026-08-24 — Add the other 22 exercise icons as real library entries, expand the ready-made plans
- `2079530` 2026-08-24 — Force a plan choice on first launch, before the app opens
- `ec41072` 2026-08-24 — Officially publish training plans (v4.0.0)

### 3.5.0 · MINOR · 2026-08-24

**Dla użytkownika (wpis „Co nowego”):**

> GYM: próba zapisania pustego treningu (bez ćwiczeń albo bez wpisanych wyników) pokazuje teraz popup na środku ekranu, zamiast krótkiego komunikatu, który sam znikał

**Commity (3):**

- `6450243` 2026-08-24 — Fix awkward CHANGELOG wording via /człowiek
- `33d7878` 2026-08-24 — Center empty-workout popup, fix its changelog wording, add close button to Plans
- `7f36ac0` 2026-08-24 — Add orange popup blocking empty-workout saves (v3.5.0)

### 3.4.0 · MINOR · 2026-08-24

**Commity (11):**

- `109d992` 2026-08-24 — Drop orange border on picker-added tiles; gate the panel checkmark on real data
- `d584910` 2026-08-24 — Revert grid "added" tiles to grayscale, move checkmark to the panel list
- `dc996c5` 2026-08-24 — Don't log picker-added exercises to the session until actually tapped
- `8bbb616` 2026-08-24 — Apply topbar-light to the plans and plan editor screens
- `8065729` 2026-08-24 — Scope the GYM light background to header+banner only, not the whole view
- `d28e672` 2026-08-24 — Fix: "Wybierz inne ćwiczenie" button always visible in GYM
- `c4f516b` 2026-08-24 — Flip banner to orange-on-white, fix dark gap, un-gray added tiles
- `4ebf766` 2026-08-24 — Plan picker: select-then-confirm with orange selection, restyle banner
- `77e7f9b` 2026-08-24 — Filter GYM tile grid to today's plan exercises, with a picker for extras
- `508cbf1` 2026-08-24 — Rework training plans: per-day exercise schedule within a single plan
- `f6f7b72` 2026-08-24 — Add training plans (beta, hidden entry point) — v3.4.0

### 3.3.1 · PATCH · 2026-08-24

**Commity (1):**

- `8a55fd3` 2026-08-24 — X on the expanded exercise panel now collapses, not deletes (v3.3.1)

### 3.3.0 · MINOR · 2026-08-24

**Dla użytkownika (wpis „Co nowego”):**

> GYM: drugie tapnięcie pustego ćwiczenia usuwa je z sesji; na liście większy ołówek i nowa ikonka kosza do szybkiego usuwania

**Commity (1):**

- `6b68d2f` 2026-08-24 — Tap-to-undo empty exercises, bigger edit icon, trash icon on the list (v3.3.0)

### 3.2.2 · PATCH · 2026-08-24

**Commity (1):**

- `43130f4` 2026-08-24 — Stop the drag from stuttering on every tile crossing (v3.2.2)

### 3.2.1 · PATCH · 2026-08-24

**Commity (1):**

- `08d483c` 2026-08-24 — Suppress iOS's native long-press image menu on exercise tiles (v3.2.1)

### 3.2.0 · MINOR · 2026-08-24

**Dla użytkownika (wpis „Co nowego”):**

> GYM: przytrzymaj i przeciągnij kafelek ćwiczenia, żeby ustawić własną kolejność — zapamiętujemy ją na stałe

**Commity (1):**

- `e8b14b1` 2026-08-24 — Drag & drop to reorder exercise tiles, long-press to start (v3.2.0)

### 3.1.8 · PATCH · 2026-08-24

**Commity (1):**

- `04e1be6` 2026-08-24 — Fix background bleeding through below the popup (v3.1.8)

### 3.1.7 · PATCH · 2026-08-24

**Commity (1):**

- `2a0c3a1` 2026-08-24 — Drive overlay top/height from window.visualViewport directly (v3.1.7)

### 3.1.6 · PATCH · 2026-08-24

**Commity (1):**

- `aacea0d` 2026-08-24 — Stop popups from jumping when the keyboard opens (v3.1.6)

### 3.1.5 · PATCH · 2026-08-24

**Commity (1):**

- `ebde210` 2026-08-24 — Try the readonly-until-focus trick against Safari's contact autofill (v3.1.5)

### 3.1.4 · PATCH · 2026-08-24

**Commity (1):**

- `470f2f5` 2026-08-24 — Wrap the multi-field "add exercise" inputs in a <form>, randomize autocomplete (v3.1.4)

### 3.1.3 · PATCH · 2026-08-24

**Commity (1):**

- `e816e5f` 2026-08-24 — Rename id="onboardName"/"newExName" away from "Name" (v3.1.3)

### 3.1.2 · PATCH · 2026-08-24

**Commity (1):**

- `92e8adc` 2026-08-24 — Add autocomplete=off to text inputs to stop Safari's contact-fill bar (v3.1.2)

### 3.1.1 · PATCH · 2026-08-24

**Dla użytkownika (wpis „Co nowego”):**

> GYM: dodawanie własnego ćwiczenia otwiera się teraz jako popup, zamiast rozwijać się w miejscu

**Commity (1):**

- `d7843ef` 2026-08-24 — Turn "add custom exercise" into a popup instead of an inline panel (v3.1.1)

### 3.1.0 · MINOR · 2026-08-24

**Dla użytkownika (wpis „Co nowego”):**

> GYM: przy dodawaniu własnego ćwiczenia apka sama podpowie pasującą ikonkę — 22 nowe ikony do wyboru

**Commity (1):**

- `8662166` 2026-08-24 — Suggest a matching icon when adding a custom exercise (v3.1.0)

### 3.0.0 · MAJOR · 2026-08-24

**Dla użytkownika (wpis „Co nowego”):**

> Aplikacja mówi teraz po polsku i angielsku — dopasowuje się automatycznie do języka telefonu

**Commity (1):**

- `1c1b153` 2026-08-24 — Add English translation, auto-detected from system language (v3.0.0)

### 2.9.0 · MINOR · 2026-08-24

**Dla użytkownika (wpis „Co nowego”):**

> GYM: siatka ćwiczeń teraz w 3 kolumnach — większe, czytelniejsze kafelki

**Commity (1):**

- `ee7c7a8` 2026-08-24 — Switch GYM exercise grid to 3 columns (v2.9.0)

### 2.8.0 · MINOR · 2026-08-24

**Dla użytkownika (wpis „Co nowego”):**

> Nowy wygląd dolnej nawigacji — pływająca, półprzezroczysta pigułka zamiast pełnej belki

**Commity (5):**

- `c345e39` 2026-08-24 — Match bottom nav inset to left/right (flat 20px), Strava-style
- `9a0043c` 2026-08-24 — Hide bottom nav while an input is focused (keyboard open)
- `29495a7` 2026-08-24 — Lower bottom nav pill closer to the screen edge, Strava-style
- `d80af62` 2026-08-24 — Set bottom nav pill inset to exactly 20px on all sides
- `b92dfdc` 2026-08-24 — Redesign bottom nav as a floating pill (v2.8.0)

### 2.7.0 · MINOR · 2026-08-24

**Dla użytkownika (wpis „Co nowego”):**

> Nowość: udostępnij trening albo bieg jako grafikę — od razu po zapisie i z poziomu Historii

**Commity (2):**

- `d62422f` 2026-08-24 — Temporarily disable share buttons until the card template is ready
- `2a03563` 2026-08-24 — Add social share cards for workouts and runs (v2.7.0)

### 2.6.0 · MINOR · 2026-08-23

**Dla użytkownika (wpis „Co nowego”):**

> Nowa opcja: zgłoś błąd albo pomysł bezpośrednio z aplikacji — ikonka w górnym pasku

**Commity (3):**

- `f0f1c6d` 2026-08-23 — Bump feedback icon touch target to 44x44 (Apple HIG minimum)
- `a5f5407` 2026-08-23 — Swap feedback icon for the provided speech-bubble SVG
- `19b64aa` 2026-08-23 — Add in-app feedback form (v2.6.0)

### 2.5.11 · PATCH · 2026-08-23

**Commity (1):**

- `7c762a5` 2026-08-23 — Align HISTORY detail card and empty-state text to the same start position

### 2.5.10 · PATCH · 2026-08-23

**Commity (1):**

- `8958986` 2026-08-23 — Widen gap between HISTORY calendar and backup-hint text

### 2.5.9 · PATCH · 2026-08-23

**Commity (1):**

- `41f7ef8` 2026-08-23 — Shrink oversized favicon/touch-icon/manifest icons, cut file 30%

### 2.5.8 · PATCH · 2026-08-22

**Commity (1):**

- `dbc6dd2` 2026-08-22 — Revert welcome-screen scroll lock entirely

### 2.5.7 · PATCH · 2026-08-22

**Commity (1):**

- `8ee5b6a` 2026-08-22 — Properly fix welcome-lock: neutralize min-height conflict, use JS-measured height

### 2.5.6 · PATCH · 2026-08-22

**Commity (1):**

- `ca3c68f` 2026-08-22 — Fix footer missing on first launch until navigating away and back

### 2.5.5 · PATCH · 2026-08-22

**Commity (1):**

- `08724d7` 2026-08-22 — Fix welcome footer overlapping the tile grid on tall-content devices

### 2.5.4 · PATCH · 2026-08-22

**Commity (1):**

- `1852c28` 2026-08-22 — Make welcome-screen scroll lock unconditional (always 100dvh, always clipped)

### 2.5.3 · PATCH · 2026-08-22

**Commity (1):**

- `3c7b970` 2026-08-22 — Temporarily hide the MÓJ PLAN button

### 2.5.2 · PATCH · 2026-08-22

**Commity (1):**

- `76fc012` 2026-08-22 — Block welcome-screen touchmove to stop iOS standalone-PWA rubber-band scroll

### 2.5.1 · PATCH · 2026-08-22

**Commity (2):**

- `d020890` 2026-08-22 — Fix Service Worker silently serving stale content via HTTP cache
- `7a6f6f9` 2026-08-22 — Fix welcome-screen scroll lock not holding on iOS Safari

### 2.5.0 · MINOR · 2026-08-22

**Dla użytkownika (wpis „Co nowego”):**

> Ekran główny nie przewija się już na standardowych telefonach — na mniejszych ekranach scrollowanie działa jak wcześniej

**Commity (1):**

- `e343a22` 2026-08-22 — Re-add welcome-screen scroll lock, conditional on content actually fitting

### 2.4.2 · PATCH · 2026-08-22

**Commity (1):**

- `f08adc4` 2026-08-22 — Fix stray bar flash during screen transitions on height-mismatched screens

### 2.4.1 · PATCH · 2026-08-22

**Commity (1):**

- `40985bc` 2026-08-22 — Replace fade-nudge transition with a real sliding screen transition

### 2.4.0 · MINOR · 2026-08-22

**Dla użytkownika (wpis „Co nowego”):**

> Płynne, kierunkowe animacje przejścia między ekranami

**Commity (1):**

- `b052276` 2026-08-22 — Revert welcome-screen size-fitting; add directional screen-transition animation

### 2.3.0 · MINOR · 2026-08-22

**Dla użytkownika (wpis „Co nowego”):**

> Przesuwanie palcem (swipe) między GYM, RUNNING, HISTORY i STATS

**Commity (1):**

- `c811b6b` 2026-08-22 — Add swipe navigation between GYM / RUNNING / HISTORY / STATS

### 2.2.0 · MINOR · 2026-08-22

**Dla użytkownika (wpis „Co nowego”):**

> Popup „Co nowego” grupuje zmiany według wersji i przewija się, gdy jest ich więcej

**Commity (1):**

- `7e7fec2` 2026-08-22 — Group changelog popup by version with scroll; lock welcome screen to viewport

### 2.1.5 · PATCH · 2026-08-22

**Commity (1):**

- `8cc6ece` 2026-08-22 — History calendar: fixed-width month/year labels so arrows stay put

### 2.1.4 · PATCH · 2026-08-22

**Commity (1):**

- `0d096bd` 2026-08-22 — Patch bumps skip the changelog popup; wider History arrow spacing; bump 2.1.4

### 2.1.3 · PATCH · 2026-08-22

**Commity (1):**

- `f89df2e` 2026-08-22 — History: drop month/year dropdowns now that arrows exist; dot version format

### 2.1.2 · PATCH · 2026-08-22

**Commity (1):**

- `f26dee3` 2026-08-22 — History calendar: split month/year navigation into independent arrows

### 2.1.1 · PATCH · 2026-08-22

**Dla użytkownika (wpis „Co nowego”):**

> Nowy, spójny zestaw ikon ćwiczeń w sekcji GYM
>
> Naprawiona nawigacja miesiącami w Historii — strzałki lewo/prawo, działa też cofanie między latami
>
> Naprawiona widoczność strzałek w wyborze daty (GYM/RUNNING)
>
> Statystyki: strzałki lewo/prawo zamiast jednego przycisku przewijającego tylko do przodu

**Commity (1):**

- `d077c3a` 2026-08-22 — Add "what's new" changelog popup, bump to v2.1.1, adopt semver

### przed 2.1.1 (bez numeru wersji) · 2026-08-21 → 2026-08-22

**Commity (29):**

- `ad9781e` 2026-08-22 — Fix invisible/unclickable prev-next month arrows in HISTORY and date-picker modal
- `360dc4b` 2026-08-22 — Replace GYM exercise tile icons with the Figma icon library set
- `7c4e024` 2026-08-22 — Fix HISTORY calendar breaking when navigating to a year with no logged data
- `ca77417` 2026-08-22 — Replace STATS date-pill single caret with left/right prev/next arrows
- `7fe86fc` 2026-08-22 — Fix welcome greeting font-size to match Figma exactly (18px, was 16px)
- `feea46b` 2026-08-22 — Restyle welcome greeting to match design: small white text above headline instead of orange caps label
- `fa03bbe` 2026-08-22 — Add lightweight local profile (name prompt), backup reminder notice, and thread profile name into export/import
- `c60f510` 2026-08-22 — Auto-reload the app when a new Service Worker takes control, so open tabs pick up updates without manual refresh
- `17eaab5` 2026-08-22 — Add PWA installability for Android: 192x192 icon in manifest, network-first Service Worker for offline support
- `532b353` 2026-08-21 — Add privacy-friendly GoatCounter analytics: track screen navigation and key actions (save workout/run, add custom exercise)
- `dafcfca` 2026-08-21 — Enlarge GYM exercise tiles slightly (grid gap 12px to 9px, ~+2px per tile)
- `eb238bd` 2026-08-21 — Unify topbar logo/plan-button height across all screens; add breathing room between header and first STATS card
- `ed7ab5f` 2026-08-21 — STATS: fix vertical spacing/hierarchy inside cards to match Figma (title-subtitle tight, section gaps generous)
- `251e6b4` 2026-08-21 — STATS: add missing GYM/RUNNING icon+label headers to each stats card
- `67c534d` 2026-08-21 — STATS: add check/uncheck icons and orange/peach colors to toggle buttons; revert running summary tiles to dark filled style matching updated Figma
- `3f23f9f` 2026-08-21 — HISTORY: full-width orange calendar from top of viewport (matching GYM/RUNNING pattern); sessions collapse to compact bars by default, click to expand, X to collapse; running sessions show stat tiles when expanded
- `be3cf82` 2026-08-21 — RUNNING: add week-progress dots and replace distance/time/pace inputs with tile display matching updated Figma design
- `79417e6` 2026-08-21 — RUNNING: full-width white panel from top of viewport (same as GYM); remove stale invisible empty-hint text
- `ea09843` 2026-08-21 — GYM screen: white topbar merges with panel, orange logo, matching Figma reference
- `d7c1bf6` 2026-08-21 — Precise 1:1 spacing/sizing fixes from Figma across all v2.0 screens
- `935a90a` 2026-08-21 — Add multi-activity dot indicator to calendar days with more than one logged session
- `397273a` 2026-08-21 — Match v2.0 STATS screen from Figma: single white card, bordered stat tiles
- `b8a6ad9` 2026-08-21 — Match v2.0 HISTORY screen from Figma: session details as white cards
- `56b17bd` 2026-08-21 — Match v2.0 GYM/RUNNING screens from Figma: unified white panel, outline exercise tiles, grayed added-state, full-width add button
- `714e402` 2026-08-21 — Match v2.0 welcome screen spacing from Figma: tighter grid padding, bigger tile icons/gap, compact plan button with caret
- `5741750` 2026-08-21 — Disable pinch and double-tap zoom for app-like feel
- `2faf353` 2026-08-21 — Add app version and copyright footer to home screen
- `4878609` 2026-08-21 — Rename to index.html
- `0322a73` 2026-08-21 — Add Thryve.html

