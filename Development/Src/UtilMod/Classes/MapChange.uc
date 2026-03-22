class MapChange extends Module;

var private array<string> SiegeMapIDs;
var private array<string> SiegeMapNames;



function create()
{
    createModule("map_change_mode", "Set Map and Mode", "Change the current map to a different one.", false, Maps);
}

public function createModule(String Name, String DisplayName, String Description, bool isTogglable, Category.Category Cat) {
    local Setting s;
    s = new class'Setting';
    s.createSetting("map_name", "Map Name", "The name of the map to change to.", SingleSelect);
    addSetting(s);
    
    super.createModule(Name, DisplayName, Description,isTogglable, Cat);
}


public function executeModule(TgPlayerController controller)
{
    `log("Executing module: xd");
}