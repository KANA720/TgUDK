class ModuleManager extends Object;

var array<Module> Modules;

function registerModules() {
    local MapChange MapChangeModule;
    local CreditsMod CreditsModule;
    local SpeedMod SpeedModule;
    local FpTpMod FpTpModule;
    local ModChangeChampion ModChangeChampion;
    local Mod_PlayPOTG Mod_PlayPOTG;


    MapChangeModule = new class'MapChange';
    MapChangeModule.create();
    Modules.AddItem(MapChangeModule);

    CreditsModule = new class'CreditsMod';
    CreditsModule.create();
    Modules.AddItem(CreditsModule);

    SpeedModule = new class'SpeedMod';
    SpeedModule.create();
    Modules.AddItem(SpeedModule);

    FpTpModule = new class'FpTpMod';
    FpTpModule.create();
    Modules.AddItem(FpTpModule);

    ModChangeChampion = new class'ModChangeChampion';
    ModChangeChampion.create();
    Modules.AddItem(ModChangeChampion);

    Mod_PlayPOTG = new class'Mod_PlayPOTG';
    Mod_PlayPOTG.create();
    Modules.AddItem(Mod_PlayPOTG);
}

function array<Module> getModules() {
    return Modules;
}

function Module getModuleByName(string ModuleName) {
    local Module m;
    foreach Modules(m) {
        if (m.getModuleName() == ModuleName) {
            return m;
        }
    }
    return none;
}

function array<Module> getModulesByCategory(Category.Category Cat) {
    local int i;
    local Module m;
    local array<Module> ModulesByCategory;

    foreach ModulesByCategory(m) {
        ModulesByCategory.RemoveItem(m);
    }
    foreach Modules(m) {
        if (m.getModuleCategory() == Cat) {
            ModulesByCategory.AddItem(m);
        }
    }

    return ModulesByCategory;
}