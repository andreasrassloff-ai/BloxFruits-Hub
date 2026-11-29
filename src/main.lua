return function(H)
    H.state.startedAt=os.clock()
    H.buildUI()
    print("[Hub 2.8.28] PlaceId:",game.PlaceId,"Sea:",H.config.sea,"Streaming:",H.world.StreamingEnabled)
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
    H.notify("Blox Fruits Hub V2.8.28","Long-session UI stability and stop diagnostics")
end
