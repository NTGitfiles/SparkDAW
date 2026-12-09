# Your first SparkDAW session (no DAW experience needed)

This is written for someone who has never used Ardour or a DAW. SparkDAW v1
opens into a ready-made session so there is nothing to set up before you make
sound.

## 1. Open the app

Run `SparkDAW` from the VSCode build task, or `tools\run.ps1`. No installer, no
sign-in, no licence prompt. On first launch you see a session called
**First Steps** with one track: **Synth 1**.

## 2. Make a sound

- Click the **play** button in the top bar (or press `Space`). A gentle click
  keeps time.
- Click in the piano-roll area on a piano-key row to place a note. Press
  `Space` again to hear it play.
- If you have a MIDI keyboard plugged in, arm the track with the small **●**
  button and play — notes appear as you play them.

## 3. Change the sound

- Double-click the synth track to open its controls. Try the waveform selector
  and the filter cutoff. Everything is audible immediately; nothing needs
  routing.
- Drag the right edge of a note to make it longer, or drag the note up/down to
  change pitch.

## 4. Mix it

- Open the mixer at the bottom. Move the **fader** up/down for volume and turn
  the **pan** knob to place the sound left/right.
- Add **EQ** or **Compressor** from the plugin list. They are already set to
  gentle, useful starting values.

## 5. Record something

- Press the round **record** button, play or sing into your microphone, then
  press **Stop**. A new audio region appears on a track.
- Press `Space` to hear it back. Nothing is destroyed — you can trim the edges
  of the region and the original recording stays intact.

## 6. Save

- `File → Save Session` writes a `.spd` file plus a session folder next to it.
- Reopen it any time with `File → Open`. SparkDAW checks the file contents, so
  a stray `.spd` file from another program will not confuse it.

## Where things live

Everything SparkDAW creates is inside its own folder: sessions in
`user_data\sessions\`, settings in `user_data\settings.ron`, crash backups in
`user_data\crash\`. Nothing is written to Windows, the registry or your
user profile.

## Shortcut cheat sheet

| Key | Action |
| --- | --- |
| `Space` | Play / stop |
| `R` | Record |
| `Ctrl+S` | Save session |
| `Ctrl+Z` / `Ctrl+Y` | Undo / redo |
| `+` / `-` | Zoom in / out |
| `Delete` | Remove selected notes/regions |
