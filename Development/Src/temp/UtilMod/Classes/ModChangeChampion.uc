class ModChangeChampion extends Module;

function create()
{
    createModule("change_champ_mod", "Switch Champion", "Changes current champion.", false, Champion);
}

public function createModule(String Name, String DisplayName, String Description, bool isTogglable, Category.Category Cat)
{
    local SingleSelectSetting s;
    s = new class'SingleSelectSetting';
    s.createSetting("champ_name", "Champion", "The champion to change to.", SingleSelect);
    s.addOption("Androxus");
    s.addOption("Ash");
    s.addOption("Barik");
    s.addOption("Bomb King");
    s.addOption("Buck");
    s.addOption("Cassie");
    s.addOption("Drogoz");
    s.addOption("Evie");
    s.addOption("Fernando");
    s.addOption("Grohk");
    s.addOption("Grover");
    s.addOption("Inara");
    s.addOption("Kinessa");
    s.addOption("Lex");
    s.addOption("Lian");
    s.addOption("Maeve");
    s.addOption("Makoa");
    s.addOption("Mal'Damba");
    s.addOption("Pip");
    s.addOption("Ruckus");
    s.addOption("Seris");
    s.addOption("Tyra");
    s.addOption("Sha Lin");
    s.addOption("Skye");
    s.addOption("Torvald");
    s.addOption("Viktor");
    s.addOption("Willo");
    s.addOption("Ying");
    s.addOption("Zhin");

    addSetting(s);

    super.createModule(Name, DisplayName, Description, isTogglable, Cat);
}

public function onEnable(TgPlayerController Controller)
{
    UtilModCheatManager(Controller.CheatManager).callConsoleCommand("switchclass" @ SingleSelectSetting(getSettings()[0]).getSelectedOption());
    Controller.ClientMessage("Switching to" @ SingleSelectSetting(getSettings()[0]).getSelectedOption());
    super.onDisable(Controller);
}