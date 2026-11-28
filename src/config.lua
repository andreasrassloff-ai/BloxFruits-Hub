return function(H)
    H.config = {
        placeId=4442272183, speed=120, speeds={60,80,120,180,240,320},
        factory=true, collect=true, autoStore=true, dropFull=true, gacha=false, noClip=false, esp=true,
        alerts=true, highValue=true, fullMap=true, weapon="Electric Claw",
        bossRetreatHP=0.40, bossResumeHP=0.95, bossRetreatDistance=180,
        bossHoverHeight=6, bossHoverHeights={4,6,8,14,18}, bossM1Interval=0.20,
        reserve=0, factoryInterval=5400, gachaInterval=7200,
        fruitInterval=(function() local d=os.date("!*t").wday return (d==1 or d==7) and 2700 or 3600 end)(),
        factoryPos=Vector3.new(448.47,199.36,-441.39),
        cafePos=Vector3.new(-385.25,73.05,297.39),
        chestTypes={Diamond={rank=3,cd=720},Gold={rank=2,cd=360},Silver={rank=1,cd=180},Unknown={rank=0,cd=720}},
        fallbackMobs={
            {name="Water Fighter",level=1450,quest="ForgottenQuest",questIndex=2,mob=true,giver=Vector3.new(-3056,240,-10145),spawn=Vector3.new(-3263,299,-10553)},
            {name="Sea Soldier",level=1425,quest="ForgottenQuest",questIndex=1,mob=true,giver=Vector3.new(-3056,240,-10145),spawn=Vector3.new(-3185,59,-9664)},
            {name="Snow Lurker",level=1375,quest="FrostQuest",questIndex=2,mob=true,giver=Vector3.new(5668,28,-6485),spawn=Vector3.new(5628,58,-6618)},
            {name="Arctic Warrior",level=1350,quest="FrostQuest",questIndex=1,mob=true,giver=Vector3.new(5668,28,-6485),spawn=Vector3.new(5935,77,-6473)},
            {name="Ship Officer",level=1325,quest="ShipQuest2",questIndex=2,mob=true,giver=Vector3.new(971,125,33246),spawn=Vector3.new(955,181,33332)},
            {name="Ship Steward",level=1300,quest="ShipQuest2",questIndex=1,mob=true,giver=Vector3.new(971,125,33246),spawn=Vector3.new(944,130,33444)},
            {name="Ship Engineer",level=1275,quest="ShipQuest1",questIndex=2,mob=true,giver=Vector3.new(1040,125,32911),spawn=Vector3.new(886,40,32801)},
            {name="Ship Deckhand",level=1250,quest="ShipQuest1",questIndex=1,mob=true,giver=Vector3.new(1040,125,32911),spawn=Vector3.new(921,126,33088)},
            {name="Lava Pirate",level=1200,quest="FireSideQuest",questIndex=2,mob=true,giver=Vector3.new(-5429,16,-5298),spawn=Vector3.new(-5251,55,-4774)},
            {name="Magma Ninja",level=1175,quest="FireSideQuest",questIndex=1,mob=true,giver=Vector3.new(-5429,16,-5298),spawn=Vector3.new(-5462,130,-5836)},
            {name="Horned Warrior",level=1125,quest="IceSideQuest",questIndex=2,mob=true,giver=Vector3.new(-6062,16,-4902),spawn=Vector3.new(-6293,91,-5503)},
            {name="Lab Subordinate",level=1100,quest="IceSideQuest",questIndex=1,mob=true,giver=Vector3.new(-6062,16,-4902),spawn=Vector3.new(-5721,63,-4785)},
            {name="Winter Warrior",level=1050,quest="SnowMountainQuest",questIndex=2,mob=true,giver=Vector3.new(607,401,-5371),spawn=Vector3.new(1234,457,-5174)},
            {name="Snow Trooper",level=1000,quest="SnowMountainQuest",questIndex=1,mob=true,giver=Vector3.new(607,401,-5371),spawn=Vector3.new(535,433,-5485)},
            {name="Vampire",level=975,quest="ZombieQuest",questIndex=2,mob=true,giver=Vector3.new(-5494,49,-795),spawn=Vector3.new(-5806,17,-1164)},
            {name="Zombie",level=950,quest="ZombieQuest",questIndex=1,mob=true,giver=Vector3.new(-5494,49,-795),spawn=Vector3.new(-5536,101,-836)},
            {name="Marine Captain",level=900,quest="MarineQuest3",questIndex=2,mob=true,giver=Vector3.new(-2441,73,-3218),spawn=Vector3.new(-2335,80,-3246)},
            {name="Marine Lieutenant",level=875,quest="MarineQuest3",questIndex=1,mob=true,giver=Vector3.new(-2441,73,-3218),spawn=Vector3.new(-2489,85,-3152)},
            {name="Factory Staff",level=800,quest="Area2Quest",questIndex=2,mob=true,giver=Vector3.new(636,73,918),spawn=Vector3.new(533,128,356)},
            {name="Swan Pirate",level=775,quest="Area2Quest",questIndex=1,mob=true,giver=Vector3.new(636,73,918),spawn=Vector3.new(1065,138,1324)},
            {name="Mercenary",level=725,quest="Area1Quest",questIndex=2,mob=true,giver=Vector3.new(-428,73,1836),spawn=Vector3.new(-865,122,1453)},
            {name="Raider",level=700,quest="Area1Quest",questIndex=1,mob=true,giver=Vector3.new(-428,73,1836),spawn=Vector3.new(69,94,2430)}
        },
        bosses={
            {name="Tide Keeper",level=1475,quest="ForgottenQuest",giver=Vector3.new(-3056,240,-10145),spawn=Vector3.new(-3711,77,-11469)},
            {name="Awakened Ice Admiral",level=1400,quest="FrostQuest",giver=Vector3.new(5668,28,-6484),spawn=Vector3.new(6473,297,-6944)},
            {name="Smoke Admiral",level=1150,quest="IceSideQuest",giver=Vector3.new(-6229,82,-4853),spawn=Vector3.new(-5078,24,-5352)},
            {name="Orbitus",alias="Fajita",level=925,quest="MarineQuest3",giver=Vector3.new(-2441,73,-3219),spawn=Vector3.new(-2086,73,-4208)},
            {name="Jeremy",level=850,quest="Area2Quest",giver=Vector3.new(635,73,919),spawn=Vector3.new(2316,449,787)},
            {name="Diamond",level=750,quest="Area1Quest",giver=Vector3.new(-427,73,1835),spawn=Vector3.new(-1569,199,-31)}
        }
    }
    H.state={running=true,mode="None",priority="None",epoch=0,history={},connections={},
        fruits={},fruitRetries={},fruitSeen={},chests={},memory={},retries={},markers={},collisions={},
        counts={fruits=0,collected=0,stored=0,dropped=0,chests=0,bosses=0,mobs=0,cores=0,gacha=0},
        factory={active=false,lastTrigger=-1000},
        gacha={nextAttempt=0,busy=false,lastFruit="None"},
        boss={retryAt=0,cooldowns={}},
        route={},routeIndex=1,explored=0,lastExplore=os.clock(),view="Fruits"}
end
