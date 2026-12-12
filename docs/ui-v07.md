# SparkDAW v0.7 — real UI redesign

This branch starts the deep redesign on top of v0.6 (blue accent, new icon,
ASIO/MIDI panel, ccache/package-only workflows, pruning).

## First changes in this branch

- Quieter chrome: no blink-alert indicators, no widget prelight, no track
  meters by default, no input meter scopes.
- Toolbar flags were already hidden in v0.5/v0.6.

## Target layout (next iterations)

- Top transport bar: session, transport, tempo, CPU/latency.
- Left track panel: track list with record/mute/solo.
- Centre arrange view with ruler, regions, automation lanes.
- Right inspector for selected track/region/plugin.
- Bottom collapsible mixer dock.
- Piano roll as a tab/panel.

## Component kit

SparkDAW buttons, knobs, faders, meters, chips and empty states; flat widgets,
32px rows, 16px panel padding, one blue accent.

## First-run session

"First Steps": MIDI synth track, metronome, 4 bars, PortAudio backend, JACK
hidden on Windows, MIDI 2.0 tab with WinMM/MME guidance.
