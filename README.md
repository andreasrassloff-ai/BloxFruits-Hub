# BloxFruits-Hub

## V2.8 development

Second Sea only. The previous 2.7 script exceeded the Luau local register limit. This rewrite stores shared state and functions on a single `H` table; every source module has a separate function scope.

- `src/`: independent modules, loaded in the explicit order in the build script.
- `dist/hub.lua`: generated single-file bundle.
- `python tools/build.py`: regenerate the bundle after editing source files.
- `luau-compile dist/hub.lua`: syntax/compilation check when the Luau CLI is installed.

Priority: Factory > detected fruit > Gacha > selected Boss/Chest/Explore mode. No obstacle avoidance. Gacha off by default. Factory and fruit collection on by default. No exact server age available; client connection duration is a lower bound.

**Development status:** untested in Roblox/Solara. Quest/Gacha interfaces and coordinates carried over from 2.7 are unverified; no guarantee of successful purchases, collection or damage. Chest cooldowns, fruit spawn timer, factory timer and prices are estimates. Roblox may prohibit executor usage and account sanctions are possible.

### Boss safety hotfix

Quest detection checks visible objective text across the HUD and prints candidate labels to F9 when verification fails. No fruit inventory restriction. Below 40% HP, boss combat attempts to retreat from the boss and waits for 95% HP before resuming. Emergency retreat supersedes normal priorities. Direct flight is not guaranteed; no invulnerability is provided.

### 2.8.2 Gacha cooldown

Parses explicit cooldown fields or time text in purchase responses and newly displayed HUD messages. If no cooldown can be read, retries after 10 minutes; confirmed purchases use a two-hour estimate. UI indicates the source. Untested against the live game.
