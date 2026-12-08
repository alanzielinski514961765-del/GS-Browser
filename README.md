# GS BROWSER

Lekka przeglądarka na silniku **Gecko** budowana pod **Windowsa** z automatycznym buildem w **GitHub Actions**.

## Moduły
- **GS Core** (`core-gecko/`) — polityki, wyłączenie zbędnej telemetrii i bazowa konfiguracja Gecko.
- **GS Skins + GS Dock + GS Grid** (`ui-gx/`) — ciemny interfejs z akcentem, pasek boczny i strona startowa.
- **GS Pulse / GS Flush / GS Throttle** (`control-panel/gs-control.ps1`) — podgląd RAM, czyszczenie working setu i zmiana priorytetu procesów.

## Wydanie paczki
Push na `main` uruchamia build i zapisuje artefakt `GS-Browser-win64`. Tag `v0.1.0` publikuje paczkę `GS-Browser-v0.1.0-win64.zip` w **Releases**.
