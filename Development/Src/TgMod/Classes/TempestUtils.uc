class TempestUtils extends Object
    abstract
    config(TempestUtils);

var config string CachedName;
var config string CachedCharacter;

static function TempestProxyActor SetupProxy(TgPlayerController PC)
{
    local TempestProxyActor ProxyActor;

    ProxyActor = PC.Spawn(Class'TgMod.TempestProxyActor', PC);
    // End:0x7D
    if(ProxyActor != none)
    {
        ProxyActor.SetOwner(PC);
        return ProxyActor;        
    }
    else
    {
        LogInternal("Failed to spawn proxy actor");
        return none;
    }
    //return ReturnValue;    
}

static event NavigationPoint GetReviveLocation(TgGame Game, Controller Player, out Vector OutLocation, out Rotator OutRotation)
{
    local NavigationPoint RestartNavPoint;
    local TgTeamPlayerStart TPS;
    local Vector Forward;

    RestartNavPoint = Game.FindPlayerStart(Player);
    // End:0x129
    if(RestartNavPoint != none)
    {
        OutLocation = RestartNavPoint.Location;
        OutRotation = RestartNavPoint.Rotation;
        // End:0x129
        if(Player.Pawn != none)
        {
            TPS = TgTeamPlayerStart(RestartNavPoint);
            // End:0x129
            if(TPS != none)
            {
                OutRotation = TPS.GetSpawnRotationFor(Player.Pawn);
            }
        }
    }
    // End:0x1CA
    if(Player.Pawn != none)
    {
        OutLocation = Player.Pawn.Location;
        OutRotation = Player.Pawn.Rotation;        
    }
    else
    {
        // End:0x229
        if(Player != none)
        {
            OutLocation = Player.Location;
            OutRotation = Player.Rotation;
        }
    }
    Forward = Vector(OutRotation);
    // End:0x27E
    if(Forward.Z < 1.0000000)
    {
        OutRotation = Rotator(Normal2D(Forward));        
    }
    else
    {
        OutRotation = MakeRotator(0, 0, 0);
    }
    return RestartNavPoint;
    //return ReturnValue;    
}

static function SetupPRI(TgRepInfo_Player PRI, int Address, string PlayerName, int Taskforce, int mountId, int TitleId)
{
    local TgPlayerController PC;

    PC = TgPlayerController(PRI.Owner);
    PC.s_nPlayerId = Address;
    PC.s_qwNetAccessFlags.A = -1;
    PC.s_qwNetAccessFlags.B = -1;
    PRI.r_nMountSkinId = mountId;
    PRI.r_nEquippedTitleId = TitleId;
    PRI.SetTaskForceNumber(byte(Taskforce), true);
    PRI.UniqueId.Uid.A = PC.s_nPlayerId;
    PRI.r_nPlayerId = PC.s_nPlayerId;
    PRI.PlayerName = PlayerName;
    PRI.bOnlySpectator = false;
    PRI.bIsSpectator = false;
    PRI.bReadyToPlay = true;
    PRI.bWaitingPlayer = false;
    PRI.bAdmin = true;
    //return;    
}

static function SpawnPawn(TgGame Game, TgPlayerController PC, int BotId, int SkinId, int DeviceSkinId, int HeadId, int mountId)
{
    local TgPawn SpawnedPawn;
    local NavigationPoint PlayerStart;
    local Vector OutLocation;
    local Rotator OutRotation;
    local TgPawn_Character CharacterPawn;

    PlayerStart = GetReviveLocation(Game, PC, OutLocation, OutRotation);
    Game.EnsureBotPrecache(BotId, SkinId, HeadId, DeviceSkinId);
    SpawnedPawn = TgPawn(Game.SpawnDefaultPawnFor(PC, PlayerStart));
    SpawnedPawn.PostPawnSetupServer();
    // End:0x311
    if(SpawnedPawn != none)
    {
        PC.Possess(SpawnedPawn, true);
        PC.AcknowledgePossession(SpawnedPawn);
        PC.WorldInfo.NetMode = NM_Standalone;
        SpawnedPawn = Game.SpawnTemplatePlayer(PC, BotId, SkinId, DeviceSkinId, HeadId);
        PC.WorldInfo.NetMode = NM_DedicatedServer;
        // End:0x2E5
        if(SpawnedPawn != none)
        {
            CharacterPawn = TgPawn_Character(SpawnedPawn);
            CharacterPawn.r_nMountSkinId = mountId;
            PC.Possess(CharacterPawn, true);
            PC.AcknowledgePossession(CharacterPawn);
            CharacterPawn.ApplyPawnSetup();
            CharacterPawn.PostPawnSetup();            
        }
        else
        {
            LogInternal("TempestUtils: Failed to spawn pawn 2");
        }        
    }
    else
    {
        LogInternal("TempestUtils: Failed to spawn pawn");
    }
    //return;    
}