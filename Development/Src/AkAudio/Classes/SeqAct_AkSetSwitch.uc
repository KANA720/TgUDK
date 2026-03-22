class SeqAct_AkSetSwitch extends SequenceAction
    native
    forcescriptorder(true)
    hidecategories(Object);

var() string SwitchGroup;
var() string Switch;

defaultproperties
{
    InputLinks(0)=(LinkDesc="Set",bHasImpulse=false,QueuedActivations=0,bDisabled=false,bDisabledPIE=false,LinkedOp=none,DrawY=0,bHidden=false,ActivateDelay=0.0000000,bMoving=false,bClampedMax=false,bClampedMin=false)
    ObjName="AkSetSwitch"
    ObjCategory="Wwise"
}