# BuildAPC — playable core v1.0

This package adds a working, server-authoritative economic gameplay loop to the existing Roblox place.

## Included
- Server-owned cash, inventory, finished PCs, staff, factory level, research, year, XP and sales.
- Component shop with unlock years and prices.
- PC production recipes that consume real inventory.
- Sales that consume finished stock and pay the player.
- Research, staff hiring, factory upgrades and year progression.
- DataStore loading, autosaving and shutdown saving.
- Multi-tab UI: Overview, Shop, Production, Warehouse, Research, Company, Finance.
- RemoteFunction validation and a per-player action cooldown.

## Install into the existing place
1. Open the existing BuildAPC place in Roblox Studio and make a backup first.
2. In Explorer, create a **Script** under **ServerScriptService**, name it `BuildAPCServer`, and paste `roblox/BuildAPCServer.server.lua`.
3. In **StarterPlayer > StarterPlayerScripts**, create a **LocalScript** named `BuildAPCClient` and paste `roblox/BuildAPCClient.client.lua`.
4. Remove/disable older BuildAPC scripts that create a conflicting economy UI or use the same remote names. Do not delete unrelated map/building scripts.
5. Publish the place. In **Game Settings > Security**, enable **Enable Studio Access to API Services** only for Studio DataStore testing. Use a separate test place where possible.
6. Run **Test > Start** with one server and one or more clients. Check the Output window.

The server creates `ReplicatedStorage/BuildAPC_Remotes` automatically.

## First gameplay loop
1. Start with $25,000.
2. Buy the components for Starter PC in Shop.
3. Open Production and produce a Starter PC.
4. Sell the finished PC.
5. Hire staff, upgrade the factory, research technologies and advance the year.

Starter PC requires one each of: Budget CPU, Entry GPU, 8 GB RAM, Basic Motherboard, Tower Case, 500W PSU and Air Cooler.
Creator PC is unlocked in 2018 and requires Creator CPU, RTX-class GPU, 16 GB RAM, Basic Motherboard, Tower Case, 500W PSU, Air Cooler and 1 TB SSD.

## Important notes / current scope
- This is a functional vertical slice, not the entire finished tycoon. It deliberately keeps the existing map intact.
- Research currently advances the technology year and records completion; the catalogue has a small starter set of representative parts. Add more parts/recipes in the server Catalog/Recipes tables.
- Staff and factory upgrades affect capacity and limits; a full timed conveyor/worker simulation, supplier contracts, random customer demand, detailed compatibility matrix, taxes, loans, competitor AI and physical factory placement are later systems.
- DataStore access cannot be verified from this repository. Studio API access and a published test place are required to test persistence.
- Never trust client-side prices or inventory. All purchase/production/sale validation runs on the server.
- Review the Output window and run multiplayer tests before publishing to players.

## Files
- `roblox/BuildAPCServer.server.lua` — server economy, validation and persistence.
- `roblox/BuildAPCClient.client.lua` — generated UI and client interaction.
