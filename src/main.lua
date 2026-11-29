return function(H)
    H.buildUI()
    if H.config.sea==0 then H.status("movement","Unknown place: automation not started"); return end
    H.startMovement()
    H.startFruit()
    H.startFactoryListeners()
    H.startLoops()
    H.notify("Blox Fruits Hub V2.8.23","Automatic First / Second / Third Sea detection")
end
