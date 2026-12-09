# SparkDAW UI style

Calm, spacious dark. Low-contrast chrome, one accent colour, generous spacing.
Not dense, not modal-heavy.

## Palette (ARGB, as used by `.colors` files)

| Role | Value |
| --- | --- |
| page background | `1C1F24FF` |
| raised panel | `22262DFF` |
| sunken lane / timeline | `181B20FF` |
| border | `2B3138FF` |
| primary text | `A8AFB8FF` |
| secondary text | `6F7883FF` |
| muted text | `4E5660FF` |
| **accent** | `7AA2C0FF` |
| accent dim | `3C5263FF` |
| clip / warning | `A96B6BFF` (desaturated, used sparingly) |

Only the accent is saturated. Meter colours stay muted until clipping.

## Type and icons

- UI: **Inter** (`assets/fonts/Inter.ttf`), bundled.
- Numeric / time / note names: **JetBrains Mono**
  (`assets/fonts/JetBrainsMono.ttf`), bundled.
- Icons: **Phosphor** (`assets/icons/Phosphor.ttf`), bundled, regular weight,
  PUA code points (e.g. play `U+E3D0`, pause `U+E39E`, stop `U+E46C`).
- Licences ship next to the fonts in `assets/fonts/` and `assets/icons/`.

## Spacing

- Panel padding: 16 px. Item spacing: 10 px. Row height: 28 px.
- Corner radius: 6-8 px. Borders: 1 px, never brighter than `border`.
- Toolbars use 12 px gaps; group related controls into quiet, unbordered sets.

## Implementation points (upstream paths)

- Colour theme: `gtk2_ardour/themes/*-ardour.colors` → new
  `calmdark-sparkdaw.colors`, with `<Ardour theme-name="SparkDAW Calm Dark">`;
  default set in `gtk2_ardour/ui_config_vars.inc.h` (`color-file = "calmdark"`).
- Widget rc: upstream `clearlooks.rc` is retained for now (the GTK engine is
  still named `Ardour`). A dedicated `sparkdaw-calm.rc` is deferred until the
  vendored engine is renamed; the accent is delivered through the `.colors`
  theme above.
- Keep all aliases used by `ui_config.cc` (including `gtk_*` aliases) pointing
  into the small palette above.
- Web surfaces (later): `share/web_surfaces/builtin/*/main.css` and
  `ardour-toolkit-theme/css/root.css`.

## Rebrand touchpoints

`--program-name=SparkDAW` covers defines, config dir, generated icon rc, theme
filename suffix and helper prefixes. Manual edits still needed in
`gtk2_ardour/about.cc`, `splash.cc`, `session_dialog.cc`, desktop/appdata files,
`tools/x-win/package.sh`, `bundle_env_mingw.cc` (`ARDOUR_SELF`),
`libs/ardour/wscript` (`PACKAGE`) and the logo/icon assets. See the research
notes recorded in the roadmap issue for the file/line list.
