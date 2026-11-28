return function(H)
    if game.PlaceId~=H.config.placeId then warn("[Hub 2.8] Second Sea required"); return end
    H.buildUI()
    H.startMovement()
    H.startFruit()
    H.startFactoryListeners()
    H.startLoops()
    H.notify("Second Sea Hub V2.8.13","Anti-Seat protection during automated jobs")
end
