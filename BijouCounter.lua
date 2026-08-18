-- Global table for the addon
BijouCounter = {}
BijouCounter.debugMode = false

-- Bijou item IDs and their display names with colors
BijouCounter.Bijous = {
    [19708] = { name = "Blue", color = "|cff4169E1" },      -- Blue Hakkari Bijou
    [19713] = { name = "Bronze", color = "|cffCD7F32" },    -- Bronze Hakkari Bijou  
    [19715] = { name = "Gold", color = "|cffFFD700" },      -- Gold Hakkari Bijou
    [19711] = { name = "Green", color = "|cff32CD32" },     -- Green Hakkari Bijou
    [19710] = { name = "Orange", color = "|cffFF8C00" },    -- Orange Hakkari Bijou
    [19712] = { name = "Purple", color = "|cff9932CC" },    -- Purple Hakkari Bijou
    [19707] = { name = "Red", color = "|cffFF4500" },       -- Red Hakkari Bijou
    [19714] = { name = "Silver", color = "|cffC0C0C0" },    -- Silver Hakkari Bijou
    [19709] = { name = "Yellow", color = "|cffFFFF00" }     -- Yellow Hakkari Bijou
}

-- Default configuration
BijouCounter.Config = {
    visible = true,
    position = {
        point = "CENTER",
        x = 0,
        y = 0
    }
}

-- Initialize SavedVariables
function BijouCounter:Initialize()
    if not BijouCounterDB then
        BijouCounterDB = {}
    end
    
    -- Set defaults if not present
    if BijouCounterDB.visible == nil then
        BijouCounterDB.visible = BijouCounter.Config.visible
    end
    
    if not BijouCounterDB.position then
        BijouCounterDB.position = BijouCounter.Config.position
    end
    
    -- Create the frame
    BijouCounter:CreateFrame()
    
    -- Set initial visibility
    if BijouCounterDB.visible then
        BijouCounter:ShowFrame()
    else
        BijouCounter:HideFrame()
    end
end

-- Create the main frame and UI elements
function BijouCounter:CreateFrame()
    -- Create main content frame (like RABFrame)
    BijouCounter.frame = CreateFrame("Frame", "BijouCounterFrame", UIParent)
    BijouCounter.frame:SetWidth(140)
    BijouCounter.frame:SetHeight(220)
    
    -- Use safer positioning - default to center if position is invalid
    local point = BijouCounterDB.position.point or "CENTER"
    local x = BijouCounterDB.position.x or 0
    local y = BijouCounterDB.position.y or 0
    
    -- Make sure we don't position off-screen
    if not point or point == "" then
        point = "CENTER"
        x = 0
        y = 0
    end
    
    BijouCounter.frame:SetPoint(point, UIParent, point, x, y)
    BijouCounter.frame:SetMovable(true)
    BijouCounter.frame:EnableMouse(true)
    
    -- Create backdrop like RABuffs main frame
    BijouCounter.frame:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 16,
        edgeSize = 16,
        insets = { left = 5, right = 5, top = 5, bottom = 5 }
    })
    
    -- Create title frame (like RAB_Title)
    BijouCounter.titleFrame = CreateFrame("Button", "BijouCounterTitle", BijouCounter.frame)
    BijouCounter.titleFrame:SetWidth(125)
    BijouCounter.titleFrame:SetHeight(22)
    BijouCounter.titleFrame:SetPoint("BOTTOM", BijouCounter.frame, "TOP", 0, -5)
    BijouCounter.titleFrame:EnableMouse(true)
    BijouCounter.titleFrame:RegisterForDrag("LeftButton")
    
    -- Create title backdrop
    BijouCounter.titleFrame:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 16,
        edgeSize = 16,
        insets = { left = 3, right = 4, top = 5, bottom = 5 }
    })
    
    -- Set up dragging for title frame
    BijouCounter.titleFrame:SetScript("OnDragStart", function() 
        BijouCounter.frame:StartMoving() 
    end)
    BijouCounter.titleFrame:SetScript("OnDragStop", function() 
        BijouCounter.frame:StopMovingOrSizing()
        BijouCounter:SavePosition()
    end)
    
    -- Create title text
    BijouCounter.titleFrame.text = BijouCounter.titleFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    BijouCounter.titleFrame.text:SetPoint("CENTER", BijouCounter.titleFrame, "CENTER", 0, 0)
    BijouCounter.titleFrame.text:SetText("|cffFFD700Bijou Counter|r")
    
    -- Create bijou count text objects
    BijouCounter.frame.bijouTexts = {}
    local yOffset = -15
    
    -- Sort bijous by name for consistent display
    local sortedBijous = {}
    for itemId, bijou in pairs(BijouCounter.Bijous) do
        table.insert(sortedBijous, {id = itemId, data = bijou})
    end
    table.sort(sortedBijous, function(a, b) return a.data.name < b.data.name end)
    
    for i, bijou in ipairs(sortedBijous) do
        local textFrame = BijouCounter.frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        textFrame:SetPoint("TOPLEFT", BijouCounter.frame, "TOPLEFT", 12, yOffset)
        textFrame:SetJustifyH("LEFT")
        BijouCounter.frame.bijouTexts[bijou.id] = textFrame
        yOffset = yOffset - 18
    end
    
    -- Create total count text
    BijouCounter.frame.totalText = BijouCounter.frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    BijouCounter.frame.totalText:SetPoint("BOTTOM", BijouCounter.frame, "BOTTOM", 0, 12)
    BijouCounter.frame.totalText:SetText("|cffFFFFFFTotal: |cff00FF000|r")
end

-- Save current frame position
function BijouCounter:SavePosition()
    local point, _, _, x, y = BijouCounter.frame:GetPoint(1)
    BijouCounterDB.position = {
        point = point,
        x = x,
        y = y
    }
end

-- Count bijous in inventory
function BijouCounter:CountBijous()
    local counts = {}
    local total = 0
    
    -- Initialize counts
    for itemId, _ in pairs(BijouCounter.Bijous) do
        counts[itemId] = 0
    end
    
    -- Scan all bags
    for bag = 0, 4 do
        local bagSlots = GetContainerNumSlots(bag)
        if bagSlots and bagSlots > 0 then
            for slot = 1, bagSlots do
                local itemLink = GetContainerItemLink(bag, slot)
                if itemLink then
                    -- Try multiple methods to extract item ID
                    local itemId = nil
                    
                    -- Method 1: Direct pattern match for item ID
                    local _, _, id1 = string.find(itemLink, "item:(%d+)")
                    if id1 then
                        itemId = tonumber(id1)
                    end
                    
                    -- Method 2: Extract from full item string
                    if not itemId then
                        local _, _, itemString = string.find(itemLink, "|c%x+|H(.+)|h%[.+%]")
                        if itemString then
                            local _, _, id2 = string.find(itemString, "item:(%d+)")
                            if id2 then
                                itemId = tonumber(id2)
                            end
                        end
                    end
                    
                    -- Check if this is a bijou we're tracking
                    if itemId and BijouCounter.Bijous[itemId] then
                        local _, itemCount = GetContainerItemInfo(bag, slot)
                        if itemCount and itemCount > 0 then
                            counts[itemId] = counts[itemId] + itemCount
                            total = total + itemCount
                        end
                    end
                end
            end
        end
    end
    
    return counts, total
end

-- Update the display
function BijouCounter:UpdateDisplay()
    if BijouCounter.debugMode then
        DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r UpdateDisplay called")
    end
    
    if not BijouCounter.frame then
        if BijouCounter.debugMode then
            DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Frame doesn't exist")
        end
        return
    end
    
    if not BijouCounter.frame:IsVisible() then
        if BijouCounter.debugMode then
            DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Frame not visible")
        end
        return
    end
    
    local counts, total = BijouCounter:CountBijous()
    if BijouCounter.debugMode then
        DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Counted total: " .. total .. " bijous")
    end
    
    -- Update individual bijou counts
    for itemId, bijou in pairs(BijouCounter.Bijous) do
        local textFrame = BijouCounter.frame.bijouTexts[itemId]
        if textFrame then
            local coloredName = "|cffFFFF00" .. bijou.name .. " Bijou:|r"
            local coloredCount = "|cff00FF00" .. counts[itemId] .. "|r"
            textFrame:SetText(coloredName .. " " .. coloredCount)
        end
    end
    
    -- Update total count
    BijouCounter.frame.totalText:SetText("|cffFFFFFFTotal: |cff00FF00" .. total .. "|r")
    
    if BijouCounter.debugMode then
        DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Display updated successfully")
    end
end

-- Show the frame
function BijouCounter:ShowFrame()
    if not BijouCounter.frame then
        DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Frame not created, creating now...")
        BijouCounter:CreateFrame()
    end
    
    if BijouCounter.frame then
        BijouCounter.frame:Show()
        BijouCounterDB.visible = true
        BijouCounter:UpdateDisplay()
        DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Frame should now be visible")
    else
        DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r ERROR: Could not create frame")
    end
end

-- Hide the frame
function BijouCounter:HideFrame()
    if BijouCounter.frame then
        BijouCounter.frame:Hide()
        BijouCounterDB.visible = false
    end
end

-- Slash command handler
SLASH_BIJOUCOUNTER1 = "/bc"
SlashCmdList["BIJOUCOUNTER"] = function(msg)
    -- Simple trim function for vanilla WoW
    if msg then
        msg = string.gsub(msg, "^%s*(.-)%s*$", "%1")
        msg = string.lower(msg)
    else
        msg = ""
    end
    
    if not BijouCounterDB then
        BijouCounter:Initialize()
    end
    
    if msg == "show" then
        BijouCounter:ShowFrame()
        DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Frame shown")
    elseif msg == "hide" then
        BijouCounter:HideFrame()
        DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Frame hidden")
    elseif msg == "toggle" then
        if BijouCounterDB.visible then
            BijouCounter:HideFrame()
            DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Frame hidden")
        else
            BijouCounter:ShowFrame()
            DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Frame shown")
        end
    elseif msg == "debug" then
        -- Toggle debug mode and scan bags
        BijouCounter.debugMode = not BijouCounter.debugMode
        if BijouCounter.debugMode then
            DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Debug mode enabled - scanning bags...")
            for bag = 0, 4 do
                local bagSlots = GetContainerNumSlots(bag)
                if bagSlots and bagSlots > 0 then
                    for slot = 1, bagSlots do
                        local itemLink = GetContainerItemLink(bag, slot)
                        if itemLink then
                            local _, _, itemId = string.find(itemLink, "item:(%d+)")
                            itemId = tonumber(itemId)
                            if itemId then
                                local _, itemCount = GetContainerItemInfo(bag, slot)
                                DEFAULT_CHAT_FRAME:AddMessage("Bag " .. bag .. " Slot " .. slot .. ": Item " .. itemId .. " x" .. (itemCount or 0))
                                if BijouCounter.Bijous[itemId] then
                                    DEFAULT_CHAT_FRAME:AddMessage("|cff00FF00Found Bijou: " .. BijouCounter.Bijous[itemId].name .. " (ID: " .. itemId .. ") x" .. (itemCount or 0) .. "|r")
                                end
                            end
                        end
                    end
                end
            end
            DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter Debug:|r Scan complete")
        else
            DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Debug mode disabled")
        end
    elseif msg == "ids" then
        -- Show our bijou ID mappings
        DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Current bijou ID mappings:")
        for itemId, bijou in pairs(BijouCounter.Bijous) do
            DEFAULT_CHAT_FRAME:AddMessage("  " .. itemId .. " = " .. bijou.color .. bijou.name .. " Hakkari Bijou|r")
        end
    elseif msg == "update" then
        -- Manual update command
        if BijouCounter.debugMode then
            DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Manual update triggered")
        end
        BijouCounter:UpdateDisplay()
    else
        DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter Usage:|r")
        DEFAULT_CHAT_FRAME:AddMessage("  /bc show - Show the bijou counter")
        DEFAULT_CHAT_FRAME:AddMessage("  /bc hide - Hide the bijou counter")
        DEFAULT_CHAT_FRAME:AddMessage("  /bc toggle - Toggle visibility")
        DEFAULT_CHAT_FRAME:AddMessage("  /bc debug - Toggle debug mode and scan bags")
        DEFAULT_CHAT_FRAME:AddMessage("  /bc ids - Show bijou ID mappings")
        DEFAULT_CHAT_FRAME:AddMessage("  /bc update - Manual update")
    end
end

-- Event handler function
local function OnEvent(self, event)
    if event == "ADDON_LOADED" then
        if arg1 == "BijouCounter" then
            BijouCounter:Initialize()
            DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Loaded successfully! Use /bc for commands")
        end
    elseif event == "BAG_UPDATE" then
        -- Update display when bag contents change
        BijouCounter:UpdateDisplay()
        if BijouCounter.debugMode then
            DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r BAG_UPDATE event fired")
        end
    elseif event == "CHAT_MSG_LOOT" then
        -- Check if the loot message contains a bijou
        if BijouCounter.debugMode then
            DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r CHAT_MSG_LOOT: " .. (arg1 or "nil"))
        end
        if arg1 then
            -- Check for "Hakkari Bijou" in the message (covers all bijou types)
            if string.find(string.lower(arg1), "hakkari bijou") or string.find(string.lower(arg1), "bijou") then
                if BijouCounter.debugMode then
                    DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Detected bijou in loot message, updating...")
                end
                -- Delay the update slightly to let the item reach the bags
                BijouCounter.updateTimer = 0.2
            end
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        -- Update display when entering world
        BijouCounter:UpdateDisplay()
    end
end

-- Timer-based update function for backup
local lastUpdate = 0
BijouCounter.updateTimer = 0
local function OnUpdate(elapsed)
    if elapsed then
        lastUpdate = lastUpdate + elapsed
        
        -- Check for pending bijou update
        if BijouCounter.updateTimer > 0 then
            BijouCounter.updateTimer = BijouCounter.updateTimer - elapsed
            if BijouCounter.updateTimer <= 0 then
                if BijouCounter.debugMode then
                    DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Delayed update triggered after bijou loot")
                end
                if BijouCounter.frame and BijouCounter.frame:IsVisible() then
                    BijouCounter:UpdateDisplay()
                elseif BijouCounter.debugMode then
                    DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Frame not visible, skipping update")
                end
                BijouCounter.updateTimer = 0
            end
        end
        
        -- Regular backup updates
        if lastUpdate >= 2 then -- Update every 2 seconds for backup
            lastUpdate = 0
            if BijouCounter.frame and BijouCounter.frame:IsVisible() then
                BijouCounter:UpdateDisplay()
            end
        end
    end
end

-- Create event frame and register events
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("BAG_UPDATE")
eventFrame:RegisterEvent("CHAT_MSG_LOOT")
eventFrame:RegisterEvent("CHAT_MSG_MONEY")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:SetScript("OnEvent", OnEvent)
eventFrame:SetScript("OnUpdate", OnUpdate)

-- Also try to hook into the loot frame events
local originalChatFrame_OnEvent = ChatFrame_OnEvent
function ChatFrame_OnEvent(event)
    if event == "CHAT_MSG_LOOT" and arg1 then
        if BijouCounter.debugMode then
            DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Hooked loot message: " .. arg1)
        end
        if string.find(string.lower(arg1), "hakkari bijou") then
            if BijouCounter.debugMode then
                DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Detected bijou via hook, updating immediately...")
            end
            -- Try immediate update instead of delayed
            if BijouCounter.frame and BijouCounter.frame:IsVisible() then
                BijouCounter:UpdateDisplay()
            elseif BijouCounter.debugMode then
                DEFAULT_CHAT_FRAME:AddMessage("|cffFFD700Bijou Counter:|r Frame not visible for immediate update")
            end
            -- Also set timer as backup
            BijouCounter.updateTimer = 0.5
        end
    end
    return originalChatFrame_OnEvent(event)
end
