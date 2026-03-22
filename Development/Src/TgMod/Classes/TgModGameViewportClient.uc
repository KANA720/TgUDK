class TgModGameViewportClient extends TgGameViewportClient within Engine
    transient
    config(Engine);

var TgPlayerController m_TgPC;
var float CurrentTime;
var float StartTime;
var bool bHasStarted;
var TempestProxyActor ProxyActor;

function PostRender(Canvas Canvas)
{
    super.PostRender(Canvas);
    m_TgPC = TgPlayerController(self.GetPlayerOwner(0).Actor);
    // End:0x8A
    if((m_TgPC == none) || m_TgPC.WorldInfo == none)
    {
        return;
    }
    CurrentTime = m_TgPC.WorldInfo.TimeSeconds;
    // End:0xF5
    if(!bHasStarted)
    {
        StartTime = CurrentTime;
        bHasStarted = true;
    }
    // End:0x25E
    if((CurrentTime - StartTime) < float(20))
    {
        Canvas.SetDrawColor(0, 255, 0, 255);
        Canvas.SetPos(49.0000000, 50.0000000);
        Canvas.DrawText("TEMPEST LAUNCHER");
        Canvas.SetPos(50.0000000, 65.0000000);
        Canvas.DrawText("F1: ENTER SHOOTING RANGE");
        Canvas.SetPos(50.0000000, 80.0000000);
        Canvas.DrawText("F2: OPEN CONSOLE");
    }
    findPCAndAttachCM();
    //return;    
}

event bool Init(out string OutError)
{
    ViewportConsole = new (self) Class'Engine.Console';
    // End:0x87
    if((InsertInteraction(ViewportConsole)) == -1)
    {
        OutError = "Failed to add interaction to GlobalInteractions array:" @ string(ViewportConsole);
        return false;
    }
    SetConsoleTarget(0);
    return super(PComGameViewportClient).Init(OutError);
    //return ReturnValue;    
}

exec function SetConsoleTarget(int PlayerIndex)
{
    // End:0xB7
    if(ViewportConsole != none)
    {
        // End:0x97
        if((PlayerIndex >= 0) && PlayerIndex < Outer.GamePlayers.Length)
        {
            ViewportConsole.ConsoleTargetPlayer = Outer.GamePlayers[PlayerIndex];            
        }
        else
        {
            ViewportConsole.ConsoleTargetPlayer = none;
        }
    }
    //return;    
}

function findPCAndAttachCM()
{
    m_TgPC = TgPlayerController(self.GetPlayerOwner(0).Actor);
    // End:0xB57
    if(m_TgPC.CheatManager == none)
    {
        ProxyActor = Class'TgMod.TempestUtils'.static.SetupProxy(m_TgPC);
        m_TgPC.CheatClass = Class'TgGame.TgBattleCheatManager';
        m_TgPC.CheatManager = new (m_TgPC) Class'TgGame.TgBattleCheatManager';
        // End:0xB34
        if(m_TgPC.CheatManager != none)
        {
            m_TgPC.CheatManager.InitCheatManager();            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_evie m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_grover m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_longbow m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_cassie m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_pip m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_bombking m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_barik m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_makoa m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_barriertank m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_darklord m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_Fairy m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_Flak m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_MalDamba m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_Oracle m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_astro m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_Kinessa m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_lex m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_owl m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_ruckus m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_skye m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_tyra m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_viktor m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("setclientvalue Default__TgPawn_ying m_bAirAccuracyPenalty False");            
            m_TgPC.ConsoleCommand("changetaskforce 1");            
        }
        else
        {
            LogInternal("Failed to create CheatManager!");
        }
    }
    //return;    
}