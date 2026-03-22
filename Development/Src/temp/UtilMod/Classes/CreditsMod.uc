class CreditsMod extends Module;

function create()
{
    createModule("credits_mod", "Unlimited Credits", "Sets credits count to 9999.", false, Cheat);
}

function createModule(string Name, string DisplayName, string Description, bool isTogglable, Category.Category Cat)
{   
    super.createModule(Name, DisplayName, Description, isTogglable, Cat);
}

public function executeModule(TgPlayerController controller)
{
    //`log("inshaallah");
    //class'TgMutator'.static.tgptn().SetCredits(9999);
    //controller.SetCredits(9999);
    UtilModCheatManager(controller.CheatManager).callConsoleCommand("GainCredits 9999");
}