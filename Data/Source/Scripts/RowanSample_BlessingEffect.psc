ScriptName RowanSample_BlessingEffect extends ActiveMagicEffect

; =============================================================================
; RowanSample_BlessingEffect.psc
; Paired ActiveMagicEffect script for RowanSample_BlessingSpell.
;
; Behavior:
;   - OnEffectStart: restores a flat amount of Health (default 25.0) to the
;     target actor and shows a HUD notification if the target is the player.
;   - OnEffectFinish: shows a HUD notification when the effect expires or is
;     dispelled from the player.
; =============================================================================

; --- Creation Kit Properties -------------------------------------------------

; Amount of Health damage restored when the blessing begins.
Float Property HealAmount = 25.0 Auto

; Notification text shown to the player when the effect starts and finishes.
String Property StartNotification = "A warm light restores your vitality." Auto
String Property FinishNotification = "The Blessing Stone's warmth fades." Auto

; --- Events ------------------------------------------------------------------

Event OnEffectStart(Actor akTarget, Actor akCaster)
    If akTarget == None
        Return
    EndIf

    ; RestoreActorValue heals damaged Health up to current maximum (no overheal).
    If HealAmount > 0.0
        akTarget.RestoreActorValue("Health", HealAmount)
    EndIf

    If akTarget == Game.GetPlayer() && StartNotification != ""
        Debug.Notification(StartNotification)
    EndIf
EndEvent

Event OnEffectFinish(Actor akTarget, Actor akCaster)
    If akTarget == None
        Return
    EndIf

    If akTarget == Game.GetPlayer() && FinishNotification != ""
        Debug.Notification(FinishNotification)
    EndIf
EndEvent
