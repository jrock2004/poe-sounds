# PoE 2 filter sounds

The custom sounds for my League Starter loot filter. The filter needs them, so install both.

## Install (PC only)

1. Follow the [League Starter filter on FilterBlade](https://www.filterblade.xyz/?profile=jrock2004&saveState=CK4F7ESDT0JDC9&isPreset=false&game=Poe2).
2. Download [league-starter-sounds.zip](https://github.com/jrock2004/poe-sounds/releases/latest/download/league-starter-sounds.zip) and open it.
3. Copy all the MP3 files into `Documents\My Games\Path of Exile 2`. If your Documents folder is in
   OneDrive, use `OneDrive\Documents\My Games\Path of Exile 2`. Don't put them in a subfolder or
   rename them.
4. In game, open Options, select the filter and reload it. Restart the game if you don't hear the
   sounds.

Consoles can't use custom sound files.

## Credits

Files with a creator's name in them are that creator's voice: Asuzara, GhazzyTV, Lolcohol,
Stefan Gold and Zizaran. All rights stay with them.

## Updating the sounds

Download the filter from FilterBlade, then run:

```powershell
.\build.ps1 "$HOME\Downloads\1 - League Starter.zip"
```

It updates `sounds/` to match the filter and builds `dist/league-starter-sounds.zip`. Commit the
changes, then attach that zip to a new GitHub release. Keep the zip's name the same so the download
link keeps working.
