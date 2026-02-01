**I. Dokumentacja projektowa**

1. Opis tematyki i cel projektu 

Temat: Aplikacja mobilna i webowa wspomagająca współpracę trenera biegania z podopiecznymi.

Cel: Cyfryzacja planów treningowych, monitorowanie postępów biegaczy oraz automatyzacja komunikacji na linii trener-zawodnik.

2. Skład zespołu i role 

Piotr Nogalski - Fullstack Developer/Project Manager

3. Stos technologiczny

Frontend: Flutter (Dart) – jedna baza kodu dla Android, iOS i Web.

Backend: Python + Django + Django REST Framework (DRF).

Baza Danych: SQL Lite, możliwość migracji do PostgreSQL.

Panel Admina: Django Admin (gotowy moduł w Django).


II. Szczegółowe funkcjonalności

Moduł Autoryzacji i Zarządzania Kontem

Backend: Endpointy oparte o djangorestframework-simplejwt (JWT) do bezpiecznego logowania i rejestracji.

Role: Wykorzystanie niestandardowego modelu User z polem role (wybór: COACH lub RUNNER). Konta trenerskie są domyślnie nieaktywne (is_active=False) i wymagają aktywacji przez Administratora.

Zarządzanie Profilem: Możliwość edycji danych osobowych (imię, nazwisko, email) oraz zmiany hasła z poziomu aplikacji mobilnej.

Sesja: Automatyczne logowanie (AutoLogin) przy starcie aplikacji dzięki przechowywaniu tokenu w pamięci urządzenia (shared_preferences).

Moduł Trenera (Panel Zarządzania)

Baza Biegaczy: Globalna lista wszystkich dostępnych biegaczy w systemie z możliwością przypisania ich do siebie ("Rekrutacja").

Zarządzanie Podopiecznymi: Lista "Moi Podopieczni" z podglądem punktów, możliwością wejścia w kalendarz ucznia oraz opcją usunięcia zawodnika z listy (rozwiązanie relacji).

Kreator Treningów z Cyklicznością: Formularz pozwalający dodawać treningi pojedyncze lub serie (codziennie/co tydzień/co miesiąc) z określeniem liczby powtórzeń.

Mój Plan: Osobisty kalendarz trenera, pozwalający mu prowadzić własne treningi niezależnie od zarządzania uczniami.

Moduł Użytkownika (Biegacza)

Interaktywny Kalendarz: Widok miesięczny (table_calendar) prezentujący zaplanowane i wykonane aktywności.

Realizacja i Edycja: Oznaczanie treningów jako "Wykonane" (status DONE), co skutkuje naliczeniem punktów. Możliwość usuwania aktywności (ikonka kosza).

Model Hybrydowy (Self-Coaching): Biegacz może samodzielnie dodawać sobie treningi (również cykliczne) i określać ich parametry (dystans, tempo), nie będąc zależnym wyłącznie od trenera.

Statystyki (Wizualizacja): Moduł wykresów (fl_chart) prezentujący postępy na pomarańczowym wykresie liniowym. Oś X to daty, oś Y to dystans kumulatywny (narastający), co obrazuje całkowity przebieg w czasie.

Dodatkowe funkcje (System Lojalnościowy i Logika Biznesowa)

Streak System (Grywalizacja):

Logika: Backend przy zaliczaniu treningu sprawdza datę ostatniej aktywności. Jeśli last_training_date == wczoraj, seria (streak) rośnie, a użytkownik otrzymuje więcej punktów (mnożnik). Przerwa resetuje serię do 1.

Filtrowanie Widoczności: Zaawansowana logika w views.py (użycie obiektu Q), dzięki której Trener widzi w kalendarzu tylko treningi swoich aktualnych uczniów oraz własne, a historia usuniętych uczniów znika z jego widoku.

III. Architektura (Modele Danych)

User (CustomUser)

Rozszerza standardowy model Django AbstractUser.

role: Wybór ('COACH', 'RUNNER').

coach: Klucz obcy do samego siebie (self), relacja Jeden-do-Wielu (Trener ma wielu uczniów, uczeń ma jednego trenera).

total_points: Sumaryczna liczba punktów lojalnościowych.

current_streak: Aktualna długość serii dni treningowych.

last_training_date: Data ostatniego zaliczonego treningu (do obliczania serii).

TrainingPlan

coach (FK): Kto utworzył plan (autor).

runner (FK): Kto ma wykonać plan (wykonawca).

date: Data zaplanowanego treningu.

title, description: Tytuł i opis treningu.

distance_km: Dystans w kilometrach (float).

pace: Tempo biegu (tekst, np. "5:30").

status: Status aktywności ('PLANNED', 'DONE').

runner_feeling: (Opcjonalnie) Ocena samopoczucia po biegu.

LoyaltyLog

user (FK): Użytkownik, który otrzymał punkty.

points: Wartość przyznanych punktów.

date: Data przyznania (automatyczna).

Cel: Tabela służąca do audytu i historii przyznawania punktów.