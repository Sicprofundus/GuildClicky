--[[
    Created by Sic
        Thanks to the lua peeps, SpecialEd, kaen01, dannuic, knightly, aquietone, brainiac and all the others
        This lua script is inspired by sl968

        I don't know much about lua so yikes might be ahead!
--]]
---@type Mq
local mq = require('mq')
---@type ImGui
-- Load ImGui library
require 'ImGui'

local ground = mq.TLO.Ground

local guildclickymsg = '\ao[\agGuildClicky\ao]\ag::\aw '
local guildclickyhelp = 'Please \ay\"/guildclicky \ag(or /gc)\ay help\"\aw for a list of available clickable guild portals.'

local function printMsg(...)
    print(guildclickymsg .. string.format(...))
end

local bValidateComplete = false

-- GUI Control variables
-- TODO: create option to allow always displayed in guild hall
local bDisplayUI = false
local framesSinceOpen = 0

local guildhallzonesbyID = {
    [345] = true, -- "Guild Hall"
    [737] = true, -- "Palatial Guild Hall"
    [738] = true, -- "Grand Guild Hall"
    [751] = true, -- "Modest Guild Hall"
}

local function insideguildhall()
    return guildhallzonesbyID[mq.TLO.Zone.ID()] == true
end

local bWasInGuildHall = false

local colors = {
    -- self = IM_COL32(38, 70, 83, 255),
    -- group = IM_COL32(42, 157, 143, 255),
    -- raid = IM_COL32(233, 196, 106, 255),
    -- zone = IM_COL32(244, 168, 97, 255),
    -- all = IM_COL32(42, 157, 143, 255)
    self = IM_COL32(100, 143, 255, 255),
    group = IM_COL32(120, 94, 240, 255),
    raid = IM_COL32(220, 38, 127, 255),
    zone = IM_COL32(254, 97, 0, 255),
    all = IM_COL32(255, 176, 0, 255)
}

local ClickableUIButtons = {
    [1] = { label = 'S', command = 'x', --[[junk]]  tooltip = 'Self',   color = colors.self },
    [2] = { label = 'G', command = '/dgga ',        tooltip = 'Group',  color = colors.group },
    [3] = { label = 'R', command = '/dgra ',        tooltip = 'Raid',   color = colors.raid },
    [4] = { label = 'Z', command = '/dgza ',        tooltip = 'Zone',   color = colors.zone },
    [5] = { label = 'A', command = '/dgae ',        tooltip = 'All',    color = colors.all }
}

local expansionList = {
    { short = 'Classic', name = 'Original' },
    { short = 'Kunark',  name = 'The Ruins of Kunark' },
    { short = 'Velious', name = 'The Scars of Velious' },
    { short = 'Luclin',  name = 'The Shadows of Luclin' },
    { short = 'PoP',     name = 'The Planes of Power' },
    { short = 'LoY',     name = 'The Legacy of Ykesha' },
    { short = 'LDoN',    name = 'Lost Dungeons of Norrath' },
    { short = 'GoD',     name = 'Gates of Discord' },
    { short = 'OoW',     name = 'Omens of War' },
    { short = 'DoN',     name = 'Dragons of Norrath' },
    { short = 'DoDH',    name = 'Depths of Darkhollow' },
    { short = 'PoR',     name = 'Prophecy of Ro' },
    { short = 'TSS',     name = 'The Serpent\'s Spine' },
    { short = 'TBS',     name = 'The Buried Sea' },
    { short = 'SoF',     name = 'Secrets of Faydwer' },
    { short = 'SoD',     name = 'Seeds of Destruction' },
    { short = 'UF',      name = 'Underfoot' },
    { short = 'HoT',     name = 'House of Thule' },
    { short = 'VoA',     name = 'Veil of Alaris' },
    { short = 'RoF',     name = 'Rain of Fear' },
    { short = 'CotF',    name = 'Call of the Forsaken' },
    { short = 'TDS',     name = 'The Darkened Sea' },
    { short = 'TBM',     name = 'The Broken Mirror' },
    { short = 'EoK',     name = 'Empires of Kunark' },
    { short = 'RoS',     name = 'Ring of Scale' },
    { short = 'TBL',     name = 'The Burning Lands' },
    { short = 'ToV',     name = 'Torment of Velious' },
    { short = 'CoV',     name = 'Claws of Veeshan' },
    { short = 'ToL',     name = 'Terror of Luclin' },
    { short = 'NoS',     name = 'Night of Shadows' },
    { short = 'LS',      name = 'Laurion\'s Song' },
    { short = 'TOB',     name = 'The Outer Brood' },
    { short = 'SoR',     name = 'Shattering of Ro' },
    { short = 'FoF',     name = 'Favors of Fortune' },
}

local expansionNames = {}
for _, e in ipairs(expansionList) do
    expansionNames[e.short] = e.name
end

-- this is not an exhaustive list and will get expanded
-- please post in the discussion thread for additions
local guildclickies = {
    -- name = { item = '', text = '', expansion = '' },
    -- [A]
    abysmal = { item = 'The Grozmok Stone', text = 'Teleport to Abysmal Sea', expansion = 'GoD' },
    akanon = { item = 'Shelf of Gnomish Spirits', text = 'Teleport to Ak\'Anon', expansion = 'Classic' },
    akanon2 = { item = 'Ak`Anon Bubble Lamp', text = 'Teleport to Ak\'Anon', expansion = 'Classic' },
    arena = { item = 'Ever-Burning Brazier of War', text = 'Teleport to the Arena', expansion = 'Classic' },
    ashengate = { item = 'Seal of Ashengate', text = 'Teleport to Ashengate, Reliquary of the Scale', expansion = 'TSS' },
    aureate = { item = 'Aureate Dragon Ring', text = 'Teleport to Aureate Covert', expansion = 'TOB' },
    -- [B]
    blackburrow = { item = 'Banner: Blackburrow', text = 'Teleport to Blackburrow', expansion = 'Classic' },
    bloodykith = { item = 'Army of Light Barricade', text = 'Teleport to Bloody Kithikor', expansion = 'SoD' },
    brells = { item = 'Temple Torchiere', text = 'Teleport to Brell\'s Temple', expansion = 'UF' },
    broodlands = { item = 'Draconic Shrine of the Brood', text = 'Teleport to The Broodlands', expansion = 'DoN' },
    butcherblock = { item = 'Statue of Brell', text = 'Teleport to Butcherblock Mountains', expansion = 'Classic' },
    -- [C]
    cabeast = { item = 'Placard: Tink N Babble', text = 'Teleport to East Cabilis', expansion = 'Kunark' },
    cabwest = { item = 'Brain in a Jar', text = 'Teleport to West Cabilis', expansion = 'Kunark' },
    crushbone = { item = 'Banner of Clan Crushbone', text = 'Teleport to Clan Crushbone', expansion = 'Classic' },
    cobalt = { item = 'Skyshrine Dragon Brazier', text = 'Teleport to Cobalt Scar', expansion = 'CoV' },
    crystalcaverns = { item = 'Painting: Froststone Gate', text = 'Teleport to Crystal Caverns', expansion = 'Velious' },
    -- [D]
    drunder = { item = 'Painting: Drunder, the Fortress of Zek', text = 'Teleport to Drunder, Fortress of Zek', expansion = 'PoP' },
    dulak = { item = 'Painting: Dulak\'s Harbor', text = 'Teleport to Dulak\'s Harbor', expansion = 'LoY' },
    -- [E]
    elddar = { item = 'Painting: Elddar Forest', text = 'Teleport to The Elddar Forest', expansion = 'PoR' },
    epicenter = { item = 'Trinket of the Center', text = 'Teleport to Heart of Fear: The Epicenter', expansion = 'RoF' },
    erudin = { item = 'Erudin Brazier', text = 'Teleport to Erudin', expansion = 'Classic' },
    everfrost = { item = 'Claw Sconce Torch', text = 'Teleport to Everfrost', expansion = 'Classic' },
    -- [F]
    feerrottb = { item = 'Ogrish Spit', text = 'Teleport to The Feerrott', expansion = 'HoT' },
    felwithesouth = { item = 'Felwithe Candelabra', text = 'Teleport to Southern Felwithe', expansion = 'Classic' },
    firiona = { item = 'Champion of Tunare Statue', text = 'Teleport to Firional Vie', expansion = 'Kunark' },
    freeportn = { item = 'Painting: Tassel\'s Tavern', text = 'Teleport to North Freeport', expansion = 'Classic' },
    frontier = { item = 'Ancient Iksar Translocator Statue', text = 'Teleport to Frontier Mountains', expansion = 'EoK' },
    froststone = { item = 'Froststone Crystal Echo', text = 'Teleport to Froststone', expansion = 'ToV' },
    fury = { item = 'Oceanographer\'s Globe', text = 'Teleport to Hate\'s Fury', expansion = 'LoY' },
    -- [G]
    gfaydark = { item = 'Torch of Kelethin', text = 'Teleport to Greater Faydark', expansion = 'Classic' },
    gorowyn = { item = 'Gorowyn Translocator Lantern', text = 'Teleport to Skyfire Mountains', expansion = 'RoS' },
    grimling = { item = 'Painting: Grimling Forest Outpost', text = 'Teleport to Grimling Forest', expansion = 'Luclin' },
    grobb = { item = 'Sign: Gunthak\'s Beltch', text = 'Teleport to Grobb', expansion = 'Classic' },
    grobb2 = { item = 'All-Seeing Skull', text = 'Teleport to Grobb', expansion = 'Classic' },
    grobb3 = { item = 'Darkone\'s Throne', text = 'Teleport to Grobb', expansion = 'Classic' },
    grobb4 = { item = 'Troll\'s Butchery', text = 'Teleport to Grobb', expansion = 'Classic' },
    growth = { item = 'Painting: Tunare\'s Tree', text = 'Teleport to Plane of Growth', expansion = 'Velious' },
    gunthak = { item = 'Gunthak Altar', text = 'Teleport to the Gulf of Gunthak', expansion = 'LoY' },
    -- [H]
    health = { item = 'Cynosure of Health', text = 'Teleport to the Plane of Health', expansion = 'TBM' },
    health2 = { item = 'Throne of the Prime Healer', text = 'Teleport to Plane of Health', expansion = 'TBM' },
    halas = { item = 'Placard: Halas', text = 'Teleport to Halas', expansion = 'Classic' },
    halas2 = { item = 'Mounted Snake Head', text = 'Teleport to Halas', expansion = 'Classic' },
    halas3 = { item = 'Mounted Bear Head', text = 'Teleport to Halas', expansion = 'Classic' },
    halas4 = { item = 'Mounted Tiger Head', text = 'Teleport to Halas', expansion = 'Classic' },
    highkeep = { item = 'Painting: High Keep Serpent', text = 'Teleport to High Keep', expansion = 'Classic' },
    highkeep2 = { item = 'Banner: The Knotted Serpent', text = 'Teleport to High Keep', expansion = 'Classic' },
    hodstock = { item = 'Aureate Dragon Ring', text = 'Teleport to Hodstock Hills', expansion = 'TOB' },
    hole = { item = 'Tattered Cazicite Banner', text = 'Teleport to The Ruins of Old Paineel', expansion = 'Classic' },
    hollowshade = { item = 'Hollowshade Moor Bonfire', text = 'Teleport to Hollowshade Moor', expansion = 'Luclin' },
    -- [I]
    iceclad = { item = 'Banner: Gnome Pirates', text = 'Teleport to Iceclad Ocean', expansion = 'Velious' },
    icewell = { item = 'Dain\'s Throne Replica', text = 'Teleport to Icewell Keep', expansion = 'Velious' },
    innothule = { item = 'Guktan Brazier', text = 'Teleport to Innothule Swamp', expansion = 'Classic' },
    innovation = { item = 'Innovative Heli-Lamp', text = 'Teleport to Plane of Innovation', expansion = 'PoP' },
    -- [J]
    -- [K]
    kael = { item = 'Banner of the Frostborn Giants', text = 'Teleport to Kael Drakkel', expansion = 'Velious' },
    kaladim = { item = 'Underfoot Monument', text = 'Teleport to North Kaladim', expansion = 'Classic' },
    kithicor = { item = 'Painting: Kithicor Forest', text = 'Teleport to Kithicor Forrest', expansion = 'Classic' },
    -- [L]
    laurion = { item = 'Laurion\'s Door', text = 'Teleport to Laurion Inn', expansion = 'LS' },
    library = { item = 'Library Wall Sconce', text = 'Teleport to The Library', expansion = 'HoT' },
    lfaydark = { item = 'Painting: Brownie Encampment', text = 'Teleport to Lesser Faydark', expansion = 'Classic' },
    lobby = { item = 'Shabby Lobby Door', text = 'Open the Door to the Lobby', expansion = 'Classic' },
    -- [M]
    marr = { item = 'Statue of Mithaniel Marr', text = 'Teleport to The Temple of Marr', expansion = 'PoP' },
    mesa = { item = 'Runed Dragon Totem', text = 'Teleport to Goru`kar Mesa', expansion = 'TSS' },
    mischief = { item = 'Mischievous Wall Torch', text = 'Teleport to Plane of Mischief', expansion = 'Velious' },
    mistmoore = { item = 'Castle of Mistmoore Throne', text = 'Teleport to Castle of Mistmoore', expansion = 'Classic' },
    misty = { item = 'Misty Thicket Halfling Bed', text = 'Teleport to Misty Thicket', expansion = 'Classic' },
    morells = { item = 'Beacon of Vivid Dreams', text = 'Teleport to Morell\'s Castle', expansion = 'HoT' },
    -- [N]
    nadox = { item = 'Nadox Chandelier', text = 'Teleport to Crypt of Nadox', expansion = 'LoY' },
    necropolis = { item = 'Effigy of the Necropolis', text = 'Teleport to Dragon Necropolis', expansion = 'Velious' },
    nedaria = { item = 'Painting: Nedaria\'s Landing', text = 'Teleport to Nedaria\'s Landing', expansion = 'Classic' },
    neriak = { item = 'Painting: The Blind Fish', text = 'Teleport to Neriak - Commons', expansion = 'Classic' },
    neriakc = { item = 'Painting: Toadstool Tavern', text = 'Teleport to Neriak - Commons', expansion = 'Classic' },
    neriak3rd = { item = 'Painting: Maiden\'s Fancy', text = 'Teleport to Neriak - Third Gate', expansion = 'Classic' },
    neriak4th = { item = 'Brazier of Eternal Malice', text = 'Teleport to Neriak - Fourth Gate', expansion = 'CotF' },
    neriakfq = { item = 'Painting: Slugs Tavern', text = 'Teleport to Neriak - Foreign Quarter', expansion = 'Classic' },
    nqeynos = { item = 'Coat of Arms: Qeynos', text = 'Teleport to North Qeynos', expansion = 'Classic' },
    nqeynos2 = { item = 'Painting: Crow\'s Pub & Casino', text = 'Teleport to North Qeynos', expansion = 'Classic' },
    nqeynos3 = { item = 'Banner: Traveler\'s Tapestry', text = 'Teleport to North Qeynos', expansion = 'Classic' },
    -- [O]
    oggok = { item = 'Oggok Boulder Lounger', text = 'Teleport to Oggok', expansion = 'Classic' },
    oot = { item = 'Islander Hammock', text = 'Teleport to Ocean of Tears', expansion = 'Classic' },
    -- [P]
    paineel = { item = 'Bookshelf of Paineel', text = 'Teleport to Paineel', expansion = 'Classic' },
    permafrost = { item = 'Frozen Barbarian Adventurer', text = 'Teleport to Permafrost', expansion = 'Classic' },
    permafrost2 = { item = 'Frozen Barbarian Adventuress', text = 'Teleport to Permafrost', expansion = 'Classic' },
    pohate = { item = 'Crimson Standard of Hate', text = 'Teleport to Plane of Hate', expansion = 'Classic' },
    polove = { item = 'Lovely Topiary', text = 'Teleport to Plane of Love', expansion = 'FoF' },
    -- [Q]
    -- [R]
    rathe = { item = 'Rathe Mountain Cart', text = 'Teleport to The Rathe Mountains', expansion = 'Classic' },
    rivervale = { item = 'Rivervale Jumjum Cart', text = 'Teleport to Rivervale', expansion = 'Classic' },
    runnyeye = { item = 'Runnyeye Adventurer\'s Head', text = 'Teleport to Liberated Citadel of Runnyeye', expansion = 'Classic' },
    -- [S]
    sanctus = { item = 'Statue: Sanctus Seru', text = 'Teleport to Sanctus Seru', expansion = 'Luclin' },
    sanctus2 = { item = 'Banner: Sanctus Seru', text = 'Teleport to Sanctus Seru', expansion = 'Luclin' },
    scarredgrove = { item = 'Mithaniel Marr\'s Strategy Table', text = 'Teleport to Scarred Grove', expansion = 'SoR' },
    seb = { item = 'Froglok Head in a Jar', text = 'Teleport to Old Sebilis', expansion = 'Kunark' },
    sharvhal = { item = 'Sculpted Vah Shir Effigy', text = 'Teleport to Shar Vahl', expansion = 'Luclin' },
    shadowhaven = { item = 'Shadow Haven Teleport Pad', text = 'Teleport to Shadow Haven', expansion = 'NoS' },
    shadeweavers = { item = 'Banner of the Vah Shir Crest', text = 'Teleport to Shadeweaver\'s Thicket', expansion = 'Luclin' },
    skyshrine = { item = 'Skyshrine Claw Sconce', text = 'Teleport to Skyshrine', expansion = 'Velious' },
    sqeynos = { item = 'Painting: Lion\'s Mane Tavern', text = 'Teleport to South Qeynos', expansion = 'Classic' },
    stratos = { item = 'Stratos Fire Platform', text = 'Teleport to Stratos', expansion = 'TBL' },
    steamfont = { item = 'Steamfont Lava Lamp', text = 'Teleport to Steamfont Mountains', expansion = 'Classic' },
    steamfont2 = { item = 'Fantastic Fuel Orb', text = 'Teleport to Steamfont Mountains', expansion = 'Classic' },
    stonebrunt = { item = 'Painting: Stonebrunt Mountains', text = 'Teleport to Stonebrunt Mountains', expansion = 'Classic' },
    surefall = { item = 'Brazier: The Everburning Ruby', text = 'Teleport to Surefall Glade', expansion = 'Classic' },
    surefall2 = { item = 'Painting: The Founder', text = 'Teleport to Surefall Glade', expansion = 'Classic' },
    swamp = { item = 'Statue: Iksar Head', text = 'Teleport to Swamp of No Hope', expansion = 'Kunark' },
    ssra = { item = 'Ssraeshza Temple Sarcophagus', text = 'Teleport to Ssraeshza Temple', expansion = 'Luclin' },
    -- [T]
    takishruins = { item = 'Painting: Ruins of Takish-Hiz', text = 'Teleport to Ruins of Takish-Hiz', expansion = 'PoR' },
    templeveeshan = { item = 'Banner of Veeshan', text = 'Teleport to The Temple of Veeshan', expansion = 'Velious' },
    thurgadin = { item = 'Dwarven Ice Statue', text = 'Teleport to Thurgadin', expansion = 'Velious' },
    tosk = { item = 'Statue of Toskirakk', text = 'Teleport to Toskirakk', expansion = 'SoD' },
    toxx = { item = 'Painting: Toxxulia Forest', text = 'Teleport to Toxxulia Forest', expansion = 'Classic' },
    trak = { item = 'Emperor Ganak Throne', text = 'Teleport to Trakanon\'s Teeth', expansion = 'Kunark' },
    trak2 = { item = 'Statue: Iksar Bust', text = 'Teleport to Trakanon\'s Teeth', expansion = 'Kunark' },
    tranquility = { item = 'Placid Pillow Tuffet', text = 'Teleport to Plane of Tranquility', expansion = 'PoP' },
    -- [U]
    umbral =  { item = 'Umbral Plains Scrying Bowl', text = 'Teleport to Umbral Plains', expansion = 'ToL' },
    -- [V]    
    veksar = { item = 'Veksar Chandelier', text = 'Teleport to Veksar', expansion = 'Kunark' },
    vexthal = { item = 'Statue of Aten Ha Ra', text = 'Teleport to Vex Thal', expansion = 'Luclin' },
    -- [W]
    war = { item = 'Plane of War Spire', text = 'Teleport to The Plane of War', expansion = 'CotF' },
    warrens = { item = 'King Gragnar\'s Throne', text = 'Teleport to The Warrens', expansion = 'Classic' },
    westernwastes = { item = 'Trinket of the Far Frozen Wastes', text = 'Teleport to Western Wastes', expansion = 'Velious' },
    -- [X]
    xorbb = { item = 'Painting: Throne of Xorbb', text = 'Teleport to Valley of King Xorbb', expansion = 'RoF' },
    -- [Y]
    -- [Z]
    -- [#] 
}

local allClickyKeys = {}
for k in pairs(guildclickies) do
    table.insert(allClickyKeys, k)
end
table.sort(allClickyKeys)

local zoneButtonLabels = {}
local missingPortalClickies = {}
local searchBuffer = ""
local selectedExpansion = ''

local function validateportal(item)
    return ground.Search(item)() ~= nil
end

local function sortvalidatedportals()
    -- we need to clear out these lits otherwise we'll add duplicates if we go in another guildhall
    zoneButtonLabels = {}
    missingPortalClickies = {}
    for k, v in pairs(guildclickies) do
        if validateportal(v.item) then
            table.insert(zoneButtonLabels, k)
        else
            table.insert(missingPortalClickies, k)
        end
    end
    table.sort(zoneButtonLabels)
    bValidateComplete = true
end

local function ReportMissingPortals()
    printMsg('\agGuildClicky potentially missing portals:')
    table.sort(missingPortalClickies)

    for _, key in ipairs(missingPortalClickies) do
        local v = guildclickies[key]
        printMsg('\arMissing:\ag%s \arto \ao%s', v.item, v.text)
    end
end

local function drawGuildClickyUI()
    -- only display the missing portal clickies if we have some in the missing table
    -- utilizing local next = next is "maximum efficiency"
    -- https://stackoverflow.com/questions/1252539/most-efficient-way-to-determine-if-a-lua-table-is-empty-contains-no-entries
    local next = next
    if next(missingPortalClickies) ~= nil then
        if ImGui.Button('Report Missing Clickies') then
            ReportMissingPortals()
        end
    end
    local inGuildHall = insideguildhall()
    if not inGuildHall then
        ImGui.TextColored(1, 0.8, 0, 1, 'Not in a guild hall: Self and Zone are disabled.')
        ImGui.TextColored(1, 0.8, 0, 1, 'Other buttons only act on characters in a guild hall.')
    end

    if inGuildHall and not bValidateComplete then
        ImGui.Text('Checking which clickies are in this guild hall...')
        return
    end

    local labels = zoneButtonLabels
    if not inGuildHall and #labels == 0 then
        labels = allClickyKeys
    end

    local availableExpansions = {}
    for _, name in ipairs(labels) do
        availableExpansions[guildclickies[name].expansion] = true
    end

    ImGui.SetNextItemWidth(200)
    if ImGui.BeginCombo('##expansion', selectedExpansion == '' and 'All Expansions' or expansionNames[selectedExpansion]) then
        if ImGui.Selectable('All Expansions', selectedExpansion == '') then
            selectedExpansion = ''
        end
        for i = #expansionList, 1, -1 do
            local e = expansionList[i]
            if availableExpansions[e.short] then
                if ImGui.Selectable(e.name, selectedExpansion == e.short) then
                    selectedExpansion = e.short
                end
            end
        end
        ImGui.EndCombo()
    end

    local bufferSize = 64
    searchBuffer = ImGui.InputTextWithHint("##search", "zone name", searchBuffer, bufferSize)

    local flags = bit32.bor(ImGuiTableFlags.Borders, ImGuiTableFlags.RowBg)
    if ImGui.BeginTable("buttons", 3, flags) then
    ImGui.TableSetupColumn("Zone", ImGuiTableColumnFlags.WidthStretch)
    ImGui.TableSetupColumn("Expansion", ImGuiTableColumnFlags.WidthFixed)
    ImGui.TableSetupColumn("Command", ImGuiTableColumnFlags.WidthFixed)
    ImGui.TableHeadersRow()
    for k, name in ipairs(labels) do
        local bdisplaybutton = false

        local clicky = guildclickies[name]

        if string.find(name:lower(), searchBuffer:lower(), 1, true)
            and (selectedExpansion == '' or clicky.expansion == selectedExpansion) then
            bdisplaybutton = true
        end

        if bdisplaybutton then
            ImGui.PushID(k)
            ImGui.TableNextRow()
            ImGui.TableSetColumnIndex(0)
            ImGui.Text(name)
            if ImGui.IsItemHovered(ImGuiHoveredFlags.DelayNone) then
                if ImGui.BeginTooltip() then
                    ImGui.Text(clicky.item)
                    ImGui.EndTooltip()
                end
            end
            ImGui.TableSetColumnIndex(1)
            ImGui.Text(clicky.expansion)
            if ImGui.IsItemHovered(ImGuiHoveredFlags.DelayNone) then
                if ImGui.BeginTooltip() then
                    ImGui.Text(expansionNames[clicky.expansion] or clicky.expansion)
                    ImGui.EndTooltip()
                end
            end
            ImGui.TableSetColumnIndex(2)
            --ImGui.TableHeader("Command")
            local iter = 0
            for _, ui in ipairs(ClickableUIButtons) do
                if iter > 0 then
                    ImGui.SameLine()
                end

                iter = iter + 1
                local bDisableButton = (ui.command == 'x' or ui.command == '/dgza ') and not inGuildHall
                ImGui.PushStyleColor(ImGuiCol.Button, ui.color)
                if bDisableButton then
                    ImGui.BeginDisabled()
                end
                if ImGui.Button(ui.label) then
                    if ui.command == 'x' then
                        mq.cmd('/guildclicky ', name)
                    else
                        mq.cmd(ui.command, '/guildclicky ', name)
                    end
                end
                if bDisableButton then
                    ImGui.EndDisabled()
                end
                if ImGui.IsItemHovered(ImGuiHoveredFlags.DelayNone) then
                    if ImGui.BeginTooltip() then
                        if ui.command == 'x' then
                            ImGui.Text("%s %s", '/guildclicky', name)
                        else
                            ImGui.Text("%s %s%s", ui.command, '/guildclicky ', name)
                        end
                        ImGui.EndTooltip()
                    end
                end
                ImGui.PopStyleColor(1)
            end
            ImGui.PopID()
        end
    end
    ImGui.EndTable()
    end

    local _, blank = ImGui.GetContentRegionAvail()
    if framesSinceOpen > 3 and ImGui.GetScrollMaxY() == 0 and blank > 1 then
        ImGui.SetWindowSize(ImGui.GetWindowWidth(), ImGui.GetWindowHeight() - blank)
    end
end

local function GuildClickyUI()
    if not bDisplayUI then
        framesSinceOpen = 0
    end

    if bDisplayUI then
        framesSinceOpen = framesSinceOpen + 1
        ImGui.PushStyleVar(ImGuiStyleVar.WindowRounding, 10)
        ImGui.PushStyleVar(ImGuiStyleVar.ScrollbarRounding, 50)
        ImGui.PushStyleVar(ImGuiStyleVar.FrameRounding, 5)
        local open, show = ImGui.Begin('GuildClicky', true)
        bDisplayUI = open
        if show then
            drawGuildClickyUI()
        end
        ImGui.PopStyleVar(3)
        ImGui.End()
    end
end

mq.imgui.init('GuildClickyUI', GuildClickyUI)

local function validatepath(item)
    return mq.TLO.Navigation.PathExists(string.format("item %s", item))()
end

local function validatemenu(clicky)
    return mq.TLO.Menu.Name() == clicky.item
end

local function validateitemdistance(clicky)
    local distance = mq.TLO.Ground.Search(clicky.item).Distance()
    return (distance and distance <= 21) or false
end

local function interactmenu(clicky)
    -- if the item is within distance, do the thing
    if validateitemdistance(clicky) then
        mq.cmd("/click right item")
        mq.delay(5000, function() return validatemenu(clicky) end)
        mq.cmdf("/squelch /notify \"%s\" menuselect", clicky.text)
    else
        printMsg('We stopped too far away from %s', clicky.item)
        mq.cmdf('/popcustom 18 20 [GuildClicky]\nWe stopped too far away from %s', clicky.item)
    end
end

local function callnav()
    mq.cmd("/nav item")
    -- chillax while we're navigating
    while mq.TLO.Navigation.Active() do
        mq.delay(100)
    end
    mq.delay(100)
end

local function do_guildportal(clicky)
    if not validateportal(clicky.item) then
        printMsg('We could not find %s', clicky.item)
        printMsg(guildclickyhelp)
        return
    end

    if not validatepath(clicky.item) then
        printMsg('We could not find a path to %s', clicky.item)
        printMsg('Please ensure that there is a valid mesh and valid path available')
        return
    end

    -- I sure wish we could do a /itemtarget clear
    mq.cmd("/squelch /target clear")
    mq.delay(100)
    mq.cmdf('/itemtarget "${Ground.Search[%s]}"', clicky.item)
    mq.delay(100)

    if mq.TLO.ItemTarget() == clicky.item then
        callnav()
        interactmenu(clicky)
    else
        printMsg('Could not target %s', clicky.item)
    end
end

local function help()
    printMsg('\agGuildClicky available options include:')
    local keys = {}
    if insideguildhall() then
        for k in pairs(guildclickies) do
            local v = guildclickies[k]
            -- we need to check the .item here otherwise we won't report items that do more than 1 location.
            if validateportal(v.item) then
                table.insert(keys, k)
            end
        end
        table.sort(keys)
    else
        printMsg('\ayNot in a guild hall, so this is every known clicky, not just the ones in your hall.')
        keys = allClickyKeys
    end

    for _, key in ipairs(keys) do
        local v = guildclickies[key]
        printMsg('\ao\"/gc %s\" \arto use \ag%s \arto \ao%s \aw[%s]', key, v.item, v.text, v.expansion)
    end
end

local function bind_guildclicky(cmd)
    if cmd == nil or cmd == 'help' then
        help()
        return
    end

    if cmd == 'ui' or cmd == 'gui' or cmd == 'show' then
        bDisplayUI = not bDisplayUI
        return
    end

    if cmd == 'missing' then
        ReportMissingPortals()
        return
    end

    if guildclickies[cmd] then
        if not insideguildhall() then
            printMsg('\arNot in a guild hall, ignoring \ag/gc %s', cmd)
            return
        end
        do_guildportal(guildclickies[cmd])
        return
    end

    -- if we didn't return after finding something, or doing help
    -- then that means it was invalid.
    printMsg('\ag%s\ax was \arinvalid.', cmd)
    printMsg(guildclickyhelp)

end

local function setup()
    mq.bind('/guildclicky', bind_guildclicky)
    mq.bind('/gc', bind_guildclicky)
    printMsg('\aoby \agSic')
    printMsg('This .lua script allows you to use guildhall clickies to port you places.')
    printMsg('You can \ay\"/gc ui\"\ax to show the clickable ui buttons')
    printMsg(guildclickyhelp)
end

local function main()
    while true do
        local inGuildHall = insideguildhall()

        if inGuildHall and not bValidateComplete then
            mq.delay(3000)
            if insideguildhall() then
                sortvalidatedportals()
            end
        end

        if bWasInGuildHall and not inGuildHall then
            bDisplayUI = false
            bValidateComplete = false
        end

        bWasInGuildHall = inGuildHall
        mq.delay(500)
    end
end

-- set it the bind and such
setup()
-- run the main loop
main()