# Sample Note & Honest Application Disclosure (`SAMPLE-NOTE.md`)

- **Date created:** 2026-12-18
- **Purpose:** Built specifically as a minimal, honest work sample for Martimius's Skyrim modding application.
- **Prior Skyrim / Creation Kit / Papyrus experience:** **None shipped.** I have no prior released Skyrim mods and have not previously shipped production Creation Kit or Papyrus work.
- **Rate & Availability:** **USD 30/hr (negotiable)** · **Tokyo (UTC+9)**.

---

## What This Sample Actually Demonstrates

Rather than overclaiming experience I don't have, this package shows how I work when ramping up on a new scripting environment:
1. **Reading primary references carefully:** Checking vanilla Skyrim SE Papyrus APIs (`Utility.GetCurrentGameTime()` returning days vs. `RegisterForSingleUpdateGameTime()` taking hours, `Spell.Cast()` vs. `Actor.AddSpell()`, `ActiveMagicEffect` lifecycle events) and avoiding SKSE/non-vanilla assumptions.
2. **Defensive, clean scripting:** Handling non-player activators, unfilled CK properties, fresh-save day-0 timestamps (`_hasBeenUsed`), pre-latent timestamp updates to avoid rapid double-triggers, and single-shot game-time updates instead of polling `RegisterForUpdate`.
3. **Radical honesty about verification gaps:** Explicitly separating what was statically checked (`CHECK.md`) from what still requires Windows + Skyrim SE + Creation Kit (`BUILD.md`), and refusing to fabricate an unverified binary `.esp`.

---

## Ready-to-Paste Tally Form Field ("What you personally built / how verified")

> I built this minimal Skyrim SE Papyrus sample specifically for this application on 2026-12-18 (`Data/Source/Scripts/RowanSample_BlessingStone.psc` and `RowanSample_BlessingEffect.psc`, plus `BUILD.md`, `CHECK.md`, and `README.md`). It implements a player-only activatable Blessing Stone with a 24 in-game hour cooldown (`Utility.GetCurrentGameTime()` + `RegisterForSingleUpdateGameTime()`), optional CK `Sound`/`Message` properties, and a paired `ActiveMagicEffect` that restores 25 Health on start and notifies on start/finish using vanilla Papyrus APIs only. To be completely upfront: I have no prior shipped Skyrim mods or Creation Kit experience, and because I authored this on Linux without Skyrim SE or Creation Kit installed, the scripts have been statically checked against UESP Creation Kit Wiki references (balanced blocks, property syntax, API signatures, and edge cases) but have **not** yet been compiled with `PapyrusCompiler.exe` or tested in-game, and I intentionally did not fabricate an unverified `.esp`. API signatures and syntax were cross-checked against UESP references during drafting, and every control-flow path and edge case was reviewed before finalizing. I am happy to start with a small paid trial task and compile/test everything in-game on a Windows Skyrim SE + Creation Kit setup. Rate: USD 30/hr (negotiable), based in Tokyo (UTC+9).
