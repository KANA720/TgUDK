class UtilModHud extends TgHud;

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
    
}

simulated function PostRender()
{
    Super.PostRender();
    `log("this is drawing ig");
    DrawDebugInfo();
    
}

simulated function DrawDebugInfo()
{
    local int i;
    local float YPos;
    
    Canvas.SetDrawColor(255, 255, 255, 255);
    Canvas.SetPos(50, 50);
    Canvas.DrawText("Debug Information:");
    
    YPos = 80;
}