class FpTpMod extends Module;

function create() {
    createModule("fp_tp_mod", "1rst/3rd Person", "Toggles between first person and third person view.", false, Util);
}

public function createModule(String Name, String DisplayName, String Description, bool isTogglable, Category.Category Cat) {
    super.createModule(Name, DisplayName, Description,isTogglable, Cat);
}

public function onEnable(TgPlayerController Controller) {
    UtilModCheatManager(Controller.CheatManager).callConsoleCommand(TgPawn(Controller.Pawn).IsFirstPerson() ? "set3p" : "set1p");
    Controller.ClientMessage("Set camera to" @ TgPawn(Controller.Pawn).IsFirstPerson() ? "Third Person" : "First Person");
}
