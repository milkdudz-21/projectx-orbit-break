# Orbit Break

![Astro and Ren at Sunspore Cay](docs/action.png)

Astro sweeps a cyan energy blade while Ren fires from the shoulder mount. In v0.4.1, press Enter at Sunspore Cay to start a 20-minute survival run. Defeat the Crown to win.

Open [dashboard.html](dashboard.html) directly in a modern browser. Download the raw file first if you are viewing this on GitHub. All HTML, CSS, JavaScript, illustrations and source listings are inline. No server, build, package installation or account is required.

![Architecture and code inspector](docs/architecture.png)

The explorer groups source by responsibility. Select a file to inspect its role and copy its contents. Planned paths describe future systems. The original dashboard retains its v0.1.0 source listings and graphics checklist. Use the game directory for current source.

## Dashboard controls

- Press **/** to search across sections and **Escape** to clear. Use the tabs and filters to narrow the view.
- Drag the minute slider or click a bar to inspect scaling. At minute 20 regular spawning stops.
- Simulate gold spending, unlock parents before children, and equip up to three perks per item. The progression reset affects only the simulated plan.
- Check review tasks and track phase completion separately. Use New entry for a prompt, script, bug or note. Changes save automatically to localStorage in the current browser. Moving the file, clearing site data or using private browsing can make entries unavailable. Copy important text to a separate backup. Entries stay out of the repository.

## Play training or survival

Import [game/project.godot](game/project.godot) in Godot 4.5.1 with Forward+ support. Press F5 to run. For desktop builds install matching export templates, add a desktop preset under Project → Export and choose Export Project.

| Action | Control |
|---|---|
| Camera-relative movement | WASD |
| Face and cleave | Move to face, hold left mouse to swing |
| Toggle automatic cleave | Q |
| Aim Ren and fire | Move pointer, hold right mouse |
| Toggle nearest-target aim and fire | E |
| Start survival in training | Enter |
| Pause or resume survival | P or Escape |
| Restart from pause or results | R |
| Return to training from pause or results | T |
| Zoom | Mouse wheel |
| Switch between gameplay and close-up | F |
| Show or hide HUD and reticle | H |

![Training range](docs/range.png)

The default camera shows both weapon cooldowns and the target ring. The horned creatures are indestructible training targets. They face the player and react to strikes.

![Close-up of the crew](docs/crew.png)

Press F for a closer view and H to hide the interface. Ren blinks and turns independently. Astro’s segmented armor follows the walk and swing cycles.

![Automatic weapons at wider zoom](docs/auto.png)

This wider view shows both automatic attacks enabled. Scroll to change the camera distance. Floating numbers show damage, with impulses on contact. The cyan pulse and melee use separate resources. Audio hooks are exposed through Events.fx. No sound bank ships with this version.

## Shoreline movement

![Rigid mushrooms at the waterline](docs/mushroom.png)

Large mushrooms block Astro while flowers, grass and the smallest mushrooms remain passable. A turquoise silhouette shows the parts of the crew behind the cap.

![Rock collision on the coast](docs/rocks.png)

Astro slides around fixed shoreline pillars. The scenery collision layer applies to the player in both modes. Enemies, shots and rolling abilities keep the existing movement rules. To repeat the collision checks, run `godot --headless --path game --fixed-fps 60 --quit-after 300 res://ShoreTest.tscn` after importing and check for SHORE PASS without assertion errors.

## Giant Bowling Ball

![Astro rolls the ball through a training target](docs/bowling.png)

Astro launches the striped ball after three seconds and every nine seconds thereafter. Move to orient the mech before launch. Abilities run alongside manual and automated weapons in both training and survival. The four segments per pilot track individual cooldowns. The caption names the next ability to fire. Enter resets active balls and cooldowns for a fresh run.

Each pooled RigidBody3D weighs 180 kg, has a 1.6 m radius and receives a 2,520 N·s impulse for 14 m/s initial speed. Spin starts at 8.75 rad/s. The ball rebounds from the rim and retires after five simulation seconds. A swept capsule detects the entire path between physics ticks. A hit deals 120 damage and a 45 N·s central impulse once per target life per cast sphere. Enemies briefly switch from steering to rigid-body motion, including on lethal impacts.

### Make an ability in the inspector

1. Duplicate game/abilities/Bowling.tres or create an Ability resource in Godot.
2. Choose Roll for one or more rolling spheres, or Shockwave for a radial impulse. Edit the title, cooldown, initial delay, damage, radius and knockback. Roll also exposes mass, speed, tint, lifetime, count and spread. Use count 3 and spread 40 for a fan, or spread 360 for an evenly spaced ring.
3. Assign the saved resource to one of four slots in game/abilities/Astro.tres or game/abilities/Ren.tres. Astro follows the chassis. Ren uses the independent turret direction. Ren starts with no equipped abilities.
4. Run the scene. Each slot has an independent clock even when slots share a resource. The 16-ball pool reserves a whole volley before launching. A full pool delays a volley by 100 ms without spending the cooldown.

New variants of these two patterns require only resources. A new motion or targeting pattern requires a corresponding implementation in AbilitySystem. The default loadout is edited in Godot. The in-game upgrade hub belongs to Phase 4.

## Survival rules

The run starts with 120 hull. Press Q and E to automate both weapons, or aim and fire manually. The clock advances in simulation time. Pausing stops it and hitstop briefly slows it.

For elapsed whole minutes m from 0 through 19, the director schedules 60 + 24m enemies per minute at uniform intervals. Each creature gets ceil(base HP × 1.12^m) health. Across the 20 intervals this gives 5,760 regular spawn opportunities. At 20:00 regular spawns stop. Surviving enemies remain until the Crown falls or hull reaches zero.

| Creature | Weight in percent | Base HP | Speed in m/s | Contact damage |
|---|---:|---:|---:|---:|
| Pink | 100 − 4m | 4 | 1.54 | 4 |
| Violet | 3m | 6 | 2.32 | 5 |
| Orange | m | 9 | 1.19 | 6 |

Every ten defeats restore 6 hull. Each boss restores another 30. Taking damage grants 1.05 seconds of protection. A boss deals 13 on contact and 22 with its delayed pulse. Move beyond the warning ring within 1.22 seconds. Mid-bosses use 136 base HP and a 3.45 m pulse. The Crown uses 245 base HP and a 4.6 m pulse. Boss health scales at arrival.

The following captures use staged encounter times to illustrate the game screens.

![Survival](docs/survival.png)

During survival, the HUD reports run time, defeats, hull, cooldowns, wave and active enemies.

![Mid-boss](docs/midboss.png)

Thorn Regent arrives at 05:00, Violet Marshal at 10:00 and Ember Prince at 15:00. The red ring marks the pulse radius.

![Final encounter](docs/final.png)

At 20:00 the Crown of the Cay appears. Its health bar takes priority over any remaining mid-bosses.

![Pause](docs/pause.png)

Pause to resume, restart the run or return to the practice targets.

![Defeat](docs/defeat.png)

Hull depletion ends the current run.

![Victory](docs/victory.png)

Defeating the Crown secures the island. Either result screen accepts R or T.

## Source map

| Folder | Responsibility |
|---|---|
| game/abilities | Resource schemas, loadouts, cooldown racks, sphere pool and impulse logic |
| game/actors | InputRouter, Astro movement, Melee and Ren aim |
| game/combat | Shooter, pooled Bolt sweeps, training Target and reusable Feedback effects |
| game/core | Events bus, Range assembly, Form geometry, Crew animation, Island scenery and Overlay HUD |
| game/data | Weapon Resource and Cleave and Pulse configurations |
| game/scenes | Range, Enemy, Ball and Bolt scenes |
| game/shaders | Toon material, outline pass and Cay, Swarm and Bowling shaders |
| game/waves | Pool, Director, Enemy, Swarm, Flock and restart checks |
| docs | Screen captures |

InputRouter emits move, aim, swing and fire in order each physics tick. The actor and weapon components subscribe independently. The muzzle borrows from 512 reusable bolts. The director and swarm share a fixed pool of 512 ordinary enemies and four reserved boss slots. Saturated ordinary spawns are counted and skipped, without backlog. Pool returns swap the last live slot into the released index. A spatial grid limits neighbor work and two MultiMeshes draw the enemies. Damage text and sparks have fixed budgets of 36 and 192 respectively. The game still makes transient engine calls, including ray query results. Performance depends on hardware and scene load.

The original dashboard retains earlier planning numbers. Use these rules and the game source for current behavior. JSON meta-progression remains a future phase.

## Forward+ setup

Range builds an ACES environment with 4× MSAA, SSAO, bloom and a shadow-casting key at (−53°, −38°, 0°). The default 42° camera looks at a point 0.94 m above the player from offset (0, 12.25, 10.8). The close-up looks at 1.62 m from offset (0, 2.6, 7.15).

Form builds rounded armor hulls and caches materials. Toon.gdshader controls highlights and rim lighting. Outline.gdshader expands selected meshes in local space. Island groups foliage by mesh and material into MultiMesh batches. The island uses fixed geometry. A stencil pass marks visible pilot pixels so only hidden portions receive a turquoise silhouette. Cay.gdshader colors the island using procedural noise and time-varying surf.

## Smoke test

After importing the project, run `godot --headless --path game --fixed-fps 60 --quit-after 430 res://Smoke.tscn` from the repository root. Check for PASS and no assertion errors. The test checks automatic attacks, camera and HUD toggles, damage, hitstop recovery and the island boundary.

Run `godot --headless --path game --fixed-fps 60 --quit-after 460 res://WaveTest.tscn` for Phase 2. Check for WAVE PASS. The test checks 72,000 scheduler ticks, catch-up and saturation, simultaneous enemies and bolts, reuse, victory, pause, retry, defeat and training. Its headless tick measurement excludes GPU rendering.

Run `godot --headless --path game --fixed-fps 60 --quit-after 1200 res://AbilityTest.tscn` for Phase 3. Check for ABILITY PASS. It covers launch velocity, spin, cooldowns, simultaneous weapons and eight slots, collision sweeps, re-entry, pooled identities, a 512-body shockwave and exhausted pool handling.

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




