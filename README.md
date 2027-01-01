# Orbit Break

Open [dashboard.html](dashboard.html) directly in a modern browser. Download the raw file first if you are viewing this on GitHub. All HTML, CSS, JavaScript, illustrations and source listings are inline. No server, build, package installation or account is required.

![Architecture and code inspector](docs/architecture.png)

The explorer groups source by responsibility. Select a file to inspect its role and copy its contents. Planned paths describe future systems. The embedded listings are snapshots of the game folder.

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

![Training range](docs/range.png)

The sandbox uses primitive meshes and indestructible physics targets. Floating numbers show damage, with impulses on contact. The cyan pulse and melee use separate resources. Audio hooks are exposed through Events.fx. No sound bank ships with this version.

## Source map

| Folder | Responsibility |
|---|---|
| game/actors | InputRouter, Astro movement, Melee and Ren aim |
| game/combat | Shooter, Bolt ray sweep and Target impulse handling |
| game/core | Events autoload and Range scene assembly |
| game/data | Weapon Resource and Cleave and Pulse configurations |
| game/scenes | Range and Bolt scenes |
| game/shaders | Toon and Outline spatial shaders |
| docs | Screen captures |

InputRouter emits move, aim, swing and fire in order each physics tick. The actor and weapon components subscribe independently. The muzzle creates Bolt instances. Target reports strikes through Events.fx to Range. The prototype uses direct target scans and instantiation. Pooling, wave scheduling, automatic abilities and the JSON hub remain future game phases. Their dashboard values are design proposals.

## Forward+ setup

The range creates its lighting in code. Use a perspective camera with a 42° vertical field of view at offset (0,18,14), looking toward the player. Keep the directional key at (−55°,−35°,0°) with shadows enabled. Select 4× MSAA, ACES, SSAO and Glow. Inspect contact shadows and emissive bolts at gameplay zoom.

Assign Toon.gdshader to a ShaderMaterial and set tint in the inspector. The light function uses two thresholds and shadow attenuation. A cubic rim emphasizes silhouettes. Attach Outline.gdshader as the next pass for a 2.5 cm inverted hull. Check hard edges and seams on final meshes. The dashboard Art & shaders tab records visual review independently of project settings.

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
