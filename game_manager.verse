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


game_manager := class(creative_device):

    @editable PlayerSpawners : []player_spawner_device = array{}
    @editable Version : int = 0

    OnBegin<override>()<suspends>:void=
        for(PlayerSpawner : PlayerSpawners):
            PlayerSpawner.SpawnedEvent.Subscribe(SpawnedEvent)


    SpawnedEvent(Agent : agent):void=
        if(PlayerRef := player[Agent]). spawn. InitPlayer(PlayerRef)


    InitPlayer(PlayerRef : player)<suspends>:void=
        if(PlayerData := GetPlayerData[PlayerRef]?):
            ValidatePlayerData(PlayerRef, Version)
            
        else:
            NewPlayerData : player_data = player_data{Version := Version}
            if. SetPlayerData[PlayerRef, NewPlayerData]



