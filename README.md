# Skyrim SE Minimal Mod Sample — Blessing Stone

A small, honest Skyrim Special Edition Papyrus scripting sample created on **2026-12-18**. It implements an activatable **Blessing Stone** with a 24 in-game hour cooldown and a paired healing `ActiveMagicEffect`, using vanilla Skyrim SE Papyrus APIs only (no SKSE required).

> **Important Status Note:** This package contains **source scripts and build/verification documentation only**. No `.esp` plugin or compiled `.pex` bytecode is included because this sample was authored on Linux without Skyrim SE or Creation Kit. See `CHECK.md` and `BUILD.md` for full details.

---

## What the Mod Does

1. **Activatable Blessing Stone (`RowanSample_BlessingStone.psc`, `extends ObjectReference`):**
   - Responds to `OnActivate` only when activated by the player (`Game.GetPlayer()`).
   - Tracks cooldown using `Utility.GetCurrentGameTime()` (converted from in-game days to hours; default `CooldownHours = 24.0`).
   - If still on cooldown, notifies the player of remaining hours (rounded up) via `Debug.Notification()`.
   - If ready, records the timestamp, casts `BlessingSpell` on the player (`BlessingSpell.Cast(player, player)`), plays an optional `Sound` (`BlessingSound.Play(Self)`), shows an optional `Message` form (falling back to `Debug.Notification()`), and schedules a single `RegisterForSingleUpdateGameTime(CooldownHours)` callback to announce when the stone has recharged.
2. **Paired Healing Effect (`RowanSample_BlessingEffect.psc`, `extends ActiveMagicEffect`):**
   - On `OnEffectStart`: restores `25.0` Health (`RestoreActorValue("Health", HealAmount)`) and displays a start notification to the player.
   - On `OnEffectFinish`: displays a finish notification when the blessing duration expires or is dispelled.

---

## Package File List

Canonical script source layout matches Skyrim SE Creation Kit's default `Data/Source/Scripts/` directory:

```text
martimius-skyrim-sample/
├── Data/
│   └── Source/
│       └── Scripts/
│           ├── RowanSample_BlessingStone.psc   # ObjectReference activator & cooldown script
│           └── RowanSample_BlessingEffect.psc  # ActiveMagicEffect heal & lifecycle script
├── BUILD.md        # Why no .esp is included + exact Windows/CK build, compile & test steps
├── CHECK.md        # Static syntax & vanilla API self-check + explicit unverified items
├── README.md       # This overview
└── SAMPLE-NOTE.md  # Honest application context & ready-to-paste Tally form summary
```

---

## Install & Test Steps (After Building in Creation Kit)

Because `.esp` creation and `.psc` -> `.pex` compilation require Skyrim SE + Creation Kit on Windows, follow `BUILD.md` first to compile the scripts and author `RowanSample_BlessingStone.esp`. Once built:

1. Install the built archive (containing `RowanSample_BlessingStone.esp` and `Scripts/RowanSample_Blessing*.pex`) via Mod Organizer 2, Vortex, or directly into `<SkyrimSE>\Data\`.
2. Enable `RowanSample_BlessingStone.esp` in your load order.
3. Launch Skyrim SE, open the console (`~`) at the main menu, and run `coc Riverwood`.
4. (Optional) Run `player.damageav health 40` so the +25 Health restoration is visible.
5. Activate the placed Blessing Stone:
   - First activation heals 25 Health, shows the blessing/start notifications, plays optional sound, and shows the finish notification once the spell duration ends.
   - Immediate re-activation reports remaining cooldown hours instead of re-casting.
   - Waiting (`T`) 24 in-game hours triggers the recharge notification and allows activation again.

---

## Known Unverified Items

- **Papyrus compilation:** Neither `.psc` file has been compiled with `PapyrusCompiler.exe` / Creation Kit yet (checked statically against UESP Creation Kit Wiki docs only; see `CHECK.md`).
- **In-game runtime testing:** Not yet tested inside Skyrim Special Edition (no Windows/Skyrim SE runtime on this Linux machine).
- **Plugin authoring:** No `.esp` file is included; Creation Kit setup steps (Activator, Spell, Magic Effect, property wiring, and Riverwood placement) are documented in `BUILD.md` and remain to be executed on Windows.
