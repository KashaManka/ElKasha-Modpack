-- FPC, Build 42.23. Adapter for Tank Water 1.4.2 and Starlit 2.1.7.
-- No network commands, saved state or Workshop file replacements.
if isServer() then return end
local mods = getActivatedMods()
if not mods:contains("TankWater") or not mods:contains("StarlitLibrary") then return end

local function fromWater(fn)
    if not getFilenameOfClosure or type(fn) ~= "function" then return false end
    local ok, path = pcall(getFilenameOfClosure, fn)
    return ok and type(path) == "string" and string.match(string.lower(path), "tankwater_client%.lua$") ~= nil
end

local function syncVisible(items)
    for i = 1, #items do
        local item = items[i]
        if item and TankWater.isMotorPump(item) then
            TankWater.setMotorPumpItemName(item)
        end
    end
end

local function install()
    local tip, pane, water = ISToolTipInv, ISInventoryPane, TankWater
    if not tip or not pane or not water or tip._fpcWaterGuard then return end
    if not tip._TankWaterPatched or not pane._TankWaterPumpNamesPatched then return end
    if not water.unwrapItem or not water.getTankTooltipItem or not water.isMotorPump
        or not water.setMotorPumpItemName then return end

    -- Only splice out a handler if it is still the outermost one. Retain EFZ,
    -- Neat UI and any other wrappers added after Tank Water.
    local okUI, ui = pcall(require, "Starlit/client/ui/InventoryUI")
    local renderer = tip.render
    local direct = fromWater(renderer) and type(tip._TankWaterOriginalRender) == "function"
    if direct then renderer = tip._TankWaterOriginalRender end
    local refresh = pane._TankWaterOriginalRefreshContainer
    local bridged = false
    if fromWater(pane.refreshContainer) and type(refresh) == "function" then
        if okUI and type(ui) == "table" and ui.preRenderItems and ui.preRenderItems.addListener then
            -- Use Starlit's existing enumeration. Tank Water also synchronizes
            -- the player's nested inventory periodically on its own.
            ui.preRenderItems:addListener(syncVisible)
            pane.refreshContainer = refresh
            bridged = true
        end
    end

    -- Starlit temporarily overrides DoTooltip on the item's shared class.
    -- Unwind that change even if a nested renderer catches a Lua error.
    local function render(self)
        local original = self.item
        if not original then return end
        local item = water.unwrapItem(original) or original
        if direct and not instanceof(item, "FluidContainer") then
            item = water.getTankTooltipItem(self, item) or item
            if water.isMotorPump(item) then water.setMotorPumpItemName(item) end
        end
        local mt = getmetatable(item)
        local class = mt and mt.__index
        local prior = type(class) == "table" and class.DoTooltip or nil
        if direct then self.item = item end
        local ok, result = pcall(renderer, self)
        self.item = original
        if prior and class.DoTooltip ~= prior then class.DoTooltip = prior end
        if not ok then
            if self.tooltip and self.tooltip.setMeasureOnly then self.tooltip:setMeasureOnly(false) end
            error(result)
        end
        return result
    end
    tip.render = render
    tip._fpcWaterGuard = true
    print("[FPC] Tank Water + Starlit: tooltip=" .. (direct and "bridge" or "guard")
        .. ", inventory=" .. (bridged and "event" or "preserved"))
end

install()
Events.OnGameStart.Add(install)
