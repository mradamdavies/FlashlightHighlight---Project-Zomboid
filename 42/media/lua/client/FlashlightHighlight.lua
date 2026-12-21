require "ISUI/ISInventoryPane"

FlashlightHighlight = FlashlightHighlight or {}

FlashlightHighlight.fill   = { r = 1.00, g = 0.72, b = 0.20, a = 0.28 }
FlashlightHighlight.border = { r = 1.00, g = 0.86, b = 0.38, a = 0.85 }

FlashlightHighlight.maxErrors = 5

local errorCount = 0
local disabled = false

---------------------------------------------------------------------
-- Detection
---------------------------------------------------------------------

local function isLitLight(item)
    if item == nil then return false end
    if not item:isActivated() then return false end
    return item:canEmitLight() == true
end

local function stackHasLitLight(stack)
    for i = 1, #stack do
        if isLitLight(stack[i]) then return true end
    end
    return false
end

---------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------

local function drawRow(pane, row, yScroll, paneHgt, width)
    local top    = (row * pane.itemHgt) + pane.headerHgt
    local scrTop = top + yScroll
    local scrBot = scrTop + pane.itemHgt

    local visTop = math.max(scrTop, pane.headerHgt)
    local visBot = math.min(scrBot, paneHgt)
    local hgt    = visBot - visTop
    if hgt <= 0 then return end

    local y = visTop - yScroll
    local f = FlashlightHighlight.fill
    local b = FlashlightHighlight.border
    pane:drawRect(1, y, width, hgt, f.a, f.r, f.g, f.b)
    pane:drawRectBorder(1, y, width, hgt, b.a, b.r, b.g, b.b)
end


local function drawDetails(pane)
    local itemslist = pane.itemslist
    local collapsed = pane.collapsed
    if not itemslist or not collapsed then return end

    local yScroll = pane:getYScroll()
    local paneHgt = pane:getHeight()
    local width   = pane:getWidth() - 1
    local maxStack = ISInventoryPane.MAX_ITEMS_IN_STACK_TO_RENDER + 1

    local row = 0
    for _, stack in ipairs(itemslist) do
        local count = 1
        for _, item in ipairs(stack.items) do
            -- Only look at rows that are actually on screen.
            local scrTop = (row * pane.itemHgt) + pane.headerHgt + yScroll
            if scrTop + pane.itemHgt > pane.headerHgt and scrTop < paneHgt then
                local lit
                if count == 1 and collapsed[stack.name] then
                    -- Collapsed header row stands in for the whole stack.
                    lit = stackHasLitLight(stack.items)
                else
                    lit = isLitLight(item)
                end
                if lit then
                    drawRow(pane, row, yScroll, paneHgt, width)
                end
            end

            row = row + 1
            if count == 1 and collapsed[stack.name] then break end
            if count == maxStack then break end
            count = count + 1
        end
    end
end

local function drawIcons(pane)
    local xpad, ypad, iw, ih = 10, 10, 40, 40
    local xmax = math.floor((pane.width - (xpad * 2)) / iw)
    if xmax < 1 then return end

    local f = FlashlightHighlight.fill
    local b = FlashlightHighlight.border
    local items = pane.inventory:getItems()
    local xcount, ycount = 0, 0

    for i = 0, items:size() - 1 do
        if isLitLight(items:get(i)) then
            local x = (xcount * iw) + xpad
            local y = (ycount * ih) + ypad
            pane:drawRect(x, y, iw - 2, ih - 2, f.a, f.r, f.g, f.b)
            pane:drawRectBorder(x, y, iw - 2, ih - 2, b.a, b.r, b.g, b.b)
        end
        xcount = xcount + 1
        if xcount >= xmax then
            xcount = 0
            ycount = ycount + 1
        end
    end
end

local function drawOverlay(pane)
    if pane.inventory == nil then return end
    if pane.mode == "details" then
        drawDetails(pane)
    elseif pane.mode == "icons" then
        drawIcons(pane)
    end
end

---------------------------------------------------------------------
-- Hook
---------------------------------------------------------------------

local originalPrerender = ISInventoryPane.prerender

function ISInventoryPane:prerender()
    originalPrerender(self)

    if disabled then return end

    local ok, err = pcall(drawOverlay, self)
    if ok then
        errorCount = 0
    else
        errorCount = errorCount + 1
        print("[FlashlightHighlight] " .. tostring(err))
        if errorCount >= FlashlightHighlight.maxErrors then
            disabled = true
            print("[FlashlightHighlight] disabled for this session after "
                  .. errorCount .. " errors")
        end
    end
end

return FlashlightHighlight
