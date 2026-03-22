class Module extends Object;

var private string ModuleName;
var private string ModuleDisplayName;
var private string ModuleDescription;
var private Category.Category ModuleCategory;
var private array<Setting> ModuleSettings;
var private bool isModuleEnabled;
var private bool isModuleTogglable;

function createModule(string Name, string DisplayName, string Description, bool isTogglable, Category.Category Cat) {
    ModuleName = Name;
    ModuleDisplayName = DisplayName;
    ModuleDescription = Description;
    ModuleCategory = Cat;
    isModuleTogglable = isTogglable; 
    `log("Module created: " @ ModuleName @ " - " @ ModuleDisplayName);
}

public function string getModuleName() {
    return ModuleName;
}

public function string getModuleDisplayName() {
    return ModuleDisplayName;
}

public function string getModuleDescription() {
    return ModuleDescription;
}

public function Category.Category getModuleCategory() {
    return ModuleCategory;
}

public function array<Setting> getSettings() {
    return ModuleSettings;
}

public function bool isEnabled() {
    return isModuleEnabled;
}

public function bool isTogglable() {
    return isModuleTogglable;
}

public function addSetting(Setting s) {
    ModuleSettings.AddItem(s);
}

public function bool hasSettings() {
    return ModuleSettings.Length > 0;
}

public function onEnable(TgPlayerController controller) {
    isModuleEnabled = true;
}

public function onDisable(TgPlayerController controller) {
    isModuleEnabled = false;
}

public function onToggle(TgPlayerController controller) {
    if (isModuleEnabled) {
        onDisable(controller);
    } else {
        onEnable(controller);
    }
}

