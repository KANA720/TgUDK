class MyMenuGFx extends GFxMoviePlayer;

function Init(optional LocalPlayer LocalPlayer)
{
    Super.Init(LocalPlayer);

    Advance(0); // Forces flash to start updating
    Start();    // Displays the movie
}

event bool FSCommand(string Command, string Arg)
{
    if (Command == "Click")
    {
        `Log("Button clicked from Scaleform!");
        return true;
    }

    return false;
}
