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
            {name="Sea Soldier",level=1425,quest="ForgottenQuest",questIndex=1,mob=true,giver=Vector3.new(-3056,240,-10145),spawn=Vector3.new(-3185,59,-9664)}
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
