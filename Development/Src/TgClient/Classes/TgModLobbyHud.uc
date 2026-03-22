class TgModLobbyHUD extends TgClientHUD
    transient
    native(LobbyUI)
    config(Game)
    hidecategories(Navigation);

    defaultproperties
    {
        m_ScenePreloads(13)=(nDepth=24,nmName="UILogin",sPath="..\\Login\\loginn.swf")
    }