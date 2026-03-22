class TgModPlayerController extends TgPlayerController
    config(Game)
    hidecategories(Navigation,Navigation,Navigation);

var string CName;
var string CCName;

event PostBeginPlay()
{
    super(PlayerController).PostBeginPlay();
    // End:0x1E
    if(Role < ROLE_Authority)
    {
    }
    //return;    
}

reliable server function ServerSendLaunchData(string PlayerName, string ChosenCharacter)
{
    LogInternal("Received character: " $ ChosenCharacter);
    CName = PlayerName;
    CCName = ChosenCharacter;
    //return;    
}

defaultproperties
{
    // Reference: CylinderComponent'TgMod_New.Default__TgModPlayerController.CollisionCylinder'
    // TemplateOwnerClass: none
    // TemplateOwnerName: 'CollisionCylinder'
    // Archetype: CylinderComponent'TgGame.Default__TgPlayerController.CollisionCylinder'
    begin object name="CollisionCylinder"
        ReplacementPrimitive=none
    end object
    CylinderComponent=CollisionCylinder
    Components[0]=CollisionCylinder
    CollisionComponent=CollisionCylinder
}