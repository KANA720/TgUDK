class UtilModCheatManager extends TgBattleCheatManager
    config(Game);

var bool bShowDebugInfo;
var array<string> DebugMessages;
var name unrollKey;
var name upKey;
var name downKey;
var name moveUpKey;
var name moveDownKey;
var name moveLeftKey;
var name moveRightKey;
var name insertKey;
delegate OnDrawDebug(Canvas C);


public function InitCheatManager()
{
    super.InitCheatManager();

    unrollKey = 'F4';
    upKey = 'PageUp';
    downKey = 'PageDown';
    moveUpKey = 'Up';
    moveDownKey = 'Down';
    moveLeftKey = 'Left';
    moveRightKey = 'Right';
    insertKey = 'Insert';
}

exec function Toggle3p() {
}

public function callConsoleCommand(string command) {
    ConsoleCommand(command, false);
}
