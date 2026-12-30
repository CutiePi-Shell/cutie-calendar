# Cutie Calendar

A simple, Cutie-styled monthly Calendar app with per-date notes stored using `CutieStore`.

## Project Layout

- `src/main.cpp` — Minimal Qt/QML entry point (matches `cutie-settings`).
- `src/qml/main.qml` — Month grid, Today/Next/Previous navigation, note indicators, and a notes card for the selected date backed by `CutieStore` (`Cutie.Store`).
- `src/qml/Card.qml` — Rounded translucent card matching `cutie-system-monitor`.

## Build

```bash
cmake -B build
cmake --build build
```
