************************************************
Imperium (base) - Copyright (c) 2026 hekuzi
Free to use and change with credit
See LICENSE.txt *
************************************************

# Imperium

A Black Ops 3 Zombies mod menu base that looks like Windows File Explorer.

Imperium is a **base**, so it comes with the menu itself and a few example options, not a full set of mods. It's a starting point for building your own menu.

**Includes:** folders and subfolders, a mouse-style pointer, classic button controls, search, sorting, four themes, and protection against BO3's HUD limits.

## What you need

- Call of Duty: Black Ops III with Zombies, on PC
- [Infinity Loader](https://www.infinityloader.com/)

## 1. Download

1. At the top of this GitHub page, click the green **Code** button.
2. Click **Download ZIP**.
3. Right-click the downloaded file and choose **Extract All**.

## 2. Install

1. Find your Infinity Loader **Projects** folder and open the Black Ops 3 folder inside it.
2. Make a new folder there called `Imperium`.
3. Copy all 10 `.gsc` files from the download into it:

```
Imperium/
  main.gsc
  structure.gsc
  features.gsc
  menu.gsc
  controls.gsc
  search.gsc
  settings.gsc
  hud.gsc
  overflow.gsc
  utilities.gsc
```

Keep all 10 files together. The menu won't compile if one is missing.

## 3. Inject

1. Start Black Ops 3 and go to the Zombies lobby. **Don't start the match yet.**
2. Open Infinity Loader and select **Black Ops 3** as the game.
3. Open the `Imperium` project.
4. Compile and inject it.
5. Start a solo or private match.

When you spawn, you should see **Infinity Loader | Project: Imperium** on screen. Only the host gets the menu.

> Button names and folder locations can differ between Infinity Loader versions. If something doesn't match, ask in the Discord linked on the Infinity Loader website.

## Controls

Press **ADS + Melee** to open the menu.

| Action | Cursor mode (default) | Classic mode |
|---|---|---|
| Move | Look around to move the pointer | ADS for up, Fire for down |
| Select | Fire | Use |
| Go back or close | Melee | Melee |

To switch modes, open `System` and select `Controls.cfg`. Search needs the pointer, so it only works in cursor mode.

## Restarting a match

A **fast restart removes the menu**. You can either:

- open `System` and click `RestartMap.bat` twice, which reloads the whole map, or
- inject the menu again.

If the menu doesn't come back after `RestartMap.bat`, inject it again.

## Troubleshooting

**The menu doesn't load**
- Inject from the lobby, before the match starts.
- Make sure you're the host.
- Check that Infinity Loader is set to Black Ops 3.

**It won't compile**
- Check that all 10 files are in the project folder.
- Remove any older copy of the menu from the project. Two copies of the same function will stop it compiling.

**Text says "Restart match"**
- The menu has reached BO3's limit for HUD text. End the match, then start a new one.

## Adding your own options

1. Add the menu entry in `structure.gsc`:

   ```
   self addAction("Examples", "Hello.bat", ::sayHello);
   ```

2. Write the function in `features.gsc`:

   ```
   sayHello()
   {
       self iprintln("Hello!");
   }
   ```

`features.gsc` also has a template for on/off toggles. Keep every `#include` and `#define` in `main.gsc`.

## Use it responsibly

Only use Imperium in solo or private matches with people who are fine with mods. Using mods in public matches can ruin the game for others and may get your account banned. You use it at your own risk.

## License

See [LICENSE.txt](LICENSE.txt) for the full terms.

Imperium is an unofficial fan project. It is not affiliated with or endorsed by Activision, Treyarch or Infinity Loader.
