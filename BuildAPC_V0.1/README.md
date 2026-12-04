# BuildAPC V0.1 — playable factory prototype

This is a clean, isolated rebuild branch. The older V7/V9 place files on `main` are untouched.

## Included
- Generated starter factory floor and assembly station.
- Server-owned starting cash and PC-kit inventory.
- ProximityPrompt assembly loop: consume one kit, wait, receive sale revenue.
- HUD showing money, kits, and game year.

## Open in Roblox Studio
This source project uses Rojo. Install Rojo and its Roblox Studio plugin, run `rojo serve` in this folder, then connect the plugin. Alternatively, copy scripts into the Roblox services shown in `default.project.json`.

## Current limitations
- No DataStore saving yet.
- One shared assembly station; no upgrades or worker AI.
- Production and sale are combined for this first vertical slice.
- Not launched in Roblox Studio in this environment; test before publishing.

## Next milestone
Separate production, quality testing, packaging, and shipment; then add purchasing/replenishment and save data.
