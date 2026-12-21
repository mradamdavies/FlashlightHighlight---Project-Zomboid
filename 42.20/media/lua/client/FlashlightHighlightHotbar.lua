require "Hotbar/ISHotbar"

FlashlightHighlight = FlashlightHighlight or {}
FlashlightHighlight.fill   = FlashlightHighlight.fill   or { r = 1.00, g = 0.72, b = 0.20, a = 0.28 }
FlashlightHighlight.border = FlashlightHighlight.border or { r = 1.00, g = 0.86, b = 0.38, a = 0.85 }
FlashlightHighlight.maxErrors = FlashlightHighlight.maxErrors or 5

local errorCount = 0
local disabled = false

local function isLitLight(item)
    if item == nil then return false end
    if not item:isActivated() then return false end
    return item:canEmitLight() == true
end

local function drawHotbarHighlight(hotbar)
    local f = FlashlightHighlight.fill
    local b = FlashlightHighlight.border
    local slotX = hotbar.margins + 1

    for i, slot in pairs(hotbar.availableSlot) do
        local item = hotbar.attachedItems[i]
        if isLitLight(item) then
            hotbar:drawRect(slotX, hotbar.margins + 1, hotbar.slotWidth, hotbar.slotHeight, f.a, f.r, f.g, f.b)
            hotbar:drawRectBorder(slotX, hotbar.margins + 1, hotbar.slotWidth, hotbar.slotHeight, b.a, b.r, b.g, b.b)
        end
        slotX = slotX + hotbar.slotWidth + hotbar.slotPad
    end
end

local originalRender = ISHotbar.render

function ISHotbar:render()
    originalRender(self)

    if disabled then return end

    local ok, err = pcall(drawHotbarHighlight, self)
    if ok then
        errorCount = 0
    else
        errorCount = errorCount + 1
        print("[FlashlightHighlight] " .. tostring(err))
        if errorCount >= FlashlightHighlight.maxErrors then
            disabled = true
            print("[FlashlightHighlight] hotbar overlay disabled for this session after "
                  .. errorCount .. " errors")
        end
    end
end

return FlashlightHighlight
