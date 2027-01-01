# Orbit Break

![Astro and Ren at Sunspore Cay](docs/action.png)

Astro sweeps a cyan energy blade while Ren fires from the shoulder mount. The v0.2.0 vertical slice is a playable combat range on Sunspore Cay.

Open [dashboard.html](dashboard.html) directly in a modern browser. Download the raw file first if you are viewing this on GitHub. All HTML, CSS, JavaScript, illustrations and source listings are inline. No server, build, package installation or account is required.

![Architecture and code inspector](docs/architecture.png)

The explorer groups source by responsibility. Select a file to inspect its role and copy its contents. Planned paths describe future systems. The original dashboard retains its v0.1.0 source listings and graphics checklist. Use the game directory for current source.

## Dashboard controls

- Press **/** to search across sections and **Escape** to clear. Use the tabs and filters to narrow the view.
- Drag the minute slider or click a bar to inspect scaling. At minute 20 regular spawning stops.
- Simulate gold spending, unlock parents before children, and equip up to three perks per item. The progression reset affects only the simulated plan.
- Check review tasks and track phase completion separately. Use New entry for a prompt, script, bug or note. Changes save automatically to localStorage in the current browser. Moving the file, clearing site data or using private browsing can make entries unavailable. Copy important text to a separate backup. Entries stay out of the repository.

## Play the training range

Import [game/project.godot](game/project.godot) in Godot 4.5.1 with Forward+ support. Press F5 to run. For desktop builds install matching export templates, add a desktop preset under Project → Export and choose Export Project.

| Action | Control |
|---|---|
| Camera-relative movement | WASD |
| Face and cleave | Move to face, hold left mouse to swing |
| Toggle automatic cleave | Q |
| Aim Ren and fire | Move pointer, hold right mouse |
| Toggle nearest-target aim and fire | E |
| Zoom | Mouse wheel |
| Switch between gameplay and close-up | F |
| Show or hide HUD and reticle | H |

![Training range](docs/range.png)

The default camera shows both weapon cooldowns and the target ring. The horned creatures are indestructible training targets. They face the player and react to strikes.

![Close-up of the crew](docs/crew.png)

Press F for a closer view and H to hide the interface. Ren blinks and turns independently. Astro’s segmented armor follows the walk and swing cycles.

![Automatic weapons at wider zoom](docs/auto.png)

This wider view shows both automatic attacks enabled. Scroll to change the camera distance. Floating numbers show damage, with impulses on contact. The cyan pulse and melee use separate resources. Audio hooks are exposed through Events.fx. No sound bank ships with this version.

## Source map

| Folder | Responsibility |
|---|---|
| game/actors | InputRouter, Astro movement, Melee and Ren aim |
| game/combat | Shooter, Bolt ray sweep and Target impulse handling |
| game/core | Events bus, Range assembly, Form geometry, Crew animation, Island scenery and Overlay HUD |
| game/data | Weapon Resource and Cleave and Pulse configurations |
| game/scenes | Range and Bolt scenes |
| game/shaders | Toon material, outline pass and Cay shore and water shader |
| docs | Screen captures |

InputRouter emits move, aim, swing and fire in order each physics tick. The actor and weapon components subscribe independently. The muzzle creates Bolt instances. Target reports strikes through Events.fx to Range. The prototype uses direct target scans and instantiation. Pooling, wave scheduling, automatic abilities and the JSON hub remain future game phases. Their dashboard values are design proposals.

## Forward+ setup

Range builds an ACES environment with 4× MSAA, SSAO, bloom and a shadow-casting key at (−53°, −38°, 0°). The default 42° camera looks at a point 0.94 m above the player from offset (0, 12.25, 10.8). The close-up looks at 1.62 m from offset (0, 2.6, 7.15).

Form builds rounded armor hulls and caches materials. Toon.gdshader controls highlights and rim lighting. Outline.gdshader expands selected meshes in local space. Island groups foliage by mesh and material into MultiMesh batches. Nearby foliage bends down to preserve the player silhouette. Cay.gdshader colors the island using procedural noise and time-varying surf.

## Smoke test

After importing the project, run `godot --headless --path game --fixed-fps 60 --quit-after 430 res://Smoke.tscn` from the repository root. Check for PASS and no assertion errors. The test checks automatic attacks, camera and HUD toggles, damage, hitstop recovery and the island boundary.

## Screen guide

![Shader filter](docs/shader.png)

Filter the explorer to review the toon and outline passes.

![Wave tuning](docs/mechanics.png)

Compare the controller settings, bowling ball proposal and minute-by-minute wave model.

![Economy](docs/progression.png)

Plan ring levels, perk slots and draft weights without editing the game.

![Visual checklist](docs/art.png)

Track lighting, material and effects review.

![Log](docs/log.png)

Record a test case, mark it resolved and track phase completion.

![Search results](docs/search.png)

Search source and design notes together.

<img src="docs/mobile.png" width="330" alt="Narrow screen explorer">

On narrow screens the explorer stacks above the code. Scroll the tab strip horizontally.

