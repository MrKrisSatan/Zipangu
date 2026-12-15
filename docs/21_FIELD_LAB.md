# Field Lab · installation and controls

This private debug build starts in the Aetheris garden. Complete the professor’s registration, talk to Sora by the path and use Check beside the three gold gauges. Return to Sora to collect a pin and jacket. A Storm coat costs 2,400 of the 3,000 starting funds at the striped awning north of the path. Use the Trainer card to cycle owned outfits. The navy Academy cap, teal Survey hat and yellow Storm hood change with the uniform, jacket and coat. They have no gameplay effects. Progress saves automatically. Identity is final after confirmation for this single-slot prototype.

## Academy enrolment

New trainers see the enrolment desk after the professor confirms their name and gender. Choose a house, a background and a career goal. Use arrows or Previous and Next to browse, Confirm to advance and Back to edit. Review the combined journal effects before signing. **Enrol saves a fixed Field Lab record.** The goal grants no professional licence. Pick Later on the first page to keep exploring. Existing trainers can use Pokégear → Academy → Visit the enrolment desk. No identity is assigned automatically.

After earning the Sky pin, visit Academy for Sora’s optional wind journal. Preview a lab report or field workshop and confirm one entry. Both keep your pin and jacket. The journal scores use provisional house and background adjustments. Check your result on the Academy tab. On physical dual display the enrolment and journal pages use the primary screen.

Signing upgrades the lab checkpoint to field-2. Keep both rotating generations together and use this build or newer once enrolled. Old clients cannot read the new schema. Closing an unsigned draft leaves your previous save intact.

## Walk into Aetheris

**Keep both checkpoint files together and use this build or newer once you enter the city.** The first district crossing writes field-3. Both earlier versions are accepted with their existing identity or with no identity assigned. The old generation survives the first write. Keep separate backups if you intend to go back to an earlier build.

Walk south from the garden starting square. At the bottom of the centre path, continue down or press Check. You arrive at the north-west gate of Celestial Park. Move down to enter the park. Stand on a gold arrow and walk outwards or use Check to cross. Crossing again on the same square takes you back. Open Map for a list of local exits.

| From Celestial Park | Route |
| --- | --- |
| North | Walk round the fountain to North Academy. Use the doorway on the right to enter Founders’ Hall. |
| West | The stadium courtyard leads south to the Pokémon Centre and west from there to the observatory. |
| East | Market Street shares the garden’s Storm coat stock. Stand below the striped awning and use Check. Continue south for the arcade and east for Civic Terrace. |
| South | Visit South Airport. Its east and west paths lead to the arcade and Pokémon Centre. |
| North-west | Return to the survey garden for Sora and the New Bark study. |

The two residence courtyards connect to the academy and their respective side streets. All public routes are free, including for trainers who deferred enrolment. Check the district for a short introduction. These are compact early courtyards with one public hall. South Airport is open for exploration. The professor’s free flights leave from the park. Scheduled public flights remain in development.

## Your first partner and practical

1. Finish enrolment. From Celestial Park, head north to North Academy and enter the building on the right. In Founders’ Hall, step up off the exit arrow and press Check. Browse the three level 5 choices. Confirm once to review, then confirm your permanent choice of Eevee, Pikachu or Riolu.
2. Open Pokégear to see your partner in Party, the two starting Potions in Bag and your first Pokédex entry. Leave the hall and go west through West Residence, then south to Celestial Stadium. Alternatively, take the west exit of Celestial Park.
3. Step away from the exit arrow and press Check. Accept Dyanari’s challenge and choose a move each turn. A Potion restores up to 20 HP and uses your turn. You earn the trainer licence whether you win or lose. Party shows the first result even after a rematch.
4. Go south from the stadium to the Pokémon Centre. Step off the arrow and press Check to restore all HP and move points for free. This also revives a fainted partner. Potions stay spent.

**Back up both checkpoint files before confirming a partner if you plan to use older builds.** Confirmation upgrades the save to field-4. The older generation rotates out on the next successful write. Closing the game mid-match returns you to the pre-match checkpoint. Completed rematches save HP, move points and Potion use.

## Flying with Atlas

After Dyanari’s practical, walk east from the stadium into Celestial Park, step away from the exit arrow and press Check. Professor Aster offers two destinations in this build. Check the destination before confirming. Back cancels. The first completed flight adds Atlas to Contacts and unlocks **Flight**. Atlas stays with the professor. No fare, badge or owned flying Pokémon is required.

**Back up both checkpoint files before the first flight if you need an older build.** A confirmed flight writes a safe departure checkpoint and then the arrival. The first arrival upgrades the save to field-5. A failed or interrupted flight restores the last completed checkpoint. Cancelling a preview does not start a flight.

- **Pallet Town** in Kanto has Professor Oak’s lab. Choose Bulbasaur, Charmander or Squirtle.
- **New Bark Town** in Johto has Professor Elm’s lab. Choose Chikorita, Cyndaquil or Totodile.

These are two small outdoor areas. Press Check in the grounds to enrol or leave without choosing. Arriving never awards a starter. **Enrolling is permanent for that region.** It transfers your current team to the PC and puts your new partner first. Choose Party → Manage team and PC to withdraw or deposit partners immediately. You must keep one active. The leader follows you with the local graphics pack installed. Withdraw your academy partner for rematches.

Use Flight or Contacts → Call Atlas to return to Celestial Park, visit the other lab or resume a previous stop. The outdoor tile and facing are saved separately for each region. A stale waypoint falls back to the lab. Leave Founders’ Hall before calling. The garden map’s separate New Bark study still grants no rewards.

## Markets and training

- In Pallet Town open Bag → Visit Harbour Market. Choose buy or sell and review the total for 1, 5 or 10 Poké Balls. Each unit moves the price. The optional disputed invoice offers a permanent choice between the Police and Rocket. Review the reputation changes before confirming. This choice cannot lock travel or lab enrolment. Balls can be held and sold. Wild capture is pending.
- Open Trainer → Progress or confirm Quests with the controller. First visits earn 70 trainer XP each. Visiting both labs reaches level 2. Preview the level 5 milestone. Choose a free origin on one of five friendship paths under Constellation. Spend a point on its gateway and a second on the friendship benefit. Resetting these points is free in this build.
- Bring the healthy academy partner in your team for the one-time picnic. Only benefits active at the picnic count. A reset preserves that gain. Other XP sources and careers remain in development.

## Import local graphics

The current Windows profile already has the verified field pack if the local import command has succeeded. On a second PC clone the repository, place the supported unmodified US English HeartGold revision 0 dump in `private/roms/` and run the following from the root.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\import_field.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build.ps1
.\build\Zipangu.exe
```

The import command accepts `-Rom` followed by an explicit local path. Windows uses the per-user Zipangu/FieldLab directory under AppData/Roaming. Keep that directory private. The menu identifies LOCAL GRAPHICS or SYNTHETIC PREVIEW. The build process excludes player files and artwork. Changing computers requires a separate local import. The approved subset and proof are in [M0B](../worklog/M0B.md). The miniature academy map and survey are original.

## Local New Bark study

Run the import again on machines with only the first field cache. The same command verifies a separate private grid and terrain pack, six static building and door models, 32 orientation frames and 56 additional frames for Atlas and the six regional starters. Repeat the import for the new terrain if you see Preview tiles. Choose **Map → New Bark · Collision study** or press M then Enter. Walk with the usual controls and use Back to return. Android uses the same conversion through Import HG. A missing or damaged grid leaves the garden map available.

This diagnostic view combines the real outdoor movement grid and local 3D terrain with four static building exteriors and doors. Installations without the building cache retain the preview façades. If the terrain cache fails verification, the study uses the older field tiles. Doorways, water and special tiles are closed. No campaign trip, story event, step counter, reward, starter claim or save write occurs. The location resets when you leave.

## Controls

| Action | Keyboard | Controller |
| --- | --- | --- |
| Walk or choose | Arrows or WASD | D-pad or left stick |
| Check or confirm | Enter or Space | A |
| Back | Escape | B |
| Pokégear | X | X |
| Previous or next tab | Q or E | Shoulder buttons |
| Map | M | Select |
| Layout | Tab | Y |
| Swap desktop or split panes | F2 | Right stick button |
| Pause | P | Start |

Type the name directly, or use the letter grid with touch or D-pad and A. Start accepts a name. On the field, move the mouse to the bottom edge or click to show controls. Use the Trainer tab and Change outfit, or A when focused there. F3 or Settings → Controls adds a binding by selecting the existing action then an unused button. Escape cancels. Closing the companion window returns to single-screen play. Use the synthetic lab for code-only testing. The import and save folders are separate from the repository.

## Linux x86-64

With Python 3.10+, curl and a graphical desktop run the following from a writable checkout. No root needed. The bootstrap fetches the official editor and matching desktop templates into work. To use a prebuilt executable, mark it executable. The import step uses the checkout and the pinned editor.

```sh
python3 tools/linux.py
work/kit-linux/Godot_v4.8-stable_linux.x86_64 --headless --path client --script res://tests/import_field.gd -- "/absolute/path/to/heartgold.nds"
chmod +x build/Zipangu.x86_64
./build/Zipangu.x86_64
```

Linux native execution and Bazzite gaming mode are unverified.

## Android ARM64 and Thor

Build with `powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build.ps1 -Android`. On the stock device enable developer options and USB debugging, connect by USB and accept this computer on the device. Use a single authorised device. Do not publish serials, personal paths, graphics or private dumps.

```powershell
$adb = ".\work\sdk\platform-tools\adb.exe"
& $adb devices
& $adb install -r .\build\zipangu-debug.apk
& $adb shell getprop ro.build.version.incremental
& $adb shell dumpsys display
& $adb shell am start -n org.zipangu.fieldlab/com.godot.game.GodotAppLauncher
```

1. Record build hash, device variant, stock firmware, display count, flags, dimensions, rotation, density and refresh rate locally. Verify offline cold launch, introduction and the shared save after reopening.
2. Finish the introduction. If there is a presentation display, tap **Activate Pokégear** on that display. After returning from another app you may need to activate it again. Confirm independent content, touch all four corners and navigate with the controller. Compare command counts on both screens. If unavailable, confirm a reason and a playable single screen. To access the full Godot Settings page use Single screen on the native panel. Try Dual display again in Settings.
3. On the single screen choose Pokégear → Settings → Import HG, then pick the supported local dump through Android’s document picker. Keep at least 130 MiB free. Confirm the field changes and persists offline. Verify cancellation, wrong file, insufficient room, permission revocation and relaunch. The process stages a bounded temporary input in the app cache. The app never writes to the original URI.
4. Test 20 disconnect, fold, sleep, rotation and resume cycles during interaction. Test Home, recents, process recreation, controller disconnect, blocked input and no repeated purchase. Record 30-minute thermal and memory evidence. Check doc 16 D01–D10 before closing the gate. Test the partner confirmation and move buttons during a display disconnect. Confirm that restarting mid-match restores the pre-match checkpoint. Cross-save, physical role reversal and full native UI parity remain open.

An absent ADB device blocks hardware acceptance. A desktop preview cannot establish physical lower-panel operation. Keep signing keys local. A debug APK built with a different key cannot upgrade the prior install in place. Preserve saves before considering any package removal.
