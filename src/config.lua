return function(H)
    H.config = {
        sea=({[2753915549]=1,[85211729168715]=1,[4442272183]=2,[79091703265657]=2,[7449423635]=3,[100117331123089]=3})[game.PlaceId] or 0, speed=120, speeds={60,80,120,180,240,320},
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
    if H.config.sea==3 then
        local c=H.config
        c.cafePos=Vector3.new(-12471,375,-7552)
        c.factoryPos=Vector3.new(-5036,315,-3179)
        c.factoryInterval=4500
        c.fallbackMobs={
            {name="Skull Slayer",level=2575,quest="TikiQuest3",questIndex=2,mob=true,giver=Vector3.new(-16665,105,1580),spawn=Vector3.new(-16855,122,1478)},
            {name="Serpent Hunter",level=2550,quest="TikiQuest3",questIndex=1,mob=true,giver=Vector3.new(-16665,105,1580),spawn=Vector3.new(-16521,106,1489)},
            {name="Isle Champion",level=2525,quest="TikiQuest2",questIndex=2,mob=true,giver=Vector3.new(-16542,56,1044),spawn=Vector3.new(-16849,22,1041)},
            {name="Sun-kissed Warrior",level=2500,quest="TikiQuest2",questIndex=1,mob=true,giver=Vector3.new(-16542,56,1044),spawn=Vector3.new(-16542,106,1044)},
            {name="Island Boy",level=2475,quest="TikiQuest1",questIndex=2,mob=true,giver=Vector3.new(-16550,56,-180),spawn=Vector3.new(-16912,12,-133)},
            {name="Isle Outlaw",level=2450,quest="TikiQuest1",questIndex=1,mob=true,giver=Vector3.new(-16550,56,-180),spawn=Vector3.new(-16163,12,-96)},
            {name="Snow Demon",level=2425,quest="CandyQuest1",questIndex=2,mob=true,giver=Vector3.new(-1149,14,-14446),spawn=Vector3.new(-916,17,-14639)},
            {name="Candy Pirate",level=2400,quest="CandyQuest1",questIndex=1,mob=true,giver=Vector3.new(-1149,14,-14446),spawn=Vector3.new(-1438,17,-14386)},
            {name="Candy Rebel",level=2375,quest="ChocQuest2",questIndex=2,mob=true,giver=Vector3.new(151,24,-12775),spawn=Vector3.new(48,26,-13029)},
            {name="Sweet Thief",level=2350,quest="ChocQuest2",questIndex=1,mob=true,giver=Vector3.new(151,24,-12775),spawn=Vector3.new(-140,26,-12652)},
            {name="Chocolate Bar Battler",level=2325,quest="ChocQuest1",questIndex=2,mob=true,giver=Vector3.new(232,24,-12200),spawn=Vector3.new(701,26,-12708)},
            {name="Cocoa Warrior",level=2300,quest="ChocQuest1",questIndex=1,mob=true,giver=Vector3.new(232,24,-12200),spawn=Vector3.new(168,26,-12239)},
            {name="Head Baker",level=2275,quest="CakeQuest2",questIndex=2,mob=true,giver=Vector3.new(-1928,38,-12841),spawn=Vector3.new(-2252,52,-13033)},
            {name="Baking Staff",level=2250,quest="CakeQuest2",questIndex=1,mob=true,giver=Vector3.new(-1928,38,-12841),spawn=Vector3.new(-1980,37,-12984)},
            {name="Cake Guard",level=2225,quest="CakeQuest1",questIndex=2,mob=true,giver=Vector3.new(-2022,37,-12031),spawn=Vector3.new(-1418,37,-12256)},
            {name="Cookie Crafter",level=2200,quest="CakeQuest1",questIndex=1,mob=true,giver=Vector3.new(-2022,37,-12031),spawn=Vector3.new(-2322,37,-12217)},
            {name="Ice Cream Commander",level=2150,quest="IceCreamIslandQuest",questIndex=2,mob=true,giver=Vector3.new(-819,65,-10967),spawn=Vector3.new(-790,209,-11010)},
            {name="Ice Cream Chef",level=2125,quest="IceCreamIslandQuest",questIndex=1,mob=true,giver=Vector3.new(-819,65,-10967),spawn=Vector3.new(-790,209,-11010)},
            {name="Peanut President",level=2100,quest="NutsIslandQuest",questIndex=2,mob=true,giver=Vector3.new(-2106,37,-10196),spawn=Vector3.new(-2151,122,-10359)},
            {name="Peanut Scout",level=2075,quest="NutsIslandQuest",questIndex=1,mob=true,giver=Vector3.new(-2106,37,-10196),spawn=Vector3.new(-2151,122,-10359)},
            {name="Posessed Mummy",level=2050,quest="HauntedQuest2",questIndex=2,mob=true,giver=Vector3.new(-9517,178,6078),spawn=Vector3.new(-9546,70,6340)},
            {name="Demonic Soul",level=2025,quest="HauntedQuest2",questIndex=1,mob=true,giver=Vector3.new(-9517,178,6078),spawn=Vector3.new(-9712,205,6193)},
            {name="Living Zombie",level=2000,quest="HauntedQuest1",questIndex=2,mob=true,giver=Vector3.new(-9481,142,5566),spawn=Vector3.new(-10104,239,6180)},
            {name="Reborn Skeleton",level=1975,quest="HauntedQuest1",questIndex=1,mob=true,giver=Vector3.new(-9481,142,5566),spawn=Vector3.new(-8762,183,6168)},
            {name="Musketeer Pirate",level=1925,quest="DeepForestIsland2",questIndex=2,mob=true,giver=Vector3.new(-12682,391,-9902),spawn=Vector3.new(-13292,520,-9905)},
            {name="Jungle Pirate",level=1900,quest="DeepForestIsland2",questIndex=1,mob=true,giver=Vector3.new(-12682,391,-9902),spawn=Vector3.new(-12267,460,-10277)},
            {name="Mythological Pirate",level=1850,quest="DeepForestIsland",questIndex=2,mob=true,giver=Vector3.new(-13233,332,-7626),spawn=Vector3.new(-13509,582,-6985)},
            {name="Forest Pirate",level=1825,quest="DeepForestIsland",questIndex=1,mob=true,giver=Vector3.new(-13233,332,-7626),spawn=Vector3.new(-13489,400,-7770)},
            {name="Fishman Captain",level=1800,quest="DeepForestIsland3",questIndex=2,mob=true,giver=Vector3.new(-10583,332,-8759),spawn=Vector3.new(-10789,427,-9131)},
            {name="Fishman Raider",level=1775,quest="DeepForestIsland3",questIndex=1,mob=true,giver=Vector3.new(-10583,332,-8758),spawn=Vector3.new(-10553,521,-8177)},
            {name="Marine Rear Admiral",level=1725,quest="MarineTreeIsland",questIndex=2,mob=true,giver=Vector3.new(2180,29,-6740),spawn=Vector3.new(3294,385,-7049)},
            {name="Marine Commodore",level=1700,quest="MarineTreeIsland",questIndex=1,mob=true,giver=Vector3.new(2180,29,-6740),spawn=Vector3.new(2198,129,-7110)},
            {name="Venomous Assailant",level=1650,quest="VenomCrewQuest",questIndex=2,mob=true,giver=Vector3.new(5206,1004,748),spawn=Vector3.new(5255,1004,345)},
            {name="Hydra Enforcer",level=1625,quest="VenomCrewQuest",questIndex=1,mob=true,giver=Vector3.new(5206,1004,748),spawn=Vector3.new(4547,1003,334)},
            {name="Dragon Crew Archer",level=1600,quest="DragonCrewQuest",questIndex=2,mob=true,giver=Vector3.new(6750,127,-711),spawn=Vector3.new(6669,481,329)},
            {name="Dragon Crew Warrior",level=1575,quest="DragonCrewQuest",questIndex=1,mob=true,giver=Vector3.new(6750,127,-711),spawn=Vector3.new(6710,52,-1139)},
            {name="Pistol Billionaire",level=1525,quest="PiratePortQuest",questIndex=2,mob=true,giver=Vector3.new(-290,44,5580),spawn=Vector3.new(-237,217,6006)},
            {name="Pirate Millionaire",level=1500,quest="PiratePortQuest",questIndex=1,mob=true,giver=Vector3.new(-290,44,5580),spawn=Vector3.new(-436,190,5551)}
        }
        c.bosses={}
    end
    if H.config.sea==1 then
        local c=H.config
        c.factory=false
        c.cafePos=Vector3.new(-1441,62,4)
        c.fallbackMobs={
            {name="Galley Captain",level=650,quest="FountainQuest",questIndex=2,mob=true,giver=Vector3.new(5258,39,4050),spawn=Vector3.new(5678,93,4967)},
            {name="Galley Pirate",level=625,quest="FountainQuest",questIndex=1,mob=true,giver=Vector3.new(5258,39,4050),spawn=Vector3.new(5557,152,3999)},
            {name="Royal Soldier",level=550,quest="SkyExp2Quest",questIndex=2,mob=true,giver=Vector3.new(-7903,5636,-1411),spawn=Vector3.new(-7760,5680,-1885)},
            {name="Royal Squad",level=525,quest="SkyExp2Quest",questIndex=1,mob=true,giver=Vector3.new(-7903,5636,-1411),spawn=Vector3.new(-7654,5637,-1408)},
            {name="Shanda",level=475,quest="SkyExp1Quest",questIndex=2,mob=true,giver=Vector3.new(-7863,5546,-378),spawn=Vector3.new(-7685,5601,-441)},
            {name="God's Guard",level=450,quest="SkyExp1Quest",questIndex=1,mob=true,giver=Vector3.new(-4722,845,-1954),spawn=Vector3.new(-4628,867,-1931)},
            {name="Fishman Commando",level=400,quest="FishmanQuest",questIndex=2,mob=true,giver=Vector3.new(61123,18,1569),spawn=Vector3.new(61738,64,1434)},
            {name="Fishman Warrior",level=375,quest="FishmanQuest",questIndex=1,mob=true,giver=Vector3.new(61123,18,1569),spawn=Vector3.new(60844,98,1298)},
            {name="Military Spy",level=325,quest="MagmaQuest",questIndex=2,mob=true,giver=Vector3.new(-5316,12,8517),spawn=Vector3.new(-5787,76,8652)},
            {name="Military Soldier",level=300,quest="MagmaQuest",questIndex=1,mob=true,giver=Vector3.new(-5316,12,8517),spawn=Vector3.new(-5369,61,8556)},
            {name="Gladiator",level=275,quest="ColosseumQuest",questIndex=2,mob=true,giver=Vector3.new(-1578,7,-2984),spawn=Vector3.new(-1521,81,-3066)},
            {name="Toga Warrior",level=250,quest="ColosseumQuest",questIndex=1,mob=true,giver=Vector3.new(-1578,7,-2984),spawn=Vector3.new(-1873,49,-2914)},
            {name="Dangerous Prisoner",level=210,quest="PrisonerQuest",questIndex=2,mob=true,giver=Vector3.new(5311,0,475),spawn=Vector3.new(5100,0,1056)},
            {name="Prisoner",level=190,quest="PrisonerQuest",questIndex=1,mob=true,giver=Vector3.new(5311,0,475),spawn=Vector3.new(4937,0,650)},
            {name="Dark Master",level=175,quest="SkyQuest",questIndex=2,mob=true,giver=Vector3.new(-4842,718,-2623),spawn=Vector3.new(-5148,439,-2333)},
            {name="Sky Bandit",level=150,quest="SkyQuest",questIndex=1,mob=true,giver=Vector3.new(-4842,718,-2623),spawn=Vector3.new(-4956,365,-2908)},
            {name="Chief Petty Officer",level=120,quest="MarineQuest2",questIndex=1,mob=true,giver=Vector3.new(-5035,29,4324),spawn=Vector3.new(-4931,66,4122)},
            {name="Snowman",level=100,quest="SnowQuest",questIndex=2,mob=true,giver=Vector3.new(1387,87,-1298),spawn=Vector3.new(1219,138,-1488)},
            {name="Snow Bandit",level=90,quest="SnowQuest",questIndex=1,mob=true,giver=Vector3.new(1387,87,-1298),spawn=Vector3.new(1356,106,-1328)},
            {name="Desert Officer",level=75,quest="DesertQuest",questIndex=2,mob=true,giver=Vector3.new(897,6,4390),spawn=Vector3.new(1547,14,4382)},
            {name="Desert Bandit",level=60,quest="DesertQuest",questIndex=1,mob=true,giver=Vector3.new(897,6,4390),spawn=Vector3.new(985,16,4418)},
            {name="Brute",level=40,quest="BuggyQuest1",questIndex=2,mob=true,giver=Vector3.new(-1140,5,3827),spawn=Vector3.new(-1388,25,4101)},
            {name="Pirate",level=30,quest="BuggyQuest1",questIndex=1,mob=true,giver=Vector3.new(-1140,5,3827),spawn=Vector3.new(-1201,41,3858)},
            {name="Gorilla",level=15,quest="JungleQuest",questIndex=2,mob=true,giver=Vector3.new(-1602,37,153),spawn=Vector3.new(-1143,40,-515)},
            {name="Monkey",level=10,quest="JungleQuest",questIndex=1,mob=true,giver=Vector3.new(-1602,37,153),spawn=Vector3.new(-1448,51,64)},
            {name="Bandit",level=1,quest="BanditQuest1",questIndex=1,mob=true,giver=Vector3.new(1061,16,1548),spawn=Vector3.new(1039,41,1577)}
        }
        c.bosses={}
    elseif H.config.sea==0 then
        H.config.factory=false
        H.config.gacha=false
        H.config.collect=false
        H.config.autoStore=false
        H.config.fallbackMobs={}
        H.config.bosses={}
    end
    H.state={running=true,mode="None",priority="None",epoch=0,history={},connections={},
        fruits={},fruitRetries={},fruitSeen={},chests={},memory={},retries={},markers={},collisions={},
        counts={fruits=0,collected=0,stored=0,dropped=0,chests=0,bosses=0,mobs=0,cores=0,gacha=0},
        factory={active=false,lastTrigger=-1000},
        gacha={nextAttempt=0,busy=false,lastFruit="None"},
        boss={retryAt=0,cooldowns={}},
        route={},routeIndex=1,explored=0,lastExplore=os.clock(),view="Fruits"}
end
