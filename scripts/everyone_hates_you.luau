-- EVERYONE HATES YOU - GTA VI 1.0.2.1 (VISE), story mode only
-- The whole city turns against you. Survive as long as you can.
--
-- Start / stop: F9, or L1 + D-pad left (LB + D-pad left)
-- Needs VISE and its bundled scripts/lib folder (ui_kit_input, ui_kit_game,
-- world_helpers). Native signatures and combat attributes: VISE docs/re-deep.

-- Settings: edit and save, VISE reloads the script by itself ------------------
local SETTINGS = {
    language = "en", -- "en" or "fr"
    key = "F9",
    pad = { "LB", "DPAD_LEFT" },
    range = 1000, -- metres; the game itself only creates people in the streets around you
    max = 120, -- people after you at once (lower it if the game gets slow)
    crowd = 3, -- how many more people the game puts in the streets (1 = normal)
    traffic = 2, -- same for cars
    cars = true, -- drivers try to run you over
    carSpeed = 40, -- metres per second (40 = 144 km/h)
    police = true, -- five stars from the first second
    storm = true, -- thunderstorm while it lasts
    levels = { 0, 20, 50, 90 }, -- seconds; only changes what people say
}

local TEXT = {
    fr = {
        start = "Tout le monde a vu ce que tu as fait.",
        stop = "Bon. Ils te pardonnent. Pour l'instant.",
        levels = {
            "Le quartier est au courant.",
            "Quelqu'un a partagé ton adresse.",
            "Même ta mère est en route.",
        },
        taunts = {
            "C'est lui ! Attrapez-le !",
            "Rends-moi mon chargeur !",
            "Tu as mis l'ananas sur la pizza !",
            "On sait que c'est toi qui ronfles !",
            "Il n'a pas rendu son caddie !",
            "Tu as spoilé la fin !",
            "Il a répondu « ok » à mon pavé !",
            "Il se gare sur deux places !",
            "Tu me dois 5 dollars depuis 2013 !",
            "Écrasez-le !",
            "Laissez-m'en un bout !",
        },
        angry = "EN COLÈRE",
        cars = "VOITURES",
        survived = "Tu as tenu",
        record = "RECORD",
        new_record = "NOUVEAU RECORD !",
    },
    en = {
        start = "Everyone saw what you did.",
        stop = "Fine. They forgive you. For now.",
        levels = {
            "The whole block knows.",
            "Someone shared your address.",
            "Even your mom is on her way.",
        },
        taunts = {
            "There! Get them!",
            "Give me back my charger!",
            "You put pineapple on the pizza!",
            "We know you're the one who snores!",
            "They never returned the shopping cart!",
            "You spoiled the ending!",
            "You replied \"k\" to my essay!",
            "They park across two spots!",
            "You've owed me 5 bucks since 2013!",
            "Run them over!",
            "Save some for me!",
        },
        angry = "ANGRY",
        cars = "CARS",
        survived = "You lasted",
        record = "BEST",
        new_record = "NEW RECORD!",
    },
}
local T = TEXT[SETTINGS.language] or TEXT.en

local Input = require("ui_kit_input")
local GameInput = require("ui_kit_game")
local World = require("world_helpers")

-- Natives by hash: some names are missing from the game's table at run time
local HASH: { [string]: string } = {
    ["ENTITY::DOES_ENTITY_EXIST"] = "0xD1F0E9882BD42914",
    ["ENTITY::GET_ENTITY_COORDS"] = "0x6C660BB25792A0F9",
    ["ENTITY::GET_ENTITY_SPEED_VECTOR"] = "0x95BE623A0D24F67E",
    ["ENTITY::IS_ENTITY_DEAD"] = "0x18AFB44582A4E077",
    ["PED::GET_PED_NEARBY_PEDS"] = "0x8173B594DC070A03",
    ["PED::GET_PED_NEARBY_VEHICLES"] = "0x05DEF27D30079634",
    ["PED::GET_VEHICLE_PED_IS_USING"] = "0xE5D157829F6B52FE",
    ["PED::IS_PED_FLEEING"] = "0xC7E07B7D44331FF4",
    ["PED::IS_PED_HUMAN"] = "0x566D8862467FF9E2",
    ["PED::IS_PED_IN_ANY_VEHICLE"] = "0xE2DA35F466854298",
    ["PED::IS_PED_IN_COMBAT"] = "0x9959D871B7A60E03",
    ["PED::IS_PED_IN_MELEE_COMBAT"] = "0xE152AEA6B1DF64D3",
    ["PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS"] = "0x9268240B607556B2",
    ["PED::SET_PED_COMBAT_ABILITY"] = "0xC94D0257389DD3F2",
    ["PED::SET_PED_COMBAT_ATTRIBUTES"] = "0xF86A1FE660886B8C",
    ["PED::SET_PED_DENSITY_MULTIPLIER_THIS_FRAME"] = "0x20E10293D13ADD21",
    ["PED::SET_PED_KEEP_TASK"] = "0xF043FD1068E2C789",
    ["PLAYER::CLEAR_PLAYER_WANTED_LEVEL"] = "0x6D738559B1B46693",
    ["PLAYER::PLAYER_PED_ID"] = "0x6471F11FF69D8A77",
    ["PLAYER::SET_PLAYER_WANTED_LEVEL"] = "0x88C97E5E37D82C5F",
    ["PLAYER::_GET_PARTNER_PED"] = "0xDA47D31E9BE29968",
    ["TASK::CLEAR_PED_TASKS"] = "0xE9500D321E10C3ED",
    ["TASK::CLEAR_PED_TASKS_IMMEDIATELY"] = "0x834CDF67555CB075",
    ["TASK::TASK_COMBAT_PED"] = "0xF8453B7B0E991B7B",
    ["TASK::TASK_VEHICLE_DRIVE_STRAIGHT_TO_POINT"] = "0x69A0F5D6F7600D04",
    ["TASK::TASK_VEHICLE_DRIVE_TO_COORD"] = "0x9A6288581D5D55D0",
    ["TASK::TASK_VEHICLE_DRIVE_WANDER"] = "0x62CC82FFB7FEBD6A",
    ["VEHICLE::GET_PED_IN_VEHICLE_SEAT"] = "0x8F49AC9944BF22DD",
    ["VEHICLE::SET_VEHICLE_DENSITY_MULTIPLIER_THIS_FRAME"] = "0x03D84ECC9F9C8B14",
    ["VEHICLE::_SET_VEHICLE_DENSITY_MULTIPLIER_CAP"] = "0x5500241FDEFFE663",
}

local function native(name: string, sig: string, ...: any): ...any
    return pcall(vise.native.call, HASH[name] or name, sig, ...)
end

local function log(text: string)
    vise.log("[EHY] " .. string.sub(text, 1, 200))
end

-- State -----------------------------------------------------------------------

-- next: when to check on them again; asked: when their neighbours were last listed
-- car: the vehicle they drive at you; stuck: how long that car has not moved
type Hater = {
    next: number, asked: number, onFoot: boolean,
    car: string?, routed: number, stuck: number, x: number, y: number,
}

-- Combat attributes of build 1.0.2.1 (not the GTA V numbers)
local ALWAYS_FIGHT, ALWAYS_FLEE, CAN_CHARGE, FIGHT_ARMED = 7, 8, 16, 23
local NO_FLEE, LEAVE_VEHICLES, INFINITE_CLIPS, VEHICLE_ATTACK = 43, 75, 107, 116

-- Off road when avoiding, oncoming traffic, shortcuts; no stop for lights, cars or people
local DRIVE_FLAGS = 0x80300

local active = false
local elapsed = 0
local level = 1
local sinceScan = 0
local sinceReport = 0
local sinceDrive = 0
local stats = { recruited = 0, fled = 0, lost = 0, rams = 0 }
local nextTaunt = 0
local haters: { [string]: Hater } = {}
local haterCount = 0
local carCount = 0
local me: string? = nil
local record = 0
local banner = ""
local bannerTime = 0
local reported = false

local saved = vise.storage.get("record")
if type(saved) == "number" then record = saved end

local function clock(seconds: number): string
    local s = math.floor(seconds)
    return string.format("%d:%02d", s // 60, s % 60)
end

local function flag(name: string, entity: string): boolean
    local ok, r = native(name, "h->b", entity)
    return ok and r == true
end

local function coords(entity: string): (number?, number, number)
    local ok, x, y, z = native("ENTITY::GET_ENTITY_COORDS", "h,b->v3", entity, true)
    if ok and type(x) == "number" then return x, y, z end
    return nil, 0, 0
end

local function playerPed(): string?
    local ok, ped = native("PLAYER::PLAYER_PED_ID", "->h")
    if ok and vise.native.handle_valid(ped) then return ped end
    return nil
end

-- GET_PED_NEARBY_PEDS / _VEHICLES give the address of a script array: element
-- count at +0x08 (32 at most), then 16-byte handles from +0x28. It must be
-- copied in the same tick. The reach is about 60 m, so scan() also asks around
-- the haters themselves: the anger spreads outwards.
local function readHandles(cell: buffer): { string }
    local out: { string } = {}
    local address = buffer.readu32(cell, 4) * 4294967296 + buffer.readu32(cell, 0)
    if address < 0x10000 then return out end
    local header = vise.memory.read(address, 0x28)
    if not header or buffer.readu32(header, 0x10) ~= 16 then return out end
    local count = math.min(buffer.readu32(header, 0x08), 32)
    if count == 0 then return out end
    local items = vise.memory.read(address + 0x28, count * 16)
    if not items then return out end
    for i = 0, count - 1 do
        local handle = buffer.readstring(items, i * 16, 16)
        if vise.native.handle_valid(handle) then table.insert(out, handle) end
    end
    return out
end

local function nearbyPeds(ped: string): { string }
    local cell = buffer.create(64)
    if not native("PED::GET_PED_NEARBY_PEDS", "h,buf,i32->", ped, cell, -1) then return {} end
    return readHandles(cell)
end

local function driverOf(vehicle: string): string?
    local ok, ped = native("VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32->h", vehicle, -1)
    if ok and vise.native.handle_valid(ped) then return ped end
    return nil
end

local function nearbyDrivers(ped: string): { string }
    local out: { string } = {}
    local cell = buffer.create(64)
    if not native("PED::GET_PED_NEARBY_VEHICLES", "h,buf->", ped, cell) then return out end
    for _, vehicle in readHandles(cell) do
        local driver = driverOf(vehicle)
        if driver then table.insert(out, driver) end
    end
    return out
end

local function vehicleOf(ped: string): string?
    local okIn, inside = native("PED::IS_PED_IN_ANY_VEHICLE", "h,b,b,b->b", ped, false, false, false)
    if not okIn or inside ~= true then return nil end
    local ok, vehicle = native("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", ped, false)
    if ok and vise.native.handle_valid(vehicle) then return vehicle end
    return nil
end

-- Haters ----------------------------------------------------------------------

local function attribute(ped: string, id: number, on: boolean)
    native("PED::SET_PED_COMBAT_ATTRIBUTES", "h,i32,b->", ped, id, on)
end

local function enrage(ped: string)
    native("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", ped, true)
    native("PED::SET_PED_KEEP_TASK", "h,b->", ped, true)
    attribute(ped, ALWAYS_FLEE, false)
    attribute(ped, ALWAYS_FIGHT, true)
    attribute(ped, NO_FLEE, true)
    attribute(ped, FIGHT_ARMED, true)
    attribute(ped, CAN_CHARGE, true)
    attribute(ped, LEAVE_VEHICLES, true)
    attribute(ped, VEHICLE_ATTACK, true)
    attribute(ped, INFINITE_CLIPS, true)
    native("PED::SET_PED_COMBAT_ABILITY", "h,i32->", ped, 2)
end

local function attack(ped: string, target: string): boolean
    local ok, err = native("TASK::TASK_COMBAT_PED", "h,h,u32,i32,i32,i32->", ped, target, 0, 16, 0, 0)
    if not ok and not reported then
        reported = true
        log("combat refused: " .. tostring(err))
    end
    return ok
end

local function calm(ped: string)
    local ok, exists = native("ENTITY::DOES_ENTITY_EXIST", "h->b", ped)
    if not ok or exists ~= true or flag("ENTITY::IS_ENTITY_DEAD", ped) then return end
    attribute(ped, ALWAYS_FIGHT, false)
    attribute(ped, NO_FLEE, false)
    attribute(ped, INFINITE_CLIPS, false)
    native("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS", "h,b->", ped, false)
    native("PED::SET_PED_KEEP_TASK", "h,b->", ped, false)
    local vehicle = vehicleOf(ped)
    if vehicle and driverOf(vehicle) == ped then
        native("TASK::TASK_VEHICLE_DRIVE_WANDER", "h,h,f32,u32,b->", ped, vehicle, 12.0, 0x104083, false)
    else
        native("TASK::CLEAR_PED_TASKS", "h,b,b->", ped, false, false)
    end
end

local function calmEveryone()
    for ped in haters do calm(ped) end
    table.clear(haters)
    haterCount, carCount = 0, 0
end

local function inCombat(ped: string, target: string): boolean
    local ok, r = native("PED::IS_PED_IN_COMBAT", "h,h->b", ped, target)
    return ok and r == true
end

-- On foot: fight. Behind a wheel: drive() takes over.
local function keepAngry(ped: string, hater: Hater, target: string)
    hater.next = elapsed + 1 + math.random() * 0.5
    if hater.car then return end
    local vehicle = vehicleOf(ped)
    if vehicle and SETTINGS.cars and not hater.onFoot and driverOf(vehicle) == ped then
        hater.car, hater.routed, hater.stuck = vehicle, -99, 0
        return
    end
    local fleeing = flag("PED::IS_PED_FLEEING", ped)
    if fleeing then stats.fled += 1 end
    if fleeing or (not inCombat(ped, target) and not flag("PED::IS_PED_IN_MELEE_COMBAT", ped)) then
        if not fleeing then stats.lost += 1 end
        enrage(ped)
        attack(ped, target)
        hater.next += 1.5
    end
end

local function scan(target: string)
    local px, py, pz = coords(target)
    if not px then return end

    -- Check on the haters, and pick the ones whose neighbours to list next
    haterCount, carCount = 0, 0
    local askers: { string } = {}
    for ped, hater in haters do
        if elapsed >= hater.next then
            if not flag("ENTITY::DOES_ENTITY_EXIST", ped) or flag("ENTITY::IS_ENTITY_DEAD", ped) then
                haters[ped] = nil
                continue
            end
            keepAngry(ped, hater, target)
        end
        haterCount += 1
        if hater.car then
            carCount += 1
        end
        if elapsed - hater.asked > 4 then table.insert(askers, ped) end
    end
    table.sort(askers, function(a, b) return haters[a].asked < haters[b].asked end)

    local okPartner, partner = native("PLAYER::_GET_PARTNER_PED", "->h")
    local seen: { [string]: boolean } = { [target] = true }
    if okPartner and vise.native.handle_valid(partner) then seen[partner] = true end
    local recruits = 0

    local function recruit(list: { string })
        for _, ped in list do
            if haterCount >= SETTINGS.max or recruits >= 40 then return end
            if haters[ped] or seen[ped] then continue end
            seen[ped] = true
            if not flag("ENTITY::DOES_ENTITY_EXIST", ped) or flag("ENTITY::IS_ENTITY_DEAD", ped)
                or not flag("PED::IS_PED_HUMAN", ped) then
                continue
            end
            local x, y, z = coords(ped)
            if not x or (x - px) ^ 2 + (y - py) ^ 2 + (z - pz) ^ 2 > SETTINGS.range ^ 2 then continue end
            local hater: Hater = {
                next = 0, asked = -99, onFoot = false,
                car = nil, routed = -99, stuck = 0, x = x, y = y,
            }
            haters[ped] = hater
            haterCount += 1
            recruits += 1
            enrage(ped)
            keepAngry(ped, hater, target)
        end
    end

    recruit(nearbyPeds(target))
    if SETTINGS.cars then recruit(nearbyDrivers(target)) end
    for i = 1, math.min(8, #askers) do
        local from = askers[i]
        haters[from].asked = elapsed
        if flag("ENTITY::DOES_ENTITY_EXIST", from) then
            recruit(nearbyPeds(from))
            if SETTINGS.cars then recruit(nearbyDrivers(from)) end
        end
    end
    stats.recruited += recruits
end

-- Every 0.3 s: far cars take the roads, close ones aim through the player
local function drive(target: string, step: number)
    local px, py, pz = coords(target)
    if not px then return end
    local okSpeed, vx, vy = native("ENTITY::GET_ENTITY_SPEED_VECTOR", "h,b->v3", target, false)
    if not okSpeed or type(vx) ~= "number" then vx, vy = 0, 0 end

    for ped, hater in haters do
        local car = hater.car
        if not car then continue end
        if not flag("ENTITY::DOES_ENTITY_EXIST", ped) or flag("ENTITY::IS_ENTITY_DEAD", ped)
            or not flag("ENTITY::DOES_ENTITY_EXIST", car) or vehicleOf(ped) ~= car then
            hater.car = nil
            hater.next = 0
            continue
        end
        local x, y = coords(car)
        if not x then continue end

        -- Wedged against something: get out and finish on foot
        hater.stuck = if (x - hater.x) ^ 2 + (y - hater.y) ^ 2 < 0.25 then hater.stuck + step else 0
        hater.x, hater.y = x, y
        if hater.stuck > 4 then
            hater.car, hater.onFoot, hater.next = nil, true, 0
            native("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", ped, false, false)
            continue
        end

        local dx, dy = px - x, py - y
        local distance = math.sqrt(dx * dx + dy * dy)
        if distance < 80 then
            -- lead a moving target, and aim 15 m behind it: no braking before the hit
            local lead = math.min(distance / SETTINGS.carSpeed, 1.5)
            dx, dy = dx + vx * lead, dy + vy * lead
            local length = math.max(math.sqrt(dx * dx + dy * dy), 0.1)
            native("TASK::TASK_VEHICLE_DRIVE_STRAIGHT_TO_POINT", "h,h,v3,f32,f32,u32,b->", ped, car,
                x + dx + dx / length * 15, y + dy + dy / length * 15, pz, SETTINGS.carSpeed, 2.0, 0, false)
            hater.routed = -99
            stats.rams += 1
        elseif elapsed - hater.routed > 3 then
            hater.routed = elapsed
            native("TASK::TASK_VEHICLE_DRIVE_TO_COORD", "h,h,v3,f32,i32,u64,i32,f32,f32->", ped, car,
                px, py, pz, SETTINGS.carSpeed, 0, "0x0000000000000000", DRIVE_FLAGS, 5.0, 60.0)
        end
    end
end

-- One line every 5 s in vise.log, to see how it goes
local function report(target: string)
    local px, py = coords(target)
    if not px then return end
    local fighting, farthest = 0, 0
    for ped in haters do
        if inCombat(ped, target) then fighting += 1 end
        local x, y = coords(ped)
        if x then farthest = math.max(farthest, math.sqrt((x - px) ^ 2 + (y - py) ^ 2)) end
    end
    log(string.format("t=%s angry=%d fighting=%d cars=%d farthest=%dm | recruited=%d fled=%d lost=%d rams=%d",
        clock(elapsed), haterCount, fighting, carCount, math.floor(farthest),
        stats.recruited, stats.fled, stats.lost, stats.rams))
end

-- Game flow -------------------------------------------------------------------

local function say(text: string, ms: number)
    pcall(vise.subtitle.show, text, ms)
end

local function restoreWorld(ped: string?)
    calmEveryone()
    native("VEHICLE::_SET_VEHICLE_DENSITY_MULTIPLIER_CAP", "f32->", 1.0)
    if SETTINGS.storm then World.reset_weather() end
    if SETTINGS.police and ped then native("PLAYER::CLEAR_PLAYER_WANTED_LEVEL", "h->", ped) end
end

local function finish(lynched: boolean)
    active = false
    restoreWorld(me)
    if lynched then
        banner = T.survived .. " " .. clock(elapsed)
        if elapsed > record then
            record = elapsed
            vise.storage.set("record", math.floor(record))
            banner ..= "  -  " .. T.new_record
        end
    else
        banner = T.stop
    end
    bannerTime = 8
    log("OFF after " .. clock(elapsed))
end

local function begin()
    me = playerPed()
    if not me or flag("ENTITY::IS_ENTITY_DEAD", me) then return end
    active, elapsed, level, sinceScan, nextTaunt = true, 0, 1, 99, 6
    sinceReport, sinceDrive = 0, 0
    stats = { recruited = 0, fled = 0, lost = 0, rams = 0 }
    native("VEHICLE::_SET_VEHICLE_DENSITY_MULTIPLIER_CAP", "f32->", math.max(1, SETTINGS.traffic))
    if SETTINGS.storm then World.set_weather("thunder", true) end
    if SETTINGS.police then native("PLAYER::SET_PLAYER_WANTED_LEVEL", "h,i32->", me, 5) end
    bannerTime, reported = 0, false
    say(T.start, 4000)
    log("ON")
end

GameInput.install({
    busy = function() return false end,
    hooks = { blur = function() return false end },
})

vise.on_tick(function(dt)
    GameInput.next_tick()
    Input.poll(dt)
    if bannerTime > 0 then bannerTime -= dt end

    if Input.combo("everyone_hates_you", SETTINGS.key, SETTINGS.pad) then
        if active then finish(false) else begin() end
    end
    if not active then return end

    local ped = playerPed()
    if not ped or ped ~= me then -- switched character
        finish(false)
        return
    end
    if flag("ENTITY::IS_ENTITY_DEAD", ped) then
        finish(true)
        return
    end

    elapsed += dt
    local nextLevel = SETTINGS.levels[level + 1]
    if nextLevel and elapsed >= nextLevel then
        level += 1
        say(T.levels[level - 1] or T.start, 4000)
        nextTaunt = elapsed + 7
    elseif elapsed >= nextTaunt then
        nextTaunt = elapsed + math.random(7, 12)
        if haterCount > 0 then say(T.taunts[math.random(#T.taunts)], 3000) end
    end

    sinceScan += dt
    if sinceScan >= 0.5 then
        sinceScan = 0
        scan(ped)
    end
    sinceDrive += dt
    if sinceDrive >= 0.3 then
        drive(ped, sinceDrive)
        sinceDrive = 0
    end
    sinceReport += dt
    if sinceReport >= 5 then
        sinceReport = 0
        report(ped)
    end
    native("PED::SET_PED_DENSITY_MULTIPLIER_THIS_FRAME", "f32->", SETTINGS.crowd)
    native("VEHICLE::SET_VEHICLE_DENSITY_MULTIPLIER_THIS_FRAME", "f32->", SETTINGS.traffic)
end)

vise.on_unload(function(reason)
    if reason ~= "shutdown" and active then restoreWorld(me) end
end)

-- Display ---------------------------------------------------------------------

vise.ui.on_hud(function()
    local width = vise.ui.viewport_size()
    if width <= 0 then width = 1920 end
    if active then
        local x = width / 2 - 150
        vise.ui.draw_rect(x, 24, 300, 62, 0.08, 0.02, 0.02, 0.85, 8)
        vise.ui.draw_rect(x, 24, 300, 4, 0.95, 0.15, 0.15, 1)
        vise.ui.draw_text(x + 16, 36, clock(elapsed), 1, 1, 1, 1)
        vise.ui.draw_text(x + 90, 36, haterCount .. " " .. T.angry, 1, 0.3, 0.3, 1)
        vise.ui.draw_text(x + 16, 60, carCount .. " " .. T.cars .. "   " .. T.record .. " " .. clock(record), 0.8, 0.8, 0.8, 1)
        for i = 1, #SETTINGS.levels do
            local on = i <= level
            vise.ui.draw_rect(x + 200 + (i - 1) * 22, 62, 16, 10, if on then 0.95 else 0.25, 0.15, 0.15, 1, 2)
        end
    elseif bannerTime > 0 then
        local tw = vise.ui.measure_text(banner)
        local w = math.max(tw, 200) + 48
        vise.ui.draw_rect(width / 2 - w / 2, 24, w, 44, 0.08, 0.02, 0.02, 0.9, 8)
        vise.ui.draw_text(width / 2 - tw / 2, 38, banner, 1, 1, 1, 1)
    end
end)

log("Loaded 1.0.0")
