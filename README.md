# Boss Notepad

A small notepad for WoW Forever with short notes for the Barrow Deeps raid: one tab per boss, laid out like a spreadsheet (ability, what it does, what to do, and each role's job). Every tab has a box for your own notes.

It only shows text. It doesn't read the fight, react to the boss, act for your character or send messages. It is free, and the code is open and readable.

## Use

- `/boss`: open or close (also the addon button at the minimap, Esc closes)
- `/boss 3` or `/boss khalith`: open that boss
- `/boss size 0.8`: smaller or bigger (0.6 to 2)
- `/boss reset`: reset position and size, your notes are kept
- Drag the window to move it.

The window can stay open in combat and you can switch tabs there. Typing in your own notes only works out of combat, so your keys always reach the game.

## Change the notes

Edit `BossNotepad/Notes.lua`, then `/reload`.

## Install

Copy the `BossNotepad` folder to `World of Warcraft\_forever_\Interface\AddOns\` and restart the game.

## Source

Notes summarised from [Barrow Deeps Raid Guide: Every Boss in 8 Minutes](https://www.youtube.com/watch?v=yUXAcWyDEYg) by Ctrl Alt Flex.

## Tests

`cd tests`, `npm install` once, then `node run.js`.
