# Improved Land Selection

Improved Selection mod for land combat units, integrated with the ReUI framework.

## Selection Categories (Onscreen Only)

When triggering the selection hotkeys, onscreen units that belong to that group and any you've added to that group are selected.

1. **Select all onscreen mml/sniper**
   - Matches: `(MOBILE * SILO * BUILTBYTIER3FACTORY * LAND) + SNIPER`
2. **Select all onscreen directfire**
   - Matches: `MOBILE * LAND * DIRECTFIRE * BUILTBYTIER3FACTORY - ENGINEER - SNIPER`
3. **Select all onscreen land AA**
   - Matches: `MOBILE * LAND * ANTIAIR - DIRECTFIRE - ENGINEER`
4. **Select all onscreen shields/deceivers**
   - Matches: `(BUILTBYTIER3FACTORY * STEALTHFIELD * MOBILE - EXPERIMENTAL) + (MOBILE * SHIELD * BUILTBYTIER3FACTORY * LAND - DIRECTFIRE)`

## Custom Bindings

You can add any selected units to the these categories dynamically through additional hotkeys. If a unit that by default fits into one of the four categories, joins another one, it will not be selected by its original category:

- **Add selected units to MML/Sniper selection**
- **Add selected units to Direct Fire selection**
- **Add selected units to Land AA selection**
- **Add selected units to Shields/Deceivers selection**

Requires: ReUI


https://github.com/user-attachments/assets/fb19a9c8-9afe-42d9-ab19-a59189f0b832

