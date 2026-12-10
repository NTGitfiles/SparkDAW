# SparkDAW v0.5 — ASIO and Windows MIDI Services

This branch adds two things to the v0.5 overhaul build.

## ASIO (PortAudio)

- The Steinberg ASIO SDK is **not committed** to the repository (its license forbids redistribution).
- CI installs `mingw-w64-ucrt-x86_64-asiosdk` from MSYS2 UCRT64.
- CI builds PortAudio from pinned v19.7.0 source with:
  - `PA_USE_ASIO=ON`
  - `ASIOSDK_ROOT_DIR=/ucrt64/include/asiosdk`
  - `PA_USE_JACK=OFF`
  - static libraries only
- The build verifies `/ucrt64/include/pa_asio.h` exists before configuring Ardour, so ASIO support cannot silently disappear.

At runtime, ASIO devices appear through the PortAudio backend in Audio/MIDI setup. WASAPI shared mode remains available.

## Windows MIDI Services / MIDI 2.0

- Windows MIDI 2.0 endpoints are managed by the Windows MIDI Services class driver.
- SparkDAW v0.5 still uses the legacy **WinMM/MME** MIDI backend, which is what Ardour supports on Windows.
- The Audio/MIDI dialog now has a **MIDI 2.0** tab that enumerates WinMM/MIDI inputs (e.g. nanoKEY2) and explains:
  - select **PortAudio** as the audio backend (not JACK),
  - choose a MIDI 1.0/legacy input,
  - enable a controller's legacy MIDI driver if it is missing.

This is detection + guidance, not a full MIDI 2.0 transport; a native MIDI 2.0 backend would need C++/WinRT and a different toolchain.

## Faster future builds

- `msys2/setup-msys2` package caching is explicit (`cache: true`).
- `actions/cache` caches `tools/cache` (pinned waf/PortAudio archives) and `src/build` (waf objects), keyed by source hashes.
- Downloads verify SHA256 before reuse, so a corrupted cache cannot produce a bad build.
