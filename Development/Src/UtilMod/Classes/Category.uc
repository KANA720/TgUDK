class Category extends Object;

enum Category {
    Maps,
    Champion,
    Util,
    Cheat,
    Fun,
    Menu,
};

enum SettingType {
    Spacer,
    Boolean,
    Int,
    Float,
    String,
    MultiSelect,
    SingleSelect,
    Exec
};

var array<Category.Category> AllCategories;
var array<Category.SettingType> AllSettingTypes;

function InitCategories()
{
    AllCategories.AddItem(Category.Maps);
    AllCategories.AddItem(Category.Champion);
    AllCategories.AddItem(Category.Util);
    AllCategories.AddItem(Category.Cheat);
    AllCategories.AddItem(Category.Fun);
    AllCategories.AddItem(Category.Menu);
}

function array<Category.Category> GetAllCategories()
{
    return AllCategories;
}

static function int CategoriesLength()
{
    return 6;
}

static function string GetCategoryDisplayName(Category.Category Cat)
{
    switch (Cat)
    {
        case Maps: return "Map Tools";
        case Champion: return "Champion Tools";
        case Util: return "Utility Tools";
        case Cheat: return "Cheats";
        case Fun: return "Fun/Misc";
        case Menu: return "Main Menu";
        default: return "Unknown";
    }
}


function InitSettingTypes()
{
    AllSettingTypes.AddItem(SettingType.Spacer);
    AllSettingTypes.AddItem(SettingType.Boolean);
    AllSettingTypes.AddItem(SettingType.Int);
    AllSettingTypes.AddItem(SettingType.Float);
    AllSettingTypes.AddItem(SettingType.String);
    AllSettingTypes.AddItem(SettingType.MultiSelect);
    AllSettingTypes.AddItem(SettingType.SingleSelect);
    AllSettingTypes.AddItem(SettingType.Exec);
}

function array<Category.SettingType> GetAllSettingTypes()
{
    return AllSettingTypes;
}

static function int TypesLength()
{
    return 8;
}

static function string GetSettingTypeDisplayName(Category.SettingType Type)
{
    switch (Type)
    {
        case Spacer: return "Spacer";
        case Boolean: return "Boolean";
        case Int: return "Integer";
        case Float: return "Float";
        case String: return "String";
        case MultiSelect: return "Multi Select";
        case SingleSelect: return "Single Select";
        case Exec: return "Execute Function";
        default: return "Unknown";
    }
}