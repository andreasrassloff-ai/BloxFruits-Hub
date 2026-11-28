return function(H)
    if game.PlaceId~=H.config.placeId and game.PlaceId~=H.config.thirdPlaceId then warn("[Hub 2.8] Second or Third Sea required"); return end
    H.buildUI()
    H.startMovement()
    H.startFruit()
    H.startFactoryListeners()
    H.startLoops()
    H.notify("Sea "..H.config.sea.." Hub V2.8.22","Sea detection and Castle Raid")
end
