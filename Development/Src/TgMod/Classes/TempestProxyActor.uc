class TempestProxyActor extends Actor
    notplaceable
    hidecategories(Navigation);

reliable client simulated function ClientAddCheats()
{
    local TgPlayerController PC;

    PC = TgPlayerController(Owner);
    PC.CheatClass = Class'TgGame.TgBattleCheatManager';
    // End:0x202
    if(PC.CheatManager == none)
    {
        PC.CheatManager = new (PC) Class'TgGame.TgBattleCheatManager';
        // End:0x1CC
        if(PC.CheatManager != none)
        {
            PC.CheatManager.InitCheatManager();
            LogInternal((("TempestProxyActor: CheatManager successfully created and initialized : " @ string(PC.CheatManager.Name)) @ ":") @ string(PC.CheatManager.Outer.Name));            
        }
        else
        {
            LogInternal("TempestProxyActor: Failed to create CheatManager!");
        }
    }
    //return;    
}

function ServerAddCheats()
{
    // End:0x1E
    if(Role == ROLE_Authority)
    {
        ClientAddCheats();
    }
    ClientAddCheats();
    //return;    
}

reliable client simulated function ClientConsoleCommand(string Command, optional bool bWriteToLog)
{
    local TgBattleCheatManager CM;

    CM = TgBattleCheatManager(TgPlayerController(Owner).CheatManager);
    // End:0x9D
    if(CM != none)
    {        
        CM.Outer.ConsoleCommand(Command, bWriteToLog);        
    }
    else
    {
        LogInternal("TempestProxyActor: No cheat manager found");
    }
    //return;    
}

reliable client simulated function ClientPrecacheClass(string godName, optional string SkinName, optional string weaponSkinName)
{
    ClientConsoleCommand((("PrecacheClass" @ godName) @ SkinName) @ weaponSkinName);
    //return;    
}

reliable client simulated function ClientTestPrecache(int nBotId, int nSkinId, int nWeaponSkinId, int nHeadId, optional bool bAll = false)
{
    ClientConsoleCommand((((("TestPrecache" @ string(nBotId)) @ string(nSkinId)) @ string(nWeaponSkinId)) @ string(nHeadId)) @ "true");
    //return;    
}

reliable client simulated function talkToClient(string Message)
{
    LogInternal("The server said to me :" @ Message);
    //return;    
}