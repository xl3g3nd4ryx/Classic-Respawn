-- Classic Respawn 1.0 for VISE (GTA VI 1.0.2.1, offline story mode).
-- Die: wake up at the nearest hospital. Get arrested: wake up at the nearest
-- police station. Save the file after changing a setting and it reloads.

local SETTINGS = {
    hospital_fee         = 1000,  -- dollars taken from your wallet when you die
    arrest_bribe         = 2500,  -- dollars taken per wanted star when arrested
    keep_other_cash      = true,  -- give back any other wallet cash the game took
    quiet_cash_popups    = true,  -- keep the game's own cash popups away, so only the fee is shown
    hide_game_respawn    = false, -- true: black screen instead of the game's own view before you are moved (about 20 s)
    extra_black          = 0.5,   -- seconds the screen stays black once you are there and the area has loaded. More if you see things pop in
    message_size         = 26,    -- size of the message on the right. 26 is the size of the game's own cash popup
    message_top          = 0.396, -- how far down its first line is: 0 is the top of the screen, 1 the bottom
    message_right        = 0.067, -- space between the text and the right edge, as a part of the screen height
    message_bold         = false, -- true: thicker letters
    preview_message      = false, -- true: keep showing example messages, to try the size and place
    death_lose_weapons   = false,
    arrest_lose_weapons  = true,
    test_spawns          = false, -- true: Page Down starts or stops a test of every place
    setup                = false, -- true: Page Down tours every place, Delete moves one to where you stand
    detailed_log         = false, -- true: write every step to vise.log, to help find a problem
}

local KEY_RECORD = 0x2E -- Delete:    record a place where you stand
local KEY_NEXT   = 0x22 -- Page Down: go to the next place to record

-- Where you wake up, recorded in the game. With "setup" on, standing within 300 m
-- of a place and pressing Delete moves its spot to where you stand.
-- A place without "z" is only a map position. It is not used until you record it, and
-- while there are any, Page Down and Delete work for those places without "setup".
-- Places found with gta6streets.com and GTA VI Landmarks Data (CC BY 4.0, map.gtadb.org).
local PLACES = {
    { kind = "hospital", name = "Ambrosia Hospital", x = -2928.5, y = 4523.4, z = 23.5, h = 6.0 },
    { kind = "hospital", name = "Vice City Hospital", x = -1026.0, y = 895.5, z = 5.73, h = 2.0 },
    { kind = "hospital", name = "Vice Beach Medical Center", x = 1026.7, y = 2076.0, z = 2.9, h = 3.6 },
    { kind = "hospital", name = "Southside Hospital", x = -1718.2, y = -2273.4, z = 5.0, h = 0.8 },
    { kind = "hospital", name = "Key Lento Clinic", x = -2008.8, y = -5199.9, z = 4.6, h = 2.7 }, -- Hamilton Private Health Clinic
    { kind = "hospital", name = "Key Lento Medical Offices", x = -2722.8, y = -6128.3, z = 4.8, h = 2.7 }, -- beside the Fleeca bank
    { kind = "hospital", name = "Capri Medical Center", x = -6844.9, y = -132.1, z = 6.7, h = 5.6 },
    { kind = "hospital", name = "Belville Hospital", x = -1415.5, y = 2866.3, z = 10.9, h = 3.5 }, -- Donald West Medical Center
    { kind = "hospital", name = "Birchers Medical Center", x = -4858.2, y = -3434.9, z = 3.2, h = 4.0 },
    { kind = "hospital", name = "Port Gellhorn Hospital", x = -6376.5, y = 3684.2, z = 11.8, h = 3.3 }, -- Henderson Medical Center
    { kind = "hospital", name = "Dalton Island Medical Center", x = 1693.3, y = -1123.0, z = 7.2, h = 2.9 },
    { kind = "hospital", name = "Kelly County Fire Station 7", x = -6248.3, y = 3058.8, z = 6.2, h = 1.6 },
    { kind = "hospital", name = "Kelly County Fire Station 65", x = -4531.6, y = 215.5, z = 10.3, h = 2.6 }, -- beside the 247 gas station
    { kind = "hospital", name = "Lummox Fire Station", x = -2426.9, y = 7914.5, z = 24.6, h = 2.3 },
    { kind = "hospital", name = "Hamlet Fire Rescue", x = -3214.9, y = -3060.5, z = 7.7, h = 4.6 },
    { kind = "police", name = "Ambrosia Police", x = -2829.8, y = 4279.8, z = 23.7, h = 3.4 },
    { kind = "police", name = "Vice Beach Police", x = 1524.1, y = 407.7, z = 5.0, h = 4.6 },
    { kind = "police", name = "Vice City Police", x = -1248.3, y = -1417.0, z = 5.7, h = 1.6 },
    { kind = "police", name = "Vice-Dale Police (Crosstown)", x = -791.8, y = 805.0, z = 5.6, h = 5.4 },
    { kind = "police", name = "Vice-Dale Police (Penmarch Isle)", x = 1195.1, y = 1687.2, z = 4.0, h = 3.3 },
    { kind = "police", name = "Washington Beach Police", x = 1385.2, y = 2610.4, z = 3.6, h = 1.2 }, -- the second Vice Beach station
    { kind = "police", name = "Key Lento Police", x = -2769.3, y = -6238.5, z = 3.7, h = 3.9 },
    { kind = "police", name = "Watson Bay Police", x = -4980.4, y = -3366.2, z = 4.0, h = 5.3 },
    { kind = "police", name = "Mariana County Sheriff", x = -3984.1, y = -2448.3, z = 26.4, h = 2.7 },
    { kind = "police", name = "Leonida Highway Patrol", x = -2535.5, y = 7932.4, z = 25.1, h = 3.3 },
    { kind = "police", name = "Hamlet Police", x = -2627.5, y = -3532.8, z = 10.3, h = 5.5 },
    { kind = "police", name = "Capri Police", x = -7017.0, y = 198.7, z = 9.3, h = 5.2 },
    { kind = "police", name = "Port Gellhorn Police", x = -6224.4, y = 3120.9, z = 6.2, h = 0.2 },
    { kind = "police", name = "Waning Sands Police", x = 144.1, y = 4117.9, z = 4.7, h = 3.6 },
    { kind = "police", name = "Belville Police", x = -1463.8, y = 2848.0, z = 11.3, h = 4.6 },
    { kind = "police", name = "Port Gellhorn Coast Guard", x = -7537.9, y = 1953.8, z = 2.7, h = 5.8 },
    { kind = "police", name = "Leonida State Prison", x = -4963.4, y = 1737.0, z = 26.3, h = 4.6 },
}

local WALLET      = 0x96F2DE61 -- PATHSET_PLAYER_CURRENCY
-- Names and IDs from the VISE menu's weapon list (MIT, github.com/letilav0/VISE).
-- Binoculars, cameras, sports gear and similar are left out, so you keep them.
local WEAPONS = {
    [0x63701876] = "Duke 1922",
    [0x29EB8AE0] = "Fairview Kalinga .50",
    [0xB46F4EFE] = "Girardi ES18",
    [0x362C337E] = "Girardi ES9",
    [0x5875B5DC] = "Klose K17",
    [0x58A6DAA2] = "Klose K17 MCD",
    [0x9FCAD864] = "Schlamm DRX",
    [0xA0F6D6A7] = "Scorpio Nipper .38",
    [0x7F0243FE] = "Pistol",
    [0x63900E61] = "Duke Mustang .357",
    [0xB0942FB7] = "Hawk & Little .38",
    [0x796A1F2A] = "Hawk & Little Morgan",
    [0xA96D4140] = "Scorpio Akulus",
    [0x40C2BFB8] = "Wortham WCR1",
    [0x78F78BAD] = "AdB PD-90",
    [0x5EA6E528] = "BZI Vatra",
    [0x3B209582] = "Deever Tech DSG",
    [0x42A2194A] = "Schlamm DW-9",
    [0x9B877501] = "Vom Feuer VF5",
    [0xEDDA1BF8] = "Vom Feuer VF5C",
    [0x241C85A2] = "Wortham W-10",
    [0x817F229B] = "Zhang Wu Type 9",
    [0x73C0E6BD] = "Fortune & Son Gorse 425",
    [0xF238661C] = "Fortune & Son Moreland 850",
    [0x2E40179C] = "Girardi AZ1200",
    [0xA4C51AAE] = "Girardi Super400",
    [0x218CBD7D] = "Girardi Verro",
    [0x8A47693C] = "Goodwin Comshot 12",
    [0x62315124] = "Kozlov KVGA-12",
    [0x6EE185AC] = "Mason & Keen Longshot",
    [0xDD26FA33] = "Mason & Keen Shortstraw",
    [0x3A7F4DE1] = "Shrewsbury Drifter",
    [0xF6A49C8C] = "Shrewsbury Hobo",
    [0xE33BF980] = "Shotgun",
    [0xD20C3144] = "AdB FRA",
    [0x298D4E30] = "Duke 556",
    [0x1CDD313E] = "Hillinger Heathen",
    [0x01B42DD9] = "Kozlov Hind",
    [0x5DD5E66D] = "Kozlov KZ-59",
    [0xB371B958] = "Vom Feuer VF-G1",
    [0xE685E32F] = "Hawk & Little Mediator",
    [0xACBF3E81] = "Hillinger M306",
    [0xCF339C0D] = "Hillinger M306 TMR",
    [0x77080F3E] = "Wortham W-14",
    [0x5694B416] = "Wortham W-22",
    [0xA13BCF8E] = "Assault Rifle",
    [0xF6F083A9] = "Fairview FF-50",
    [0x2F824957] = "Fairview FF-SR",
    [0x13A8DC79] = "Fortune & Son Laird 350",
    [0x3DB03763] = "Shrewsbury SM-69",
    [0xC4E9D4ED] = "Shrewsbury SMS-01",
    [0xD1882243] = "AdB M350 Combat MG",
    [0xF2FB85F4] = "Goodwin LMG 6",
    [0x9C7767FE] = "Arras Bullhead",
    [0x7115D13A] = "Deever Tech GLR40",
    [0x1FEF3CBD] = "Hauners H-AT RPG",
    [0x9A605B86] = "Hillinger Boomer",
    [0xCECD88AB] = "Arras Flasher",
    [0xF591E1D5] = "Coil Shocker",
    [0x5DDF8E20] = "Hauners H-AT (Homing)",
    [0x82ACE2D4] = "Flash Grenade",
    [0xC24E18BF] = "Frag Grenade",
    [0x517AB3F0] = "Molotov",
    [0x25EAE03C] = "Sticky Bomb",
    [0xA856495A] = "Aluminum Bat",
    [0x29E48687] = "Baseball Bat",
    [0x304358ED] = "Baton",
    [0xE9578D10] = "Brass Knuckles",
    [0x8D6185FC] = "Bushcraft Knife",
    [0x98E79C22] = "Chef's Knife",
    [0xF59F9D17] = "Claw Hammer",
    [0xD5B28DE0] = "Cleaver",
    [0x92B24A47] = "Club Hammer",
    [0x4969611C] = "Combat Knife",
    [0xD39BACD9] = "Crowbar",
    [0xEC26DA4A] = "Diving Knife",
    [0xBB98E9A9] = "EDC Knife",
    [0x1F1A340C] = "Fillet Knife",
    [0x6B992EEE] = "Hunting Knife",
    [0xED6E6008] = "Machete",
    [0x72E7B75C] = "Mallet",
    [0x2EDAFB4B] = "Pipe",
    [0xDC972F17] = "Pipe Wrench",
    [0x25DCBACC] = "Pool Cue",
    [0xFB1F3128] = "Shovel",
    [0x027DF103] = "Sledgehammer",
    [0x44B3E022] = "Spade",
    [0xA17B7528] = "Survival Knife",
    [0x3DEF9F33] = "Switchblade",
    [0xC64CC482] = "Torque Wrench",
    [0x8A545EC9] = "Vegetable Knife",
    [0x6531E559] = "Wrench",
    [0x3BB4EDF6] = "Claw Hammer (01A)",
    [0x573FE73A] = "Claw Hammer (03A)",
    [0x2ADA4BA0] = "Pipe Wrench (01B)",
    [0x57DF654F] = "Shovel (02A, Variant 1)",
    [0xCD41EFD4] = "Shovel (02A, Variant 2)",
    [0x535741A4] = "Wrench (04B)",
}

local SAMPLE_MS   = 250
local TRY_MS      = 250    -- the game pulls you back for about 2 s, so keep trying
local GIVE_UP_MS  = 40000
local NEAR_M      = 25
local HOLD_MS     = 1000   -- stay frozen at least this long so the ground loads
local HOLD_MIN_MS = 600    -- or this long after a real respawn, where the area is being loaded as well
local HOLD_MAX_MS = 3000   -- and at most this long, where the ground cannot be looked up
local GROUND_MS   = 500    -- the ground must be there this long before you are let go
local GROUND_MAX_MS = 30000 -- and if it never shows, you go back to where the game put you
local DRIFT_M     = 1.5    -- moved this far while held: the game pulled you away
local GUARD_MS    = 15000  -- then watch this long for a fall through the ground
local WARP_MS     = 5000   -- a sudden jump this soon after arriving is the game moving you
local TEST_MS      = 6000   -- a spawn test watches each place this long
local LIFT        = 0.05   -- meters above the recorded standing height, so you do not visibly drop
local RESCUES     = 5      -- how often to put you back after one respawn
local FALL_M      = 4
local RECHECK_MS  = 4000   -- look at the wallet again, in case the game charges late
local BUSTED_MS   = 2000   -- after a death or arrest, set your cash aside this soon, before the game takes it
local HUD_MAX_MS  = 45000  -- a hidden HUD is always back after this long
local DROP_Z      = 120    -- Page Down drops you in from here, unable to be hurt
local RECORD_M    = 300    -- how close to a place you must be to record it

local clock, next_sample, started = 0, 0, false
local was_dead, arrest, death, move, bill, drop, guard, strip = false, nil, nil, nil, nil, nil, nil, nil
local take, hud = nil, nil -- the wallet being watched, and the HUD while it is hidden
local wallet, mission, mission_until = nil, false, 0
local invincible = false -- while Page Down drops you in
local complained, queue = {}, {}

local function log(text) table.insert(queue, "[classic-respawn] " .. text) end
local function flush() -- VISE drops lines past 16 per tick
    for _ = 1, math.min(8, #queue) do vise.log(table.remove(queue, 1)) end
end
local function detail(text) if SETTINGS.detailed_log then log(text) end end
local function call(name, sig, ...)
    local r = table.pack(pcall(vise.native.call, name, sig, ...))
    if r[1] then return true, r[2], r[3], r[4] end
    if not complained[name] then
        complained[name] = true
        log("FAILED " .. name .. ": " .. tostring(r[2]))
    end
    return false
end
-- Messages on screen: the game's hint box, or a HUD toast if that is refused.
local later = {} -- messages waiting for the HUD
local function text_buffer(text) return buffer.fromstring(text:sub(1, 250) .. "\0") end
local function notice(title, text)
    local sent, hint = call("VISE::_SHOW_HINT", "buf,buf,f32,u32,u32,u32,u32->i32",
        text_buffer(title), text_buffer(text), 6.0, 0, 0, 0, 0)
    if sent and hint and hint ~= 0 then return end
    local ok, id, why = pcall(vise.gameui.notice, "toast", title, text, nil, 6)
    if not ok or type(id) ~= "number" then log("MESSAGE refused: " .. tostring(ok and why or id)) end
end
-- The black screen that hides the move to the hospital or station. VISE draws it
-- anew every frame, so it is gone as soon as this script stops, reloads or fails.
local DARK_MAX    = 45  -- seconds, for one respawn in all
local DARK_CLEAR  = 0.4 -- and then take this long to clear
local DARK_STALL  = 5   -- clear if the game has not run this script for so long
local view = { good = nil, next = 0, last = nil } -- what the camera and the game's screen are doing
local screen = { on = false, since = -1000, ended = -1000, clear = nil, beat = 0, last = nil }

screen.able = (vise.time and vise.time.clock and vise.ui and vise.ui.on_hud) and true or false
-- "lines" are for the small text on the right. Without them it is the game's hint box.
local function say(text, title, lines)
    title = title or "Classic Respawn"
    log("NOTE " .. title .. ": " .. text)
    table.insert(later, { title = title, text = text, lines = lines, at = clock })
end

-- The message on the right, made to look like the game's own cash popup: the same color,
-- outline, size and place, measured in a screenshot, and a wallet drawn here. It uses the
-- game's own font, which VISE reads from the running game, or VISE's font without that.
local SMALL_S = 6   -- seconds on screen
local FADE_S  = 0.3
local small = { lines = nil, since = 0, drawn = -1000, font = nil, next = 0, tries = 0 }
local function find_font()
    if small.font or clock < small.next or small.tries >= 60 then return end
    small.next = clock + 1000
    if not (vise.ui.draw_game_atlas and vise.gameui and vise.gameui.game_atlas) then small.tries = 60; return end
    local ok, atlas, why = pcall(vise.gameui.game_atlas)
    if not ok or type(atlas) ~= "table" then
        if why ~= "building" then small.tries += 1; small.next = clock + 11000 end
        return
    end
    local sizes = {}
    for _, f in ipairs(atlas.fonts) do
        if f.face == (SETTINGS.message_bold and "bold" or "plain") and #f.glyphs > 0 then
            local letters = {}
            for i = 1, #f.glyphs, 7 do letters[f.glyphs[i]] = i end
            table.insert(sizes, { f = f, letters = letters, w = atlas.width, h = atlas.height })
        end
    end
    if #sizes == 0 then small.tries = 60; return end
    table.sort(sizes, function(a, b) return a.f.size < b.f.size end)
    small.font = sizes
    detail("FONT of the game ready")
end
-- The game shows these colors about half as bright again, so they are set darker here.
-- On screen they come out as the colors of its popup, measured in screenshots.
local RED = { 1, 0.263, 0.271 }
local AROUND = { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 }, { -0.7, -0.7 }, { 0.7, -0.7 }, { -0.7, 0.7 }, { 0.7, 0.7 } }
-- "y" is the middle of the capitals, "right" the end of the text.
local function plain_line(text, right, y, size, alpha, edge) -- VISE's font
    if not vise.ui.draw_text_px then return false end
    local weight = SETTINGS.message_bold and 2 or 1
    size *= 1.33 -- its letters are smaller for their size
    y -= size * 0.55
    for _, o in ipairs(AROUND) do
        vise.ui.draw_text_px(right + o[1] * edge, y + o[2] * edge, text, size, 0, 0, 0, alpha, weight, 2)
    end
    return vise.ui.draw_text_px(right, y, text, size, RED[1], RED[2], RED[3], alpha, weight, 2) ~= false
end
-- Returns the font that was drawn, or nil if nothing was.
local function draw_line(text, right, y, size, alpha)
    local edge = math.max(1, size * 0.055) -- the black outline
    local t
    for _, one in ipairs(small.font or {}) do -- the smallest that is big enough, so it stays sharp
        t = one
        if one.f.size >= size then break end
    end
    if not t then return plain_line(text, right, y, size, alpha, edge) and "VISE" or nil end
    local f = t.f
    local g, scale = f.glyphs, size / f.size
    local top = y - (f.cap_top + f.cap / 2) * scale
    local placed, x = {}, 0
    for n = 1, #text do
        local code = text:byte(n)
        local i = t.letters[code] or t.letters[63]
        if i then
            if code ~= 32 then table.insert(placed, { i = i, x = x + g[i + 5] * scale }) end
            x += g[i + 6] * scale
        end
    end
    local left = right - x
    local function letters(dx, dy, c)
        for _, l in ipairs(placed) do
            local i = l.i
            local gx, gy, gw, gh = g[i + 1], g[i + 2], g[i + 3], g[i + 4]
            if vise.ui.draw_game_atlas(left + l.x + dx, top + dy, gw * scale, gh * scale,
                gx / t.w, gy / t.h, (gx + gw) / t.w, (gy + gh) / t.h, c[1], c[2], c[3], alpha) == false then return false end
        end
        return true
    end
    -- VISE can know the font and still not draw it, when it read the font before its own
    -- drawing had started.
    for _, o in ipairs(AROUND) do
        if not letters(o[1] * edge, o[2] * edge, { 0, 0, 0 }) then
            return plain_line(text, right, y, size, alpha, edge) and "VISE" or nil
        end
    end
    return letters(0, 0, RED) and "game" or nil
end
-- A wallet in a dark circle. The numbers are parts of the circle's width, from its middle.
local function draw_wallet(x, y, d, alpha)
    local function part(l, t, r, b, round, cr, cg, cb)
        vise.ui.draw_rect(x + l * d, y + t * d, (r - l) * d, (b - t) * d, cr, cg, cb, alpha, round * d)
    end
    part(-0.5, -0.5, 0.5, 0.5, 0.5, 0.092, 0.092, 0.136)
    part(-0.455, -0.455, 0.455, 0.455, 0.455, 0.153, 0.153, 0.153)
    part(-0.27, -0.20, 0.24, 0.19, 0.045, 1, 0.15, 0.186)
    part(-0.21, -0.142, 0.24, -0.118, 0, 0.153, 0.153, 0.153) -- the fold
    part(0.055, -0.065, 0.25, 0.093, 0.07, 0.153, 0.153, 0.153) -- the clasp
    part(0.095, -0.018, 0.155, 0.042, 0.03, 1, 0.15, 0.186)
end
local function draw_small(now) -- every frame
    small.drawn = now
    if not small.lines or now - screen.beat > DARK_STALL then return end
    local age = now - small.since
    if age >= SMALL_S then return end
    local w, h = 0, 0
    if vise.ui.viewport_size then w, h = vise.ui.viewport_size() end
    if w <= 0 or h <= 0 then return end
    local alpha = math.clamp(math.min(age, SMALL_S - age) / FADE_S, 0, 1)
    local size = SETTINGS.message_size * h / 1080
    local right, y = w - h * SETTINGS.message_right, h * SETTINGS.message_top
    for _, line in ipairs(small.lines) do
        local drew = draw_line(line.text, right, y, size, alpha)
        if not drew then small.refused = true; return end
        small.drew = drew
        if line.wallet then draw_wallet(right + size * 1.035, y, size * 1.25, alpha) end
        y += size * 1.56
    end
end
local function can_draw()
    return screen.able and not small.refused and (small.font or vise.ui.draw_text_px) and vise.time.clock() - small.drawn < 1
end
local function dollars(n) -- 10000 is "$10,000"
    local text = string.format("%d", n)
    repeat
        local more
        text, more = text:gsub("^(%d+)(%d%d%d)", "%1,%2")
    until more == 0
    return "$" .. text
end
local function message_lines(place, cost, weapons)
    local lines = {}
    if place then table.insert(lines, { text = place }) end
    if weapons then table.insert(lines, { text = "Weapons confiscated" }) end
    table.insert(lines, { text = cost, wallet = true })
    return lines
end
local sample = 0
local function step_messages()
    if small.lines and small.refused then -- nothing was drawn, so show this one in the hint box
        log("MESSAGE could not be drawn, using the hint box")
        small.lines = nil
        if small.from then notice(small.from.title, small.from.text) end
        return
    end
    if small.lines and small.drew ~= small.told then
        small.told = small.drew
        log("MESSAGE drawn in " .. (small.drew == "game" and "the game's" or "VISE's") .. " font")
    end
    if small.lines and vise.time.clock() - small.since >= SMALL_S then small.lines = nil end
    if hud or screen.on or small.lines then return end
    if #later == 0 then
        if SETTINGS.preview_message and can_draw() then
            sample += 1
            small.lines = sample % 2 == 1 and message_lines("Port Gellhorn Hospital", "Medical fees -$1,000", false)
                or message_lines("Vice-Dale Police (Penmarch Isle)", "Bribe -$5,000", true)
            small.since = vise.time.clock()
        end
        return
    end
    if clock < later[1].at then return end
    local m = table.remove(later, 1)
    if m.lines and can_draw() then
        small.lines, small.since, small.from = m.lines, vise.time.clock(), m
    else
        notice(m.title, m.text)
    end
end

-- The HUD switch. "hud_hidden" is stored so that a reload cannot leave it off.
local HUD_SWITCH = "0xE51744387071BD00" -- HUD::_SET_HUD_ENABLED
local function set_hud(on) return call(HUD_SWITCH, "b->", on) end
local function hide_hud()
    if hud or not SETTINGS.quiet_cash_popups then return end
    vise.storage.set("hud_hidden", true)
    if set_hud(false) then
        hud = { ends = clock + HUD_MAX_MS }
        detail("HUD hidden")
    end
end
local function show_hud()
    hud = nil
    set_hud(true)
    vise.storage.set("hud_hidden", false)
    detail("HUD back")
    for _, m in ipairs(later) do m.at = clock + 1000 end -- let the HUD settle first
end
local function step_hud()
    -- every tick, as the game may switch it back on by itself
    if clock >= hud.ends then show_hud() else set_hud(false) end
end
local function show(p) return string.format("%.1f, %.1f, %.1f", p.x, p.y, p.z) end
local function flat(a, b) return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2) end
local function dist(a, b) return math.sqrt(flat(a, b) ^ 2 + (a.z - b.z) ^ 2) end

local function read()
    local ok, ped = call("PLAYER::PLAYER_PED_ID", "->h")
    if not ok or not ped then return nil end
    local good, valid = pcall(vise.native.handle_valid, ped)
    if not good or not valid then return nil end
    local got, x, y, z = call("ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
    if not got then return nil end
    local _, dead = call("ENTITY::IS_ENTITY_DEAD", "h->b", ped)
    return { ped = ped, p = { x = x, y = y, z = z }, dead = dead }
end

-- "busy" is stored so that a reload halfway cannot leave you frozen.
local function freeze(ped, on)
    if on then vise.storage.set("busy", true) end
    call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ped, on)
    if not on and not invincible then vise.storage.set("busy", false) end
end
local function protect(ped, on)
    invincible = on
    if on then vise.storage.set("busy", true) end
    call("ENTITY::SET_ENTITY_INVINCIBLE", "h,b->", ped, on)
    if not on then vise.storage.set("busy", false) end
end
local function put(ped, x, y, z)
    call("STREAMING::REQUEST_COLLISION_AT_COORD", "v3->", x, y, z)
    return call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->",
        ped, x, y, z, false, false, false, 0.0)
end
local function ground_ready(ped, since)
    if clock - since < HOLD_MS then return false end
    if clock - since >= HOLD_MAX_MS then return true end
    local ok, loaded = call("ENTITY::HAS_COLLISION_LOADED_AROUND_ENTITY", "h->b", ped)
    return not ok or loaded == true
end

-- Is there solid ground under this spot? nil when the game cannot be asked.
local function ground_at(spot)
    local out_z, normal = buffer.create(16), buffer.create(16)
    local ok, hit = call("MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD", "v3,buf,buf->b",
        spot.x, spot.y, spot.z + 1.5, out_z, normal)
    if not ok then return nil end
    local z = buffer.readf32(out_z, 0)
    return hit == true and z > spot.z - 3 and z < spot.z + 1.5
end
-- Keep you still on the spot until the ground is really there. True once let go.
local function new_hold(spot) return { spot = spot, since = clock, next = clock, moved = 0 } end
local SCENE_MS = 2000 -- no ground after this long: also ask the game to load the whole area
local function drop_area()
    if screen.area then call("STREAMING::LOAD_SCENE_STOP", "->") end
    screen.area = nil
end
local function load_area(spot) -- ask the game to load everything around the spot
    drop_area()
    local _, busy = call("STREAMING::IS_LOAD_SCENE_ACTIVE", "->b")
    if busy then call("STREAMING::LOAD_SCENE_STOP", "->") end
    local _, began = call("STREAMING::LOAD_SCENE_START_SPHERE", "v3,f32,i32->b", spot.x, spot.y, spot.z, 60.0, 0)
    screen.area, screen.ready, screen.area_at = began == true, began ~= true and clock or nil, clock
end
local function check_area(give_up)
    if screen.ready then return end
    local _, loaded = call("STREAMING::IS_LOAD_SCENE_LOADED", "->b")
    if loaded or give_up then
        screen.ready = clock
        detail(string.format("AREA %s after %d ms", loaded and "loaded" or "not loaded in full", clock - screen.area_at))
    end
end
local function stop_scene(h)
    if h.scene then call("STREAMING::LOAD_SCENE_STOP", "->"); h.scene = nil end
end
local function step_hold(s, h)
    if clock >= h.next then
        h.next = clock + TRY_MS
        call("STREAMING::REQUEST_COLLISION_AT_COORD", "v3->", h.spot.x, h.spot.y, h.spot.z)
        if dist(s.p, h.spot) > DRIFT_M then
            h.moved += 1
            put(s.ped, h.spot.x, h.spot.y, h.spot.z + LIFT)
        end
        call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", s.ped, true) -- the game may let go of you by itself
        local found = ground_at(h.spot)
        h.blind = found == nil
        h.ground = found and (h.ground or clock) or nil
    end
    local held = clock - h.since
    if not h.ground and not h.blind and not h.asked and held >= SCENE_MS then
        h.asked = true
        local _, busy = call("STREAMING::IS_LOAD_SCENE_ACTIVE", "->b")
        if busy then call("STREAMING::LOAD_SCENE_STOP", "->") end
        local _, began = call("STREAMING::LOAD_SCENE_START_SPHERE", "v3,f32,i32->b", h.spot.x, h.spot.y, h.spot.z, 60.0, 0)
        h.scene = began == true
        if screen.area ~= nil then h.scene, screen.area = nil, began == true end -- stays until the screen clears
        detail(string.format("AREA load %s after %d ms, another was running: %s", began and "started" or "refused", held, tostring(busy)))
    end
    local ready
    if h.blind then ready = ground_ready(s.ped, h.since)
    else ready = h.ground and held >= (h.min or HOLD_MS) and clock - h.ground >= GROUND_MS end
    if not ready and held < GROUND_MAX_MS then return false end
    freeze(s.ped, false)
    stop_scene(h)
    h.took = held
    h.result = h.blind and "unknown" or h.ground and "found" or "never found"
    detail(string.format("HOLD %d ms, ground %s, pulled away %d times", held, h.result, h.moved))
    return true
end

-- These six were recorded about 9 cm too high. Lower the saved spots, once.
local TOO_HIGH = { "Leonida State Prison", "Port Gellhorn Coast Guard", "Hamlet Fire Rescue",
    "Lummox Fire Station", "Kelly County Fire Station 7", "Kelly County Fire Station 65" }
local function lower_spots()
    local n = 0
    for _, name in ipairs(TOO_HIGH) do
        if not vise.storage.get(name .. ".lowered") then
            vise.storage.set(name .. ".lowered", true)
            local z = vise.storage.get(name .. ".z")
            if z then vise.storage.set(name .. ".z", z - 0.09); n += 1 end
        end
    end
    if n > 0 then log(string.format("LOWERED %d saved spots by 0.09 m", n)) end
end
local function recorded(place)
    local get = function(k) return vise.storage.get(place.name .. "." .. k) end
    local x, y, z = get("x"), get("y"), get("z")
    if x and y and z then return { x = x, y = y, z = z, h = get("h") } end
    return place.z and place or nil
end
local function nearest(kind, from)
    local best, spot, best_d = nil, nil, math.huge
    for _, place in ipairs(PLACES) do
        local r = place.kind == kind and recorded(place)
        if r and flat(r, from) < best_d then best, spot, best_d = place, r, flat(r, from) end
    end
    return best, spot
end

-- Money and weapons ---------------------------------------------------------
local function cash(amount)
    local ok, balance = call("VISE::_ADD_CASH", "u32,i64->i64", WALLET, amount)
    return ok and balance and balance >= 0 and balance or nil
end
-- From the death or arrest until the bill is settled, look at the wallet every
-- tick. When the game empties it, put back all but the fee right away.
--
-- The game's popups wait until the HUD is back, so hiding it does not help.
-- Instead the cash is set aside first and the game finds nothing to take.
-- "owed" is stored so that a reload or a crash halfway cannot lose it.
local function set_aside()
    local t = take
    t.tried = true
    local now = cash(0)
    if not now or now == 0 then return end
    vise.storage.set("owed", t.target)
    if cash(-now) == 0 then
        t.held = now
        detail(string.format("CASH set aside %d, %d ms after the %s", now, clock - t.began, t.why))
    else
        vise.storage.set("owed", false)
        log("CASH could not be set aside")
    end
end
local function give_back() -- the whole amount, when no arrest came of it
    if not take or not take.held then return end
    detail(string.format("CASH gave back %d, wallet now %s", take.held, tostring(cash(take.held))))
    take.held = nil
    vise.storage.set("owed", false)
end
local owed_since = nil
local function step_owed() -- left over from before a reload or a crash
    local owed = vise.storage.get("owed")
    if take or bill or death or move or type(owed) ~= "number" then owed_since = nil; return end
    local now = cash(0)
    if not now then return end
    if now > 0 or owed <= 0 then vise.storage.set("owed", false); return end
    owed_since = owed_since or clock
    if clock - owed_since < 5000 then return end
    vise.storage.set("owed", false)
    log(string.format("CASH returned %d from before the reload, wallet now %s", owed, tostring(cash(owed))))
end
-- Stars are remembered for a while, in case the game clears them just before the arrest shows.
local STARS_MS = 10000
local stars, stars_at, arrest_fee = 0, 0, SETTINGS.arrest_bribe
local function read_stars(s)
    local ok, now = call("PLAYER::GET_PLAYER_WANTED_LEVEL", "h->i32", s.ped)
    if ok and now and now > 0 then
        stars, stars_at = now, clock
    elseif clock - stars_at > STARS_MS then
        stars = 0
    end
    return now
end
local function set_arrest_fee(s)
    local now = read_stars(s)
    arrest_fee = SETTINGS.arrest_bribe * math.max(1, stars) -- at least one star's worth
    detail(string.format("STARS at arrest: now=%s used=%d bribe=%d", tostring(now), math.max(1, stars), arrest_fee))
    stars = 0
end
local function watch_wallet(why, before, is_mission)
    give_back()
    take = nil
    if not before or is_mission or not SETTINGS.keep_other_cash then
        if hud then show_hud() end
        return
    end
    local fee = why == "death" and SETTINGS.hospital_fee or arrest_fee
    take = { why = why, began = clock, next = clock, target = math.max(0, before - fee), tries = 0 }
end
local function step_take()
    local t = take
    if t.held then return end
    if SETTINGS.quiet_cash_popups and not t.tried and (t.why == "arrest" and arrest or t.why == "death" and death) and clock - t.began >= BUSTED_MS then
        set_aside()
        return
    end
    if clock < t.next or t.tries >= 5 then return end
    local now = cash(0)
    if not now or now >= t.target then return end
    hide_hud()
    t.tries += 1
    t.next = clock + 1000 -- the game may need a moment to book it
    local after = cash(t.target - now)
    detail(string.format("CASH game took it %d ms after the %s: now=%d target=%d after=%s",
        clock - t.began, t.why, now, t.target, tostring(after)))
end
local function bill_done()
    bill, take = nil, nil
    if hud then hud.ends = math.min(hud.ends, clock) end
end
local function step_bill()
    local b = bill
    if clock < b.next_try or (take and clock < take.next) then return end
    b.next_try = clock + 1000
    b.tries += 1
    local now = cash(0)
    local target = math.max(0, b.before - b.fee)
    if b.booked then -- second look
        if now and now < target and SETTINGS.keep_other_cash then
            detail(string.format("CASH dropped to %d after booking, back to %s", now, tostring(cash(target - now))))
        end
        bill_done()
        return
    end
    if now and now < target and not SETTINGS.keep_other_cash then target = now end
    local after = now and (now == target and now or cash(target - now))
    detail(string.format("CASH before=%d now=%s target=%d after=%s try=%d",
        b.before, tostring(now), target, tostring(after), b.tries))
    if after == target then
        if take then
            if take.held then take.held = nil; vise.storage.set("owed", false) end
            take.next = clock + 1000
        end
        local cost = string.format("%s -%s", b.label, dollars(math.min(b.fee, b.before)))
        local text = cost
        local weapons = false
        if b.label == "Bribe" and strip and strip.had then -- one message for both
            text = "Weapons confiscated. " .. cost
            weapons = true
            strip.told = true
        end
        say(text, b.at, message_lines(b.at, cost, weapons))
        b.booked = true
        b.next_try = clock + RECHECK_MS
    elseif b.tries >= 5 then
        say("Could not update your wallet, so the game's own balance stands")
        bill_done()
    end
end
-- Weapons: first the game's removal by carry class (1 melee and thrown,
-- 2 handguns, 3 long guns), then one by one for anything left, then keep
-- looking for a while in case the game hands some back.
local STRIP_STEP_MS  = 750
local STRIP_WATCH_MS = 15000
local SLOT_NONE      = 0xA1212100 -- SLOTID_NONE
local REASON_DEFAULT = 0xF77DE93D -- REMOVE_REASON_DEFAULT

local function held_weapons(ped)
    local held = {}
    for id, name in pairs(WEAPONS) do
        local _, carried = call("WEAPON::IS_PED_CARRYING_WEAPON", "h,u32->b", ped, id)
        local owned = carried
        if not carried then
            _, owned = call("WEAPON::HAS_PED_GOT_WEAPON", "h,u32,i32,b->b", ped, id, 0, false)
        end
        if owned then table.insert(held, { id = id, name = name, carried = carried == true }) end
    end
    table.sort(held, function(x, y) return x.name < y.name end)
    return held
end
local function list_weapons(held)
    local names = {}
    for i, w in ipairs(held) do
        if i > 8 then table.insert(names, "and " .. (#held - 8) .. " more"); break end
        table.insert(names, w.name .. (w.carried and "" or " (owned, not carried)"))
    end
    return #names > 0 and table.concat(names, ", ") or "none"
end
-- The raw ID of the weapon in hand, in case it is one the list above lacks.
local function in_hand(ped)
    local ok, id = call("WEAPON::GET_SELECTED_PED_WEAPON", "h->u32", ped)
    return ok and string.format("0x%08X", id) or "unknown"
end
local function remove_one(ped, weapon)
    local ok, inventory = call("INVENTORY::_INVENTORY_GET_INVENTORY_ID_FROM_PED", "h->i32", ped)
    if not ok or inventory == 0 or inventory == -1 then return "no inventory" end
    local parent, guid = buffer.create(32), buffer.create(32)
    local _, found = call("INVENTORY::INVENTORY_GET_GUID_FROM_ITEMID", "i32,buf,u32,u32,buf->b",
        inventory, parent, weapon.id, SLOT_NONE, guid)
    local empty = true
    for i = 0, 15 do if buffer.readu8(guid, i) ~= 0 then empty = false end end
    if not found or empty then return "item not found" end
    local sent, result = call("WEAPON::_REMOVE_WEAPON_FROM_PED_BY_GUID", "h,buf,u32->i32", ped, guid, REASON_DEFAULT)
    return sent and "result " .. tostring(result) or "call failed"
end
local function take_weapons(ped, at)
    local held = held_weapons(ped)
    detail("WEAPONS before removal: " .. list_weapons(held) .. " | in hand " .. in_hand(ped))
    strip = { ends = clock + STRIP_WATCH_MS, next = clock, pass = 0, had = #held > 0, at = at, last = list_weapons(held) }
end
local function step_strip(s)
    local t = strip
    if s.dead then strip = nil; return end
    if clock < t.next then return end
    t.next = clock + STRIP_STEP_MS
    local held = held_weapons(s.ped)
    local now = list_weapons(held)
    if now ~= t.last then detail(string.format("WEAPONS after pass %d: %s", t.pass, now)); t.last = now end
    if clock >= t.ends then
        detail(string.format("WEAPONS at the end, %d passes: %s | in hand %s", t.pass, now, in_hand(s.ped)))
        if #held > 0 then say("Could not take: " .. now) elseif t.had and not t.told then say("Weapons confiscated", t.at, { { text = t.at or "Weapons confiscated" }, t.at and { text = "Weapons confiscated" } or nil }) end
        strip = nil
        return
    end
    if #held == 0 then return end
    t.pass += 1
    if t.pass % 2 == 1 then
        for class = 1, 3 do
            call("WEAPON::_REMOVE_ALL_PED_WEAPONS_OF_CATEGORY", "h,i32,u32->", s.ped, class, 0)
        end
    else
        for i = 1, math.min(#held, 6) do
            local result = remove_one(s.ped, held[i])
            if t.pass <= 4 then detail(string.format("WEAPONS removing %s: %s", held[i].name, result)) end
        end
    end
end
local function penalties(s, why, before, at)
    local died = why == "death"
    local fee = died and SETTINGS.hospital_fee or arrest_fee
    if before then
        bill = { before = before, fee = fee, tries = 0, next_try = clock + 1000,
                 label = died and "Medical fees" or "Bribe", at = at }
    else
        log("CASH unknown before the " .. why .. ", so nothing was charged")
    end
    if (died and SETTINGS.death_lose_weapons) or (not died and SETTINGS.arrest_lose_weapons) then
        take_weapons(s.ped, at)
    end
end

-- Respawning ----------------------------------------------------------------
-- Spawn test: the same move, hold and fall guard as a real respawn, for every
-- place, with nothing charged or taken. You cannot be hurt while it runs.
local test = nil
local function test_next(s)
    local t = test
    local place = not t.stop and t.order[t.n + 1]
    local spot = place and recorded(place) or t.home
    if not place then
        place = { name = "where you started" }
        t.going_home = true
    end
    t.jump, t.marked = flat(spot, s.p), false
    move = { why = "test", test = true, place = place, spot = spot, home = s.p, began = clock, next_try = clock, tries = 0 }
end
-- South half and north half by turns, so that every jump is several kilometers.
local function test_order()
    local sorted, order = {}, {}
    for _, place in ipairs(PLACES) do if recorded(place) then table.insert(sorted, place) end end
    table.sort(sorted, function(a, b) return recorded(a).y < recorded(b).y end)
    local half = math.ceil(#sorted / 2)
    for i = 1, half do
        table.insert(order, sorted[i])
        if sorted[i + half] then table.insert(order, sorted[i + half]) end
    end
    return order
end
local function test_end(s, note)
    local t = test
    test = nil
    protect(s.ped, false)
    for _, f in ipairs(t.failed) do log("TEST FAILED " .. f) end
    log(string.format("TEST SUMMARY: %d of %d tested, %d passed, %d failed%s",
        t.n, t.total, t.n - #t.failed, #t.failed, note and ", " .. note or ""))
    say(string.format("%d of %d tested, %d failed%s", t.n, t.total, #t.failed, note and ". " .. note or ""), "Spawn test")
end
local function test_result(s, place, problem, hold, drop)
    local t = test
    if t.going_home then test_end(s, t.stop and "stopped early" or nil); return end
    if t.marked then problem = problem and problem .. ", and you marked it" or "you marked it" end
    t.n += 1
    local line = string.format("%s: %s", place.name, problem or "ok")
    if problem then table.insert(t.failed, line) end
    log(string.format("TEST %d/%d %s %s | jump %.0f m, held %d ms, ground %s, dropped %s", t.n, t.total,
        problem and "FAIL" or "PASS", line, t.jump, hold and hold.took or 0, hold and hold.result or "not reached",
        drop and string.format("%.2f m", drop) or "unknown"))
    say(string.format("%d of %d: %s", t.n, t.total, problem or "ok"), place.name)
    test_next(s)
end
local function test_cancel(s, note) -- at once: the game has taken over
    if move and move.test then
        if move.there then stop_scene(move.there) end
        move = nil
    end
    if guard and guard.test then
        if guard.hold then stop_scene(guard.hold) end
        guard = nil
    end
    freeze(s.ped, false)
    test_end(s, note)
end
local function test_key(s)
    if test then
        test.stop = true
        say("Stopping after this place", "Spawn test")
    elseif mission or stars > 0 or arrest or move or guard or bill or take or strip then
        say(mission and "Not during a mission" or stars > 0 and "Lose your wanted level first"
            or "Wait a few seconds, then try again", "Spawn test")
    else
        local order = test_order()
        test = { home = s.p, order = order, failed = {}, n = 0, total = #order }
        protect(s.ped, true)
        log("TEST started at " .. show(s.p))
        test_next(s)
    end
end

local function start_respawn(s, why, from, before)
    local place, spot = nearest(why == "death" and "hospital" or "police", from)
    log(string.format("%s at %s, going to %s, %.0f m away", why, show(from), place.name, flat(from, spot)))
    move = { why = why, place = place, spot = spot, before = before, home = s.p, began = clock, next_try = clock, tries = 0,
        waiting = screen.able }
end
-- The game plays a scene at its own spot after it revives you: a look at the place,
-- a fade to black, then you waking up there. It holds the camera and the map loading
-- until that is over, so let it finish, fully loaded, and move you in the black after it.
local WAKE_MAX_MS = 16000 -- but move you anyway after this long
local WAKE_GAP_MS = 300   -- let the game finish placing you first
local MOVE_INPUT = vise.joaat and vise.joaat("INPUT_MOVE_UD")
local function push_stick() -- the same as you pushing the stick, which ends the waking up
    if MOVE_INPUT then call("PAD::SET_CONTROL_VALUE_NEXT_FRAME", "i32,u32,f32->b", 0, MOVE_INPUT, -1.0) end
end
local function step_wake(s)
    local m = move
    m.home = s.p
    local waited = clock - m.began
    if view.shown then m.saw = true end
    local yours = view.shown and view.play and view.gap and view.gap < 8
    m.yours = yours and (m.yours or clock) or nil
    -- Now and then it skips the scene and wakes you right away. The screen then comes back
    -- from black on your normal camera, where the scene has one of its own.
    if view.black then m.dark = true elseif not view.play then m.scene = true end
    local skipped = m.dark and not m.scene and not view.black and view.play and view.gap and view.gap < 8
    m.skipped = skipped and (m.skipped or clock) or nil
    if not m.over then
        local why = m.saw and view.black and "its scene ended"
            or m.skipped and clock - m.skipped >= 80 and "it skipped its scene"
            or m.yours and clock - m.yours >= 1000 and "you have control"
            or waited >= WAKE_MAX_MS and "waited long enough"
        if not why then return end
        m.over = clock
        log(string.format("WAKE %d ms after you were revived: %s", waited, why))
    end
    if clock - m.over < WAKE_GAP_MS then return end
    call("TASK::CLEAR_PED_TASKS_IMMEDIATELY", "h,b,b->", s.ped, false, false)
    m.waiting, m.began, m.next_try = false, clock, clock
end
-- The ground never showed: go back to where the game had put you, rather than
-- be dropped into nothing. Returns the new spot, or nil if that was it already.
local function fall_back(s, hold, spot, home)
    if hold.result ~= "never found" or spot == home then return nil end
    log("NO GROUND at the place, going back to " .. show(home))
    put(s.ped, home.x, home.y, home.z + LIFT)
    freeze(s.ped, true)
    return home
end
local function step_move(s)
    local m = move
    if s.dead then
        if m.frozen then freeze(s.ped, false) end
        if m.there then stop_scene(m.there) end
        log("Died while being moved"); move = nil
        return
    end
    if m.waiting then step_wake(s); return end
    if m.tries > 0 and dist(s.p, m.spot) < NEAR_M then
        if not m.there then
            m.there = new_hold(m.spot)
            if not m.test and screen.able then
                m.there.min = HOLD_MIN_MS
                load_area(m.spot)
            end
            if not m.frozen then freeze(s.ped, true); m.frozen = true end
            if m.spot.h then call("ENTITY::SET_ENTITY_HEADING", "h,f32->", s.ped, m.spot.h) end
        elseif not step_hold(s, m.there) then
            if screen.area ~= nil then check_area(false) end
            if not m.test and view.gap and view.gap > NEAR_M then push_stick() end -- you are held still
        else
            local home = fall_back(s, m.there, m.spot, m.home)
            if home then
                if m.test then move = nil; test_result(s, m.place, "no ground found", m.there); return end
                say(m.place.name .. " did not load, so you stay here")
                m.spot, m.there = home, new_hold(home)
                if screen.able then load_area(home) end
                return
            end
            log(string.format("ARRIVED at %s after %d tries, %d ms", m.place.name, m.tries, clock - m.began))
            move = nil
            guard = { spot = m.spot, began = clock, ends = clock + GUARD_MS, last = m.spot, home = m.home, rescues = 0 }
            if m.test then
                guard.test, guard.place, guard.first = true, m.place, m.there
                guard.ends = clock + (test.going_home and 1000 or TEST_MS)
                return
            end
            penalties(s, m.why, m.before, m.place.name)
        end
        return
    end
    if m.there then stop_scene(m.there); m.there = nil end
    if m.why ~= "test" then m.home = s.p end -- where the game wants you
    if m.frozen then freeze(s.ped, false); m.frozen = false end
    if clock - m.began > GIVE_UP_MS then
        move = nil
        if m.test then test_result(s, m.place, "could not be moved there"); return end
        say("Could not move you to " .. m.place.name)
        penalties(s, m.why, m.before)
    elseif clock >= m.next_try then
        m.tries += 1
        m.next_try = clock + TRY_MS
        put(s.ped, m.spot.x, m.spot.y, m.spot.z + LIFT)
    end
end

-- After you are let go: if you fall through the ground, or the game moves you
-- away again, put you back and hold you until the ground is there.
local function step_guard(s)
    local g = guard
    if s.dead then
        if g.hold then freeze(s.ped, false); stop_scene(g.hold) end
        guard = nil
        detail("GUARD ended: died")
        return
    end
    if g.hold then
        if step_hold(s, g.hold) then
            local home = fall_back(s, g.hold, g.spot, g.home)
            if home then
                g.problem = "no ground found"
                g.spot, g.hold = home, new_hold(home)
                return
            end
            g.hold = nil
            g.last = g.spot
            g.ends = clock + (g.test and TEST_MS or GUARD_MS)
        end
        return
    end
    local fell = s.p.z < g.spot.z - FALL_M and flat(s.p, g.spot) <= NEAR_M
    local warped = flat(s.p, g.last) > NEAR_M and clock - g.began < WARP_MS
    g.last = s.p
    if not g.drop and clock - g.began < 5000 and flat(s.p, g.spot) < 1 then -- how far you drop once let go
        g.from = g.from or s.p.z
        g.low = math.min(g.low or s.p.z, s.p.z)
    elseif not g.drop and g.from then
        g.drop = g.from - g.low
        detail(string.format("DROP %.2f m after letting go, now %+.2f m from the recorded height", g.drop, s.p.z - g.spot.z))
    end
    if (fell or warped) and g.rescues < RESCUES then
        g.rescues += 1
        g.problem = fell and "fell through the ground" or "moved away by the game"
        log(string.format("%s %d ms after arriving, now at %s, putting you back",
            fell and "FELL through the ground" or "MOVED by the game", clock - g.began, show(s.p)))
        put(s.ped, g.spot.x, g.spot.y, g.spot.z + LIFT)
        freeze(s.ped, true)
        g.hold = new_hold(g.spot)
    elseif clock > g.ends or flat(s.p, g.spot) > NEAR_M then
        detail(string.format("GUARD ended: %s, at %s", clock > g.ends and "time up" or "you left the spot", show(s.p)))
        guard = nil
        if g.test then
            local off = s.p.z - g.spot.z
            local problem = g.problem
                or g.first.result == "never found" and "no ground found"
                or flat(s.p, g.spot) > NEAR_M and "you left the spot too early"
                or math.abs(off) > 1.5 and string.format("ended %.1f m %s the spot", math.abs(off), off < 0 and "below" or "above")
            test_result(s, g.place, problem or nil, g.first, g.drop)
        end
    end
end

local function watch(s)
    if test and (s.dead or mission) then test_cancel(s, s.dead and "you died" or "a mission started") end
    if s.dead == true and not was_dead then
        death = { p = s.p, before = wallet, mission = mission or clock < mission_until }
        arrest = nil
        watch_wallet("death", wallet, death.mission)
        log(string.format("DEATH at %s, wallet=%s, mission=%s", show(s.p), tostring(wallet), tostring(death.mission)))
    elseif death and s.dead == false then
        local d = death
        death = nil
        if d.mission then log("Mission, so left to the game") else start_respawn(s, "death", d.p, d.before) end
    end
    if s.dead ~= nil then was_dead = s.dead end
    if s.dead or move then return end

    local _, held = call("PLAYER::IS_PLAYER_BEING_ARRESTED", "h,b->b", s.ped, true)
    if held and not arrest then
        if test then test_cancel(s, "you were arrested") end
        arrest = { p = s.p, before = wallet, mission = mission or clock < mission_until }
        set_arrest_fee(s)
        watch_wallet("arrest", wallet, arrest.mission)
        log(string.format("ARREST at %s, wallet=%s, mission=%s", show(s.p), tostring(wallet), tostring(arrest.mission)))
        detail("WEAPONS at arrest: " .. list_weapons(held_weapons(s.ped)) .. " | in hand " .. in_hand(s.ped))
    elseif arrest and not held then
        local a = arrest
        a.free = a.free or clock
        if dist(a.p, s.p) > NEAR_M then -- the game has released you somewhere else
            arrest = nil
            if a.mission then log("Mission, so left to the game") else start_respawn(s, "arrest", a.p, a.before) end
        elseif clock - a.free > 10000 then
            give_back()
            arrest, take = nil, nil
            if hud then show_hud() end
            log("Arrest ended without a release")
        end
    end
    if not arrest then read_stars(s) end
    if arrest or move or bill then return end

    local ok, active = call("VISE::_IS_MISSION_ACTIVE", "->b")
    mission = not ok or active == true -- if this cannot be read, leave respawns alone
    if mission then mission_until = clock + 5000 end
    wallet = cash(0) or wallet
end

-- After a real respawn the game goes on loading the map around its own spot, so
-- point the loading at ours until you are there and the picture is back.
local focus = { on = false, next = 0 }
local function step_focus()
    local spot = move and not move.test and not move.waiting and move.spot
        or guard and not guard.test and (guard.hold or screen.on) and guard.spot or nil
    if spot then
        if clock < focus.next then return end
        focus.next = clock + TRY_MS
        if not focus.on then
            focus.on = true
            vise.storage.set("focus_set", true)
        end
        call("STREAMING::SET_FOCUS_POS_AND_VEL", "v3,v3->", spot.x, spot.y, spot.z, 0.0, 0.0, 0.0)
    elseif focus.on then
        focus.on, focus.next = false, 0
        call("STREAMING::CLEAR_FOCUS", "->")
        vise.storage.set("focus_set", false)
    end
end

-- Where the camera really is, and what the game is doing with the screen.
local VIEW_M      = 60   -- a camera farther from you than this is showing some other place
local VIEW_S      = 0.3  -- it must be with you this long before the screen clears
local VIEW_WAIT   = 10   -- but wait no longer than this after you arrive
local function step_view(s)
    local now = vise.time.clock()
    local ok, x, y, z = call("CAMERA::GET_FINAL_RENDERED_CAM_COORD", "->v3")
    local far = ok and x and dist({ x = x, y = y, z = z }, s.p) or 0
    local got, shown = call("CAMERA::IS_SCREEN_FADED_IN", "->b")
    view.far, view.gap, view.shown = far > VIEW_M, ok and x and far or nil, got and shown == true
    view.from = view.from or now
    if view.far or screen.cam or (got and shown == false) then view.good = nil else view.good = view.good or now end
    local _, dark = call("CAMERA::IS_SCREEN_FADED_OUT", "->b")
    local _, play = call("CAMERA::IS_GAMEPLAY_CAM_RENDERING", "->b")
    view.black, view.play = dark == true, play == true
    local _, set = call("STREAMING::_IS_FOCUS_SET", "->b")
    local _, loading = call("STREAMING::IS_LOAD_SCENE_ACTIVE", "->b")
    local _, switching = call("STREAMING::IS_PLAYER_SWITCH_IN_PROGRESS", "->b")
    local state = string.format("%s, %s, game screen %s, focus %s, area load %s, switch %s",
        view.far and "camera AWAY" or "camera with you",
        screen.cam and "mod's camera" or play and "normal camera" or "scene camera", dark and "black" or shown and "clear" or "fading",
        set and "set" or "free", loading and "on" or "off", switching and "on" or "off")
    if state ~= view.last or now >= view.next then
        view.last, view.next = state, now + 2
        detail(string.format("VIEW %.1f s: %s | camera %s, %.0f m from you | you %s",
            now - view.from, state, ok and x and show({ x = x, y = y, z = z }) or "unknown", far, show(s.p)))
    end
end

-- Once you are there and while it is still black: have the area loaded, and get the
-- camera to you. If the game's scene will not let go of it, a camera of our own next to
-- you takes over for a moment, so the scenery loads here, and then hands back to yours.
local AREA_S   = 5  -- wait at most this long for the area
local CAM_S    = 3  -- keep our own camera this long
local function drop_cam()
    if not screen.cam then return end
    local id = screen.cam
    screen.cam = nil
    call("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", false, false, 0, true, false, 0)
    call("CAMERA::SET_CAM_ACTIVE", "i32,b->", id, false)
    call("CAMERA::DESTROY_CAM", "i32,b->", id, false)
    log("CAMERA handed back")
end
local function step_arrival(s, waited, now)
    local spot = guard.spot
    if screen.area == nil then load_area(spot) end
    check_area(waited >= AREA_S)
    if screen.cam then
        if now - screen.cam_at >= CAM_S then drop_cam() end
    elseif view.far and waited >= 1 and not screen.cut then
        screen.cut = true
        log("CAMERA still away, ending the game's scene camera")
        call("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", false, false, 0, true, false, 0)
    elseif view.far and waited >= 2 and not screen.cam_at then
        local h = spot.h or 0
        local ok, id = call("CAMERA::CREATE_CAMERA_WITH_PARAMS", "u32,v3,v3,f32,b,i32->i32",
            vise.joaat("DEFAULT_SCRIPTED_CAMERA"), spot.x + math.sin(h) * 4, spot.y - math.cos(h) * 4, spot.z + 1.2,
            -0.1, 0.0, h, 55.0, true, 2)
        screen.cam_at = now
        if ok and id and id ~= 0 then
            screen.cam = id
            call("CAMERA::SET_CAM_ACTIVE", "i32,b->", id, true)
            call("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", true, false, 0, true, false, 0)
        end
        log("CAMERA of our own " .. (screen.cam and "on" or "refused"))
    end
end

-- Goes black when you are about to be moved and clears once you, the camera and the
-- area are there. With "hide_game_respawn" it is black from the game's own fade-out on.
local function step_screen(s)
    local now = vise.time.clock()
    local last = screen.last
    screen.last = s.p
    local p = death or arrest
    local want = (move and not move.test and (not move.waiting or move.over)) or (guard and not guard.test and guard.hold)
    local watching = screen.on or (p and not p.mission) or (move and not move.test) or (guard and not guard.test)
    if watching then step_view(s) else view = { next = 0 } end
    if SETTINGS.hide_game_respawn and move and move.waiting then want = true end
    if SETTINGS.hide_game_respawn and p and not p.mission then
        if not p.dark then
            local _, faded = call("CAMERA::IS_SCREEN_FADED_OUT", "->b")
            p.dark = faded == true and "the game faded out"
                or last and flat(s.p, last) > NEAR_M and "the game moved you"
                or p == death and s.dead == false and "you were revived" or nil
            if p.dark then detail("HIDING the game's own view, as " .. p.dark) end
        end
        want = want or p.dark
    end
    if want then
        if not screen.wanted and now - screen.ended > 20 then screen.since = now end
        screen.wanted = true
        if now - screen.since < DARK_MAX then
            if not screen.on then detail("SCREEN black") end
            drop_cam()
            screen.on, screen.clear, screen.left, screen.cut, screen.cam_at = true, nil, nil, nil, nil
            return
        end
    end
    if not want then screen.wanted = false end
    if not screen.on then
        if not move then drop_area() end
        return
    end
    if now - screen.since >= DARK_MAX then
        screen.clear = math.min(screen.clear or now, now)
    elseif not screen.clear then
        screen.left = screen.left or now
        local waited = now - screen.left
        if guard and not s.dead and waited < VIEW_WAIT then step_arrival(s, waited, now) end
        if s.dead or not guard or waited >= VIEW_WAIT
            or screen.ready and clock - screen.ready >= SETTINGS.extra_black * 1000 and waited >= SETTINGS.extra_black and view.good and now - view.good >= VIEW_S then
            screen.clear = now
        end
    end
    if screen.clear then drop_cam() end
    if screen.clear and now >= screen.clear + DARK_CLEAR then
        drop_area()
        screen.on, screen.clear, screen.ended = false, nil, now
        detail(string.format("SCREEN clear, %.1f s after going black", now - screen.since))
        for _, m in ipairs(later) do m.at = math.max(m.at, clock + 300) end
    end
end
if screen.able then
    vise.ui.on_hud(function() -- drawing only, as the game cannot be called from here
        local now = vise.time.clock()
        draw_small(now)
        if not screen.on then return end
        if now - screen.beat > DARK_STALL or now - screen.since > DARK_MAX + DARK_CLEAR then return end
        local alpha = screen.clear and 1 - (now - screen.clear) / DARK_CLEAR or 1
        if alpha <= 0 then return end
        local w, h = 0, 0
        if vise.ui.viewport_size then w, h = vise.ui.viewport_size() end
        if w <= 0 or h <= 0 then w, h = 8000, 5000 end
        vise.ui.draw_rect(0, 0, w, h, 0, 0, 0, math.min(1, alpha), 0)
    end)
end

-- Setup ---------------------------------------------------------------------
local function left_to_record()
    local n = 0
    for _, place in ipairs(PLACES) do if not recorded(place) then n += 1 end end
    return n
end
local toured = 0
local aim = nil -- the place Page Down took you to, as some stand side by side
local function next_place(s)
    for _ = 1, #PLACES do
        toured = toured % #PLACES + 1
        local place = PLACES[toured]
        local spot = recorded(place)
        if SETTINGS.setup or not spot then
            aim = place
            drop = { since = clock }
            if spot then
                put(s.ped, spot.x, spot.y, spot.z + 0.5)
                if spot.h then call("ENTITY::SET_ENTITY_HEADING", "h,f32->", s.ped, spot.h) end
                say("Delete moves the spot to where you stand", place.name)
            else
                protect(s.ped, true)
                put(s.ped, place.x, place.y, DROP_Z)
                say("Walk to the entrance, face the way you want to wake up, then press Delete", place.name)
            end
            freeze(s.ped, true)
            return
        end
    end
    say("Every place is recorded")
end
local function record(s)
    local best, best_d = nil, math.huge
    for _, place in ipairs(PLACES) do
        local d = flat(place, s.p)
        if d < (place.reach or RECORD_M) and (SETTINGS.setup or not place.z) then
            if place == aim then best = place; break end
            if d < best_d then best, best_d = place, d end
        end
    end
    if not best then say("No place to record close by"); return end
    aim = nil
    local ok, h = call("ENTITY::GET_ENTITY_HEADING", "h->f32", s.ped)
    for k, v in pairs({ x = s.p.x, y = s.p.y, z = s.p.z, h = ok and h or 0 }) do
        vise.storage.set(best.name .. "." .. k, v)
    end
    if invincible then protect(s.ped, false) end
    log(string.format("SPOT %s | %s | %.1f", best.name, show(s.p), ok and h or 0))
    say(string.format("Recorded, %d to go", left_to_record()), best.name)
end
local keys_on = SETTINGS.setup

local function step(dt)
    clock += dt * 1000
    flush()
    if not vise.native.available() then return end
    if hud then step_hud() end
    if take then step_take() end
    if screen.able then find_font() end
    step_messages()
    local s = read()
    if not s then return end
    if not started then
        started = true
        lower_spots()
        if vise.storage.get("hud_hidden") then show_hud() end
        if vise.storage.get("focus_set") then call("STREAMING::CLEAR_FOCUS", "->"); vise.storage.set("focus_set", false) end
        if vise.storage.get("busy") then protect(s.ped, false); freeze(s.ped, false) end
        local left = left_to_record()
        log(string.format("Classic Respawn 1.0 loaded, %d places", #PLACES)) -- in vise.log only
        if left > 0 then say(left .. " places to record") end
        keys_on = keys_on or left > 0
        for _, place in ipairs(PLACES) do
            local r = (SETTINGS.setup or not place.z) and recorded(place)
            if r then detail(string.format("SPOT %s | %s | %.1f", place.name, show(r), r.h or 0)) end
        end
    end
    if drop and ground_ready(s.ped, drop.since) then freeze(s.ped, false); drop = nil end
    if move then step_move(s) end
    if guard then step_guard(s) end
    if bill then step_bill() end
    if strip then step_strip(s) end
    if clock >= next_sample then
        next_sample = clock + SAMPLE_MS
        step_owed()
        watch(s)
    end
    step_focus()
    if screen.able then step_screen(s) end
    if SETTINGS.test_spawns and not SETTINGS.setup and not s.dead then
        if vise.input.just_pressed(KEY_NEXT) then test_key(s) end
        if test and not test.going_home and vise.input.just_pressed(KEY_RECORD) then
            test.marked = true
            say("Marked as bad", (move and move.place or guard and guard.place).name)
        end
    elseif keys_on and not s.dead and not move and not drop and not arrest and not mission then
        if vise.input.just_pressed(KEY_RECORD) then record(s) end
        if vise.input.just_pressed(KEY_NEXT) then next_place(s) end
    end
end
local function let_go()
    if screen.cam then
        pcall(vise.native.call, "CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", false, false, 0, true, false, 0)
        pcall(vise.native.call, "CAMERA::DESTROY_CAM", "i32,b->", screen.cam, false)
        screen.cam = nil
    end
    if screen.area then pcall(vise.native.call, "STREAMING::LOAD_SCENE_STOP", "->"); screen.area = nil end
    if focus.on then pcall(vise.native.call, "STREAMING::CLEAR_FOCUS", "->"); focus.on = false end
end
vise.on_tick(function(dt)
    local ok, err = pcall(step, dt)
    if not ok then let_go(); error(err, 0) end
    if screen.able then screen.beat = vise.time.clock() end -- not reached after an error, so the screen clears
end)

vise.on_unload(function()
    let_go()
    if hud then pcall(vise.native.call, HUD_SWITCH, "b->", true) end
end)
