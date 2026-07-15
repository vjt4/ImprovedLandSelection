# Improved Land Selection

Improved Selection mod for land combat units, integrated with the ReUI framework.

## Selection Categories (Onscreen Only)

1. **Select all onscreen mml/sniper**
   - Matches: `(MOBILE * SILO * BUILTBYTIER3FACTORY * LAND) + SNIPER`
2. **Select all onscreen directfire**
   - Matches: `MOBILE * LAND * DIRECTFIRE * BUILTBYTIER3FACTORY - ENGINEER - SNIPER`
3. **Select all onscreen land AA**
   - Matches: `MOBILE * LAND * ANTIAIR - DIRECTFIRE - ENGINEER`

## Custom Bindings

You can add custom units (e.g. mobile shields, stealth fields, etc.) that do not natively fit into these categories to your selections using the following actions:
- **Add selected units to MML/Sniper selection**
- **Add selected units to Direct Fire selection**
- **Add selected units to Land AA selection**

When triggering the selection hotkeys, any alive, onscreen units that you have added to that group will also be selected.

Requires: ReUI
