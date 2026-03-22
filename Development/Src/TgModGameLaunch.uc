class TgModGameLaunch extends TgGameLaunch
    config(Game)
    hidecategories(Navigation,Movement,Collision,Navigation,Movement,Collision);

event InitGame(string Options, out string ErrorMessage)
{
    local string ChosenName, ChosenCharacter, ServerIP;
    local TgPlayerController TgPC;

    super(GameInfo).InitGame(Options, ErrorMessage);
    ChosenName = ParseOption(Options, "name");
    ChosenCharacter = ParseOption(Options, "class");
    ServerIP = ParseOption(Options, "serverip");
    // End:0xEE
    foreach AllActors(Class'TgGame.TgPlayerController', TgPC)
    {        
        TgPC.ConsoleCommand("switchlevel" @ ServerIP);
        LogInternal("lmao");        
    }    
    LogInternal("worked?" @ Options);
    //return;    
}