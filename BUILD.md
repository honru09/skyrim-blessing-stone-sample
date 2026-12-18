# Build, Compile & In-Game Test Guide (`BUILD.md`)

## 1. Why No `.esp` or `.pex` File Is Included

Skyrim Special Edition plugins (`.esp`) use Bethesda's binary **TES4** record format (a `TES4` master header followed by grouped `GRUP` records such as `ACTI`, `SPEL`, `MGEF`, `CELL`, `REFR`, and embedded `VMAD` virtual-machine sections that bind Papyrus script names and FormID properties against `Skyrim.esm`).

Generating a valid, crash-free `.esp` with real `Skyrim.esm` FormID references, `VMAD` script property bindings, and exterior worldspace placement (`REFR` coordinates) cannot be done reliably on a Linux host without Creation Kit or a Windows modding toolchain. **No fake or unverified `.esp` was fabricated here.**

### Exactly What Is Missing in This Linux Environment

1. **Skyrim Special Edition installation** (`SkyrimSE.exe`, `Data/Skyrim.esm`, `Data/Update.esm`, meshes/sounds).
2. **Creation Kit for Skyrim SE** (Windows; provides `CreationKit.exe`, `Papyrus Compiler/PapyrusCompiler.exe`, `TESV_Papyrus_Flags.flg`, and `Data/Scripts.zip`).
3. **Vanilla Papyrus `.psc` source headers** (unpacked from `Data/Scripts.zip`, e.g., `Form.psc`, `ObjectReference.psc`, `Actor.psc`, `ActiveMagicEffect.psc`, `Spell.psc`, `Sound.psc`, `Message.psc`, `Utility.psc`, `Game.psc`, `Debug.psc`), which `PapyrusCompiler.exe` requires via `-i` to compile any script extending vanilla classes.

---

## 2. Canonical Script Layout Used by This Package

This package uses Skyrim SE Creation Kit's default script source directory:

```text
Data/
└── Source/
    └── Scripts/
        ├── RowanSample_BlessingStone.psc
        └── RowanSample_BlessingEffect.psc
```

> **Note:** Skyrim Special Edition Creation Kit defaults to `Data\Source\Scripts\*.psc` (whereas legacy Skyrim LE used `Data\Scripts\Source\*.psc`). Compiled bytecode outputs to `Data\Scripts\*.pex`.

---

## 3. Step-by-Step Build Instructions (Windows + Skyrim SE + Creation Kit)

### Step 1: Prepare Vanilla Script Sources
1. Install **Skyrim Special Edition** and **Creation Kit** (via Steam) into the same Skyrim SE directory (referred to below as `<SkyrimSE>`).
2. Extract `<SkyrimSE>\Data\Scripts.zip` so vanilla `.psc` files reside in `<SkyrimSE>\Data\Source\Scripts\`.
3. Copy both sample `.psc` files from this package's `Data/Source/Scripts/` into `<SkyrimSE>\Data\Source\Scripts\`.

### Step 2: Compile the Papyrus Scripts (`.psc` -> `.pex`)

You can compile either inside Creation Kit or from the Windows command line:

**Option A — Creation Kit UI**
1. Launch Creation Kit.
2. Open **Gameplay -> Compile Papyrus Scripts...**
3. Select `RowanSample_BlessingStone` and `RowanSample_BlessingEffect`, then click **Compile**.
4. Confirm zero errors and verify both `.pex` files exist in `<SkyrimSE>\Data\Scripts\`.

**Option B — Command Line (`PapyrusCompiler.exe`)**
Run from `<SkyrimSE>` (adjust paths if using Mod Organizer 2):
```bat
"Papyrus Compiler\PapyrusCompiler.exe" ^
  "Data\Source\Scripts\RowanSample_BlessingStone.psc" ^
  -f="Data\Source\Scripts\TESV_Papyrus_Flags.flg" ^
  -i="Data\Source\Scripts" ^
  -o="Data\Scripts"

"Papyrus Compiler\PapyrusCompiler.exe" ^
  "Data\Source\Scripts\RowanSample_BlessingEffect.psc" ^
  -f="Data\Source\Scripts\TESV_Papyrus_Flags.flg" ^
  -i="Data\Source\Scripts" ^
  -o="Data\Scripts"
```

### Step 3: Create the Plugin (`.esp`) in Creation Kit
1. In Creation Kit, choose **File -> Data...**
2. Check **Skyrim.esm** (and **Update.esm** if desired), leave **Active File** blank, and click **OK**.
3. Save immediately via **File -> Save** as `RowanSample_BlessingStone.esp` (this sets it as the active plugin).

### Step 4: Create the Magic Effect (`MGEF`)
1. In the Object Window, go to **Magic -> Magic Effect**, right-click -> **New**.
2. Configure:
   - **ID:** `RowanSample_BlessingMGEF`
   - **Name:** `Blessing Stone Vitality`
   - **Effect Archetype:** `Script`
   - **Casting Type:** `Fire and Forget`
   - **Delivery:** `Self`
   - **Flags:** check `No Hit Event` (optional) and leave `No Duration` unchecked so `OnEffectFinish` fires when the duration ends.
3. In the **Papyrus Scripts** panel (bottom-right), click **Add**, select `RowanSample_BlessingEffect`, and click **OK**.
4. Click **Properties** on the attached script to verify defaults (`HealAmount = 25.0`, `StartNotification`, `FinishNotification`), then click **OK** to save the Magic Effect.

### Step 5: Create the Blessing Spell (`SPEL`)
1. Go to **Magic -> Spell**, right-click -> **New**.
2. Configure:
   - **ID:** `RowanSample_BlessingSpell`
   - **Name:** `Blessing Stone's Favor`
   - **Type:** `Spell`
   - **Casting:** `Fire and Forget`
   - **Delivery:** `Self`
3. In the **Effects** list, right-click -> **New**:
   - **Effect:** `RowanSample_BlessingMGEF`
   - **Duration:** `15` (short 15-second duration makes testing `OnEffectFinish` quick; raise to e.g. `300` for gameplay).
4. Click **OK** to save the Spell.

### Step 6: Optional Message & Sound Forms
- **Optional Message (`MESG`):** Under **Miscellaneous -> Message**, create `RowanSample_BlessingMsg`, leave **Message Box** unchecked (so it shows as a HUD notification), set text (e.g., `You feel the stone's blessing wash over you.`), and click **OK**. Or skip this step to use the script's built-in `Debug.Notification()` fallback.
- **Optional Sound (`SNDR`):** Note any vanilla Sound Descriptor ID under **Audio -> Sound Descriptor** (for example, a shrine or restoration sound) if you want audio feedback on activation.

### Step 7: Create the Activator (`ACTI`) & Fill Script Properties
1. Go to **WorldObjects -> Activator**, right-click -> **New**.
2. Configure:
   - **ID:** `RowanSample_BlessingStoneACTI`
   - **Name:** `Blessing Stone`
   - **Model:** Click **Edit** and select a vanilla shrine or standing-stone `.nif` (or duplicate a vanilla shrine Activator, rename its ID to `RowanSample_BlessingStoneACTI`, and clear its existing scripts).
3. In the **Papyrus Scripts** panel, click **Add** -> select `RowanSample_BlessingStone`.
4. Select `RowanSample_BlessingStone` and click **Properties**:
   - `BlessingSpell` -> `RowanSample_BlessingSpell` (**required**)
   - `BlessingMessage` -> `RowanSample_BlessingMsg` (optional; leave `<None>` for fallback notification)
   - `BlessingSound` -> chosen vanilla Sound Descriptor (optional; leave `<None>` for silent)
   - `CooldownHours` -> `24.0` (default)
5. Click **OK** to close Properties and save the Activator.

### Step 8: Place the Stone in the World & Save
1. In the **Cell View** window, select World Space **Tamriel**, then double-click **Riverwood** (e.g., `Riverwood` exterior cell near the town entrance/bridge).
2. Drag `RowanSample_BlessingStoneACTI` from the Object Window into the Render Window beside the road.
3. Press **`F`** to snap the stone cleanly to the terrain surface.
4. Choose **File -> Save** to write `Data\RowanSample_BlessingStone.esp`.

### Step 9: Test In-Game
1. Enable `RowanSample_BlessingStone.esp` in Mod Organizer 2, Vortex, or `Plugins.txt`.
2. Launch Skyrim SE. At the main menu, open the console (`~`) and run:
   ```text
   coc Riverwood
   ```
3. Optional: hurt the player first so the heal is visible on the health bar:
   ```text
   player.damageav health 40
   ```
4. Walk up to the **Blessing Stone** and activate it (`E`):
   - Confirm Health increases by `25`.
   - Confirm the blessing notification (`BlessingMessage` or fallback) and `StartNotification` appear.
   - Confirm optional sound plays (if assigned).
   - Wait 15 real-time seconds (or whatever duration you set in Step 5) and confirm `FinishNotification` appears.
5. Activate the stone again immediately:
   - Confirm no second heal occurs and the HUD displays `The Blessing Stone is recharging (24 hours remaining).`
6. Open the Wait menu (`T`) and wait `12` hours, then activate again:
   - Confirm remaining hours drops to ~`12 hours remaining`.
7. Wait another `12` hours (total 24+ in-game hours):
   - Confirm `The Blessing Stone's power has returned.` fires via `OnUpdateGameTime`.
   - Activate the stone again and confirm the blessing grants cleanly.

### Step 10: Package the Built Mod
Bundle the compiled artifacts into a clean zip (matching Skyrim SE's `Data/` structure):
```text
RowanSample_BlessingStone.esp
Scripts/
├── RowanSample_BlessingStone.pex
└── RowanSample_BlessingEffect.pex
Source/
└── Scripts/
    ├── RowanSample_BlessingStone.psc
    └── RowanSample_BlessingEffect.psc
```

---

## 4. Note on SSEEdit (xEdit) & Programmatic Alternatives

- **SSEEdit (xEdit):** Useful *after* Creation Kit for inspecting records, verifying `VMAD` property bindings, and cleaning accidental wild edits (`QuickAutoClean`). While xEdit can create new `.esp` files and copy/edit records (`ACTI`, `SPEL`, `MGEF`, `VMAD`) manually or via Pascal xEdit scripts, it **cannot compile `.psc` to `.pex`** and has **no 3D viewport** for placing worldspace `REFR` objects cleanly.
- **Mutagen / Spriggit (C# / .NET):** Can programmatically generate or round-trip TES4 `.esp` plugins from code/YAML, but still require a real `Skyrim.esm` installation on disk to resolve master FormIDs and still rely on `PapyrusCompiler.exe` (or Caprica) + vanilla `.psc` headers to produce `.pex` bytecode.
- For this small sample, **Creation Kit for authoring/placement/compilation + SSEEdit for final inspection** is the cleanest standard workflow.
