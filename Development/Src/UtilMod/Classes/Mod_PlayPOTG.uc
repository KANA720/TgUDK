class Mod_PlayPOTG extends Module;

function create() {
    createModule("play_potg_mod", "Play POTG", "Triggers the POTG(Play of the game) animation.", false, Fun);
}

public function createModule(String Name, String DisplayName, String Description, bool isTogglable, Category.Category Cat) {
    super.createModule(Name, DisplayName, Description,isTogglable, Cat);
}

public function onEnable(TgPlayerController Controller) {
    UtilModCheatManager(Controller.CheatManager).callConsoleCommand("PlayPotG");
    Controller.ClientDebugPlayPotg();
}

public function onDisable(TgPlayerController Controller){
    UtilModCheatManager(Controller.CheatManager).callConsoleCommand("ResetPotG");
}