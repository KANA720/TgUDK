class Siege extends TgGame_Paladins_Siege;

var TgGame m_TgG;
var TgRepInfo_Game GRI;

var int m_nPlayerCount;
var array<TgPlayerController> m_Players;
var array<TgPawn> pendingMountPawns;

var array<TempestProxyActor> m_ProxyActors;

var Champions champions;
var Maps allmaps;

var string nextMap;
var bool isTravelling;

var APlayerConfigData PlayerConfig;
var AServerConfigData ServerConfig;

var config bool bStorePlayerData;
var config bool bAutoLoadPlayerData;

struct PendingLoginData
{
    var int netAddress;
    var string playerName;
    var string championName;
    var string team;
    var string password;
    var bool processed;
};
var array<PendingLoginData> pendingLogins;

struct ServerOptions {
    var int maxPlayers;
    var string password;
    var string mapName;
    var array<string> allowedChampions;
    var bool allowSpectators;
    var bool totalMayhem;
};

var ServerOptions sOptions;

public event InitGame(String Options, out String ErrorMessage)
{
    super.InitGame(Options, ErrorMessage);

    sOptions.maxPlayers = toInt(ParseOption(Options, "maxplayers"));
    sOptions.password = ParseOption(Options, "serverpassword");
    sOptions.allowSpectators = HasOption(Options, "allowSpectators");
    sOptions.totalMayhem = HasOption(Options, "totalMayhem");
    if(sOptions.maxPlayers == 0)
        sOptions.maxPlayers = 10;

    ParseStringIntoArray(ParseOption(Options, "allowedChampions"), sOptions.allowedChampions, ",", true);
}

event PreLogin(string Options, string Address, const UniqueNetId UniqueId, bool bSupportsAuth, out string ErrorMessage)
{
    local PendingLoginData Data;
    local APlayerConfigData.PlayerInfo StoredInfo;
    local int intAdd;
    local int i;
    
    super.PreLogin(Options, Address, UniqueId, bSupportsAuth, ErrorMessage);
    
    intAdd = toInt(Repl(Address, ".", ""));
    
    // Remove existing pending login
    for (i = pendingLogins.Length - 1; i >= 0; i--) {
        if (pendingLogins[i].NetAddress == intAdd) {
            pendingLogins.Remove(i, 1);
            break;
        }
    }
    // Try to load stored player data
    if (bAutoLoadPlayerData && PlayerConfig != None) {
        StoredInfo = PlayerConfig.FindPlayerByAddress(intAdd);
        if (StoredInfo.NetAddress != 0) { // Found stored data 
            Data.NetAddress = intAdd;
            Data.PlayerName = (ParseOption(Options, "name") != "") ? decodeURLParam(ParseOption(Options, "name")) : StoredInfo.PlayerName;
            Data.ChampionName = (ParseOption(Options, "class") != "") ? ParseOption(Options, "class") : StoredInfo.ChampionName;
            Data.Team = (ParseOption(Options, "team") != "") ? ParseOption(Options, "team") : StoredInfo.Team;
            Data.password = ParseOption(Options, "password");
            Data.processed = false;
            
        } else {
            // Create new player data
            Data.NetAddress = intAdd;
            Data.PlayerName = decodeURLParam(ParseOption(Options, "name"));
            Data.ChampionName = ParseOption(Options, "class");
            Data.Team = ParseOption(Options, "team");
            Data.password = ParseOption(Options, "password");
            Data.processed = false;
        }
    } else {
        Data.NetAddress = intAdd;
        Data.PlayerName = decodeURLParam(ParseOption(Options, "name"));
        Data.ChampionName = ParseOption(Options, "class");
        Data.Team = ParseOption(Options, "team");
        Data.password = ParseOption(Options, "password");
        Data.processed = false;
    }
    
    pendingLogins.AddItem(Data);
}

public event PostLogin(PlayerController NewPlayer)
{
    local TgPlayerController TgPC;
    local TgSpectatorController TgSPC;
    local TempestProxyActor ProxyActor;
    local TgRepInfo_Player TgRPI;
    local PendingLoginData Data;
    local APlayerConfigData.PlayerInfo PlayerInfo;
    local ChampionDataa SelectedChampion;
    local int i, Address, randChamp, j;
    local bool bFound;
    local int playersTF1, playersTF2;
    local string championToPrecache;
    
    super.PostLogin(NewPlayer);
    
    Address = toInt(Repl(NewPlayer.GetPlayerNetworkAddress(), ".", ""));
    bFound = false;
    
    // Find pending login data
    for (i = pendingLogins.Length - 1; i >= 0; i--) {
        if (pendingLogins[i].NetAddress == Address) {
            Data = pendingLogins[i];
            bFound = true;
            break;
        }
    }
    
    if (!bFound) {
        Data.PlayerName = "Player " $ string(m_nPlayerCount + 1);
        Data.ChampionName = sOptions.allowedChampions[randChamp];
        Data.Team = "";
        Data.NetAddress = Address;
    }
    
    // Store player data in config if enabled
    if (bStorePlayerData && PlayerConfig != None) {
        PlayerInfo.PlayerName = Data.PlayerName;
        PlayerInfo.ChampionName = Data.ChampionName;
        PlayerInfo.Team = Data.Team;
        PlayerInfo.Password = Data.Password;
        PlayerInfo.NetAddress = Data.NetAddress;
        PlayerInfo.bProcessed = false;
        
        PlayerConfig.SavePlayerInfo(PlayerInfo);
    }
    
    TgPC = TgPlayerController(NewPlayer);
    TgRPI = TgRepInfo_Player(NewPlayer.PlayerReplicationInfo);
    ProxyActor = Class'TempestUtils'.static.SetupProxy(TgPC);
    ProxyActor.ServerAddCheats();
    
    m_nPlayerCount++;
    
    if (hasLoginBeenRejected(NewPlayer, Data))
        return;
    
    m_ProxyActors.AddItem(ProxyActor);
    
    if (Role == Role_Authority)
        initServerCheatManager(TgPC);
    
    // Precache allowed champions
    for (i = 0; i < sOptions.allowedChampions.Length; i++) {
        ProxyActor.ClientPrecacheClass(sOptions.allowedChampions[i]);
    }
    
    SelectedChampion = setChampion(Data);
    
    Class'TempestUtils'.static.SetupPRI(TgRPI, m_nPlayerCount, toInt(Repl(Data.NetAddress, ".", "")), Data.PlayerName, false, getTeam(Data));
    Class'TempestUtils'.static.SpawnPawn(self, TgPC, SelectedChampion.BotId, SelectedChampion.SkinId, SelectedChampion.DeviceSkinId);
    TgPawn(TgPC.Pawn).m_bAirAccuracyPenalty = false;
    
    if (Role == ROLE_Authority)
    {
        TgBattleCheatManager(TgPC.CheatManager).EDBN(SelectedChampion.Talent, 26);
        TgBattleCheatManager(TgPC.CheatManager).EDBN(SelectedChampion.card1, 5);
        TgBattleCheatManager(TgPC.CheatManager).EDBN(SelectedChampion.card2, 19);
        TgBattleCheatManager(TgPC.CheatManager).EDBN(SelectedChampion.card3, 20);
        TgBattleCheatManager(TgPC.CheatManager).EDBN(SelectedChampion.card4, 21);
        TgBattleCheatManager(TgPC.CheatManager).EDBN(SelectedChampion.card5, 22);
        TgBattleCheatManager(TgPC.CheatManager).EDBN(SelectedChampion.sprayId, 17);
        TgBattleCheatManager(TgPC.CheatManager).EDBN(SelectedChampion.mountId, 23);
    }
    TgPC.ServerAcknowledgePossession(TgPC.Pawn);
    TgRPI.UpdateIdAndProfile();
    ProxyActor.ClientConsoleCommand("setreadytoplay");
    TgPC.SwitchCamera("third");
    Data.processed = true;
}

// fuck you stewart
exec function ClearStoredPlayers() {
    if (PlayerConfig != None) {
        PlayerConfig.ClearAllPlayers();
        `log("Cleared all stored player data");
    }
}

exec function ListStoredPlayers() {
    local int i;
    
    if (PlayerConfig != None) {
        `log("Stored Players (" $ PlayerConfig.SavedPlayers.Length $ "):");
        for (i = 0; i < PlayerConfig.SavedPlayers.Length; i++) {
            `log(i @ PlayerConfig.SavedPlayers[i].PlayerName @ PlayerConfig.SavedPlayers[i].ChampionName @ PlayerConfig.SavedPlayers[i].Team);
        }
    }
}

public function Logout(Controller Exiting) {
    local int i;
    local TgPlayerController TgPC;
    local TgRepInfo_Player TgRPI;
    super.Logout(Exiting);
    m_nPlayerCount--;
    /*
    TgPC = TgPlayerController(Exiting);
    TgPC.Pawn.Destroy();
    TgPC.Destroy();
    TgRPI = TgRepInfo_Player(Exiting.PlayerReplicationInfo);
    TgRPI.Destroy();
    removeBots();
     */
    if(!isTravelling) {
        for (i = 0; i < m_ProxyActors.Length; i++) {
        if (m_ProxyActors[i].Owner == Exiting) {
                m_ProxyActors.Remove(i, 1);
                //TgPlayerController(Exiting).Pawn.Destroy();
                //TgPlayerController(Exiting).Destroy();
        }
    }
    }
}

public event PreBeginPlay() {
    super.PreBeginPlay();
    m_TgG = TgGame(WorldInfo.Game);

    Champions = new class'Champions';
    Champions.loadChampions();

    allmaps = new class'Maps';
    allmaps.loadMaps();

    m_nPlayerCount = 0;
}

public event PostBeginPlay() {
    local TgRepInfo_Game GRI;
    local TgRepInfo_TaskForce Taskforce1, Taskforce2;
    super.PostBeginPlay();
    bAutoLoadPlayerData = true;
    bStorePlayerData = true;

    m_TgG = TgGame(WorldInfo.Game);
    GRI = TgRepInfo_Game(WorldInfo.GRI);
    
    isTravelling = false;
    //WorldInfo.NetMode = NM_Standalone;
    SetTimer(20, true, 'cleanUpProcessedLogins');
    if(Role == Role_Authority) {
        if (bStorePlayerData) {
            PlayerConfig = new class'APlayerConfigData';
            PlayerConfig.InitializeConfig();
        }
        ServerConfig = new class'AServerConfigData';
        ServerConfig.InitializeConfig();
    }
    if(sOptions.TotalMayhem) {
        SetTimer(1, true, 'runTotalMayhem');
        m_fBaseRespawnTime = 1;
        m_fDefenseRespawnIncrease=0;
        m_fAttackRespawnIncrease=0;
        //GRI.r_bSiegeEngineRequiresAlliesToMove
    }
    //proceedEndGame();
    //SetTimer(60, true, 'displayMOTD');
}

private function removeBots() {
    local TgAIController TgAI;

    foreach AllActors(class'TgAIController', TgAI) {
        TgAI.KilledBy(TgAI.Pawn);
        TgAI.Pawn.Destroy();
        TgAI.Destroy();
    }
}

private function int getTeam(PendingLoginData Data) {
    local int playersTF1, playersTF2;
    switch(Data.Team)
    {
        case "1": return 1; break;
        case "2": return 2; break;
    }
    playersTF1 = GRI.GetTaskForce(1).GetPlayerCount();
    playersTF2 = GRI.GetTaskForce(2).GetPlayerCount();
    if(playersTF1 > 5) return 2;
    if(playersTF2 > 5) return 1;
    //return playersTF1 < playersTF2 ? 1 : 2;
    return (m_nPlayerCount % 2 == 0) ? 1 : 2;
}

public function TaskforceWin(Int nTaskForce, EVictoryType VictoryType) {
    local TgPlayerController TgPC;
    local int rmap;
    local array<MapData> ValidMaps;
    local int i;
    local string Gamemode;
    Gamemode = "Siege";

    super.TaskforceWin(nTaskForce, VictoryType);

    isTravelling = true;

    // Filter maps that support the current gamemode
    for(i = 0; i < allmaps.MapDatabase.Length; i++) {
        if(allmaps.MapDatabase[i].MapGamemodes.Find(Gamemode) != INDEX_NONE) {
            ValidMaps.AddItem(allmaps.MapDatabase[i]);
        }
    }

    // Pick a random map from valid maps, or fallback to any map if none found
    if(ValidMaps.Length > 0) {
        rmap = rand(ValidMaps.Length);
        nextMap = ValidMaps[rmap].MapName;

        foreach AllActors(class'TgPlayerController', TgPC) {
            TgPC.ClientMessage("The server will soon restart and your game will close.", , 15);
            TgPC.ClientMessage("The next Map will be:" @ ValidMaps[rmap].MapReadableName, , 15);
        }
    } else {
        // Fallback to original behavior if no maps support current gamemode
        rmap = rand(allmaps.MapDatabase.Length);
        nextMap = allmaps.MapDatabase[rmap].MapName;

        foreach AllActors(class'TgPlayerController', TgPC) {
            TgPC.ClientMessage("The server will soon restart and your game will close.", , 15);
            TgPC.ClientMessage("The next Map will be:" @ allmaps.MapDatabase[rmap].MapReadableName, , 15);
        }
    }

    SetTimer(6, false, 'proceedEndGame');
}

private function cleanUpProcessedLogins() {
    local int i;
    for (i = pendingLogins.Length - 1; i >= 0; i--) {
        if (pendingLogins[i].processed) {
            pendingLogins.Remove(i, 1);
            break;
        }
    }
}

private event proceedEndGame() {
    local TempestProxyActor ProxyActor;
    //removeBots();
    foreach m_ProxyActors(ProxyActor) {
        ProxyActor.ClientConsoleCommand("quit");
    }
    if(Role ==  ROLE_Authority) {     
        foreach m_ProxyActors(ProxyActor) {
            m_ProxyActors.RemoveItem(ProxyActor);
        }
        switchmap();
        //ProcessClientTravel(map, guid, false, false);
    }
}

private event runTotalMayhem() {
    local TgPlayerController TgPC;
    local TgPawn Pawn;
    foreach AllActors(class'TgPlayerController', TgPC) {
        Pawn = TgPawn(TgPC.Pawn);
        if(TgPC != none && Pawn != none) {
            reduceCooldownAndBoostUltCharge(Pawn);
        }
    }
}

private function reduceCooldownAndBoostUltCharge(TgPawn Pawn) {
    local float ultChargeMount, cdRatio, CD, NewCD;
    ultChargeMount = 2.5f;
    cdRatio = 0.2f;
    if(Pawn.MySpawnGatesAreOpen() && Pawn.ShouldRecharge()) Pawn.SetProperty(2, Pawn.GetEnergy() + ultChargeMount);
    
    if(Pawn.GetDeviceByEqPoint(3).GetCooldownRemaining() > 0) {
        CD = Pawn.GetDeviceByEqPoint(3).GetCooldownRemaining();

        NewCD = CD - (Pawn.GetDeviceByEqPoint(3).GetCooldownTime() * cdRatio);
        if(NewCD < 0) NewCD = 0;
        Pawn.GetDeviceByEqPoint(3).ResetCooldown(0, NewCD);
    }

    if(Pawn.GetDeviceByEqPoint(4).GetCooldownRemaining() > 0) {
        CD = Pawn.GetDeviceByEqPoint(4).GetCooldownRemaining();
        NewCD = CD - (Pawn.GetDeviceByEqPoint(4).GetCooldownTime() * cdRatio);
        if(NewCD < 0) NewCD = 0;
        Pawn.GetDeviceByEqPoint(4).ResetCooldown(0, NewCD);
    }

    if(Pawn.GetDeviceByEqPoint(16).GetCooldownRemaining() > 0) {
        CD = Pawn.GetDeviceByEqPoint(16).GetCooldownRemaining();
        NewCD = CD - (Pawn.GetDeviceByEqPoint(16).GetCooldownTime() * cdRatio);
        if(NewCD < 0) NewCD = 0;
        Pawn.GetDeviceByEqPoint(16).ResetCooldown(0, NewCD);
    }        
}

private function bool hasLoginBeenRejected(PlayerController NewPlayer, PendingLoginData data) {
    if(isTravelling) {
        //ProxyActor.writeToMe("You have been kicked from the server. Reason : The server is restarting.", 10, 400, 250, 255, 0, 0, 255);
        m_TgG.RejectLogin(NewPlayer.Player, "ff");
        m_nPlayerCount--;
        `log("A player (" $ Data.playerName $ ")" @ "has been forced to disconnect due to: The server is restarting.");
        return true;
    }

    if(sOptions.password != "") {
        if(Data.password != sOptions.password) {
            //ProxyActor.writeToMe("You have been kicked from the server. Reason : Incorrect Password.", 10, 400, 250, 255, 0, 0, 255);
            m_TgG.RejectLogin(NewPlayer.Player, "ff");
            m_nPlayerCount--;
            `log("A player (" $ Data.playerName $ ")" @ "has been forced to disconnect due to: Wrong password.");
            return true;
        }
    }

    if(!sOptions.allowSpectators && (Data.team == "spec" || Data.team == "spectator")) {
        m_TgG.RejectLogin(NewPlayer.Player, "ff");
        m_nPlayerCount--;
        `log("A player (" $ Data.playerName $ ")" @ "has been forced to disconnect due to: The server doesn't allow spectators.");
        return true;
    }

    if(m_nPlayerCount > maxPlayers) {
        //ProxyActor.writeToMe("You have been kicked from the server. Reason : The server is full.", 10, 400, 250, 255, 0, 0, 255);
        m_TgG.RejectLogin(NewPlayer.Player, "ff");
        m_nPlayerCount--;
        `log("A player (" $ Data.playerName $ ")" @ "has been forced to disconnect due to: The server is full.");
        return true;
    }
    return false;
}

// This is quite messy so it needs to be commented and if i don't do it now i'll never do it
private function ChampionDataa setChampion(PendingLoginData Data) {
    local int i, randChamp;
    local string incomingName;
    local ChampionDataa selectedChampion;
    
    incomingName = Locs(Data.ChampionName);
    
    // First check if the incoming name (or its aliases) is in allowed champions
    if (isChampionAllowed(incomingName)) {
        // Find and return the champion by name or alias
        selectedChampion = findChampionByNameOrAlias(incomingName);
        return selectedChampion;
    }
    
    // If not allowed, return a random champion from allowed ones
    randChamp = Rand(sOptions.allowedChampions.Length);
    selectedChampion = findChampionByNameOrAlias(Locs(sOptions.allowedChampions[randChamp]));
    return selectedChampion;
}

private function bool isChampionAllowed(string championName) {
    local int i, j;
    
    // Check against allowed champions list
    for (i = 0; i < ServerConfig.Champion.Length; i++) {
        // Check if this champion's main name is in the allowed list
        if (sOptions.allowedChampions.Find(Locs(ServerConfig.Champion[i].name)) != INDEX_NONE) {
            // Check main name
            if (Locs(ServerConfig.Champion[i].name) == championName) {
                return true;
            }
            
            // Check aliases
            for (j = 0; j < ServerConfig.Champion[i].aliases.Length; j++) {
                if (Locs(ServerConfig.Champion[i].aliases[j]) == championName) {
                    return true;
                }
            }
        }
    }
    return false;
}

private function ChampionDataa findChampionByNameOrAlias(string championName) {
    local int i, j;
    local ChampionDataa emptyChampion;
    
    for (i = 0; i < ServerConfig.Champion.Length; i++) {
        // Check main name
        if (Locs(ServerConfig.Champion[i].name) == championName) {
            return ServerConfig.Champion[i];
        }
        
        // Check aliases
        for (j = 0; j < ServerConfig.Champion[i].aliases.Length; j++) {
            if (Locs(ServerConfig.Champion[i].aliases[j]) == championName) {
                return ServerConfig.Champion[i];
            }
        }
    }
    
    // Return empty champion if not found (this should never happen)
    return emptyChampion;
}

private function switchmap() {
    ProcessServerTravel(nextMap, true);
    //removeBots();  
}

private function greet() {
    local TgPlayerController TgPC;
    foreach AllActors(class'TgPlayerController', TgPC) {
        TgPC.ClientMessage("This is TempestMp DEV 18 made by Cinnamon", , 15);
        TgPC.ClientMessage("This is a dev version, expect bugs and instability.", , 15);
    }
}

private function displayMOTD() {
    local TgPlayerController TgPC;
    foreach AllActors(class'TgPlayerController', TgPC) {
        TgPC.ClientMessage("Noticed a bug? Report it to the staff members!", , 10);
        TgPC.ClientMessage("Keep an eye out for next playtests!", , 10);
        TgPC.ClientMessage("<3 KANA, Old Viktor, Tom, Kyiro, Cinnamon <3", , 10);
    }
}

private function initServerCheatManager(TgPlayerController TgPC) {
    TgPC.CheatClass = Class'TgGame.TgBattleCheatManager';
    if(TgPC.CheatManager == none) {
        TgPC.CheatManager = new (TgPC) Class'TgGame.TgBattleCheatManager';
        if(TgPC.CheatManager != none) {
            TgPC.CheatManager.InitCheatManager();
            `Log((("TempestProxyActor: CheatManager successfully created and initialized : " @ string(TgPC.CheatManager.Name)) @ ":") @ string(TgPC.CheatManager.Outer.Name));                
        } else {
            `Log("TempestProxyActor: Failed to create CheatManager!");
        }
    }
}

private function int toInt(coerce int strNb) {
    return strNb;
}

private function string decodeURLParam(string EncodedParam)
{
    local string decodedParam;
    decodedParam = encodedParam;
    
    // Decode common URL entities
    decodedParam = Repl(decodedParam, "%spc", " ");
    decodedParam = Repl(decodedParam, "%qtm", "?");
    decodedParam = Repl(decodedParam, "%amp", "&");
    decodedParam = Repl(decodedParam, "%eql", "=");
    decodedParam = Repl(decodedParam, "%hsh", "#");
    decodedParam = Repl(decodedParam, "%prc", "%");
    
    return decodedParam;
}