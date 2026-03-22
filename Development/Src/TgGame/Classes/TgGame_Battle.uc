class TgGame_Battle extends TgGame_Mission
    native(Game)
    config(Game)
    hidecategories(Navigation,Movement,Collision);

event int GetPlayerCount() {}