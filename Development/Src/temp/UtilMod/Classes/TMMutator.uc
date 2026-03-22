class TMMutator extends Mutator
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
    // Add the levels to stream here instead of defaultproperties (crash for some reason)
    //Level.PackageName = 'lobbymapv4_teamlobby';
    //m_LevelsToStream.AddItem(Level);

    //Level.PackageName = 'lobbymapv3';
    //m_LevelsToStream.AddItem(Level);

    // Check the levels status every second

    // Call the original PreBeginPlay
    super.PreBeginPlay();
}

// Called when the game starts
event PostBeginPlay()
{
    // Call the original PostBeginPlay
    super.PostBeginPlay();

    // Controllers should be available at this point, if not increase the delay
    Init();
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

            break;
        }
    }
}

public exec function increaseEnergy() {
    energyLevel += 1;
}

// defaultproperties
// {
//     m_LevelsToStream(0) = 'lobbymapv4_teamlobby'
//     m_LevelsToStream(1) = 'lobbymapv4_p'
// }