# Obsidian: Inkdrop theme

Makes Obsidian look like Inkdrop v6 (default light and dark): notebooks on the
left, a note list in the middle, a raw-Markdown editor on the right. It uses
only built-in Obsidian features, so no community plugins are needed.

- `themes/Inkdrop/` is the theme.
- `Notes.base` is the note list. It shows the notes in the open note's folder.
- `themes/Inkdrop/apply-layout.py` adds the note list to the left sidebar.

## Install

Replace `<vault>` with the path to your vault.

1. Copy the files:

   ```sh
   cp -r themes/Inkdrop "<vault>/.obsidian/themes/"
   cp Notes.base "<vault>/"
   ```

   Keep the name `Notes.base` and keep it in the vault root. The theme and the
   layout script both look for it there.

2. In Obsidian, open **Settings → Appearance**. Select the **Inkdrop** theme
   and turn off the ribbon.

3. Open **Settings → Editor**. Set the default editing mode to **Source mode**,
   turn on line numbers, and turn off readable line length.

4. Quit Obsidian, then add the note list to the layout:

   ```sh
   python3 "<vault>/.obsidian/themes/Inkdrop/apply-layout.py" "<vault>"
   ```

   Obsidian reads its layout only at startup and overwrites it while running,
   so the script refuses to run while Obsidian is open. Pass `--wait` to make
   it wait until you quit. The previous layout is saved as
   `.obsidian/workspace.pre-inkdrop.json`.

   To do this step by hand instead, open `Notes.base` and drag its tab to the
   bottom edge of the left sidebar.

## Notes

- Built and checked on Linux with Obsidian 1.15. Not yet checked on macOS.
- Fonts fall back from Inter and Adwaita Sans to the system font, and from
  JetBrains Mono to the system monospace font.
- The theme hides Obsidian's own window buttons on Linux and Windows.
- Colors come from Inkdrop's published design tokens
  (<https://github.com/inkdropapp/css>, MIT).
