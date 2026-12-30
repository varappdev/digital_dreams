# Digital Dreams

A Roblox game written in Luau. The files here are the source of truth, and Rojo syncs them one way into Roblox Studio.

## Structure

`default.project.json` maps folders to Roblox services:

| Folder | In Studio | Holds |
| --- | --- | --- |
| `src/first` | `ReplicatedFirst.First` | Client code that runs before the game has replicated |
| `src/client` | `StarterPlayerScripts.Client` | All other client code |
| `src/server` | `ServerScriptService.Server` | Server code |
| `src/maps` | `ServerStorage.Maps` | One Model per world, with an invisible `Spawn` part marking where players arrive |
| `src/shared` | `ReplicatedStorage.Shared` | Modules and remotes used by both sides |
| `packages/roblox` | `ReplicatedStorage.Packages` | Installed dependencies |

- Rojo turns `*.server.luau` into a Script, `*.client.luau` into a LocalScript and any other `*.luau` into a ModuleScript. Other instances, such as RemoteEvents, are `*.model.json` files.
- `packages/`, `e.rbxl` and `sourcemap.json` are generated and gitignored. Change a dependency's source with `embr patch`, so the edit survives installs.

## Tools

- **Ember** (`embr`) manages packages, tool versions and scripts, all declared in `ember.toml`. Packages come from the Wally index, but `embr` replaces the Wally CLI. After changing `ember.toml`, run `embr install`, then `embr check`.
- **Rojo** syncs and builds. The user normally has `embr serve` running already, so check before starting another.
- **darklua** is pinned for Luau processing.
- **luau-lsp** provides types in the editor, reading `sourcemap.json`. Refresh it with `embr run sourcemap` after adding or moving files.
- **Roblox Studio MCP** is for inspecting state, playtesting and throwaway checks. Make every lasting script change in the files here.

`scripts/fix-ember-links.sh` runs after every install. It works around `embr` 1.1.0 linking Wally packages where their submodules can't find them; without it, packages such as React fail on require.

If a newly mapped service in `default.project.json` doesn't appear in Studio, disconnect and reconnect the Rojo plugin.

## Conventions

- Build UI with React (`Packages.react` and `Packages["react-roblox"]`), except the loading screen, main menu and travel screen. Those are one scene of plain instances, `src/first/Scene.luau`, so that Play works before `Packages` has replicated. Keep `Packages` out of ReplicatedFirst, where it would delay the start of the game.
- The scene hides Roblox's own UI (chat, health bar, player list) while it is up, and turns it back on in a world.
- `src/first/Art` holds the scene's pictures as ready-made pixels, written by `design/loading-screen/blender/export.py`. They need "Allow Mesh / Image APIs" on in the published game's Security settings; without it, `src/first/FlatArt.luau` draws the scene from plain shapes.
- Move a player to another world with `Worlds.travel(player, name)` on the server. Each client holds only its own current world, built at the origin; the server's Workspace holds none, so server code can't raycast or touch map parts.
- The server sets the `World` attribute on a Player to the name of the world they are in. It is nil in the main menu and during travel, when their character is held at the origin.
- Players see each other only when they are in the same world. `isVisible` in `src/client/PlayerVisibility.client.luau` decides this, so exceptions go there. Keep every world at the origin rather than spreading them out, because rendering breaks up far from it.
- Put a world's own code in a `Start` ModuleScript directly inside its map, never in a Script or LocalScript, which would run while the map is still arriving. It returns `function(map)`, called on the client once the travel screen has cleared, which may return a cleanup function for when the player leaves.
- A part in a map's `Doors` folder takes players who touch it to the world in its `Destination` attribute.
- New files fall under the project's default dual licence. Mark a file that uses another licence from `LICENSES/` with an `SPDX-License-Identifier` header.
