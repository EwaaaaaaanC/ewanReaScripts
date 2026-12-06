-- @description Detect Duplicate Marker Names (entire project)
-- @author ewan
-- @version 0.7
-- @about
--   Returns duplicate marker names in console. Used to prevent assets with duplicate names on render.

local retval, num_markers, num_regions = reaper.CountProjectMarkers(0)
local totalMarkers = num_markers + num_regions

local markersNames = {}
local markersPos = {}

-- 1. Collect all project markers (skipping regions)
for i = 0, totalMarkers - 1 do
    local _, isrgn, pos, _, name, markrgnindex = reaper.EnumProjectMarkers(i)
    if not isrgn then
        local entry = {
            id = markrgnindex,
            name = name,
            pos = pos,
            time_str = reaper.format_timestr(pos, "")
        }
        
        -- Group by name (skip unnamed markers)
        if name ~= "" then
            markersNames[name] = markersNames[name] or {}
            table.insert(markersNames[name], entry)
        end
        
        -- Group by exact position (rounded to 6 decimal places to avoid float drift)
        local pos_key = string.format("%.6f", pos)
        markersPos[pos_key] = markersPos[pos_key] or {}
        table.insert(markersPos[pos_key], entry)
    end
end

reaper.ClearConsole()
local found_any = false

-- 2. Output Duplicate Names
reaper.ShowConsoleMsg(":) :) :) Detecting Duplicate Markers... (: (: (:\n")
for name, list in pairs(markersNames) do
    if #list > 1 then
        found_any = true
        reaper.ShowConsoleMsg(string.format('\ndetected "%s" %d times)\n', name, #list))
        for _, m in ipairs(list) do
            reaper.ShowConsoleMsg(string.format("  - Marker #%d at %s\n", m.id, m.time_str))
        end
    end
end

if not found_any then
    reaper.ShowConsoleMsg("\nNo duplicate markers found.\n")
end

