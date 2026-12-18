# Static Syntax & API Self-Check (`CHECK.md`)

> **Verification Status — READ FIRST**
> - **NOT compiled** with `PapyrusCompiler.exe` or Creation Kit.
> - **NOT tested in-game** in Skyrim Special Edition.
> - **Environment limitation:** Authored on a Linux machine without Skyrim SE, Creation Kit, `PapyrusCompiler.exe`, or Bethesda's vanilla `.psc` source archive (`Scripts.zip`).
> - Everything below is a **manual + scripted static check** against the UESP Creation Kit Wiki Papyrus reference. Real compilation and in-game verification on Windows are still required (see `BUILD.md`).

---

## 1. Files Checked

Canonical source layout (Skyrim SE Creation Kit default):
- `Data/Source/Scripts/RowanSample_BlessingStone.psc` (132 lines)
- `Data/Source/Scripts/RowanSample_BlessingEffect.psc` (48 lines)

---

## 2. Structural & Syntax Checklist

Checked manually and verified with a Python structural parser (stripping `;` comments outside string literals):

| Check | `RowanSample_BlessingStone.psc` | `RowanSample_BlessingEffect.psc` |
|---|---|---|
| `ScriptName` matches filename | PASS (`RowanSample_BlessingStone`) | PASS (`RowanSample_BlessingEffect`) |
| Parent script class valid | PASS (`extends ObjectReference`) | PASS (`extends ActiveMagicEffect`) |
| `Event` / `EndEvent` balanced | PASS (2 / 2: `OnActivate`, `OnUpdateGameTime`) | PASS (2 / 2: `OnEffectStart`, `OnEffectFinish`) |
| `Function` / `EndFunction` balanced | PASS (2 / 2: `GetRemainingCooldownHours`, `RoundUpPositiveFloat`) | PASS (0 / 0) |
| `If` / `Else` / `EndIf` balanced | PASS (11 If / 11 EndIf) | PASS (5 If / 5 EndIf) |
| Parentheses & string quotes balanced | PASS | PASS |
| No statement-ending semicolons | PASS (`;` used only for comments) | PASS (`;` used only for comments) |
| Cast syntax uses `as <Type>` | PASS (`akActionRef as Actor`, `afValue as Int`, `truncated as Float`) | N/A |
| String concatenation uses `+` | PASS (`"..." + displayHours + "..."`) | N/A |

### Property Declarations Checked

`RowanSample_BlessingStone.psc`:
- `Spell Property BlessingSpell Auto` — Form property, no literal initializer (valid).
- `Message Property BlessingMessage Auto` — Optional Form property (valid).
- `Sound Property BlessingSound Auto` — Optional Form property (valid).
- `Float Property CooldownHours = 24.0 Auto` — Primitive `Auto` property with float default (valid).

`RowanSample_BlessingEffect.psc`:
- `Float Property HealAmount = 25.0 Auto` — Primitive `Auto` property with float default (valid).
- `String Property StartNotification = "A warm light restores your vitality." Auto` — Primitive `Auto` property with string default (valid).
- `String Property FinishNotification = "The Blessing Stone's warmth fades." Auto` — Primitive `Auto` property with string default (valid).

---

## 3. Vanilla Papyrus API Verification

Every external symbol called in both scripts was checked against the UESP Creation Kit Wiki Papyrus reference (vanilla Skyrim SE; zero SKSE or third-party dependencies):

| Call in Script | Owning Vanilla Script | Vanilla Signature | Notes |
|---|---|---|---|
| `Game.GetPlayer()` | `Game` | `Actor Function GetPlayer() native global` | Used in both scripts to identify the player actor. |
| `Utility.GetCurrentGameTime()` | `Utility` | `Float Function GetCurrentGameTime() native global` | Returns elapsed in-game **days** as `Float`; multiplied by `24.0` to convert to in-game hours. |
| `Debug.Notification(text)` | `Debug` | `Function Notification(String asNotificationText) native global` | Displays top-left HUD notification text. |
| `BlessingSpell.Cast(player, player)` | `Spell` | `Function Cast(ObjectReference akSource, ObjectReference akTarget = None) native` | `Actor` extends `ObjectReference`, so `player` is valid for both arguments. |
| `BlessingSound.Play(Self)` | `Sound` | `Int Function Play(ObjectReference akSource) native` | `Self` extends `ObjectReference`; return value (instance ID) intentionally ignored. |
| `BlessingMessage.Show()` | `Message` | `Int Function Show(Float afArg1 = 0.0, ...) native` | Optional CK `Message` form; return value ignored. |
| `RegisterForSingleUpdateGameTime(CooldownHours)` | `Form` (inherited by `ObjectReference`) | `Function RegisterForSingleUpdateGameTime(Float afInterval) native` | `afInterval` is in **in-game hours**; auto-unregisters on fire, avoiding `RegisterForUpdate` save-bloat risk. |
| `Event OnActivate(ObjectReference akActionRef)` | `ObjectReference` | `Event OnActivate(ObjectReference akActionRef)` | Standard activation event. |
| `Event OnUpdateGameTime()` | `Form` (inherited by `ObjectReference`) | `Event OnUpdateGameTime()` | Companion event for `RegisterForSingleUpdateGameTime`. |
| `Event OnEffectStart(Actor akTarget, Actor akCaster)` | `ActiveMagicEffect` | `Event OnEffectStart(Actor akTarget, Actor akCaster)` | Fires when the magic effect starts on the target. |
| `Event OnEffectFinish(Actor akTarget, Actor akCaster)` | `ActiveMagicEffect` | `Event OnEffectFinish(Actor akTarget, Actor akCaster)` | Fires when the magic effect expires or is dispelled. |
| `akTarget.RestoreActorValue("Health", HealAmount)` | `Actor` | `Function RestoreActorValue(String asValueName, Float afAmount) native` | Restores damaged Health up to current maximum (no overheal). |

Note on `Math.Ceiling`: deliberately avoided in favor of a 6-line pure-Papyrus `RoundUpPositiveFloat()` helper (`as Int` truncation check) so the script stays self-contained within the core vanilla APIs above.

---

## 4. Edge Cases Reviewed Statically

1. **Non-player activations:** `akActionRef as Actor` checked for `None` and `!= Game.GetPlayer()`; followers/NPCs cannot consume or trigger the player's cooldown.
2. **Unfilled required property in CK:** If `BlessingSpell == None`, notifies the user clearly instead of failing silently.
3. **Day-0 fresh save (`coc Riverwood`):** `_hasBeenUsed = False` prevents a near-`0.0` initial `Utility.GetCurrentGameTime()` value from falsely reading as on cooldown on first activation.
4. **Rapid double-activation:** `_lastUsedGameTime` and `_hasBeenUsed` are updated *before* latent calls (`Spell.Cast`, `Sound.Play`, `Message.Show`).
5. **Zero/negative `CooldownHours`:** Treated as no cooldown; `RegisterForSingleUpdateGameTime` is skipped when `CooldownHours <= 0.0`.
6. **Optional `BlessingSound` and `BlessingMessage`:** Null-checked before calling `.Play()` / `.Show()`.
7. **Null target in `ActiveMagicEffect`:** `akTarget == None` guarded in both `OnEffectStart` and `OnEffectFinish`.

---

## 5. What Still Requires Windows + Creation Kit Verification

- Compiling both `.psc` files with `PapyrusCompiler.exe` against the official Skyrim SE `Data/Source/Scripts/` vanilla headers and `TESV_Papyrus_Flags.flg` to confirm zero compiler errors or warnings.
- Authoring `RowanSample_BlessingStone.esp`, wiring properties in Creation Kit, and verifying runtime behavior in Skyrim SE (heal amount, HUD notifications, cooldown math across Wait/Sleep, and `OnUpdateGameTime` firing after 24 in-game hours).
