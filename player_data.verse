# -- Fortnite Modules -- #
using { /Fortnite.com/UI }
using { /Fortnite.com/Game }
using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Fortnite.com/FortPlayerUtilities }

# -- Verse Modules -- #
using { /Verse.org/Random }
using { /Verse.org/Colors }
using { /Verse.org/Assets }
using { /Verse.org/Simulation }
using { /Verse.org/Simulation/Tags }
using { /Verse.org/SceneGraph }

# -- Unreal Engine Modules -- #
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }


var PlayerDataMap<public> : weak_map(player, player_data) = map{}


player_data<public> := class<final><persistable>:
    
    Version : int = 0
    Coins : float = 0.0
    Gems : float = 0.0


MakePlayerProfileData<public><constructor>(Src:player_data)<transacts> := player_data:

    Version := Src.Version
    Coins := Src.Coins
    Gems := Src.Gems


SetPlayerData<public>(PlayerRef : player, UpdatedData : player_data)<decides><transacts>:?void=
    var Result : ?void = false

    if(PlayerData := GetPlayerData[PlayerRef]?, FitsInPlayerMap[UpdatedData]):
        if. set PlayerDataMap[PlayerRef] = UpdatedData
        set Result = option. void()

    Result


GetPlayerData<public>(PlayerRef : player)<decides><transacts>:?player_data=
    var ResultData : ?player_data = false

    if(PlayerRef.IsActive[]):
        if(ExistingData := PlayerDataMap[PlayerRef]):
            set ResultData = option. ExistingData

        else if:
            NewData := player_data{}
            set PlayerDataMap[PlayerRef] = NewData

        then. set ResultData = option. NewData

    ResultData


ValidatePlayerData<public>(PlayerRef : player, CurrentVersion : int):void=
    if(PlayerData := GetPlayerData[PlayerRef]?, PlayerData.Version < CurrentVersion):
        NewPlayerData : player_data = player_data{Version := CurrentVersion}
        if. SetPlayerData[PlayerRef, NewPlayerData]
