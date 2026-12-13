-- Run outside the game with Lua 5.1 or LuaJIT.
-- luajit tests/offline-combat.lua /path/to/unpacked/sim_offline_combat.script
-- Input must be the trusted Anomaly game script. It runs in this Lua process.
-- This test exercises candidate selection. It never simulates damage or edits saves.
local input = assert(arg and arg[1], "Pass the path to the unpacked sim_offline_combat.script")
local file = assert(io.open(input, "rb"))
local source = file:read("*a")
file:close()

WARFARE = false
clsid = setmetatable({}, {__index = function(_, k) return k end})
local settings = {
    ["alife/general/offline_combat"] = "full",
    ["alife/general/alife_stalker_pop"] = 1,
    ["alife/general/alife_mutant_pop"] = 1.5
}
ui_options = { get = function(k) return settings[k] end }
ini_sys = { r_bool_ex = function() return true end } -- all test squads are common
game_relations = { is_factions_enemies = function(a,b)
    return (a == "greh" and b == "dolg") or (b == "greh" and a == "dolg")
end }
task_manager = { get_task_manager = function() return {task_info={}} end }
function get_object_story_id() return nil end
function empty_table(t) for k in pairs(t) do t[k] = nil end end
function ResetTimeEvent() end
function printdbg() end
local hooks = {}
function RegisterScriptCallback(name, cb) hooks[name] = cb end
function UnregisterScriptCallback(name, cb)
    if hooks[name] == cb then hooks[name] = nil end
end
-- Both squads remain assigned to the same smart terrain. Force a reproducible
-- iteration order, with the squad in the crowded level tested first.
function shuffle_table(t) table.sort(t) end
SIMBOARD = { squads = {} }
function alife()
    return { object = function(_, id) return SIMBOARD.squads[id] end }
end

-- Map ID and local X,Z coordinates rounded to centimetres from the installed graph.
local vertex = {
    [668]  = {3,  81.22, -134.46}, -- Garbage
    [870]  = {3,-261.10,  229.39}, -- Garbage exit towards Wild Territory
    [1963] = {8,  80.92, -149.47}  -- Wild Territory
}
function game_graph()
    return {vertex = function(_, id)
        return {level_id = function() return vertex[id][1] end}
    end}
end
local function place(s, id)
    s.m_game_vertex_id = id
    s.position = {x=vertex[id][2], z=vertex[id][3]}
end
local function create(id, community, v)
    local s = {
        id=id, common=true, online=false,
        clsid=function() return clsid.online_offline_group_s end,
        section_name=function() return community end,
        get_squad_community=function() return community end,
        npc_count=function() return 1 end
    }
    place(s, v)
    SIMBOARD.squads[id] = s
    return s
end

-- Export only the local rescan function to the test harness.
local scan = assert(loadstring(source .. "\nreturn coordinator\n", "@" .. input))()
assert(type(scan) == "function", "Missing coordinator in this version of the script")
local calls = 0
function simulate_battle() calls = calls + 1 end
local function probe(s)
    calls = 0
    if settings["alife/general/offline_combat"] == "full" then
        hooks.squad_on_update(s)
    else
        hooks.smart_terrain_on_update({id=5})
    end
    return calls
end
local function setup(count)
    empty_table(SIMBOARD.squads)
    empty_table(opponents)
    SIMBOARD.smarts = {[5]={squads={[1]=true,[2]=true}}}
    local a = create(1, "greh", 668)
    local b = create(2, "dolg", 870)
    for i=3,count do create(i, "other", 870) end
    return a,b
end

-- Each test starts with 40 squads on map 3. That leaves 39 after the
-- crossing, so the population check stays open on map 3 throughout.
local failed = 0
for _,mode in ipairs({"full","on_smarts_only"}) do
    settings["alife/general/offline_combat"] = mode
    local function expect(label, s, wanted)
        local result = probe(s)
        local ok = result == wanted
        if not ok then failed = failed + 1 end
        print(string.format("%-15s %-30s expected %d  actual %d  %s",
            mode, label, wanted, result, ok and "PASS" or "FAIL"))
    end
    local a,b = setup(40)
    place(b, 668)
    b.position.x = a.position.x + 19
    scan()
    expect("nearby enemies on same map", a, 1)
    b.position.x = a.position.x + 20
    expect("exact 20 m boundary", a, 0)
    a,b = setup(40)
    scan()
    expect("far apart before crossing", a, 0)
    place(b, 1963)
    expect("separate maps before rescan", a, 0)
    scan()
    expect("separate maps after rescan", a, 0)
end
print(string.format("%d of 10 checks failed", failed))
-- Stock Anomaly 1.5.2 and 1.5.3 reproduce three failures in this setup.
-- A correct level check should pass all ten without disabling valid combat.
-- Report the stock Full-mode population boundary separately from the tests.
-- These measurements are descriptive so tuning can be evaluated independently.
settings["alife/general/offline_combat"] = "full"
for _, count in ipairs({23,36,38,39}) do
    local a,b = setup(count)
    place(b, 668)
    b.position.x = a.position.x + 19
    scan()
    print(string.format("Full mode, %d eligible, 19 m apart, %d battle calls", count, probe(a)))
end

if failed > 0 then os.exit(1) end
