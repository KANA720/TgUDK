class SpeedMod extends Module;


var private float originalSpeed;

function create()
{
    createModule("speed_mod", "Speedhack", "Sets credits count to 9999.", true, Cheat);
}

function createModule(string Name, string DisplayName, string Description, bool isTogglable, Category.Category Cat)
{   
    local Setting s;
    s = new class'Setting';
    s.createSetting("test", "test Name", "The name of the test to change to.", SingleSelect);
    addSetting(s);

    super.createModule(Name, DisplayName, Description, isTogglable, Cat);
}

public function onEnable(TgPlayerController Controller)
{
    originalSpeed = TgPawn(Controller.Pawn).GroundSpeed;
    TgPawn(Controller.Pawn).GroundSpeed = 10000.0;
}

public function onDisable(TgPlayerController Controller)
{
    TgPawn(Controller.Pawn).GroundSpeed = originalSpeed;
}