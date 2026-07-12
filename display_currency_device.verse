
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }

currency_type := enum{ Coins, Gems }

damageable_prop_inst := class:

    @editable Prop : creative_prop = creative_prop{}
    @editable Manipulator : prop_manipulator_device = prop_manipulator_device{}
    @editable Type : currency_type = currency_type.Coins

    var Device : display_currency_device = display_currency_device{}
    var IsAnimating : logic = false

    Init()<suspends>:void=
        Manipulator.HarvestingEvent.Subscribe(PropHarvested)


    PropHarvested(HarvestingAgent : agent):void=
        Print("Prop Harvested")
            if:
                HarvestingPlayerRef := player[HarvestingAgent]
                ExistingPlayerData := GetPlayerData[HarvestingPlayerRef]?
            then:

                var CoinsToAdd : float = 0.0
                var GemsToAdd : float = 0.0

                # - Handle Type
                case(Type):
                    currency_type.Coins => set CoinsToAdd = 1000.0
                    currency_type.Gems => set GemsToAdd = 1000.0

                UpdatedPlayerData := player_data:
                    Coins := ExistingPlayerData.Coins + CoinsToAdd
                    Gems := ExistingPlayerData.Gems + GemsToAdd
                    MakePlayerProfileData<constructor>(ExistingPlayerData)
                if. SetPlayerData[HarvestingPlayerRef, UpdatedPlayerData]
                Device.UpdatePlayerWidget(HarvestingPlayerRef)

                spawn. PlayAnimation()


    PlayAnimation()<suspends>:void=
        if(not IsAnimating?):
            set IsAnimating = true

            Position := Prop.GetTransform().Translation
            Rotation := Prop.GetTransform().Rotation
            Scale := Prop.GetTransform().Scale

            Prop.MoveTo(transform{Translation := Position, Rotation := Rotation, Scale := Scale * 0.85}, 0.125)
            Prop.MoveTo(transform{Translation := Position, Rotation := Rotation, Scale := Scale}, 0.125)

            set IsAnimating = false


display_currency_device := class(creative_device):

    @editable GameManager : game_manager = game_manager{}
    @editable DamageableProps : []damageable_prop_inst = array{}

    var CurrencyWidgetMap : [player]UI.WBP_Currency_HUD = map{}
    ToMessage<localizes>(String : string) : message = "{String}"

    OnBegin<override>()<suspends>:void=
        for(PlayerSpawner : GameManager.PlayerSpawners):
            PlayerSpawner.SpawnedEvent.Subscribe(SpawnedEvent)
            
        for(PropInst : DamageableProps):
            set PropInst.Device = Self
            PropInst.Init()


    # - When a Player spawns into the game
    SpawnedEvent(SpawningAgent : agent):void=
        if(PlayerRef := player[SpawningAgent]). spawn. InitPlayerWidget(PlayerRef)


    # - Initialize the Player's Currency Widget
    InitPlayerWidget(PlayerRef : player)<suspends>:void=
        Sleep(0.33)

        if(ExistingWidget := CurrencyWidgetMap[PlayerRef]):
            UpdatePlayerWidget(PlayerRef)

        else if(PlayerUI := GetPlayerUI[PlayerRef]):
            NewWidget := UI.WBP_Currency_HUD{}
            if. set CurrencyWidgetMap[PlayerRef] = NewWidget
            PlayerUI.AddWidget(NewWidget)
            UpdatePlayerWidget(PlayerRef)


    # - Update the Player's Currency Widget with latest data
    UpdatePlayerWidget(PlayerRef : player):void=
        if:
            PlayerData := GetPlayerData[PlayerRef]?
            PlayerUI := GetPlayerUI[PlayerRef]
            Widget := CurrencyWidgetMap[PlayerRef]
        then:
            set Widget.Coins = FToNormalMessage(PlayerData.Coins)
            set Widget.Gems = FToNormalMessage(PlayerData.Gems)