return function(H)
    H.state.startedAt=os.clock()
    H.buildUI()
    H.connect(H.player.OnTeleport,function(state,placeId)
        warn("[Hub TELEPORT]",tostring(state),"Destination:",placeId,"Current JobId:",game.JobId)
    end)
    print("[Hub 2.8.30] PlaceId:",game.PlaceId,"Sea:",H.config.sea,"Streaming:",H.world.StreamingEnabled,"JobId:",game.JobId)
    if H.config.sea==0 then
        H.status("movement","Unknown PlaceId: "..tostring(game.PlaceId).." | ESP only")
        H.startFruit()
        task.spawn(function()
            while H.state.running do
                local ok,err=pcall(function() H.scan(); H.updateUI() end)
                if not ok then warn("[ESP scan]",err) end
                task.wait(6)
            end
        end)
        return
    end
    H.startMovement()
    H.startFruit()
    H.startFactoryListeners()
    H.startLoops()
    H.notify("Blox Fruits Hub V2.8.30","Gacha purchase confirmation and dialog fixes")
end
