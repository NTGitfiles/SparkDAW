# SparkDAW v0.6 — Cubase-style UI overhaul

Target: Cubase LE-style layout, SparkDAW branding, Cubase-style blue accent.

## Layout

- Top transport bar: session name, transport controls, tempo/time signature, CPU/latency.
- Left track panel: track list, record-arm, mute/solo, colour swatches.
- Centre: arrange view with ruler, regions, automation lanes; piano roll as a tab/panel.
- Right: inspector for selected track/region/plugin.
- Bottom: collapsible mixer dock.
- Status bar: backend, sample rate, CPU, disk.

## Visual tokens

- Chrome: graphite `#1C1F24` / `#22262D`, borders `#2B3138`.
- Accent: Cubase-style blue `#3E8FD6`; dim `#2F6FA8`; light `#5A9FD8`.
- Text: primary `#D6DBE2`, secondary `#8B939D`, muted `#5A626C`.
- Inter UI font, JetBrains Mono for numbers, Phosphor icons, SparkDAW bolt brand mark.

## Component kit

- Reusable SparkDAW buttons, knobs, faders, meters, chips and empty states.
- Flat widgets, 32px rows, 16px panel padding, 6-8px radius.
- One accent colour; no gradients, no gloss.

## First run

- "First Steps" session: MIDI synth track, metronome, 4 bars.
- PortAudio backend default; JACK hidden on Windows.
- MIDI 2.0 tab lists WinMM/MME inputs with fallback guidance.

## Build speed

- ccache shim caches compiler output.
- Package-only workflow repackages from a staged artifact without recompiling.
- Object/archive caches avoid repeated downloads and full rebuilds.
- Pruning removes development-only files from the installer.

## Scope note

The deep C++ layout/widget changes land incrementally on this branch after the base palette, speed and packaging work is validated by CI.
