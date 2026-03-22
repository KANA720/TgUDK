class TgSeqAct_DebugLog extends SequenceAction
    forcescriptorder(true)
    hidecategories(Object);

var() string LogText;

simulated event Activated()
{
    local TgPlayerController TgPC;
    foreach GetWorldInfo().AllControllers(Class'TgPlayerController', TgPC)
    {
        if(TgPC.IsLocalPlayerController())
        {
            TgPC.ClientMessage(LogText);

            break;
        }
    }

    return;
}

defaultproperties
{
    ObjName="Debug Log"
    ObjCategory="TgMod"
}