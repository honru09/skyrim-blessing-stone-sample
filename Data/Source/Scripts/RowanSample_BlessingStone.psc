ScriptName RowanSample_BlessingStone extends ObjectReference

; =============================================================================
; RowanSample_BlessingStone.psc
; Minimal activatable Blessing Stone for Skyrim Special Edition (vanilla API).
;
; Behavior:
;   - When activated by the player, checks an in-game cooldown tracked via
;     Utility.GetCurrentGameTime() (which returns elapsed in-game days).
;   - If still on cooldown, displays the remaining hours (rounded up) via
;     Debug.Notification().
;   - If ready, casts BlessingSpell on the player, plays an optional Sound,
;     shows an optional Message (or a fallback Debug.Notification), records the
;     timestamp, and registers a single game-time update for cooldown expiry.
; =============================================================================

; --- Creation Kit Properties -------------------------------------------------

; Required: Fire-and-Forget Self spell that carries RowanSample_BlessingEffect.
; Using Spell.Cast(player, player) instead of Actor.AddSpell() ensures a timed
; Self spell cleanly triggers OnEffectStart / OnEffectFinish on each activation.
Spell Property BlessingSpell Auto

; Optional: If assigned in Creation Kit, shown when the blessing is granted.
; Leave None to use the fallback Debug.Notification() text.
Message Property BlessingMessage Auto

; Optional: Sound descriptor played from this stone upon granting the blessing.
Sound Property BlessingSound Auto

; Cooldown length in in-game hours (default: 24 in-game hours = 1 in-game day).
Float Property CooldownHours = 24.0 Auto

; --- Internal State ----------------------------------------------------------

; Stored in-game day timestamp from Utility.GetCurrentGameTime().
Float _lastUsedGameTime = -1.0

; Explicit flag so first activation on a brand-new save (e.g. coc Riverwood
; where game time can be near 0.0) never falsely triggers cooldown.
Bool _hasBeenUsed = False

; --- Events ------------------------------------------------------------------

Event OnActivate(ObjectReference akActionRef)
    Actor player = Game.GetPlayer()
    Actor activatorActor = akActionRef as Actor

    ; Ignore activations from NPCs, followers, or non-actor triggers.
    If activatorActor == None || activatorActor != player
        Return
    EndIf

    ; Guard against an unfilled required property in Creation Kit.
    If BlessingSpell == None
        Debug.Notification("Blessing Stone error: BlessingSpell property is not set.")
        Return
    EndIf

    Float currentGameTime = Utility.GetCurrentGameTime()
    Float remainingHours = GetRemainingCooldownHours(currentGameTime)

    If remainingHours > 0.0
        Int displayHours = RoundUpPositiveFloat(remainingHours)
        If displayHours == 1
            Debug.Notification("The Blessing Stone is recharging (1 hour remaining).")
        Else
            Debug.Notification("The Blessing Stone is recharging (" + displayHours + " hours remaining).")
        EndIf
        Return
    EndIf

    ; Record timestamp before latent calls to prevent double-triggers on rapid activation.
    _lastUsedGameTime = currentGameTime
    _hasBeenUsed = True

    ; Cast the blessing spell on the player.
    BlessingSpell.Cast(player, player)

    ; Play optional sound originating from this stone.
    If BlessingSound != None
        BlessingSound.Play(Self)
    EndIf

    ; Show optional CK Message form or fallback HUD notification.
    If BlessingMessage != None
        BlessingMessage.Show()
    Else
        Debug.Notification("You receive the stone's blessing.")
    EndIf

    ; Schedule a single game-time update (interval is in in-game hours).
    ; Single updates unregister automatically when fired, avoiding polling bloat.
    If CooldownHours > 0.0
        RegisterForSingleUpdateGameTime(CooldownHours)
    EndIf
EndEvent

Event OnUpdateGameTime()
    ; Re-verify elapsed game time in case of floating-point drift.
    If _hasBeenUsed && GetRemainingCooldownHours(Utility.GetCurrentGameTime()) <= 0.0
        _hasBeenUsed = False
        Debug.Notification("The Blessing Stone's power has returned.")
    EndIf
EndEvent

; --- Helper Functions --------------------------------------------------------

; Converts Utility.GetCurrentGameTime() difference (days) into remaining hours.
Float Function GetRemainingCooldownHours(Float afCurrentGameTime)
    If !_hasBeenUsed || CooldownHours <= 0.0
        Return 0.0
    EndIf

    Float elapsedHours = (afCurrentGameTime - _lastUsedGameTime) * 24.0
    Float remaining = CooldownHours - elapsedHours

    If remaining <= 0.0
        Return 0.0
    EndIf

    Return remaining
EndFunction

; Pure-Papyrus ceiling for positive floats (avoids external helper dependencies).
Int Function RoundUpPositiveFloat(Float afValue)
    Int truncated = afValue as Int
    If afValue > (truncated as Float)
        Return truncated + 1
    EndIf
    Return truncated
EndFunction
