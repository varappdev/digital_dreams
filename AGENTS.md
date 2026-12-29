# Digital Dreams

A Roblox game written in Luau. The files here are the source of truth, and Rojo syncs them one way into Roblox Studio.

## Structure

`default.project.json` maps folders to Roblox services:

| Folder | In Studio | Holds |
| --- | --- | --- |
| `src/first` | `ReplicatedFirst.First` | Client code that runs before the game has replicated |
| `src/client` | `StarterPlayerScripts.Client` | All other client code |
| `src/server` | `ServerScriptService.Server` | Server code |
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

- Build UI with React (`Packages.react` and `Packages["react-roblox"]`). The loading screen uses plain instances because it runs before `Packages` has replicated.
- The server sets the `Loaded` attribute on a Player once their loading screen is finished and their character is released. Wait for it before starting anything the player should see.
- New files fall under the project's default dual licence. Mark a file that uses another licence from `LICENSES/` with an `SPDX-License-Identifier` header.
