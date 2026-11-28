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

Quest detection checks visible objective text across the HUD and prints candidate labels to F9 when verification fails. Boss combat pauses when a physical fruit is detected; at 70% HP it attempts a retreat to the quest giver, with a 95% HP start threshold. Emergency retreat supersedes normal priorities. Fruit classification and direct flight are not guaranteed; no invulnerability is provided.
