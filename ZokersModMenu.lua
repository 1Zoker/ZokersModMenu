--- STEAMODDED HEADER
--- MOD_NAME: ZokersModMenu
--- MOD_ID: ZokersModMenu
--- MOD_AUTHOR: [Zoker]
--- MOD_DESCRIPTION: Complete game customization: Build custom decks with enhancements/seals/editions, set starting items (jokers/vouchers/tags), adjust all stats (money/hands/discards/slots), modify ante scaling, give any item during runs, unlock all content.
--- BADGE_COLOUR: 708b91
--- PREFIX: cs
--- PRIORITY: 0
--- VERSION: 2.2.0

----------------------------------------------
------------MOD CODE -------------------------

local mod = SMODS.current_mod
mod.config = mod.config or {}
local cfg = mod.config

local VERSION = "2.2.0"
local VANILLA = "Vanilla"

----------------------------------------------
-- Saved settings
----------------------------------------------

-- Everything that is written to the config file. Anything else found in the
-- file (old versions also saved menu pages and tabs there) is dropped on load.
local DEFAULTS = {
    starting_money = 4,
    starting_hands = 4,
    starting_discards = 3,
    hand_size = 8,
    hand_levels = 1,
    joker_slots = 5,
    consumable_slots = 2,
    ante_scaling = 1,
    free_rerolls = false,
    use_custom_stats = false,
    use_custom_deck = false,
    use_starting_items = false,
    allow_give_during_runs = false,
    mod_disabled = false,
    menu_key = "c",
    custom_deck = {},
    starting_jokers = {},
    starting_vouchers = {},
    starting_tags = {},
    starting_joker_edition = "base",
    give_joker_edition = "base",
    -- Deck builder "brush"
    current_enhancement = "base",
    current_seal = "none",
    current_edition = "base",
    -- Give card settings
    give_card_rank = "A",
    give_card_suit = "S",
    give_card_enhancement = "base",
    give_card_seal = "none",
    give_card_edition = "base",
}

local function save_config()
    SMODS.save_mod_config(mod)
end

local function load_config()
    for key in pairs(cfg) do
        if DEFAULTS[key] == nil then cfg[key] = nil end
    end
    for key, default in pairs(DEFAULTS) do
        if type(cfg[key]) ~= type(default) then
            cfg[key] = type(default) == "table" and {} or default
        end
    end

    -- Old formats: jokers saved as plain keys, cards saved as "AS"-style strings
    for i, joker in ipairs(cfg.starting_jokers) do
        if type(joker) == "string" then
            cfg.starting_jokers[i] = {key = joker, edition = "base"}
        end
    end
    for i, card in ipairs(cfg.custom_deck) do
        if type(card) == "string" then
            card = {rank = card:sub(1, 1), suit = card:sub(2, 2)}
            cfg.custom_deck[i] = card
        end
        card.enhancement = card.enhancement or "base"
        card.seal = card.seal or "none"
        card.edition = card.edition or "base"
    end
end

load_config()

----------------------------------------------
-- Static option lists
----------------------------------------------

local SUITS = {
    {key = "S", name = "Spades"},
    {key = "H", name = "Hearts"},
    {key = "D", name = "Diamonds"},
    {key = "C", name = "Clubs"},
}

local RANKS = {}
for _, rank in ipairs({"A", "2", "3", "4", "5", "6", "7", "8", "9", "T", "J", "Q", "K"}) do
    RANKS[#RANKS + 1] = {key = rank, name = rank == "T" and "10" or rank}
end

local GREY = {0.3, 0.3, 0.3, 1}

local ENHANCEMENTS = {
    {key = "base", name = "Base", colour = GREY},
    {key = "m_bonus", name = "Bonus", colour = {0.2, 0.4, 0.8, 1}},
    {key = "m_mult", name = "Mult", colour = {0.8, 0.2, 0.2, 1}},
    {key = "m_wild", name = "Wild", colour = {0.1, 0.1, 0.1, 1}},
    {key = "m_glass", name = "Glass", colour = {0.6, 0.6, 0.6, 0.7}},
    {key = "m_steel", name = "Steel", colour = {0.4, 0.4, 0.4, 1}},
    {key = "m_stone", name = "Stone", colour = {0.2, 0.2, 0.2, 1}},
    {key = "m_gold", name = "Gold", colour = {0.8, 0.7, 0.2, 1}},
    {key = "m_lucky", name = "Lucky", colour = {0.9, 0.9, 0.5, 1}},
}

local SEALS = {
    {key = "none", name = "No Seal", colour = GREY},
    {key = "Gold", name = "Gold Seal", colour = {0.8, 0.7, 0.2, 1}},
    {key = "Red", name = "Red Seal", colour = {0.8, 0.2, 0.2, 1}},
    {key = "Blue", name = "Blue Seal", colour = {0.2, 0.4, 0.8, 1}},
    {key = "Purple", name = "Purple Seal", colour = {0.6, 0.2, 0.8, 1}},
}

local CARD_EDITIONS = {
    {key = "base", name = "Base", colour = GREY},
    {key = "foil", name = "Foil", colour = {0.2, 0.4, 0.8, 1}},
    {key = "holo", name = "Holographic", colour = {0.8, 0.2, 0.2, 1}},
    {key = "polychrome", name = "Polychrome", colour = {0.8, 0.2, 0.5, 1}},
}

local JOKER_EDITIONS = {
    CARD_EDITIONS[1], CARD_EDITIONS[2], CARD_EDITIONS[3], CARD_EDITIONS[4],
    {key = "negative", name = "Negative", colour = {0.1, 0.1, 0.1, 1}},
}

-- Option lists by name, so buttons can refer to them
local OPTION_LISTS = {
    suits = SUITS,
    ranks = RANKS,
    enhancements = ENHANCEMENTS,
    seals = SEALS,
    card_editions = CARD_EDITIONS,
    joker_editions = JOKER_EDITIONS,
}

local STATS = {
    {key = "starting_money", label = "Money", min = 0, max = 5000, prefix = "$"},
    {key = "starting_hands", label = "Hands", min = 1, max = 25},
    {key = "starting_discards", label = "Discards", min = 0, max = 25},
    {key = "hand_size", label = "Hand Size", min = 1, max = 50},
    {key = "hand_levels", label = "Hand Levels", min = 1, max = 100},
    {key = "joker_slots", label = "Joker Slots", min = 0, max = 100},
    {key = "consumable_slots", label = "Consumables", min = 0, max = 15},
}
local STATS_BY_KEY = {}
for _, stat in ipairs(STATS) do STATS_BY_KEY[stat.key] = stat end

local ANTE_SCALES = {1, 1.5, 2, 3, 5}

----------------------------------------------
-- Small helpers
----------------------------------------------

local function log(message)
    print("ZokersModMenu: " .. message)
end

local function clamp(value, min, max)
    return math.max(min, math.min(max, value))
end

local function find_option(options, key)
    for index, option in ipairs(options) do
        if option.key == key then return option, index end
    end
    return options[1], 1
end

local function shift_held()
    local held = G.CONTROLLER and G.CONTROLLER.held_keys
    return held and (held.lshift or held.rshift) and true or false
end

local function in_run()
    return G.STAGE == G.STAGES.RUN and G.GAME ~= nil
end

local function active()
    return not cfg.mod_disabled
end

local function set_stat(key, value)
    local stat = STATS_BY_KEY[key]
    value = tonumber(value)
    if not stat or not value then return false end
    cfg[key] = clamp(math.floor(value), stat.min, stat.max)
    return true
end

----------------------------------------------
-- Item catalog (jokers, vouchers, tags, consumables)
----------------------------------------------

-- Built from the game's own tables, so vanilla and modded items are always
-- current and grouped by the mod that added them.
local catalog = nil

local function owner_of(object)
    local owner = object.original_mod or (not object.taken_ownership and object.mod) or nil
    if type(owner) == "table" then
        return owner.name or owner.id
    end
end

local function prettify_key(key)
    local text = key:gsub("^tag_", ""):gsub("^[jvcp]_", ""):gsub("_", " ")
    return (text:gsub("(%a)([%w']*)", function(first, rest) return first:upper() .. rest end))
end

local function display_name(key, set, object)
    local ok, name = pcall(localize, {type = "name_text", key = key, set = set})
    if ok and type(name) == "table" then name = table.concat(name, " ") end
    if ok and type(name) == "string" and name ~= "" and name ~= "ERROR" then
        return name
    end
    if object and type(object.name) == "string" and object.name ~= "" and object.name ~= key then
        return object.name
    end
    return prettify_key(key)
end

local function build_catalog()
    local sets = {}

    local function add(set, key, object)
        local entry = sets[set]
        if not entry then
            entry = {groups = {}, group_names = {}}
            sets[set] = entry
        end
        local group_name = owner_of(object) or VANILLA
        local group = entry.groups[group_name]
        if not group then
            group = {}
            entry.groups[group_name] = group
            entry.group_names[#entry.group_names + 1] = group_name
        end
        group[#group + 1] = {key = key, name = display_name(key, set, object)}
    end

    local consumable_sets = {}
    for key, center in pairs(G.P_CENTERS) do
        if center.set == "Joker" or center.set == "Voucher" then
            add(center.set, key, center)
        elseif center.consumeable and center.set then
            if not sets[center.set] then
                consumable_sets[#consumable_sets + 1] = center.set
            end
            add(center.set, key, center)
        end
    end
    for key, tag in pairs(G.P_TAGS) do
        add("Tag", key, tag)
    end

    for _, entry in pairs(sets) do
        for _, group in pairs(entry.groups) do
            table.sort(group, function(a, b)
                local name_a, name_b = a.name:lower(), b.name:lower()
                if name_a ~= name_b then return name_a < name_b end
                return a.key < b.key
            end)
        end
        table.sort(entry.group_names, function(a, b)
            if (a == VANILLA) ~= (b == VANILLA) then return a == VANILLA end
            return a:lower() < b:lower()
        end)
    end

    local vanilla_order = {Tarot = 1, Planet = 2, Spectral = 3}
    table.sort(consumable_sets, function(a, b)
        local order_a, order_b = vanilla_order[a] or 99, vanilla_order[b] or 99
        if order_a ~= order_b then return order_a < order_b end
        return a < b
    end)

    catalog = {sets = sets, consumable_sets = consumable_sets}
    return catalog
end

local function get_catalog()
    return catalog or build_catalog()
end

local function catalog_set(set)
    return get_catalog().sets[set] or {groups = {}, group_names = {}}
end

local function item_name(key, set)
    for _, group in pairs(catalog_set(set).groups) do
        for _, item in ipairs(group) do
            if item.key == key then return item.name end
        end
    end
    return prettify_key(key)
end

----------------------------------------------
-- Giving things to the player
----------------------------------------------

local function new_card(area, center, front, params)
    return Card(area.T.x + area.T.w / 2, area.T.y, G.CARD_W, G.CARD_H, front, center, params)
end

local function add_joker(key, edition, silent)
    local center = G.P_CENTERS[key]
    if not (center and G.jokers) then return false end
    local card = new_card(G.jokers, center, nil, {bypass_discovery_center = true, bypass_discovery_ui = true})
    if edition and edition ~= "base" then
        card:set_edition({[edition] = true}, true, true)
    end
    card:add_to_deck()
    G.jokers:emplace(card)
    if not silent then card:start_materialize() end
    return true
end

local function add_consumable(key)
    local center = G.P_CENTERS[key]
    if not (center and G.consumeables) then return false end
    local card = new_card(G.consumeables, center, nil, {bypass_discovery_center = true, bypass_discovery_ui = true})
    card:add_to_deck()
    G.consumeables:emplace(card)
    card:start_materialize()
    return true
end

-- Same call the game uses for a deck's starting vouchers: the effect is
-- applied without spending money or touching the voucher in the shop.
local function add_voucher(key)
    local center = G.P_CENTERS[key]
    if not (center and G.GAME) then return false end
    G.GAME.used_vouchers = G.GAME.used_vouchers or {}
    if G.GAME.used_vouchers[key] then return false end
    G.GAME.used_vouchers[key] = true
    Card.apply_to_run(nil, center)
    return true
end

local function add_run_tag(key)
    if not (G.P_TAGS[key] and G.GAME) then return false end
    add_tag(Tag(key))
    return true
end

-- Tags only take effect when the game asks them to. This mirrors what the game
-- does after a blind is skipped, so money/level/pack tags fire straight away.
local function trigger_tags()
    G.E_MANAGER:add_event(Event({
        blocking = false,
        func = function()
            if not (G.GAME and G.GAME.tags) then return true end
            for _, tag in ipairs(G.GAME.tags) do
                tag:apply_to_run({type = "immediate"})
            end
            if G.STATE ~= G.STATES.BLIND_SELECT then return true end
            if not G.blind_select then return false end -- blind screen still opening
            for _, tag in ipairs(G.GAME.tags) do
                if tag:apply_to_run({type = "new_blind_choice"}) then break end
            end
            return true
        end
    }))
end

local function build_playing_card(area, data)
    local front = G.P_CARDS[data.suit .. "_" .. data.rank]
    if not front then return nil end
    local center = data.enhancement ~= "base" and G.P_CENTERS[data.enhancement] or G.P_CENTERS.c_base
    G.playing_card = (G.playing_card or 0) + 1
    local card = new_card(area, center, front, {playing_card = G.playing_card})
    if data.edition and data.edition ~= "base" then
        card:set_edition({[data.edition] = true}, true, true)
    end
    if data.seal and data.seal ~= "none" then
        card:set_seal(data.seal, true, true)
    end
    table.insert(G.playing_cards, card)
    return card
end

local function give_playing_card(data)
    if not (G.deck and G.playing_cards) then return false end
    local to_hand = G.STATE == G.STATES.SELECTING_HAND and G.hand
        and #G.hand.cards < G.hand.config.card_limit
    local area = to_hand and G.hand or G.deck
    local card = build_playing_card(area, data)
    if not card then return false end
    G.deck.config.card_limit = G.deck.config.card_limit + 1
    area:emplace(card)
    card:start_materialize()
    return true, to_hand and "hand" or "deck"
end

local function unlock_all()
    for _, pool in ipairs({G.P_CENTERS, G.P_BLINDS, G.P_TAGS}) do
        for _, item in pairs(pool) do
            if not item.demo and not item.wip then
                item.unlocked = true
                item.discovered = true
                item.alerted = true
            end
        end
    end
    set_profile_progress()
    set_discover_tallies()
    G:save_progress()
    G.FILE_HANDLER.force = true
    log("Unlocked and discovered all jokers, consumables, vouchers, decks, blinds and tags")
end

----------------------------------------------
-- Taking things away from the player
----------------------------------------------

local function remove_card(card)
    if not card or card.cs_removing then return false end
    card.cs_removing = true -- hides it from the lists while it dissolves
    card:start_dissolve()
    return true
end

-- Cards in an area that are not already on their way out
local function live_cards(area)
    local cards = {}
    for _, card in ipairs(area and area.cards or {}) do
        if not card.cs_removing and not card.removed then cards[#cards + 1] = card end
    end
    return cards
end

local function voucher_extra(key)
    local center = G.P_CENTERS[key]
    return center and center.config and center.config.extra or 0
end

-- For two-tier vouchers that set a value: the value with whatever is still owned
local function tier_value(default, tier1, tier2, scale)
    local owned = G.GAME.used_vouchers
    if owned[tier2] then return voucher_extra(tier2) * (scale or 1) end
    if owned[tier1] then return voucher_extra(tier1) * (scale or 1) end
    return default
end

local function reprice_cards()
    for _, card in pairs(G.I and G.I.CARD or {}) do
        if card.set_cost then card:set_cost() end
    end
end

-- The game has no "un-redeem", so each vanilla voucher's effect is reversed here.
-- Called after the voucher has been taken out of G.GAME.used_vouchers.
local VOUCHER_UNDO = {}
do
    local function pair(tier1, tier2, undo)
        VOUCHER_UNDO[tier1] = undo
        VOUCHER_UNDO[tier2] = undo
    end
    pair("v_overstock_norm", "v_overstock_plus", function() change_shop_size(-1) end)
    pair("v_tarot_merchant", "v_tarot_tycoon", function()
        G.GAME.tarot_rate = tier_value(4, "v_tarot_merchant", "v_tarot_tycoon", 4)
    end)
    pair("v_planet_merchant", "v_planet_tycoon", function()
        G.GAME.planet_rate = tier_value(4, "v_planet_merchant", "v_planet_tycoon", 4)
    end)
    pair("v_hone", "v_glow_up", function()
        G.GAME.edition_rate = tier_value(1, "v_hone", "v_glow_up")
    end)
    pair("v_seed_money", "v_money_tree", function()
        G.GAME.interest_cap = tier_value(25, "v_seed_money", "v_money_tree")
    end)
    pair("v_clearance_sale", "v_liquidation", function()
        G.GAME.discount_percent = tier_value(0, "v_clearance_sale", "v_liquidation")
        reprice_cards()
    end)
    VOUCHER_UNDO.v_magic_trick = function() G.GAME.playing_card_rate = 0 end
    pair("v_grabber", "v_nacho_tong", function(key)
        local extra = voucher_extra(key)
        G.GAME.round_resets.hands = G.GAME.round_resets.hands - extra
        ease_hands_played(-math.min(extra, G.GAME.current_round.hands_left))
    end)
    pair("v_wasteful", "v_recyclomancy", function(key)
        local extra = voucher_extra(key)
        G.GAME.round_resets.discards = G.GAME.round_resets.discards - extra
        ease_discard(-math.min(extra, G.GAME.current_round.discards_left))
    end)
    pair("v_reroll_surplus", "v_reroll_glut", function(key)
        local extra = voucher_extra(key)
        G.GAME.round_resets.reroll_cost = G.GAME.round_resets.reroll_cost + extra
        G.GAME.current_round.reroll_cost = G.GAME.current_round.reroll_cost + extra
        calculate_reroll_cost(true)
    end)
    VOUCHER_UNDO.v_crystal_ball = function() G.consumeables:change_size(-1) end
    VOUCHER_UNDO.v_antimatter = function() G.jokers:change_size(-1) end
    pair("v_paint_brush", "v_palette", function() G.hand:change_size(-1) end)
    -- Only the per-round penalty is given back; the ante is left where it is
    VOUCHER_UNDO.v_hieroglyph = function(key)
        G.GAME.round_resets.hands = G.GAME.round_resets.hands + voucher_extra(key)
    end
    VOUCHER_UNDO.v_petroglyph = function(key)
        G.GAME.round_resets.discards = G.GAME.round_resets.discards + voucher_extra(key)
    end
    -- Blank, Telescope, Observatory, Illusion, Omen Globe, Director's Cut and
    -- Retcon are only checked by key, so clearing the flag is all they need
    for _, key in ipairs({"v_blank", "v_telescope", "v_observatory", "v_illusion", "v_omen_globe",
        "v_directors_cut", "v_retcon"}) do
        VOUCHER_UNDO[key] = function() end
    end
end

-- Returns removed, effect_reversed
local function remove_voucher(key)
    if not (G.GAME and G.GAME.used_vouchers and G.GAME.used_vouchers[key]) then return false end
    G.GAME.used_vouchers[key] = nil

    local voucher_card
    for _, card in ipairs(live_cards(G.vouchers)) do
        if card.config.center.key == key then voucher_card = card break end
    end

    local center = G.P_CENTERS[key]
    local reversed = false
    if VOUCHER_UNDO[key] then
        VOUCHER_UNDO[key](key)
        reversed = true
    elseif center and type(center.unredeem) == "function" then
        -- Convention some content mods follow for their own vouchers
        reversed = pcall(center.unredeem, center, voucher_card)
    end

    remove_card(voucher_card)
    return true, reversed
end

local function remove_run_tag(tag)
    if not tag or tag.cs_removing then return false end
    tag.cs_removing = true
    tag:remove()
    return true
end

----------------------------------------------
-- Applying settings to a new run
----------------------------------------------

local function apply_custom_deck()
    for i = #G.playing_cards, 1, -1 do
        G.playing_cards[i]:remove()
    end
    G.playing_cards = {}
    G.playing_card = 0

    for _, data in ipairs(cfg.custom_deck) do
        local card = build_playing_card(G.deck, data)
        if card then G.deck:emplace(card) end
    end
    G.deck.config.card_limit = #G.playing_cards
    G.GAME.starting_deck_size = #G.playing_cards
end

local function resize_area(area, target)
    if area and area.config then
        area:change_size(target - area.config.card_limit)
    end
end

local function apply_starting_stats()
    G.GAME.dollars = cfg.starting_money
    G.GAME.round_resets.hands = cfg.starting_hands
    G.GAME.round_resets.discards = cfg.starting_discards
    G.GAME.current_round.hands_left = cfg.starting_hands
    G.GAME.current_round.discards_left = cfg.starting_discards
    resize_area(G.hand, cfg.hand_size)
    resize_area(G.jokers, cfg.joker_slots)
    resize_area(G.consumeables, cfg.consumable_slots)

    for name, hand in pairs(G.GAME.hands) do
        local level = hand.level
        if type(level) ~= "number" then level = tonumber(tostring(level)) or 1 end
        if cfg.hand_levels > level then
            level_up_hand(nil, name, true, cfg.hand_levels - level)
        end
    end
end

local function apply_starting_items()
    for _, key in ipairs(cfg.starting_vouchers) do
        add_voucher(key)
    end
    for _, joker in ipairs(cfg.starting_jokers) do
        add_joker(joker.key, joker.edition, true)
    end
    local tags_added = false
    for _, key in ipairs(cfg.starting_tags) do
        tags_added = add_run_tag(key) or tags_added
    end
    if tags_added then trigger_tags() end
end

local ref_start_run = Game.start_run
function Game:start_run(args)
    ref_start_run(self, args)

    -- Only new runs are changed; continued runs keep whatever they were saved with
    if not active() or (args and args.savetext) then return end

    if cfg.use_custom_deck and #cfg.custom_deck > 0 then
        apply_custom_deck()
    end

    if cfg.use_custom_stats or cfg.free_rerolls or cfg.use_starting_items then
        -- Queued so it runs after the selected deck's own start-of-run effects
        G.E_MANAGER:add_event(Event({
            func = function()
                if cfg.use_custom_stats then apply_starting_stats() end
                if cfg.free_rerolls then calculate_reroll_cost(true) end
                if cfg.use_starting_items then apply_starting_items() end
                return true
            end
        }))
    end
end

local ref_calculate_reroll_cost = calculate_reroll_cost
function calculate_reroll_cost(skip_increment)
    if active() and cfg.free_rerolls and G.GAME and G.GAME.current_round then
        G.GAME.current_round.reroll_cost = 0
        return
    end
    return ref_calculate_reroll_cost(skip_increment)
end

local ref_get_blind_amount = get_blind_amount
function get_blind_amount(ante)
    local amount = ref_get_blind_amount(ante)
    if active() and cfg.use_custom_stats and cfg.ante_scaling ~= 1 then
        amount = amount * cfg.ante_scaling
        if type(amount) == "number" then amount = math.floor(amount) end
    end
    return amount
end

----------------------------------------------
-- Menu plumbing
----------------------------------------------

-- What the menu is currently showing. Deliberately not saved: a saved tab that
-- points at a mod which is no longer installed is what used to empty the lists.
local ui = {
    pickers = {},          -- per-picker {group, page, group_page}
    picker = nil,          -- id of the open picker
    consumable_set = nil,  -- consumable type being given
    input = nil,           -- {key, title, value} while typing a number
    capturing_key = false,
    status = nil,
    right_click = false,   -- true while a right-click is being handled
}

-- Right-click and Shift+click both mean "remove" in the item lists
local function remove_requested()
    return ui.right_click or shift_held()
end

local menus = {}

local function show(definition)
    if G.OVERLAY_MENU then G.OVERLAY_MENU:remove() end
    G.OVERLAY_MENU = UIBox{
        definition = definition,
        config = {align = "cm", offset = {x = 0, y = 0}, major = G.ROOM_ATTACH, bond = "Weak"}
    }
    G.OVERLAY_MENU.zokers_menu = true
end

local function reset_ui()
    ui.picker = nil
    ui.input = nil
    ui.capturing_key = false
    ui.status = nil
end

local function open_menu(name)
    reset_ui()
    show(menus[name]())
end

local function refresh(name)
    show(menus[name]())
end

local function menu_is_open()
    return G.OVERLAY_MENU and G.OVERLAY_MENU.zokers_menu
end

local function close_menu()
    ui.input = nil
    ui.capturing_key = false
    if menu_is_open() then
        G.OVERLAY_MENU:remove()
        G.OVERLAY_MENU = nil
    end
end

-- UI node helpers
local function text(str, scale, colour)
    return {n = G.UIT.T, config = {text = tostring(str), scale = scale or 0.5, colour = colour or G.C.WHITE}}
end

local function row(nodes, padding)
    return {n = G.UIT.R, config = {align = "cm", padding = padding or 0.1}, nodes = nodes}
end

local function spacer(padding)
    return row({}, padding or 0.1)
end

local function title_row(str, scale)
    return {n = G.UIT.R, config = {align = "cm", padding = 0.2, colour = {0, 0, 0, 1}, r = 0.1},
        nodes = {text(str, scale or 0.8)}}
end

-- opts: w, h, colour, scale, ref (passed to the handler), enabled, padding
local function button(label, handler, opts)
    opts = opts or {}
    local enabled = opts.enabled ~= false
    return {n = G.UIT.C, config = {
        align = "cm", padding = opts.padding or 0.08, r = 0.1,
        minw = opts.w or 2.5, minh = opts.h or 1,
        colour = enabled and (opts.colour or G.C.BLUE) or {0.4, 0.4, 0.4, 1},
        button = enabled and handler or nil,
        hover = enabled,
        ref_table = opts.ref,
    }, nodes = {text(label, opts.scale or 0.5)}}
end

local function nav_button(label, menu, opts)
    opts = opts or {}
    opts.ref = {menu = menu}
    opts.colour = opts.colour or {0.6, 0.6, 0.6, 1}
    return button(label, "cs_nav", opts)
end

local function root(nodes, minw, minh)
    return {n = G.UIT.ROOT, config = {align = "cm", minw = minw or 8, minh = minh or 10,
        colour = {0, 0, 0, 0.8}, r = 0.1, padding = 0.1}, nodes = nodes}
end

-- Shrinks long labels, then truncates if they would become unreadable
local function fit_label(label, max_chars, scale)
    if #label <= max_chars then return label, scale end
    local scaled = scale * max_chars / #label
    if scaled >= scale * 0.7 then return label, scaled end
    return label:sub(1, max_chars - 2) .. "..", scale
end

-- A button that steps a saved setting through one of the OPTION_LISTS
local function cycle_button(label, key, list_name, menu, opts)
    local option = find_option(OPTION_LISTS[list_name], cfg[key])
    opts = opts or {}
    opts.colour = option.colour or {0.4, 0.4, 0.8, 1}
    opts.ref = {key = key, list = list_name, menu = menu}
    return button(label .. ": " .. option.name, "cs_cycle", opts)
end

G.FUNCS.cs_nav = function(e)
    open_menu(e.config.ref_table.menu)
end

G.FUNCS.cs_cycle = function(e)
    local ref = e.config.ref_table
    local options = OPTION_LISTS[ref.list]
    local _, index = find_option(options, cfg[ref.key])
    cfg[ref.key] = options[index % #options + 1].key
    save_config()
    refresh(ref.menu)
end

G.FUNCS.cs_open_main_menu = function()
    catalog = nil -- pick up any content registered since the last time
    open_menu("main")
end

G.FUNCS.cs_close_menu = function()
    close_menu()
end

----------------------------------------------
-- Main menu
----------------------------------------------

local TOGGLES = {
    {key = "use_custom_stats", label = "Starting Stats"},
    {key = "use_starting_items", label = "Starting Items"},
    {key = "use_custom_deck", label = "Custom Deck"},
    {key = "allow_give_during_runs", label = "Give Items"},
    {key = "free_rerolls", label = "Free Rerolls"},
}

function menus.main()
    local running = in_run()
    local nodes = {
        title_row("ZOKERS MOD MENU", 1),
        spacer(0.15),
        row({button("Starting Stats", "cs_nav", {w = 6.2, colour = {0.2, 0.6, 0.8, 1},
            ref = {menu = "stats"}, enabled = cfg.use_custom_stats})}),
        row({button("Starting Items", "cs_nav", {w = 6.2, colour = {0.8, 0.2, 0.8, 1},
            ref = {menu = "starting_items"}, enabled = cfg.use_starting_items})}),
        row({button("Build Deck", "cs_nav", {w = 6.2, colour = {0.6, 0.8, 0.2, 1},
            ref = {menu = "deck"}, enabled = cfg.use_custom_deck})}),
        row({button("Give", "cs_nav", {w = 6.2, colour = {0.2, 0.8, 0.8, 1},
            ref = {menu = "give"}, enabled = cfg.allow_give_during_runs})}),
        spacer(),
    }

    -- Feature switches; locked while a run is in progress
    for _, toggle in ipairs(TOGGLES) do
        local on = cfg[toggle.key]
        local state_colour = on and {0.2, 0.7, 0.2, 1} or {0.7, 0.2, 0.2, 1}
        local state
        if running then
            state = text(on and "YES" or "NO", 0.5, on and {0.4, 1, 0.4, 1} or {1, 0.4, 0.4, 1})
        else
            state = button(on and "YES" or "NO", "cs_toggle",
                {w = 1.2, h = 0.6, padding = 0.05, colour = state_colour, ref = {key = toggle.key}})
        end
        nodes[#nodes + 1] = row({text(toggle.label .. ": "), state}, 0.05)
    end

    nodes[#nodes + 1] = row({
        button("Unlock", "cs_unlock_all", {w = 2, colour = {0.8, 0.6, 0.2, 1}}),
        button("Reset", "cs_reset_all", {w = 2, colour = G.C.RED, enabled = not running}),
        button("Close", "cs_close_menu", {w = 2, colour = {0.6, 0.6, 0.6, 1}}),
    }, 0.2)

    return root(nodes)
end

G.FUNCS.cs_toggle = function(e)
    local key = e.config.ref_table.key
    cfg[key] = not cfg[key]
    save_config()
    refresh("main")
end

G.FUNCS.cs_unlock_all = function()
    unlock_all()
end

G.FUNCS.cs_reset_all = function()
    if in_run() then return end
    local keep = {menu_key = cfg.menu_key}
    for key, default in pairs(DEFAULTS) do
        cfg[key] = type(default) == "table" and {} or default
    end
    cfg.menu_key = keep.menu_key
    save_config()
    refresh("main")
    log("All settings reset to defaults")
end

----------------------------------------------
-- Starting stats
----------------------------------------------

function menus.stats()
    local nodes = {
        title_row("STARTING STATS"),
        row({text("Click a value to type it. Hold Shift for steps of 10.", 0.35, {0.7, 0.7, 0.7, 1})}, 0.05),
    }

    for _, stat in ipairs(STATS) do
        local value = (stat.prefix or "") .. tostring(cfg[stat.key])
        nodes[#nodes + 1] = row({
            {n = G.UIT.C, config = {align = "cr", minw = 3}, nodes = {text(stat.label .. ":")}},
            button("-", "cs_stat_step", {w = 0.8, h = 0.8, padding = 0.05, colour = G.C.RED,
                ref = {key = stat.key, step = -1}}),
            button(value, "cs_stat_edit", {w = 2, h = 0.8, padding = 0.05, colour = {0.2, 0.2, 0.2, 1},
                ref = {key = stat.key}}),
            button("+", "cs_stat_step", {w = 0.8, h = 0.8, padding = 0.05, colour = G.C.GREEN,
                ref = {key = stat.key, step = 1}}),
        }, 0.05)
    end

    local scale_buttons = {
        {n = G.UIT.C, config = {align = "cr", minw = 3}, nodes = {text("Ante Scaling:")}}
    }
    for _, scale in ipairs(ANTE_SCALES) do
        scale_buttons[#scale_buttons + 1] = button(scale .. "x", "cs_ante_scale", {
            w = 0.9, h = 0.8, padding = 0.05, scale = 0.4, ref = {scale = scale},
            colour = cfg.ante_scaling == scale and {0.6, 0.2, 0.8, 1} or GREY,
        })
    end
    nodes[#nodes + 1] = row(scale_buttons, 0.05)

    nodes[#nodes + 1] = row({
        button("Reset", "cs_stat_reset", {colour = G.C.RED}),
        nav_button("Back", "main"),
    }, 0.2)

    return root(nodes, 8, 11)
end

G.FUNCS.cs_stat_step = function(e)
    local ref = e.config.ref_table
    set_stat(ref.key, cfg[ref.key] + ref.step * (shift_held() and 10 or 1))
    save_config()
    refresh("stats")
end

G.FUNCS.cs_ante_scale = function(e)
    cfg.ante_scaling = e.config.ref_table.scale
    save_config()
    refresh("stats")
end

G.FUNCS.cs_stat_reset = function()
    for _, stat in ipairs(STATS) do cfg[stat.key] = DEFAULTS[stat.key] end
    cfg.ante_scaling = DEFAULTS.ante_scaling
    save_config()
    refresh("stats")
end

-- Typing a value
function menus.input()
    local stat = STATS_BY_KEY[ui.input.key]
    return root({
        title_row("Enter " .. stat.label, 0.6),
        row({{n = G.UIT.C, config = {align = "cm", padding = 0.15, minw = 4, minh = 1, r = 0.05,
            colour = {0.2, 0.2, 0.2, 1}, outline = 2, outline_colour = {0.8, 0.8, 0.8, 1}},
            nodes = {text(ui.input.value .. "_", 0.7)}}}, 0.2),
        row({text("Type a number (" .. stat.min .. "-" .. stat.max .. ") and press Enter", 0.4, {0.7, 0.7, 0.7, 1})}),
        row({
            button("Confirm", "cs_input_confirm", {w = 2, h = 0.8, colour = G.C.GREEN}),
            button("Cancel", "cs_input_cancel", {w = 2, h = 0.8, colour = G.C.RED}),
        }, 0.2),
    }, 6, 4)
end

G.FUNCS.cs_stat_edit = function(e)
    local key = e.config.ref_table.key
    ui.input = {key = key, value = tostring(cfg[key])}
    refresh("input")
end

G.FUNCS.cs_input_confirm = function()
    if ui.input and set_stat(ui.input.key, ui.input.value) then save_config() end
    open_menu("stats")
end

G.FUNCS.cs_input_cancel = function()
    open_menu("stats")
end

----------------------------------------------
-- Deck builder
----------------------------------------------

local function matches_brush(card, rank, suit)
    return card.rank == rank and card.suit == suit
        and card.enhancement == cfg.current_enhancement
        and card.seal == cfg.current_seal
        and card.edition == cfg.current_edition
end

function menus.deck()
    local grey_text = {0.7, 0.7, 0.7, 1}
    local nodes = {
        title_row("DECK BUILDER"),
        row({text("Size: " .. #cfg.custom_deck .. " cards")}, 0.05),
        row({text("Click to add, right-click (or Shift+click) to remove. Counts are for the options below.", 0.35, grey_text)}, 0.05),
        row({text("Make sure to have at least one of every suit", 0.35, grey_text)}, 0.05),
        row({
            cycle_button("Enhancement", "current_enhancement", "enhancements", "deck", {w = 3.2, h = 0.8, scale = 0.4}),
            cycle_button("Seal", "current_seal", "seals", "deck", {w = 3.2, h = 0.8, scale = 0.4}),
            cycle_button("Edition", "current_edition", "card_editions", "deck", {w = 3.2, h = 0.8, scale = 0.4}),
        }),
    }

    for _, suit in ipairs(SUITS) do
        local suit_row = {
            {n = G.UIT.C, config = {align = "cr", minw = 1.6}, nodes = {text(suit.name .. ":", 0.4)}}
        }
        for _, rank in ipairs(RANKS) do
            local count = 0
            for _, card in ipairs(cfg.custom_deck) do
                if matches_brush(card, rank.key, suit.key) then count = count + 1 end
            end
            local colour = GREY
            if count >= 8 then colour = G.C.RED
            elseif count >= 6 then colour = {1, 0.5, 0.2, 1}
            elseif count >= 4 then colour = {0.8, 0.6, 0.2, 1}
            elseif count >= 1 then colour = G.C.GREEN end

            local label, scale = fit_label(count > 0 and (rank.name .. "(" .. count .. ")") or rank.name, 4, 0.3)
            suit_row[#suit_row + 1] = button(label, "cs_deck_card", {
                w = 0.7, h = 0.7, padding = 0.02, scale = scale, colour = colour,
                ref = {rank = rank.key, suit = suit.key},
            })
        end
        nodes[#nodes + 1] = row(suit_row, 0.03)
    end

    nodes[#nodes + 1] = row({
        button("Standard 52", "cs_deck_standard", {colour = {0.2, 0.6, 0.8, 1}}),
        button("Clear All", "cs_deck_clear", {colour = G.C.RED}),
        nav_button("Back", "main"),
    }, 0.3)

    return root(nodes, 12, 10)
end

local function brush_card(rank, suit)
    return {rank = rank, suit = suit, enhancement = cfg.current_enhancement,
        seal = cfg.current_seal, edition = cfg.current_edition}
end

G.FUNCS.cs_deck_card = function(e)
    local ref = e.config.ref_table
    if remove_requested() then
        for i = #cfg.custom_deck, 1, -1 do
            if matches_brush(cfg.custom_deck[i], ref.rank, ref.suit) then
                table.remove(cfg.custom_deck, i)
                break
            end
        end
    else
        table.insert(cfg.custom_deck, brush_card(ref.rank, ref.suit))
    end
    save_config()
    refresh("deck")
end

G.FUNCS.cs_deck_standard = function()
    cfg.custom_deck = {}
    for _, suit in ipairs(SUITS) do
        for _, rank in ipairs(RANKS) do
            table.insert(cfg.custom_deck, brush_card(rank.key, suit.key))
        end
    end
    save_config()
    refresh("deck")
end

G.FUNCS.cs_deck_clear = function()
    cfg.custom_deck = {}
    save_config()
    refresh("deck")
end

----------------------------------------------
-- Item picker (shared by every starting-item and give list)
----------------------------------------------

local function index_of(list, value)
    for i, item in ipairs(list) do
        if item == value then return i end
    end
end

local function toggle_in_list(list, key, remove_only)
    local index = index_of(list, key)
    if index then
        table.remove(list, index)
    elseif not remove_only then
        table.insert(list, key)
    end
end

local function give_result(ok, name, extra)
    if ok then
        ui.status = "Gave: " .. name .. (extra or "")
        play_sound("card1", 1.2, 0.4)
    else
        ui.status = "Could not give " .. name
    end
end

-- Result of taking one held copy of an item away
local function take_result(ok, name, note)
    if ok then
        ui.status = "Removed: " .. name .. (note or "")
        play_sound("cancel", 1, 0.4)
    else
        ui.status = "You have no " .. name
    end
end

-- The most recently added card of that kind in an area, if any
local function held_card(area, key)
    local cards = live_cards(area)
    for i = #cards, 1, -1 do
        if cards[i].config.center.key == key then return cards[i] end
    end
end

local GIVE_HINT = "Click to give, right-click to remove one you hold"

local function require_run()
    if in_run() then return true end
    ui.status = "Start a run first"
    return false
end

-- set:     catalog set to list (a function when it depends on menu state)
-- back:    menu to return to
-- edition: saved setting holding the joker edition, if the list has one
-- count:   how many times an item is currently selected (starting items)
-- click:   what picking an item does; its second argument is true for a
--          right-click or Shift+click, which means "remove"
-- clear:   empties the selection (adds a Clear All button)
local PICKERS = {
    start_jokers = {
        title = "SELECT STARTING JOKERS", set = "Joker", back = "starting_items",
        hint = "Click to add, right-click (or Shift+click) to remove",
        edition = "starting_joker_edition",
        count = function(key)
            local count = 0
            for _, joker in ipairs(cfg.starting_jokers) do
                if joker.key == key and joker.edition == cfg.starting_joker_edition then count = count + 1 end
            end
            return count
        end,
        click = function(key, shift)
            if shift then
                for i = #cfg.starting_jokers, 1, -1 do
                    local joker = cfg.starting_jokers[i]
                    if joker.key == key and joker.edition == cfg.starting_joker_edition then
                        table.remove(cfg.starting_jokers, i)
                        break
                    end
                end
            else
                table.insert(cfg.starting_jokers, {key = key, edition = cfg.starting_joker_edition})
            end
            save_config()
        end,
        clear = function() cfg.starting_jokers = {} end,
    },
    start_vouchers = {
        title = "SELECT STARTING VOUCHERS", set = "Voucher", back = "starting_items",
        hint = "Click to select, right-click to deselect",
        count = function(key) return index_of(cfg.starting_vouchers, key) and 1 or 0 end,
        click = function(key, shift)
            toggle_in_list(cfg.starting_vouchers, key, shift)
            save_config()
        end,
        clear = function() cfg.starting_vouchers = {} end,
    },
    start_tags = {
        title = "SELECT STARTING TAGS", set = "Tag", back = "starting_items",
        hint = "Click to select, right-click to deselect",
        count = function(key) return index_of(cfg.starting_tags, key) and 1 or 0 end,
        click = function(key, shift)
            toggle_in_list(cfg.starting_tags, key, shift)
            save_config()
        end,
        clear = function() cfg.starting_tags = {} end,
    },
    give_joker = {
        title = "GIVE JOKER", set = "Joker", back = "give", hint = GIVE_HINT,
        edition = "give_joker_edition",
        click = function(key, remove)
            if not require_run() then return end
            local name = item_name(key, "Joker")
            if remove then
                take_result(remove_card(held_card(G.jokers, key)), name)
            else
                give_result(add_joker(key, cfg.give_joker_edition), name)
            end
        end,
    },
    give_voucher = {
        title = "GIVE VOUCHER", set = "Voucher", back = "give", hint = GIVE_HINT,
        click = function(key, remove)
            if not require_run() then return end
            local name = item_name(key, "Voucher")
            if remove then
                local ok, reversed = remove_voucher(key)
                take_result(ok, name, ok and not reversed and " (its effect may remain)" or nil)
            elseif G.GAME.used_vouchers and G.GAME.used_vouchers[key] then
                ui.status = "Already have " .. name
            else
                give_result(add_voucher(key), name)
            end
        end,
    },
    give_tag = {
        title = "GIVE TAG", set = "Tag", back = "give", hint = GIVE_HINT,
        click = function(key, remove)
            if not require_run() then return end
            if remove then
                local held
                for _, tag in ipairs(G.GAME.tags or {}) do
                    if tag.key == key and not tag.cs_removing then held = tag end
                end
                take_result(remove_run_tag(held), item_name(key, "Tag"))
                return
            end
            local ok = add_run_tag(key)
            if ok then trigger_tags() end
            give_result(ok, item_name(key, "Tag"))
        end,
    },
    give_consumable = {
        title = function() return "GIVE " .. tostring(ui.consumable_set):upper() end,
        set = function() return ui.consumable_set end, back = "consumables", hint = GIVE_HINT,
        click = function(key, remove)
            if not require_run() then return end
            local name = item_name(key, ui.consumable_set)
            if remove then
                take_result(remove_card(held_card(G.consumeables, key)), name)
            else
                give_result(add_consumable(key), name)
            end
        end,
    },
}

local ITEMS_PER_PAGE = 20
local ITEMS_PER_ROW = 5
local GROUPS_PER_PAGE = 5

local function resolve(value)
    if type(value) == "function" then return value() end
    return value
end

-- Returns the picker's view state with its tab and pages forced into range
local function picker_view(id)
    local picker = PICKERS[id]
    local entry = catalog_set(resolve(picker.set))
    local state = ui.pickers[id]
    if not state then
        state = {}
        ui.pickers[id] = state
    end
    if not entry.groups[state.group] then
        state.group = entry.group_names[1]
        state.page = 1
    end
    local items = entry.groups[state.group] or {}
    local pages = math.max(1, math.ceil(#items / ITEMS_PER_PAGE))
    local group_pages = math.max(1, math.ceil(#entry.group_names / GROUPS_PER_PAGE))
    state.page = clamp(state.page or 1, 1, pages)
    state.group_page = clamp(state.group_page
        or math.ceil((index_of(entry.group_names, state.group) or 1) / GROUPS_PER_PAGE), 1, group_pages)
    return picker, state, entry, items, pages, group_pages
end

function menus.picker()
    local id = ui.picker
    local picker, state, entry, items, pages, group_pages = picker_view(id)
    local nodes = {title_row(resolve(picker.title))}

    if picker.hint then
        nodes[#nodes + 1] = row({text(picker.hint, 0.35, {0.7, 0.7, 0.7, 1})}, 0.05)
    end
    if picker.edition then
        nodes[#nodes + 1] = row({cycle_button("Edition", picker.edition, "joker_editions", "picker", {w = 4, h = 0.8})})
    end

    -- One tab per content source (Vanilla, then each mod)
    if #entry.group_names > 1 then
        local tabs = {}
        if group_pages > 1 then
            tabs[#tabs + 1] = button("<", "cs_picker_group_page", {w = 0.6, h = 0.6, padding = 0.04, scale = 0.4,
                colour = {0.4, 0.4, 0.4, 1}, ref = {step = -1}})
        end
        local first = (state.group_page - 1) * GROUPS_PER_PAGE + 1
        for i = first, math.min(first + GROUPS_PER_PAGE - 1, #entry.group_names) do
            local name = entry.group_names[i]
            local label, scale = fit_label(name, 12, 0.35)
            tabs[#tabs + 1] = button(label, "cs_picker_group", {w = 1.9, h = 0.6, padding = 0.04, scale = scale,
                colour = name == state.group and {0.2, 0.8, 0.8, 1} or GREY, ref = {group = name}})
        end
        if group_pages > 1 then
            tabs[#tabs + 1] = button(">", "cs_picker_group_page", {w = 0.6, h = 0.6, padding = 0.04, scale = 0.4,
                colour = {0.4, 0.4, 0.4, 1}, ref = {step = 1}})
        end
        nodes[#nodes + 1] = row(tabs, 0.05)
    end

    nodes[#nodes + 1] = row({text("Page: " .. state.page .. "/" .. pages)})

    -- Item grid
    if #items == 0 then
        nodes[#nodes + 1] = row({text("Nothing to show here", 0.45, {0.7, 0.7, 0.7, 1})}, 0.3)
    end
    local first = (state.page - 1) * ITEMS_PER_PAGE + 1
    local grid_row
    for i = first, math.min(first + ITEMS_PER_PAGE - 1, #items) do
        if (i - first) % ITEMS_PER_ROW == 0 then
            grid_row = row({}, 0.03)
            nodes[#nodes + 1] = grid_row
        end
        local item = items[i]
        local count = picker.count and picker.count(item.key) or 0
        local suffix = count > 0 and picker.edition and (" (" .. count .. ")") or ""
        local label, scale = fit_label(item.name, 15 - #suffix, 0.26)
        grid_row.nodes[#grid_row.nodes + 1] = button(label .. suffix, "cs_picker_item", {
            w = 1.9, h = 0.7, padding = 0.05, scale = scale,
            colour = count > 0 and {0.6, 0.2, 0.8, 1} or {0.4, 0.4, 0.8, 1},
            ref = {key = item.key},
        })
    end

    if ui.status then
        nodes[#nodes + 1] = row({text(ui.status, 0.4, {0.4, 1, 0.4, 1})}, 0.05)
    end

    local controls = {}
    if pages > 1 then
        controls[#controls + 1] = button("< Previous", "cs_picker_page", {colour = {0.8, 0.2, 0.2, 1}, ref = {step = -1}})
    end
    if picker.clear then
        controls[#controls + 1] = button("Clear All", "cs_picker_clear", {colour = G.C.RED})
    end
    if pages > 1 then
        controls[#controls + 1] = button("Next >", "cs_picker_page", {colour = {0.2, 0.8, 0.2, 1}, ref = {step = 1}})
    end
    if #controls > 0 then nodes[#nodes + 1] = row(controls, 0.15) end
    nodes[#nodes + 1] = row({nav_button("Back", picker.back)})

    return root(nodes, 12, 10)
end

local function open_picker(id)
    reset_ui()
    ui.picker = id
    refresh("picker")
end

G.FUNCS.cs_open_picker = function(e)
    local ref = e.config.ref_table
    if ref.consumable_set then ui.consumable_set = ref.consumable_set end
    open_picker(ref.picker)
end

G.FUNCS.cs_picker_item = function(e)
    ui.status = nil
    PICKERS[ui.picker].click(e.config.ref_table.key, remove_requested())
    refresh("picker")
end

G.FUNCS.cs_picker_group = function(e)
    local state = ui.pickers[ui.picker]
    state.group = e.config.ref_table.group
    state.page = 1
    refresh("picker")
end

G.FUNCS.cs_picker_page = function(e)
    local _, state, _, _, pages = picker_view(ui.picker)
    state.page = (state.page + e.config.ref_table.step - 1) % pages + 1
    refresh("picker")
end

G.FUNCS.cs_picker_group_page = function(e)
    local _, state, _, _, _, group_pages = picker_view(ui.picker)
    state.group_page = (state.group_page + e.config.ref_table.step - 1) % group_pages + 1
    refresh("picker")
end

G.FUNCS.cs_picker_clear = function()
    PICKERS[ui.picker].clear()
    save_config()
    refresh("picker")
end

----------------------------------------------
-- Starting items
----------------------------------------------

function menus.starting_items()
    local function count_row(label, list, colour)
        return row({text("Selected " .. label .. ": "), text(#list, 0.5, colour)}, 0.05)
    end
    local function picker_row(label, id, colour)
        return row({button(label, "cs_open_picker", {w = 6, colour = colour, ref = {picker = id}})})
    end
    return root({
        title_row("STARTING ITEMS"),
        count_row("Jokers", cfg.starting_jokers, {1, 0.5, 0.8, 1}),
        count_row("Vouchers", cfg.starting_vouchers, {0.4, 1, 0.4, 1}),
        count_row("Tags", cfg.starting_tags, {0.4, 0.8, 1, 1}),
        spacer(),
        picker_row("Jokers", "start_jokers", {0.6, 0.2, 0.8, 1}),
        picker_row("Vouchers", "start_vouchers", {0.2, 0.6, 0.3, 1}),
        picker_row("Tags", "start_tags", {0.2, 0.5, 0.8, 1}),
        spacer(),
        row({
            button("Clear All", "cs_clear_starting_items", {colour = G.C.RED}),
            nav_button("Back", "main"),
        }, 0.2),
    })
end

G.FUNCS.cs_clear_starting_items = function()
    cfg.starting_jokers = {}
    cfg.starting_vouchers = {}
    cfg.starting_tags = {}
    save_config()
    refresh("starting_items")
end

----------------------------------------------
-- Give menus
----------------------------------------------

function menus.give()
    local function entry(label, handler, ref, colour)
        return row({button(label, handler, {w = 6, colour = colour, ref = ref})})
    end
    local nodes = {
        title_row("GIVE ITEM"),
        row({text(in_run() and "Select item type to give" or "Start a run to give items", 0.4, {0.7, 0.7, 0.7, 1})}, 0.05),
        entry("Money", "cs_nav", {menu = "give_money"}, {0.8, 0.7, 0.2, 1}),
        entry("Card", "cs_nav", {menu = "give_card"}, {0.2, 0.6, 0.8, 1}),
        entry("Consumable", "cs_nav", {menu = "consumables"}, {0.6, 0.2, 0.8, 1}),
        entry("Joker", "cs_open_picker", {picker = "give_joker"}, {0.8, 0.2, 0.5, 1}),
        entry("Voucher", "cs_open_picker", {picker = "give_voucher"}, {0.2, 0.6, 0.3, 1}),
        entry("Tag", "cs_open_picker", {picker = "give_tag"}, {0.2, 0.5, 0.8, 1}),
        spacer(),
        row({nav_button("Back", "main")}),
    }
    return root(nodes)
end

function menus.consumables()
    local nodes = {title_row("SELECT CONSUMABLE TYPE")}
    for _, set in ipairs(get_catalog().consumable_sets) do
        nodes[#nodes + 1] = row({button(set, "cs_open_picker", {w = 6, colour = {0.6, 0.2, 0.8, 1},
            ref = {picker = "give_consumable", consumable_set = set}})})
    end
    nodes[#nodes + 1] = spacer()
    nodes[#nodes + 1] = row({nav_button("Back", "give")})
    return root(nodes)
end

local MONEY_AMOUNTS = {10, 50, 100, 1000}

function menus.give_money()
    local nodes = {
        title_row("GIVE MONEY"),
        row({text("Current: $" .. tostring(G.GAME and G.GAME.dollars or 0))}),
    }
    for _, amount in ipairs(MONEY_AMOUNTS) do
        nodes[#nodes + 1] = row({button("Give $" .. amount, "cs_give_money",
            {w = 6, colour = {0.8, 0.7, 0.2, 1}, ref = {amount = amount}})})
    end
    nodes[#nodes + 1] = row({button("Infinite Money", "cs_give_money",
        {w = 6, colour = {0.9, 0.5, 0.1, 1}, ref = {amount = 1e15}})})
    nodes[#nodes + 1] = row({button("Reset to $0", "cs_give_money", {w = 6, colour = G.C.RED, ref = {reset = true}})})
    if ui.status then
        nodes[#nodes + 1] = row({text(ui.status, 0.4, {0.4, 1, 0.4, 1})}, 0.05)
    end
    nodes[#nodes + 1] = row({nav_button("Back", "give")})
    return root(nodes)
end

G.FUNCS.cs_give_money = function(e)
    if require_run() then
        local ref = e.config.ref_table
        -- Applied immediately so the total shown in the menu is already correct
        ease_dollars(ref.reset and -G.GAME.dollars or ref.amount, true)
        ui.status = nil
    end
    refresh("give_money")
end

function menus.give_card()
    local function option(label, key, list)
        return row({cycle_button(label, key, list, "give_card", {w = 5, h = 0.8})}, 0.05)
    end
    local rank = find_option(RANKS, cfg.give_card_rank)
    local suit = find_option(SUITS, cfg.give_card_suit)
    local nodes = {
        title_row("GIVE CARD"),
        row({text("Current: " .. rank.name .. " of " .. suit.name)}),
        option("Rank", "give_card_rank", "ranks"),
        option("Suit", "give_card_suit", "suits"),
        option("Enhancement", "give_card_enhancement", "enhancements"),
        option("Seal", "give_card_seal", "seals"),
        option("Edition", "give_card_edition", "card_editions"),
        spacer(),
        row({button("Give Card", "cs_give_card", {w = 5, colour = G.C.GREEN})}),
    }
    if ui.status then
        nodes[#nodes + 1] = row({text(ui.status, 0.4, {0.4, 1, 0.4, 1})}, 0.05)
    end
    nodes[#nodes + 1] = row({nav_button("Back", "give")})
    return root(nodes)
end

G.FUNCS.cs_give_card = function()
    if require_run() then
        local rank = find_option(RANKS, cfg.give_card_rank)
        local suit = find_option(SUITS, cfg.give_card_suit)
        local ok, where = give_playing_card({
            rank = rank.key, suit = suit.key,
            enhancement = cfg.give_card_enhancement,
            seal = cfg.give_card_seal,
            edition = cfg.give_card_edition,
        })
        give_result(ok, rank.name .. " of " .. suit.name, ok and (" (to " .. where .. ")") or nil)
    end
    refresh("give_card")
end

----------------------------------------------
-- Steamodded config tab
----------------------------------------------

-- The config tab lives in Steamodded's own overlay, which pauses the game;
-- exit it properly before showing ours so the game is not left paused.
local function leave_other_overlay()
    if G.OVERLAY_MENU and not menu_is_open() then
        G.FUNCS.exit_overlay_menu()
    end
end

mod.config_tab = function()
    return {n = G.UIT.ROOT, config = {align = "cm", padding = 0.1, colour = G.C.CLEAR}, nodes = {
        row({text("Zoker's Mod Menu", 0.8)}),
        row({text("Press '" .. cfg.menu_key:upper() .. "' in-game or click below to open", 0.4)}),
        row({button("Open Mod Menu", "cs_open_main_menu_from_config", {w = 3})}, 0.2),
        row({
            text("Menu Key: "),
            button(cfg.menu_key:upper(), "cs_change_menu_key",
                {w = 1.2, h = 0.7, padding = 0.05, colour = {0.4, 0.6, 0.8, 1}}),
        }),
        create_toggle({label = "Disable mod", ref_table = cfg, ref_value = "mod_disabled",
            callback = function() save_config() end}),
    }}
end

G.FUNCS.cs_open_main_menu_from_config = function()
    leave_other_overlay()
    G.FUNCS.cs_open_main_menu()
end

function menus.key_capture()
    return root({
        title_row("PRESS NEW KEY", 0.6),
        row({text("Press any key to set as menu key", 0.4, {0.7, 0.7, 0.7, 1})}),
        row({text("Current: " .. cfg.menu_key:upper(), 0.4, {1, 1, 0, 1})}),
        row({button("Cancel", "cs_close_menu", {w = 2, h = 0.8, colour = G.C.RED})}, 0.2),
    }, 6, 4)
end

G.FUNCS.cs_change_menu_key = function()
    leave_other_overlay()
    open_menu("key_capture")
    ui.capturing_key = true
end

----------------------------------------------
-- Keyboard
----------------------------------------------

local RESERVED_KEYS = {}
for _, key in ipairs({"escape", "return", "kpenter", "space", "tab", "backspace", "lshift", "rshift",
    "lctrl", "rctrl", "lalt", "ralt", "up", "down", "left", "right"}) do
    RESERVED_KEYS[key] = true
end

local ref_key_press = Controller.key_press
function Controller:key_press(key)
    -- Choosing a new menu key
    if ui.capturing_key and menu_is_open() then
        if key == "escape" then
            close_menu()
        elseif not RESERVED_KEYS[key] then
            cfg.menu_key = key
            save_config()
            close_menu()
            log("Menu key changed to " .. key:upper())
        end
        return
    end

    -- Typing a stat value
    if ui.input and menu_is_open() then
        if key == "return" or key == "kpenter" then
            G.FUNCS.cs_input_confirm()
        elseif key == "escape" then
            G.FUNCS.cs_input_cancel()
        elseif key == "backspace" then
            ui.input.value = ui.input.value:sub(1, -2)
            refresh("input")
        else
            local digit = key:match("^kp(%d)$") or key:match("^%d$")
            if digit and #ui.input.value < 6 then
                ui.input.value = ui.input.value .. digit
                refresh("input")
            end
        end
        return
    end

    local ret = ref_key_press(self, key)

    if key == cfg.menu_key and not self.text_input_hook then
        if menu_is_open() then
            close_menu()
        elseif not G.OVERLAY_MENU and (G.STAGE == G.STAGES.RUN or G.STATE == G.STATES.MENU) then
            G.FUNCS.cs_open_main_menu()
        end
    end
    return ret
end

----------------------------------------------
-- Mouse
----------------------------------------------

-- Buttons where a right-click means "remove"
local RIGHT_CLICK_BUTTONS = {cs_picker_item = true, cs_deck_card = true}

local ref_queue_R_cursor_press = Controller.queue_R_cursor_press
function Controller:queue_R_cursor_press(x, y)
    if menu_is_open() then
        -- The cursor may be over a button's label, so look a few levels up
        local node = self.hovering and self.hovering.target
        for _ = 1, 4 do
            if not node then break end
            local handler = node.config and node.config.button
            if handler and RIGHT_CLICK_BUTTONS[handler] then
                ui.right_click = true
                G.FUNCS[handler](node)
                ui.right_click = false
                return
            end
            node = node.parent
        end
    end
    if ref_queue_R_cursor_press then
        return ref_queue_R_cursor_press(self, x, y)
    end
end

----------------------------------------------
-- Console commands (for a console mod such as DebugPlus)
----------------------------------------------

local function console_stat(key)
    return function(value)
        if set_stat(key, value) then
            save_config()
            log(STATS_BY_KEY[key].label .. " set to " .. cfg[key])
        else
            log("Expected a number")
        end
    end
end

cs_money = console_stat("starting_money")
cs_hands = console_stat("starting_hands")
cs_discards = console_stat("starting_discards")
cs_hand_size = console_stat("hand_size")
cs_hand_levels = console_stat("hand_levels")
cs_slots = console_stat("joker_slots")
cs_consumable_slots = console_stat("consumable_slots")

local function console_flag(key, label)
    return function(value)
        cfg[key] = value ~= false
        save_config()
        log(label .. (cfg[key] and " enabled" or " disabled"))
    end
end

cs_free_rerolls = console_flag("free_rerolls", "Free rerolls")
cs_custom_stats = console_flag("use_custom_stats", "Starting stats")
cs_starting_items = console_flag("use_starting_items", "Starting items")
cs_custom_deck = console_flag("use_custom_deck", "Custom deck")
function cs_enable_custom_deck() cs_custom_deck(true) end
function cs_disable_custom_deck() cs_custom_deck(false) end

-- Accepts 'j_joker' or just 'joker'
local function console_key(key, prefix, pool)
    key = tostring(key)
    if pool[key] then return key end
    if pool[prefix .. key] then return prefix .. key end
    log("Unknown item: " .. key)
end

function cs_add_joker(key, edition)
    key = console_key(key, "j_", G.P_CENTERS)
    if not key then return end
    table.insert(cfg.starting_jokers, {key = key, edition = find_option(JOKER_EDITIONS, edition).key})
    save_config()
    log("Added starting joker " .. key)
end

function cs_add_voucher(key)
    key = console_key(key, "v_", G.P_CENTERS)
    if not key or index_of(cfg.starting_vouchers, key) then return end
    table.insert(cfg.starting_vouchers, key)
    save_config()
    log("Added starting voucher " .. key)
end

function cs_add_tag(key)
    key = console_key(key, "tag_", G.P_TAGS)
    if not key or index_of(cfg.starting_tags, key) then return end
    table.insert(cfg.starting_tags, key)
    save_config()
    log("Added starting tag " .. key)
end

local function console_list(set)
    return function()
        local entry = catalog_set(set)
        for _, group_name in ipairs(entry.group_names) do
            for _, item in ipairs(entry.groups[group_name]) do
                print(item.key .. "  -  " .. item.name .. " [" .. group_name .. "]")
            end
        end
    end
end

cs_list_jokers = console_list("Joker")
cs_list_vouchers = console_list("Voucher")
cs_list_tags = console_list("Tag")

function cs_show()
    for _, stat in ipairs(STATS) do
        print(stat.label .. ": " .. cfg[stat.key])
    end
    print("Ante scaling: " .. cfg.ante_scaling .. "x")
    for _, toggle in ipairs(TOGGLES) do
        print(toggle.label .. ": " .. (cfg[toggle.key] and "on" or "off"))
    end
    print("Custom deck: " .. #cfg.custom_deck .. " cards")
    print("Starting jokers/vouchers/tags: " .. #cfg.starting_jokers .. "/"
        .. #cfg.starting_vouchers .. "/" .. #cfg.starting_tags)
end

function cs_open() G.FUNCS.cs_open_main_menu() end
cs_unlock_all = unlock_all

log("v" .. VERSION .. " loaded - press '" .. cfg.menu_key:upper() .. "' to open the menu")
