# BijouCounter

BijouCounter is a WoW 1.12 / TurtleWoW addon that tracks Hakkari Bijous in your bags and shows a live count in a small movable window.

It is designed for players farming Zul'Gurub bijous who want a quick at-a-glance inventory counter without opening bags and manually counting stacks.

## Features

- Tracks all 9 Hakkari Bijou colors
- Shows individual counts for each bijou type
- Shows a total bijou count
- Updates automatically when your bags change
- Reacts to loot messages for quick refreshes after looting bijous
- Small movable on-screen frame
- Saves visibility and frame position between sessions
- Includes slash commands for visibility, updates, and debugging

## Tracked bijous

- Blue Hakkari Bijou
- Bronze Hakkari Bijou
- Gold Hakkari Bijou
- Green Hakkari Bijou
- Orange Hakkari Bijou
- Purple Hakkari Bijou
- Red Hakkari Bijou
- Silver Hakkari Bijou
- Yellow Hakkari Bijou

## Installation

1. Copy the `BijouCounter` folder into `Interface\AddOns\`
2. Make sure the final path is:
   `Interface\AddOns\BijouCounter\`
3. Start the game or reload the UI with `/reload`

## Usage

Once loaded, the addon can display a window showing your current bijou counts.

- Drag the title bar to move the frame
- The addon remembers its last position
- The display updates automatically while visible

## Slash commands

- `/bc` - show command help
- `/bc show` - show the bijou counter frame
- `/bc hide` - hide the frame
- `/bc toggle` - toggle frame visibility
- `/bc update` - force a manual refresh
- `/bc debug` - toggle debug mode and scan bags
- `/bc ids` - print the tracked bijou item IDs

## How it works

BijouCounter scans bags 0 through 4, checks item IDs against the Hakkari Bijou list, and totals the matching stacks.

It updates from:

- `BAG_UPDATE`
- `PLAYER_ENTERING_WORLD`
- loot chat messages that contain Hakkari Bijous
- a periodic backup refresh while the frame is visible

## Notes

- The counter only shows bag inventory, not bank or mail storage.
- Automatic refreshes while hidden are intentionally limited; showing the frame forces an immediate update.
- Debug mode prints bag scan and loot-detection information to chat.

## Files

- `BijouCounter.lua` - addon logic and UI creation
- `BijouCounter.toc` - addon metadata
