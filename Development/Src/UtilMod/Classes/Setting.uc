class Setting extends Object;

var private string SettingName;
var private string SettingDisplayName;
var private Category.SettingType SettingType;
var private string SettingDescription;

function createSetting(string Name, string DisplayName, string Description, Category.SettingType Type)
{
    SettingName = Name;
    SettingDisplayName = DisplayName;
    SettingType = Type;
    SettingDescription = Description;
}

function string getName()
{
    return SettingName;
}

function string getDisplayName()
{
    return SettingDisplayName;
}

function string getDescription()
{
    return SettingDescription;
}

function Category.SettingType getType()
{
    return SettingType;
}

function executeSetting() {}

function renderSetting(Canvas canvas) {}