class SingleSelectSetting extends Setting;

var private array<string> options;
var private string selectedOption;

public function addOption(string option) {
    options.AddItem(option);
}

public function string getOption(int index) {
    return options[index];
}

public function array<string> getOptions() {
    return options;
}

public function string getSelectedOption() {
    return selectedOption;
}

public function bool isSelectedOption(string name) {
    return name == selectedOption;
}

public function setSelectedOption(int index) {
    selectedOption = getOption(index);
}