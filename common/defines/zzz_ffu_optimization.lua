--------------------------------------------------------------------------------
-- FFU performance defines
-- Based on HOI4 Multi-Optimization 1.0.7 (workshop 3796036936), integrated into FFU.
-- Loads after TFB_defines.lua and FFU's zz_*.lua (file name sorts last).
--
-- Lines marked "-- [FFU keeps]" are switched OFF on purpose: they would undo
-- visuals FFU sets itself (busier skies, lively seas, 3D cities, city lights,
-- trains, winter snow). Remove the marker to switch one back on.
--
-- Not taken from FPS BOOSTER (workshop 3765424442): its safe log/memory lines
-- are already below; the rest disables trees/shadows/fog of war/3D cities,
-- blanks terrain textures, removes ground snow and flooding from weather.txt
-- (gameplay), and makes the AI re-check templates/equipment/doctrines far less
-- often (slower AI). Disable both workshop mods when playing FFU.
--------------------------------------------------------------------------------
local function apply(t, k, v, vanilla)
	local tbl = NDefines[t]
	if not tbl then return end
	local c = tbl[k]
	if c == nil or type(v) ~= "number" or type(c) ~= "number" or v == vanilla then
		tbl[k] = v
	elseif v < vanilla then
		tbl[k] = math.min(c, v)
	else
		tbl[k] = math.max(c, v)
	end
end

--------------------------------------------------------------------------------
-- [1] GRAPHICS AND DRAW DISTANCES
-- Pure rendering. No effect on rules, AI or the simulation.
--------------------------------------------------------------------------------

-- Trees stop being drawn closer in
apply("NGraphics", "TREE_FADE_NEAR", 180.0, 250.0)                             -- 250.0
apply("NGraphics", "TREE_FADE_FAR", 220.0, 350.0)                              -- 350.0

-- Weather is the single most expensive map effect at low zoom
apply("NGraphics", "WEATHER_DISTANCE_CUTOFF", 400, 1500)                       -- 1500
apply("NGraphics", "WEATHER_DISTANCE_FADE_LENGTH", 150, 400)                   -- 400
apply("NGraphics", "WEATHER_PLAYBACK_RATE", 0.08, 0.15)                        -- 0.15
apply("NGraphics", "WEATHER_PLAYBACK_RATE_CUTOFF", 400, 500)                   -- 500

-- Buildings and map objects
-- [FFU keeps: FFU 3D city objects] apply("NGraphics", "MAP_BUILDINGS_SHRINK_DISTANCE", 100, 180)                  -- 180
-- [FFU keeps: FFU 3D map objects] apply("NGraphics", "DRAW_MAP_OBJECTS_CUTOFF", 250, 1100.0)                     -- 1100.0

-- Shadows and water refraction
apply("NGraphics", "DRAW_SHADOWS_CUTOFF", 150, 400)                            -- 400
apply("NGraphics", "DRAW_SHADOWS_FADE_LENGTH", 20, 50)                         -- 50

-- Unit icons group into stacks sooner. These three are the only keys here that
-- the parent mod also sets (cm_graphics.lua: 100 / 325.0 / 400); ours group
-- earlier, which is the entire point of the mod. Comment them out to hand the
-- decision back to the parent.
apply("NGraphics", "MAP_ICONS_GROUP_CAM_DISTANCE", 50.0, 90.0)                 -- vanilla 90.0, TNO 100
apply("NGraphics", "MAP_ICONS_STATE_GROUP_CAM_DISTANCE", 150.0, 180.0)         -- vanilla 180.0, TNO 325.0
apply("NGraphics", "MAP_ICONS_STRATEGIC_GROUP_CAM_DISTANCE", 280, 350)         -- vanilla 350, TNO 400
-- MAP_ICONS_COARSE_COUNTRY_GROUPING_DISTANCE is deliberately NOT set: the
-- source mod raises it to 280 while TNO already uses a tighter 200.
apply("NGraphics", "MAPICON_GROUP_PASSES", 4, 20)                              -- 20

-- GRADIENT_BORDERS_REFRESH_FREQ is deliberately left at vanilla 0.12. Its
-- comment - "how frequent is gradient borders repainting" - does not say
-- whether the number is a rate or an interval, and two optimisation mods move
-- it in opposite directions (Better Zoom Performance to 0.05, FPS BOOSTER to
-- 0.30). One of them is making borders repaint 2.4x MORE often. Until the
-- direction is established, this file does not touch it.

-- Arrow and order-line geometry
apply("NGraphics", "RAID_ARROW_NAVAL_SUBDIVISIONS", 6, 20)                     -- 20
apply("NGraphics", "RAID_ARROW_LAND_SUBDIVISIONS", 6, 20)                      -- 20
apply("NGraphics", "RAID_ARROW_BALLISTIC_MAX_SEGMENTS", 40, 100)               -- 100
apply("NGraphics", "RAID_ARROW_AIR_MAX_SEGMENTS", 40, 100)                     -- 100
apply("NGraphics", "UNIT_ARROW_DISTANCE_CUTOFF", 700, 875)                     -- 875
apply("NGraphics", "ORDER_MOVE_SMOOTHEN_PASSES", 1, 2)                         -- 2
apply("NGraphics", "ORDER_MOVE_SMOOTHNESS", 0.92, 0.99)                        -- 0.99

-- Naval clutter
apply("NGraphics", "NAVAL_COMBAT_DISTANCE_CUTOFF", 900, 1500)                  -- 1500
apply("NGraphics", "NAVAL_MISSION_ICONS_DISTANCE_CUTOFF", 1000, 1600)          -- 1600
apply("NGraphics", "NAVAL_MINES_DISTANCE_CUTOFF", 600, 800)                    -- 800

-- Infrastructure and tactical icons
apply("NGraphics", "AIRBASE_ICON_DISTANCE_CUTOFF", 700, 900)                   -- 900
apply("NGraphics", "NAVALBASE_ICON_DISTANCE_CUTOFF", 700, 900)                 -- 900
apply("NGraphics", "FACILITY_DISTANCE_CUTOFF", 700, 900)                       -- 900
apply("NGraphics", "RADAR_ICON_DISTANCE_CUTOFF", 800, 1100)                    -- 1100
apply("NGraphics", "RESISTANCE_MAP_ICON_DISTANCE_CUTOFF", 900, 1200)           -- 1200
apply("NGraphics", "DECISION_MAP_ICON_DISTANCE_CUTOFF", 750, 1000)             -- 1000
apply("NGraphics", "CRYPTOLOGY_MAP_ICON_DISTANCE_CUTOFF", 750, 1000)           -- 1000
apply("NGraphics", "RAILWAY_ICON_CUTOFF", 700, 900.0)                          -- 900.0
apply("NGraphics", "SUPPLY_ICON_CUTOFF", 700, 900.0)                           -- 900.0
apply("NGraphics", "CAPITAL_ICON_CUTOFF", 800, 1100)                           -- 1100

-- Front and order line geometry. The two intersection tests are labelled
-- "(optimization)" in vanilla itself and cost O(n) per drawn point; TNO runs
-- dozens of simultaneous fronts by the mid-70s.
apply("NGraphics", "ROOT_FRONT_MAX_INTERSECTION_TESTS_FRONT", 10, 30)          -- 30
apply("NGraphics", "ROOT_FRONT_MAX_INTERSECTION_TESTS_ORDER", 10, 25)          -- 25

-- Border meshes rebuild after a bigger territorial change instead of every 10
-- provinces. TNO redraws borders constantly through its warlord phases.
apply("NGraphics", "GRADIENT_BORDERS_FIELD_COUNTRY_REFRESH", 25, 10)           -- 10

-- 3D models and combat overlays
apply("NGraphics", "UNITS_DISTANCE_CUTOFF", 80, 120)                           -- 120
-- [FFU keeps: FFU zz_lively_seas.lua sets 900] apply("NGraphics", "SHIPS_DISTANCE_CUTOFF", 150, 240)                          -- 240
apply("NGraphics", "UNITS_ICONS_DISTANCE_CUTOFF", 700, 900)                    -- 900
apply("NGraphics", "LAND_COMBAT_DISTANCE_CUTOFF", 900, 1500)                   -- 1500
apply("NGraphics", "ADJACENCY_RULE_DISTANCE_CUTOFF", 900, 1700)                -- 1700
apply("NGraphics", "DRAW_REFRACTIONS_CUTOFF", 150, 250)                        -- 250
apply("NGraphics", "PROV_CONSTRUCTION_ICON_DISTANCE_CUTOFF", 300, 400)         -- 400
apply("NGraphics", "STATE_CONSTRUCTION_ICON_DISTANCE_CUTOFF", 600, 800)        -- 800
apply("NGraphics", "RESISTANCE_MAP_ICON_MODIFIERS_DISTANCE_CUTOFF", 350, 500)  -- 500
apply("NGraphics", "PROVINCE_ANIM_TEXT_DISTANCE_CUTOFF", 350, 500)             -- 500

-- City sprawl is decoration only; it stops being drawn much closer in.
-- [FFU keeps: FFU 3D city objects] apply("NGraphics", "CITY_SPRAWL_SHRINK_DISTANCE", 100, 220.0)                  -- 220.0 [FPS BOOSTER 0]
-- Province name labels and trade route lines
apply("NGraphics", "PROVINCE_NAME_DRAW_DISTANCE", 300, 500.0)                  -- 500.0 [FPS BOOSTER 250]
-- [FFU keeps: FFU zz_lively_seas.lua: busy convoy routes] apply("NGraphics", "TRADE_ROUTE_MAX_LINES", 3, 6)                              -- 6     [FPS BOOSTER 3]

-- Optional. FPS BOOSTER sets this to 0, which stops fog of war being drawn at
-- all. That is a real GPU saving and a real change to what you can read off
-- the map - unscouted ground stops looking unscouted. Left off by default
-- because it changes information, not just looks.
-- apply("NGraphics", "DRAW_FOW_CUTOFF", 0, 400)                                  -- 400

-- Wagons drawn per train. The railway network is dense in TNO and every wagon
-- is a separate drawn mesh.
-- [FFU keeps: FFU Living Roads] apply("NGraphics", "MAX_TRAIN_WAGON_COUNT", 2, 6)                              -- 6

-- Raid map icons are re-evaluated per frame; vanilla marks this PERFORMANCE
apply("NRaids", "MAX_TARGETS_TO_UPDATE_PER_FRAME", 25, 100)                    -- 100

-- Optional, costs flag sharpness. With 512 country tags the medium flag atlas
-- is the largest single texture the launcher builds. Uncomment on a GPU short
-- of VRAM; flags in portraits and the country selector get softer.
-- apply("NGraphics", "COUNTRY_FLAG_MEDIUM_TEX_MAX_SIZE", 512, 1024)              -- 1024

-- Post-processing glow. Vanilla keeps a night variant of each commented out,
-- so the pair below is the whole bloom pass; at 0 it stops being drawn. This
-- one is visible: lit cities and the sun off water lose their halo.
-- [Extreme Optimization Mod, workshop 3799636529]
-- [FFU keeps: FFU city lights] apply("NGraphics", "BLOOM_SCALE", 0, 0.9)                                      -- 0.9
-- [FFU keeps: FFU city lights] apply("NGraphics", "EMISSIVE_BLOOM_STRENGTH", 0, 1.0)                          -- 1.0

-- Dynamic snow and mud painting on the ground (Extreme Optimization Mod, map version only).
-- [FFU keeps: keeps winter snow on the map] apply("NGraphics", "POSTEFFECT_PER_PROVINCE_MIN_SNOW", 0, 0.1)                 -- 0.1
-- [FFU keeps: keeps winter snow on the map] apply("NGraphics", "POSTEFFECT_PER_PROVINCE_MAX_SNOW", 0, 0.2)                 -- 0.2
-- [FFU keeps: keeps winter snow on the map] apply("NGraphics", "POSTEFFECT_TOTAL_MAX_SNOW", 0, 0.05)                       -- 0.05

-- One drawn aircraft per N real ones. Source mods put these in NAir, which the
-- engine never reads; they live in NAirGfx.
-- [FFU keeps: FFU zz_lb_air.lua: busier skies] apply("NAirGfx", "BOMBERS_DIVISION_FACTOR", 200, 30)                           -- 30
-- [FFU keeps: FFU zz_lb_air.lua: busier skies] apply("NAirGfx", "FIGHTERS_DIVISION_FACTOR", 200, 30)                          -- 30
-- [FFU keeps: FFU air battle graphics] apply("NAirGfx", "MISSILES_DIVISION_FACTOR", 200, 60)                          -- 60
-- [FFU keeps: FFU air battle graphics] apply("NAirGfx", "TRANSPORT_DIVISION_FACTOR", 200, 30)                         -- 30
-- [FFU keeps: FFU air battle graphics] apply("NAirGfx", "AIRPLANES_CURVE_POINT_DENSITY", 0.5, 2.0)                    -- 2.0, lower = fewer midpoints

-- Combat animations, a separate set from the four factors above: vanilla's own
-- comment is "Number of fighters needed for a single instance of this
-- animation". One model now stands for thirty planes instead of one, so a
-- crowded air zone draws a fraction of the models it used to.
-- [Extreme Optimization Mod, workshop 3799636529]
-- [FFU keeps: FFU air battle graphics] apply("NAirGfx", "AIRPLANES_1_FIGHTER_PATROL_ANIM", 30, 1)                     -- 1
-- [FFU keeps: FFU air battle graphics] apply("NAirGfx", "AIRPLANES_3_FIGHTER_PATROL_ANIM", 90, 3)                     -- 3
-- [FFU keeps: FFU air battle graphics] apply("NAirGfx", "AIRPLANES_1_BOMBER_BOMBING_ANIM", 30, 1)                     -- 1
-- [FFU keeps: FFU air battle graphics] apply("NAirGfx", "AIRPLANES_3_BOMBER_BOMBING_ANIM", 90, 3)                     -- 3
-- [FFU keeps: FFU air battle graphics] apply("NAirGfx", "AIRPLANES_1_FIGHTER_VS_1_FIGHTER_ANIM", 30, 1)               -- 1
-- [FFU keeps: FFU air battle graphics] apply("NAirGfx", "AIRPLANES_3_FIGHTER_VS_3_FIGHTER_ANIM", 90, 3)               -- 3
-- [FFU keeps: FFU air battle graphics] apply("NAirGfx", "AIRPLANES_1_TRANSPORT_SUPPLY_ANIM", 30, 1)                   -- 1
-- [FFU keeps: FFU air battle graphics] apply("NAirGfx", "AIRPLANES_3_TRANSPORT_SUPPLY_ANIM", 90, 3)                   -- 3
-- [FFU keeps: FFU air battle graphics] apply("NAirGfx", "AIRPLANES_1_SCOUT_PLANE_PATROL_ANIM", 30, 1)                 -- 1
-- [FFU keeps: FFU air battle graphics] apply("NAirGfx", "AIRPLANES_3_SCOUT_PLANE_PATROL_ANIM", 90, 3)                 -- 3

-- The always-on general-to-frontline line is culled sooner. Source mod puts
-- this in NGraphics, where nothing reads it; it lives in NMapMode.
apply("NMapMode", "DEPLOYED_GENERAL_FRONT_LINE_MAX_CAMERA_HEIGHT", 150.0, 350.0) -- 350.0

--------------------------------------------------------------------------------
-- [2] LOGS, HISTORIES AND TICK SPREADING
-- Memory and CPU only. Shortens how long the game keeps records you can no
-- longer act on; no rule or AI decision reads any of it.
--------------------------------------------------------------------------------

apply("NGame", "COMBAT_LOG_MAX_MONTHS", 3, 12)                                 -- 12
apply("NGame", "MESSAGE_TIMEOUT_DAYS", 14, 60)                                 -- 60
apply("NResistance", "GARRISON_LOG_MAX_MONTHS", 3, 12)                         -- 12
apply("NNavy", "CONVOY_LOSS_HISTORY_TIMEOUT_MONTHS", 3, 24)                    -- 24
apply("NNavy", "NAVAL_COMBAT_RESULT_TIMEOUT_YEARS", 0.25, 2)                   -- 2
apply("NNavy", "NAVAL_ACCIDENTS_DAYS_TO_LIVE", 30, 120)                        -- 120
apply("NMilitary", "GENERATE_AI_DIV_COMMAND_HISTORY_ENTRIES", false, true)     -- true

apply("NGame", "AIR_LOG_TIMEOUT_HOURS", 12, 24)                                -- 24

-- Divisional history: entries are written and stored per division for the
-- whole game. Raising the thresholds means fewer of them, nothing else.
apply("NMilitary", "VPS_FOR_HISTORY_ENTRY", 10, 3)                             -- 3
apply("NMilitary", "VPS_FOR_HIGH_HISTORY_ENTRY", 25, 8)                        -- 8
apply("NMilitary", "CASUALTY_COUNT_FOR_HISTORY_ENTRY", 200000, 40000)          -- 40000

-- EVENT_PROCESS_OFFSET (vanilla 20) is deliberately NOT raised. Spreading
-- event checks over more days is the same kind of call-rate cut as block [4],
-- neither source mod touches it, and in an event-driven parent mod a week's
-- delay on a fired event is felt directly.
-- Wait longer before the game drops your speed or pauses on lag
apply("NGame", "LAG_DAYS_FOR_LOWER_SPEED", 60, 10)                             -- 10
apply("NGame", "LAG_DAYS_FOR_PAUSE", 100, 25)                                  -- 25

--------------------------------------------------------------------------------
-- [3] AI: FEWER ENTITIES, NOT SLOWER THINKING
--
-- An earlier version of this block throttled how often the AI re-evaluates
-- templates, doctrines, research and diplomacy. That is the cheapest saving
-- available and it is also the one the player feels, because an AI that
-- rechecks its templates every 30 days fields obsolete divisions for a month.
-- It has been removed.
--
-- What is left reduces the NUMBER of things the simulation has to carry -
-- divisions, templates, equipment variants, task forces - which costs the AI
-- nothing in reaction speed. Sources are named per line:
--   [BA]   Better AI 1.15            (workshop 3369706283)
--   [SM]   Sheep's Mod               (workshop 3265939166)
--   [BOTH] both mods, independently, in the same direction
-- Values are ours; the tag records who else moved the key off vanilla.
--------------------------------------------------------------------------------

-- Do not raise new divisions while the ones in the field are under-equipped.
-- Vanilla's own comment: "Cancel unit production if below this to get
-- resources out to units in the field". Better AI's 0.80, not the 0.85 an
-- earlier version used: in a long war the AI's field strength sits between
-- 70 and 85 for months, and at 0.85 it stopped raising divisions at all.
apply("NAI", "MIN_FIELD_STRENGTH_TO_BUILD_UNITS", 0.80, 0.7)                   -- 0.7  [BA 0.80]

-- A template nobody is fielding stops reserving equipment for itself.
-- [SM ships this at 0, commented out]
apply("NAI", "LAND_DESIGN_DEMAND_UNUSED_TEMPLATE", 0, 1)                       -- 1
-- Obsolete kit goes to garrisons instead of the front. [SM used 300000]
apply("NAI", "LOW_PRIO_TEMPLATE_BONUS_FOR_GARRISONS", 50000, 1000)             -- 1000
-- Retire dead templates sooner, so fewer of them are carried around.
apply("NAI", "REMOVE_OBSOLETE_TEMPLATE_DAYS", 90, 180)                         -- 180

-- Equipment variants: how much XP the AI must bank before it designs another
-- one. Raising this cuts the number of distinct variants the production and
-- stockpile code tracks - but an AI that never designs a variant fields base
-- equipment with no modules, which is markedly weaker. Six mods were compared
-- here and the land cutoff is the only one where any of them raises it too
-- (Smarter Ai and Expert AI both 50), so that is where this stops.
apply("NAI", "DEFAULT_MODULE_VARIANT_CREATION_XP_CUTOFF_LAND", 50, 35)         -- 35   [Smarter 50, Expert 50, BM 20]
-- NAVY and AIR are left at vanilla on purpose. Every mod measured moves them
-- DOWN (navy: Smarter 25, Expert 25, BM 30, Better AI 30 against vanilla 50;
-- air: BM and Better AI 15, the rest keep 25). An earlier version of this file
-- set 80 and 50 - alone, and against all of them - for a saving of a handful
-- of variants per country. Not worth the equipment quality.
-- DESIRE_USE_XP_TO_UPDATE_LAND_TEMPLATE is left at vanilla 2.0. The one mod
-- with an opinion here (Sheep's) raises it to 25.0, twelve times up. Halving
-- it, as this file used to, slows how fast the AI modernises its divisions and
-- saves almost nothing.

-- Fleet sizes are left at vanilla on purpose. An earlier version took the AI
-- mods' larger task forces (NAVY_PREFERED_MAX_SIZE 45, SCREEN_TASKFORCE_MAX_
-- SHIP_COUNT 24, MAX_CAPITALS_PER_AUTO_TASK_FORCE 20, CARRIER_TASKFORCE_MAX_
-- CARRIER_COUNT 6 - Better AI and Sheep's both raise all four). The saving is
-- the smallest in this block - a few dozen task forces fewer to iterate - and
-- what the keys change is how the AI fights at sea: bigger stacks win battles
-- but cover fewer sea zones. That is a behaviour choice, which belongs to the
-- parent mod or to an AI mod loaded below this one, not to an optimisation.

-- Army: fewer divisions pulled into each combat and each front. [BOTH]
apply("NAI", "RESERVE_TO_COMMITTED_BALANCE", 0.2, 0.3)                         -- 0.3  [BA 0.2, SM 0.15]
apply("NSupply", "AI_FRONT_DIVISIONS_PER_SUPPLY_POINT", 0.85, 1.0)             -- 1.0  [BOTH 0.85]
apply("NAI", "ENTRENCHMENT_WEIGHT", 4.0, 2.0)                                  -- 2.0  [BOTH 4.0]
-- Vanilla's comment: switch to standard cohesion means "less moving around". [BA]
apply("NAI", "MIN_AI_UNITS_PER_TILE_FOR_STANDARD_COHESION", 2.0, 1.5)          -- 1.5
-- Army leaders: stop the AI reshuffling generals between armies every few
-- days. The assignment pass rescores every leader for every army; with a
-- mild 1.2 bonus for the sitting leader, small skill or trait changes flip
-- the winner and the AI swaps commanders back and forth (each swap also
-- rebuilds the army's modifiers). A strong keep-bonus and a strong penalty
-- for poaching an assigned leader make the first good pick stick. [FFU]
apply("NAI", "ARMY_LEADER_ASSIGN_KEEP_CURRENT_LEADER_FACTOR", 4.0, 1.2)       -- 1.2
apply("NAI", "ARMY_LEADER_ASSIGN_DONT_STEAL_OTHER_FACTOR", 0.2, 0.75)         -- 0.75
-- Generals stay at an idle HQ longer before being pulled out again.
apply("NAI", "ARMY_LEADER_ASSIGN_WITHDRAW_DAYS", 30, 7)                       -- 7
-- AIFC_UNIT_RATIO_BASE is left at vanilla 0.15. An earlier version took Better
-- AI's 0.10; that is a share of the surplus divisions handed to offensives,
-- not an amount of computation, so it thinned every AI attack by a third and
-- saved nothing measurable.

-- Naval target re-evaluation. This is the one cadence family kept, because
-- it is the sea AI picking regions, not the army AI reacting to the player,
-- and both mods (raids) or Better AI (the rest) raise it themselves.
apply("NAI", "RAIDS_CREATE_FREQUENCY_DAYS", 20, 7)                             -- 7    [BOTH 20]
apply("NAI", "CONVOY_RAIDING_TARGET_RECALC_DAYS", 30, 15)                      -- 15   [BA 30]
apply("NAI", "STRIKE_FORCE_TARGET_RECALC_DAYS", 20, 5)                         -- 5    [BA 20]
apply("NAI", "AI_OBJECTIVE_DEFAULT_TARGET_RECALC_DAYS", 20, 5)                 -- 5    [BA 20]

--------------------------------------------------------------------------------
-- [5] AI: HOW BIG ONE EVALUATION IS
--
-- Both source mods trade these against block [4]: they cap a search so a
-- single pass gets cheaper, then spend the saving on running the pass more
-- often. Taking the cap and NOT the extra passes is a saving on both sides,
-- and the cap is where the quality cost is smallest - the AI still reaches
-- its conclusion, it just stops considering candidates it was never going
-- to pick.
--
-- Note on reading the source mods: a smaller number is not automatically a
-- tighter search. FRONT_CUTOFF_MIN_EDGE_PROXIMITY (vanilla 2, both mods 1)
-- looks like a tightening and is the opposite - it is the minimum distance to
-- the front edge at which a cutoff opportunity is considered, so lowering it
-- admits MORE candidates. It is not taken. Every key below was read against
-- its vanilla comment, not its number.
--------------------------------------------------------------------------------

-- AI force concentration pathfinding. Vanilla's own comment: "Only allow paths
-- with total cost <= this. WARNING: increasing this value may cause stuttering
-- and other performance issues (since AIFC will evaluate larger areas)." So
-- lowering it is the documented direction, and Better AI lowers it to 5 while
-- separately raising the AIFC frequency; we take the cap and leave the
-- frequency at vanilla.
apply("NAI", "AIFC_PATH_MAX_COST", 5.0, 7.0)                                   -- 7.0  [BA 5]

-- MICRO_POCKET_SIZE is deliberately left at vanilla 4. An earlier version of
-- this file set 3, on the reading that micro-ing fewer pockets is cheaper.
-- That reading is not safe: vanilla's comment - "Pockets with a size equal to
-- or lower than this will be microed by the AI, FOR EFFICIENCY" - says micro
-- is the cheap path for a small pocket, not the expensive one, in which case
-- raising the number is the saving. BM Frontline AI sets 8 in the live NAI
-- table (and 6 again in NMilitary, where it does nothing), Sheep's sets 3.
-- Two mods, opposite directions, and a comment that reads both ways: left alone.

-- Naval production churn: never swap a hull already on the slipway for a newer
-- design. Pairs with REFIT_SHIP_RELUCTANCE in block [4].
apply("NAI", "PRODUCTION_MAX_PROGRESS_TO_SWITCH_NAVAL", 0, 0.1)                -- 0.1  [BA 0, Expert 0.001, BM 0]
-- Same idea for anything expensive: finish the item instead of switching away
-- from it. Vanilla: "If produced item is expensive (producing less than
-- one/week), wait to finish item if progress is above this."
apply("NAI", "PRODUCTION_WAIT_TO_FINISH_IF_EXPENSIVE", 0.02, 0.1)              -- 0.1  [BA 0.02, BM 0.02]

-- Carriers more than half a year from launch drop out of the carrier-plane
-- want calculation instead of being counted and re-counted.
apply("NAI", "CARRIER_CAPACITY_IN_PRODUCTION_MAX_DAYS_LEFT_TO_INCLUDE_FACTOR", 180, 365) -- 365 [BA 180]

-- Optional. Doubling naval invasion preparation (vanilla 60 days) means fewer
-- invasions launched, and each invasion costs transport paths, a new front and
-- often a retreat. BM Frontline AI sets 120, but writes it into the wrong
-- table, so its own copy never applies; 90 is the moderate end of the same
-- idea. Off by default because it does slow the AI down, it does not just make
-- it cheaper.
-- apply("NNavy", "NAVAL_INVASION_PREPARE_DAYS", 90, 60)                          -- 60   [BM 120, dead line]

-- Optional. Vanilla: "Percentage of how much fronts should request from other
-- lower priority fronts, 0 means once a front gets hold of a unit it stays
-- there forever until its demand is reduced, CONTROLS SHUFFLING OF UNITS."
-- Division shuffling between fronts is one of the heaviest things the army AI
-- does - every move is a path plus a supply recalculation. Neither source mod
-- touches this key; both leave it at 0.5. Lowering it to 0.35 means a hot
-- front pulls fewer divisions away from a quiet one, which is a saving and
-- also a slower reinforcement. Smarter Ai takes it all the way down to 0.1;
-- 0.35 is the cautious end of that, so it is on by default now that a mod
-- has committed to the direction.
apply("NAITheatre", "AI_THEATRE_DISTRIBUTION_MAX_PERCENT_UNMET_DEMAND_PER_FRONT", 0.35, 0.5) -- 0.5  [Smarter Ai 0.1]

-- Optional, and the one place in this block where the cap does cost the AI
-- something real. Vanilla: "The X fronts with highest AIFC score are considered
-- for AI force concentration." Dropping 4 -> 3 cuts a quarter of the AIFC work
-- per country per pass, across every country at war, but it also means one
-- fewer simultaneous offensive effort. Neither source mod touches it.
-- apply("NAI", "AIFC_MAX_NR_FRONTS", 3, 4)                                       -- 4

--------------------------------------------------------------------------------
-- [4] AI: HOW OFTEN IT RE-CHECKS ITSELF
--
-- Only keys whose call rate a source mod cuts ITSELF. Twelve keys an earlier
-- version of this file raised on our own judgement - the CHECK_BEST family,
-- unit roles, attached wings, naval goals, supply bottlenecks, the equipment
-- market, trade routes, diplomatic offers, raid target evaluation - are gone.
-- Neither Better AI nor Sheep's touches them, so raising them was our guess
-- against two mods that had read the same table and left them alone.
--
-- The naval target re-evaluation group lives in block [3], with the other
-- keys Better AI raises.
--------------------------------------------------------------------------------

-- Air priorities. The two mods disagree - Sheep's raises it to 7, Better AI
-- lowers it to 3 - so this takes the less frequent of the two, which is
-- Sheep's own tested number rather than a midpoint invented here.
apply("NAI", "DAYS_BETWEEN_AIR_PRIORITIES_UPDATE", 7, 4)                       -- 4    [SM 7, BA 3]

-- Ship refits are the largest single source of AI production churn. Sheep's
-- sets 5000, which is "never refit anything"; 120 keeps refits possible for a
-- genuinely obsolete hull without the AI reshuffling its yards every month.
apply("NAI", "REFIT_SHIP_RELUCTANCE", 120, 28)                                 -- 28   [SM 5000]

-- Resurrected from a dead line. Sheep's writes
-- "NDefines.MIN_INVASION_ORG_FACTOR_TO_EXECUTE = 0.7" with no NAI table, so
-- its own copy does nothing; Better AI sets the same key correctly at 0.8.
-- Both therefore want the AI to hold an invasion until its troops are ready.
-- A launched-too-early invasion costs a transport path, a new front and a
-- retreat, so this is the one dead line worth carrying forward.
apply("NAI", "MIN_INVASION_ORG_FACTOR_TO_EXECUTE", 0.8, 0.4)                   -- 0.4  [BM 0.85, BA 0.8, SM 0.7 dead]

--------------------------------------------------------------------------------
-- Deliberately NOT taken:
--   NFocus.MAX_SAVED_FOCUS_PROGRESS   - TNO sets 20 on purpose; a rule, not a knob
--   NGame.GAME_SPEED_SECONDS          - changes pacing, not cost
--   handsoff_autorun.txt              - runs debug_assert and forces gamespeed 5
--   the SOO game rule and its spirit  - its trigger is false outside 1936, and
--                                       the spirit is -250% factory output
--   RESEARCH_DAYS_BETWEEN_WEIGHT_UPDATE, AIFC_UPDATE_FREQUENCY_DAYS,
--   AIFC_UNIT_NUDGE_FREQUENCY_DAYS, UPDATE_SUPPLY_MOTORIZATION_FREQUENCY_HOURS,
--   UPGRADE_DIVISION_RELUCTANCE   - cadence keys BOTH source mods make MORE
--                                   frequent, not less; going the other way
--                                   would be our guess against their testing
--   HOURS_BETWEEN_ENCIRCLEMENT_DISCOVERY, REINFORCEMENT_REQUEST_DAYS_FREQUENCY
--                                 - delaying these is what "dumber AI" means
--   FRONT_EVAL_UNIT_ACCURACY, MAX_MICRO_ATTACKS_PER_ORDER,
--   PLAN_MIN_AUTOMATED_EMPTY_POCKET_SIZE, MIN_PLAN_VALUE_TO_MICRO_INACTIVE,
--   RESEARCH_DAYS_BETWEEN_WEIGHT_UPDATE, VARIANT_CREATION_XP_RESERVE_*
--                                     - both source mods agree on these, and
--                                       all six INCREASE work per tick
--------------------------------------------------------------------------------
