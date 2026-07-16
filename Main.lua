ReUI.Require
{
    "ReUI.Core >= 1.1.0",
    "ReUI.Actions >= 1.2.0",
}

function Main(isReplay)
    -- ================================================================
    -- CUSTOM SELECTION TABLES
    -- Keys are entity ID strings, values are unit objects.
    -- Stores units added via custom hotkeys.
    -- ================================================================
    local customMmlSniper = {}
    local customDirectFire = {}
    local customLandAA = {}
    local customShieldsDeceivers = {}

    local customGroups = {
        mmlSniper = customMmlSniper,
        directFire = customDirectFire,
        landAA = customLandAA,
        shieldsDeceivers = customShieldsDeceivers,
    }

    -- ================================================================
    -- HELPERS
    -- ================================================================

    local function GetEntityId(unit)
        local ok, eid = pcall(function() return unit:GetEntityId() end)
        if ok then return eid end
        return nil
    end

    -- A custom assignment takes priority over category matching. This lets a
    -- unit be moved into one selection group without appearing in the others.
    local function IsAssignedToAnotherGroup(eid, groupName)
        for name, group in customGroups do
            if name ~= groupName and group[eid] then
                return true
            end
        end
        return false
    end

    local function AddSelectedToGroup(groupName)
        local sel = GetSelectedUnits()
        if not sel then return end

        local targetGroup = customGroups[groupName]
        for _, unit in sel do
            local eid = GetEntityId(unit)
            if eid then
                -- Remove this unit from every group first, so custom groups
                -- remain mutually exclusive.
                for _, group in customGroups do
                    group[eid] = nil
                end
                targetGroup[eid] = unit
            end
        end
    end

    local function IsUnitOnScreen(unit)
        if unit == nil or IsDestroyed(unit) then return false end
        local ok, pos = pcall(function() return unit:GetPosition() end)
        if not ok or not pos then return false end

        local worldview = import('/lua/ui/game/worldview.lua').viewLeft
        if not worldview then return false end

        local okProj, screenPos = pcall(function() return worldview:Project(pos) end)
        if not okProj or not screenPos then return false end

        local left = worldview.Left()
        local right = worldview.Right()
        local top = worldview.Top()
        local bottom = worldview.Bottom()

        local x = screenPos.x or screenPos[1]
        local y = screenPos.y or screenPos[2]

        if x and y and x >= left and x <= right and y >= top and y <= bottom then
            return true
        end
        return false
    end

    -- ================================================================
    -- CATEGORY FILTERS
    -- ================================================================

    -- MML / Sniper: (MOBILE * SILO * BUILTBYTIER3FACTORY * LAND) + SNIPER
    local function IsMmlSniper(unit)
        if unit == nil or IsDestroyed(unit) then return false end
        local ok, bp = pcall(function() return unit:GetBlueprint() end)
        if not ok or not bp then return false end
        local cats = bp.CategoriesHash
        if not cats then return false end

        local isMml = cats['MOBILE'] ~= nil
            and cats['SILO'] ~= nil
            and cats['BUILTBYTIER3FACTORY'] ~= nil
            and cats['LAND'] ~= nil

        local isSniper = cats['SNIPER'] ~= nil

        return isMml or isSniper
    end

    -- Direct Fire: MOBILE * LAND * DIRECTFIRE * BUILTBYTIER3FACTORY - ENGINEER - SNIPER
    local function IsDirectFire(unit)
        if unit == nil or IsDestroyed(unit) then return false end
        local ok, bp = pcall(function() return unit:GetBlueprint() end)
        if not ok or not bp then return false end
        local cats = bp.CategoriesHash
        if not cats then return false end

        return cats['MOBILE'] ~= nil
            and cats['LAND'] ~= nil
            and cats['DIRECTFIRE'] ~= nil
            and cats['BUILTBYTIER3FACTORY'] ~= nil
            and cats['ENGINEER'] == nil
            and cats['SNIPER'] == nil
    end

    -- Land AA: MOBILE * LAND * ANTIAIR - DIRECTFIRE - ENGINEER
    local function IsLandAA(unit)
        if unit == nil or IsDestroyed(unit) then return false end
        local ok, bp = pcall(function() return unit:GetBlueprint() end)
        if not ok or not bp then return false end
        local cats = bp.CategoriesHash
        if not cats then return false end

        return cats['MOBILE'] ~= nil
            and cats['LAND'] ~= nil
            and cats['ANTIAIR'] ~= nil
            and cats['DIRECTFIRE'] == nil
            and cats['ENGINEER'] == nil
    end

    -- Shields / Deceivers: (BUILTBYTIER3FACTORY * STEALTHFIELD * MOBILE - EXPERIMENTAL) + (MOBILE * SHIELD * BUILTBYTIER3FACTORY * LAND - DIRECTFIRE)
    local function IsShieldsDeceivers(unit)
        if unit == nil or IsDestroyed(unit) then return false end
        local ok, bp = pcall(function() return unit:GetBlueprint() end)
        if not ok or not bp then return false end
        local cats = bp.CategoriesHash
        if not cats then return false end

        local isStealth = cats['BUILTBYTIER3FACTORY'] ~= nil
            and cats['STEALTHFIELD'] ~= nil
            and cats['MOBILE'] ~= nil
            and cats['EXPERIMENTAL'] == nil

        local isShield = cats['MOBILE'] ~= nil
            and cats['SHIELD'] ~= nil
            and cats['BUILTBYTIER3FACTORY'] ~= nil
            and cats['LAND'] ~= nil
            and cats['DIRECTFIRE'] == nil

        return isStealth or isShield
    end

    -- ================================================================
    -- ADD TO CUSTOM BINDINGS FUNCTIONS
    -- ================================================================

    local function AddToMmlSniper(_sel)
        AddSelectedToGroup('mmlSniper')
    end

    local function AddToDirectFire(_sel)
        AddSelectedToGroup('directFire')
    end

    local function AddToLandAA(_sel)
        AddSelectedToGroup('landAA')
    end

    local function AddToShieldsDeceivers(_sel)
        AddSelectedToGroup('shieldsDeceivers')
    end

    -- ================================================================
    -- SELECT FUNCTIONS
    -- ================================================================

    local function SelectMmlSniper(_sel)
        local ok, allUnits = pcall(function()
            return ReUI.Units.Get(categories.ALLUNITS)
        end)
        if not ok or not allUnits then return end

        local toSelect = {}
        local selectedIds = {}

        local function AddToSelect(unit)
            local eid = GetEntityId(unit)
            if eid and not selectedIds[eid] then
                selectedIds[eid] = true
                table.insert(toSelect, unit)
            end
        end

        -- 1. Default matching units that are onscreen
        for _, unit in allUnits do
            local eid = GetEntityId(unit)
            if IsMmlSniper(unit) and eid and not IsAssignedToAnotherGroup(eid, 'mmlSniper') and IsUnitOnScreen(unit) then
                AddToSelect(unit)
            end
        end

        -- 2. Custom bound units that are onscreen and alive
        for eid, unit in customMmlSniper do
            if IsDestroyed(unit) then
                customMmlSniper[eid] = nil
            elseif IsUnitOnScreen(unit) then
                AddToSelect(unit)
            end
        end

        if table.getn(toSelect) > 0 then
            SelectUnits(toSelect)
        else
            SelectUnits({})
        end
    end

    local function SelectDirectFire(_sel)
        local ok, allUnits = pcall(function()
            return ReUI.Units.Get(categories.ALLUNITS)
        end)
        if not ok or not allUnits then return end

        local toSelect = {}
        local selectedIds = {}

        local function AddToSelect(unit)
            local eid = GetEntityId(unit)
            if eid and not selectedIds[eid] then
                selectedIds[eid] = true
                table.insert(toSelect, unit)
            end
        end

        -- 1. Default matching units that are onscreen
        for _, unit in allUnits do
            local eid = GetEntityId(unit)
            if IsDirectFire(unit) and eid and not IsAssignedToAnotherGroup(eid, 'directFire') and IsUnitOnScreen(unit) then
                AddToSelect(unit)
            end
        end

        -- 2. Custom bound units that are onscreen and alive
        for eid, unit in customDirectFire do
            if IsDestroyed(unit) then
                customDirectFire[eid] = nil
            elseif IsUnitOnScreen(unit) then
                AddToSelect(unit)
            end
        end

        if table.getn(toSelect) > 0 then
            SelectUnits(toSelect)
        else
            SelectUnits({})
        end
    end

    local function SelectLandAA(_sel)
        local ok, allUnits = pcall(function()
            return ReUI.Units.Get(categories.ALLUNITS)
        end)
        if not ok or not allUnits then return end

        local toSelect = {}
        local selectedIds = {}

        local function AddToSelect(unit)
            local eid = GetEntityId(unit)
            if eid and not selectedIds[eid] then
                selectedIds[eid] = true
                table.insert(toSelect, unit)
            end
        end

        -- 1. Default matching units that are onscreen
        for _, unit in allUnits do
            local eid = GetEntityId(unit)
            if IsLandAA(unit) and eid and not IsAssignedToAnotherGroup(eid, 'landAA') and IsUnitOnScreen(unit) then
                AddToSelect(unit)
            end
        end

        -- 2. Custom bound units that are onscreen and alive
        for eid, unit in customLandAA do
            if IsDestroyed(unit) then
                customLandAA[eid] = nil
            elseif IsUnitOnScreen(unit) then
                AddToSelect(unit)
            end
        end

        if table.getn(toSelect) > 0 then
            SelectUnits(toSelect)
        else
            SelectUnits({})
        end
    end

    local function SelectShieldsDeceivers(_sel)
        local ok, allUnits = pcall(function()
            return ReUI.Units.Get(categories.ALLUNITS)
        end)
        if not ok or not allUnits then return end

        local toSelect = {}
        local selectedIds = {}

        local function AddToSelect(unit)
            local eid = GetEntityId(unit)
            if eid and not selectedIds[eid] then
                selectedIds[eid] = true
                table.insert(toSelect, unit)
            end
        end

        -- 1. Default matching units that are onscreen
        for _, unit in allUnits do
            local eid = GetEntityId(unit)
            if IsShieldsDeceivers(unit) and eid and not IsAssignedToAnotherGroup(eid, 'shieldsDeceivers') and
                IsUnitOnScreen(unit) then
                AddToSelect(unit)
            end
        end

        -- 2. Custom bound units that are onscreen and alive
        for eid, unit in customShieldsDeceivers do
            if IsDestroyed(unit) then
                customShieldsDeceivers[eid] = nil
            elseif IsUnitOnScreen(unit) then
                AddToSelect(unit)
            end
        end

        if table.getn(toSelect) > 0 then
            SelectUnits(toSelect)
        else
            SelectUnits({})
        end
    end

    -- ================================================================
    -- REGISTER HOTKEYS
    -- ================================================================
    ReUI.Actions.SelectionAction("Select all onscreen mml/sniper", SelectMmlSniper, "Improved Land Selection")
    ReUI.Actions.SelectionAction("Select all onscreen directfire", SelectDirectFire, "Improved Land Selection")
    ReUI.Actions.SelectionAction("Select all onscreen land AA", SelectLandAA, "Improved Land Selection")
    ReUI.Actions.SelectionAction("Select all onscreen shields/deceivers", SelectShieldsDeceivers,
        "Improved Land Selection")

    ReUI.Actions.SelectionAction("Add selected units to MML/Sniper selection", AddToMmlSniper, "Improved Land Selection")
    ReUI.Actions.SelectionAction("Add selected units to Direct Fire selection", AddToDirectFire,
        "Improved Land Selection")
    ReUI.Actions.SelectionAction("Add selected units to Land AA selection", AddToLandAA, "Improved Land Selection")
    ReUI.Actions.SelectionAction("Add selected units to Shields/Deceivers selection", AddToShieldsDeceivers,
        "Improved Land Selection")

end
