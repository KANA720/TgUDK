class TgMutator extends Mutator
    config(TgMod);
    //transient

// Custom level struct to load any level into another
struct CustomLevel
{
	/* The Package name */
	var name PackageName;
	/* Is the level streamed/loaded */
	var bool bIsLoaded;
};

// The list of custom levels to stream
var array<CustomLevel> m_LevelsToStream;

// Our controller
var TgPlayerController m_TgPC;

var int tgdemerde;
var AkBaseSoundObject m_RoundEndAlert;

// TEST: Mesh flipping
var TgMod_DynamicMeshActor TestDynamicMesh;
var StaticMesh TestMesh;
var bool bFlip;

var int energyLevel;

// Called before the game starts
event PreBeginPlay()
{
    local CustomLevel Level;
    // Add the levels to stream here instead of defaultproperties (crash for some reason)
    //Level.PackageName = 'lobbymapv4_teamlobby';
    //m_LevelsToStream.AddItem(Level);

    //Level.PackageName = 'lobbymapv3';
    //m_LevelsToStream.AddItem(Level);

    // Check the levels status every second
    SetTimer(1.0, true, 'CheckLevels');

    // Call the original PreBeginPlay
    super.PreBeginPlay();
}

// Called when the game starts
event PostBeginPlay()
{
    // Call the original PostBeginPlay
    super.PostBeginPlay();

    // Controllers should be available at this point, if not increase the delay
    SetTimer(0.5, false, 'StreamLevels');
    SetTimer(0.5, false, 'Init');
    // ...

    // TEST: Mesh flipping
    SetTimer(0.5, true, 'MeshFlipTest');

    setTimer(0.5, true, 'ModuleFire');

    SetTimer(1, true, 'increaseEnergy');
}

function ModuleFire() {
    
}

// Used to check the custom levels status
function CheckLevels()
{
    local int LevelIndex;
    local int StreamLevelIndex;
    local LevelStreaming TheLevel;

    if (WorldInfo.StreamingLevels.length > 0)
    {
        for (LevelIndex = 0; LevelIndex < WorldInfo.StreamingLevels.Length; LevelIndex++)
        {
            TheLevel = WorldInfo.StreamingLevels[LevelIndex];

            if( TheLevel != none )
            {
                // For each level, find ours and check if they are loaded
                for (StreamLevelIndex = 0; StreamLevelIndex < m_LevelsToStream.Length; StreamLevelIndex++)
                {
                    if (m_LevelsToStream[StreamLevelIndex].PackageName == TheLevel.PackageName)
                    {
                        // `log( "levelStatus: " $ TheLevel.PackageName $ "\n    bShouldBeVisible: "
                        //     $ TheLevel.bShouldBeVisible  $ "\n    bIsVisible: "
                        //     $ TheLevel.bIsVisible  $ "\n    bShouldBeLoaded: "
                        //     $ TheLevel.bShouldBeLoaded  $ "\n    LoadedLevel: "
                        //     $ TheLevel.LoadedLevel  $ "\n    bHasLoadRequestPending: "
                        //     $ TheLevel.bHasLoadRequestPending  $ " "
                        //     ) ;
                        if (TheLevel.LoadedLevel != None && !TheLevel.bHasLoadRequestPending && !m_LevelsToStream[StreamLevelIndex].bIsLoaded)
                        {
                            m_LevelsToStream[StreamLevelIndex].bIsLoaded = true;
                            // Our level is loaded, send the event
                            OnLevelStreamed(TheLevel.PackageName);
                        }
                    }
                }
            }
        }
    }
    // END DEBUG
}

// Used to stream the custom levels
function StreamLevels()
{
    local int i;

    if (m_LevelsToStream.Length == 0)
    {
        `log("[TGMOD] No custom levels to stream");
        return;
    }

    for (i = 0; i < m_LevelsToStream.Length; i++)
    {
        `log("[TGMOD] Level " @ m_LevelsToStream[i].PackageName @ " is being streamed in!");

        // We only want the level to be loaded, not visible (in this case)
        OnlyLoadLevel(m_LevelsToStream[i].PackageName);
    }
}

// TEST: Mesh flipping
function MeshFlipTest()
{
    if (TestDynamicMesh != None)
    {
        if (bFlip && TestMesh != None)
        {
            TestDynamicMesh.MeshComponent.SetStaticMesh(TestMesh);
            bFlip = false;
        }
        else
        {
            TestDynamicMesh.MeshComponent.SetStaticMesh(StaticMesh'EngineMeshes.Cube');
            bFlip = true;
        }
    }
}

// This is fired when a custom level is streamed in
event OnLevelStreamed(name PackageName)
{
    // TEST: Mesh flipping
    local Vector SpawnLocation;
    local Rotator SpawnRotation;

    `log("[TGMOD] Level " @ PackageName @ " has been streamed in!");

    // LobbyMapV4_TeamLobby is loaded, do whatever
    if (PackageName == m_LevelsToStream[0].PackageName)
    {
        // Load Meshes
        TestMesh = StaticMesh(DynamicLoadObject("lm_prematch.sm.sm_lm_prematch_columns_b", Class'Engine.StaticMesh'));

        // Spawn a test mesh from LobbyMapV4_TeamLobby.upk
        SpawnLocation = vect(0, 0, 300);
        SpawnRotation = rot(0, 0, 0);

        TestDynamicMesh = Spawn(class'TgMod_DynamicMeshActor', None, '', SpawnLocation, SpawnRotation);
        if (TestDynamicMesh != None)
        {
            TestDynamicMesh.MeshComponent.SetStaticMesh(TestMesh);
            //TestDynamicMesh.MeshComponent.SetScale3D(vect(2,2,2));
        }
    }
}

// Initialize the mod
function Init()
{
    local TgPlayerController TgPC;
    foreach AllActors(class'TgPlayerController', TgPC)
    {
        if (TgPC.IsLocalPlayerController())
        {
            m_TgPC = TgPC;
            //class'UtilModAccessors'.default.playerController = m_TgPC;

            // Do whatever you want after this
            HookMeUp();
            // ...
            
            m_TgPC.ClientMessage("=======  UTIL MENU  ========", , 15.0);
            m_TgPC.ClientMessage(">> UTIL MENU HAS BEEN LOADED! <<", , 15.0);
            m_TgPC.ClientMessage(">> Thank you for installing, have fun! <<", , 15.0);
            m_TgPC.ClientMessage("=======  UTIL MENU  ========", , 15.0);

            m_TgPC.PlayerInput.SetBind(UtilModCheatManager(m_TgPC.CheatManager).unrollKey, "unrollMenu");
            m_TgPC.PlayerInput.SetBind(UtilModCheatManager(m_TgPC.CheatManager).insertKey, "selectCategory");
            m_TgPC.PlayerInput.SetBind(UtilModCheatManager(m_TgPC.CheatManager).moveUpKey, "prevCategory");
            m_TgPC.PlayerInput.SetBind(UtilModCheatManager(m_TgPC.CheatManager).moveDownKey, "nextCategory");
            m_TgPC.PlayerInput.SetBind(UtilModCheatManager(m_TgPC.CheatManager).moveRightKey, "expandCategory");
            m_TgPC.PlayerInput.SetBind(UtilModCheatManager(m_TgPC.CheatManager).moveLeftKey, "unexpandCategory");
            UtilModCheatManager(m_TgPC.CheatManager).callConsoleCommand("spawnbot viktor 1");
            UtilModCheatManager(m_TgPC.CheatManager).callConsoleCommand("spawnbot kinessa 1");
            UtilModCheatManager(m_TgPC.CheatManager).callConsoleCommand("spawnbot androxus 1");
            UtilModCheatManager(m_TgPC.CheatManager).callConsoleCommand("spawnbot lian 1");
            UtilModCheatManager(m_TgPC.CheatManager).callConsoleCommand("spawnbot lex 1");
            UtilModCheatManager(m_TgPC.CheatManager).callConsoleCommand("spawnbot zhin 1");
            UtilModCheatManager(m_TgPC.CheatManager).callConsoleCommand("spawnbot fernando 1");
            UtilModCheatManager(m_TgPC.CheatManager).callConsoleCommand("spawnbot ruckus 1");
            UtilModCheatManager(m_TgPC.CheatManager).callConsoleCommand("spawnbot cassie 1");

            UtilModCheatManager(m_TgPC.CheatManager).callConsoleCommand("spawnbot viktor 2");
            UtilModCheatManager(m_TgPC.CheatManager).callConsoleCommand("spawnbot kinessa 2");
            UtilModCheatManager(m_TgPC.CheatManager).callConsoleCommand("spawnbot androxus 2");
            UtilModCheatManager(m_TgPC.CheatManager).callConsoleCommand("spawnbot lian 2");
            UtilModCheatManager(m_TgPC.CheatManager).callConsoleCommand("spawnbot lex 2");
            UtilModCheatManager(m_TgPC.CheatManager).callConsoleCommand("spawnbot zhin 2");
            UtilModCheatManager(m_TgPC.CheatManager).callConsoleCommand("spawnbot fernando 2");
            UtilModCheatManager(m_TgPC.CheatManager).callConsoleCommand("spawnbot ruckus 2");
            UtilModCheatManager(m_TgPC.CheatManager).callConsoleCommand("spawnbot cassie 2");
            UtilModCheatManager(m_TgPC.CheatManager).callConsoleCommand("spawnbot ash 2");
            
            //TgPawn(m_TgPC.Pawn).SetProperty(2, 10);
            
            //m_TgPC.C;
            break;
        }
    }
}

function HookMeUp()
{
    m_TgPC.CheatClass = class'UtilModCheatManager';
    
    if (m_TgPC.CheatManager == None)
    {
        m_TgPC.CheatManager = new(m_TgPC) class'UtilModCheatManager';
        if (m_TgPC.CheatManager != None)
        {
            m_TgPC.CheatManager.InitCheatManager();
            `Log("CheatManager successfully created and initialized : " @ m_TgPC.CheatManager.Name @ ":" @ m_TgPC.CheatManager.Outer.Name);
        }
        else
        {
            `Log("Failed to create CheatManager!");
        }
    }

    if(m_TgPC.Pawn != None)
    {
        if(m_TgPC.Pawn.IsA('TgPawn'))
        {
            // TgPawn(m_TgPC.Pawn).GroundSpeed = 10000.0;
            TgPawn(m_TgPC.Pawn).SetTaskForceNumber(1);
            //class'UtilModAccessors'.default.pawn = TgPawn(m_TgPC.Pawn);
            //class'UtilModAccessors'.default.laou = 1;
            // GMC usually, but doesn't work here (yet)
            m_TgPC.s_qwNetAccessFlags.A = 0xFFFFFFFF;
            m_TgPC.s_qwNetAccessFlags.B = 0xFFFFFFFF;
            //TgPawn(m_TgPC.Pawn).SetTaskForceNumber(1);
        }
    }
}


event Tick(float DeltaTime)
{
    super.Tick(DeltaTime);
}

/* streaming level utils */

private final function SetLevelStreamingStatus(Name PackageName, bool bShouldBeLoaded, bool bShouldBeVisible)
{
    local TgPlayerController PC;
    local int i;
    local LevelStreamingKismet lsk;
    local LevelStreaming ls;
    local bool found;
    
    if (PackageName != 'All')
    {
        if (bShouldBeLoaded)
        {
            found = FALSE;
            for (i = 0; i < WorldInfo.StreamingLevels.Length; i++)
            {
                ls = WorldInfo.StreamingLevels[i];
                if (ls.PackageName == PackageName)
                {
                    found = TRUE;
                    break;
                }
            }
            if (!found)
            {
                // Here we need to add a new level streaming kismet for it to be loaded.
                // We also need to un-const the PackageName and WorldInfo.StreamingLevels to be able to compile this script.
                // This is a bit hacky but it works and that's all we need.
                lsk = new(None) Class'LevelStreamingKismet';
                lsk.PackageName = PackageName;
                WorldInfo.StreamingLevels.AddItem(lsk);
            }
        }
        foreach WorldInfo.AllControllers(Class'TgPlayerController', PC)
        {
            //`log("Setting level streaming status for " @ PC.Name @ " for " @ PackageName @ " to " @ bShouldBeLoaded @ " " @ bShouldBeVisible);
            PC.ClientUpdateLevelStreamingStatus(PackageName, bShouldBeLoaded, bShouldBeVisible, TRUE);
        }
    }
    else
    {
        foreach WorldInfo.AllControllers(Class'TgPlayerController', PC)
        {
            for (i = 0; i < WorldInfo.StreamingLevels.Length; i++)
            {
                //`log("Setting level streaming status for " @ PC.Name @ " for " @ WorldInfo.StreamingLevels[i].PackageName @ " to " @ bShouldBeLoaded @ " " @ bShouldBeVisible);
                PC.ClientUpdateLevelStreamingStatus(WorldInfo.StreamingLevels[i].PackageName, bShouldBeLoaded, bShouldBeVisible, TRUE);
            }
        }
    }
}

public function increaseEnergy() {
    if(TgPawn(m_TgPC.Pawn).GetEnergy() < 100) {
        energyLevel += 1;
    } else {
        energyLevel = 0;
    }
    TgPawn(m_TgPC.Pawn).SetProperty(2, TgPawn(m_TgPC.Pawn).GetEnergy() + energyLevel);//1554
    `log(TgPawn(m_TgPC.Pawn).GetPropIndex(1554));
}

public final exec function StreamLevelIn(Name PackageName)
{
    SetLevelStreamingStatus(PackageName, TRUE, TRUE);
}

public final exec function OnlyLoadLevel(Name PackageName)
{
    SetLevelStreamingStatus(PackageName, TRUE, FALSE);
}

public final exec function StreamLevelOut(Name PackageName)
{
    SetLevelStreamingStatus(PackageName, FALSE, FALSE);
}

/* Debug utils */

function DumpPawnComponents(TgPawn TgP)
{
    local int Index;
    local ActorComponent Comp;
    foreach TgP.ComponentList(class'ActorComponent', Comp)
    {
        if (Comp != None)
        {
            `log("Component:" @ Comp.Class @ "->" @ Comp.Name);

            if(Comp.IsA('TgSkeletalMeshComponent'))
            {
                `log("  ->" @ TgSkeletalMeshComponent(Comp).SkeletalMesh.Name);

                if(TgSkeletalMeshComponent(Comp).SkeletalMesh.Name == 'skl_pc_androxus_skin00a')
                {
                    //`log("      -> Setting mesh to: " @ m_smTestMesh.Name);
                    //TgSkeletalMeshComponent(Comp).SetSkeletalMesh(m_smTestMesh);
                }
            }

            if(Comp.IsA('TgCustomCharacterComponent'))
            {
                `log("  ->" @ TgCustomCharacterComponent(Comp).m_SourceMeshList.Length @ " meshes");

                for (Index = 0; Index < TgCustomCharacterComponent(Comp).m_SourceMeshList.Length; Index++)
                {
                    `log("  -> [" $ Index $ "]" @ TgCustomCharacterComponent(Comp).m_SourceMeshList[Index].Name);
                }
            }
        }
    }
}

defaultproperties
{
    tgdemerde=3;
    m_RoundEndAlert=AkEvent'WW_UI_Default.UI_InGame_Alert_FirstBlood_Play'
}

// defaultproperties
// {
//     m_LevelsToStream(0) = 'lobbymapv4_teamlobby'
//     m_LevelsToStream(1) = 'lobbymapv4_p'
// }