function love.load()
    love.filesystem.setIdentity("RainDex")

    title = "RainDex"
    subtitle = "Viva-Dex Field Logger"
    phase = "v1.0: Final Field Flow"

    screenMode = "home"
    cursorIndex = 1
    photoCounter = 1
    keyboardText = ""

    selectedSite = "None"
    selectedPlant = "None"
    selectedCondition = "None"
    selectedMoisture = "None"
    selectedDrainage = "None"
    selectedCover = "None"
    selectedIssue = "None"
    selectedPollinators = "None"
    selectedPhoto = "None"
    selectedNotes = "None"
    statusMessage = "Ready"
    
    totalLogs = 0
    lastLogPreview = "No logs yet"

    sites = {"Henry Ford Centennial Library", "Rouge River EIC", "Golfview Park", "Addams Elementary", "Unlisted Site"}

    plants = {
        {name = "Blue Flag Iris", bloom = "May-July", color = "Blue/Purple", ptype = "Wetland Perennial"},
        {name = "False Blue Indigo", bloom = "May-June", color = "Blue/Purple", ptype = "Wildflower"},
        {name = "Fox Sedge", bloom = "April-June", color = "Greenish", ptype = "Grass/Sedge"},
        {name = "Grays Sedge", bloom = "May-July", color = "Green", ptype = "Grass/Sedge"},
        {name = "Marsh Marigold", bloom = "April-May", color = "Yellow", ptype = "Wetland Perennial"},
        {name = "Virginia Bluebells", bloom = "April-May", color = "Blue", ptype = "Wildflower"},
        {name = "Jacob's Ladder", bloom = "April-June", color = "Blue", ptype = "Wildflower"},
        {name = "Prairie Smoke", bloom = "April-June", color = "Pink", ptype = "Wildflower"},
        {name = "Wild Strawberry", bloom = "April-June", color = "White", ptype = "Ground Cover"},
        {name = "Unknown Plant", bloom = "Unknown", color = "Unknown", ptype = "Unknown"}
    }

    conditions = {"Vigorous", "Blooming", "Stressed", "Predated", "Senescent", "Unknown"}
    moistureLevels = {"Dry (1-3)", "Moist (4-7)", "Wet (8-10)", "Not Measured"}
    drainageList = {"No Surface Water", "Damp Soil", "Saturated Soil", "Standing Water", "Erosion/Sediment", "Not Measured"}
    coverList = {"Dense Vegetation", "Patchy Vegetation", "Bare Soil", "Mulch Dominant", "Weed Dominant", "Standing Water", "Not Measured"}
    issues = {"No Issue", "Dry Soil", "Standing Water", "Trash", "Weeds", "Plant Dieback", "Unknown Issue"}
    pollinatorList = {"None Observed", "Bees", "Butterflies", "Flies/Other", "Hummingbird", "Multiple", "Not Measured"}

    -- REORDERED UI: Left column (Identity & Water), Right column (Diagnosis & Evidence)
    homeButtons = {
        {label = "Site", x = 10, y = 10, w = 145, h = 28, action = "site"},
        {label = "Plant", x = 10, y = 45, w = 145, h = 28, action = "plant"},
        {label = "Veg. Activity", x = 10, y = 80, w = 145, h = 28, action = "condition"},
        {label = "Moisture", x = 10, y = 115, w = 145, h = 28, action = "moisture"},
        {label = "Drainage", x = 10, y = 150, w = 145, h = 28, action = "drainage"},
        
        {label = "Cover", x = 165, y = 10, w = 145, h = 28, action = "cover"},
        {label = "Issue", x = 165, y = 45, w = 145, h = 28, action = "issue"},
        {label = "Pollinators", x = 165, y = 80, w = 145, h = 28, action = "pollinators"},
        {label = "Photo ID", x = 165, y = 115, w = 145, h = 28, action = "photo"},
        {label = "Notes", x = 165, y = 150, w = 145, h = 28, action = "notes"},
        
        {label = "Save Log", x = 10, y = 195, w = 300, h = 35, action = "save"}
    }
    
    updateDashboardMemory()
end

function drawBackground(r, g, b, width, height)
    love.graphics.setColor(r, g, b)
    love.graphics.rectangle("fill", 0, 0, width, height)
    love.graphics.setColor(1, 1, 1)
end

function setAccentColor()
    love.graphics.setColor(0.95, 0.90, 0.65)
end

function parseCSVLine(s)
    s = s .. ',' 
    local t = {}
    local fieldstart = 1
    repeat
        if string.find(s, '^"', fieldstart) then
            local a, c
            local i = fieldstart
            repeat a, i, c = string.find(s, '"("?)', i+1) until c ~= '"'    
            if not i then error('unmatched "') end
            local f = string.sub(s, fieldstart+1, i-1)
            table.insert(t, (string.gsub(f, '""', '"')))
            fieldstart = string.find(s, ',', i) + 1
        else
            local nexti = string.find(s, ',', fieldstart)
            table.insert(t, string.sub(s, fieldstart, nexti-1))
            fieldstart = nexti + 1
        end
    until fieldstart > string.len(s)
    return t
end

function updateDashboardMemory()
    local filename = "raindex_log.csv"
    totalLogs = 0
    lastLogPreview = "No logs yet"
    if love.filesystem.getInfo(filename) then
        local lastLine = nil
        for line in love.filesystem.lines(filename) do
            if line:match("%S") then lastLine = line; totalLogs = totalLogs + 1 end
        end
        if totalLogs > 1 and lastLine then
            totalLogs = totalLogs - 1 
            local fields = parseCSVLine(lastLine)
            if #fields >= 4 then lastLogPreview = fields[3] .. " (" .. fields[4] .. ")" end
        else
            totalLogs = 0; lastLogPreview = "No logs yet"
        end
    end
end

function csvSafe(value)
    value = tostring(value)
    value = string.gsub(value, '"', '""')
    return '"' .. value .. '"'
end

function saveToCSV()
    local filename = "raindex_log.csv"
    local dateStr = os.date("%Y-%m-%d %H:%M:%S") 
    local plantType = "Unknown"
    local bloomWindow = "Unknown"

    for i, p in ipairs(plants) do
        if p.name == selectedPlant then plantType = p.ptype; bloomWindow = p.bloom end
    end

    if not love.filesystem.getInfo(filename) then
        -- FINAL SCHEMA ORDER
        local header = "site,date,plant,veg_activity,moisture,drainage,ground_cover,issue,pollinators,photo_id,notes,bloom_window,plant_type\n"
        love.filesystem.append(filename, header)
    end

    -- Match schema order exactly
    local csvRow = table.concat({
        csvSafe(selectedSite), csvSafe(dateStr), csvSafe(selectedPlant),
        csvSafe(selectedCondition), csvSafe(selectedMoisture), csvSafe(selectedDrainage),
        csvSafe(selectedCover), csvSafe(selectedIssue), csvSafe(selectedPollinators),
        csvSafe(selectedPhoto), csvSafe(selectedNotes), csvSafe(bloomWindow), csvSafe(plantType)
    }, ",") .. "\n"

    local success, err = love.filesystem.append(filename, csvRow)
    
    if success then
        statusMessage = "Log Saved to CSV!"
        if selectedPhoto ~= "None" then photoCounter = photoCounter + 1 end
        
        selectedPlant = "None"; selectedCondition = "None"; selectedMoisture = "None"; 
        selectedDrainage = "None"; selectedCover = "None"; selectedIssue = "None"; 
        selectedPollinators = "None"; selectedPhoto = "None"; selectedNotes = "None";
        
        cursorIndex = 2 -- Snap back to Plant
        updateDashboardMemory()
    else
        statusMessage = "Error: " .. tostring(err)
    end
end

function getCurrentListLength()
    if screenMode == "home" then return #homeButtons end
    if screenMode == "site" then return #sites + 1 end
    if screenMode == "plant" then return #plants + 1 end
    if screenMode == "condition" then return #conditions + 1 end
    if screenMode == "moisture" then return #moistureLevels + 1 end
    if screenMode == "drainage" then return #drainageList + 1 end
    if screenMode == "cover" then return #coverList + 1 end
    if screenMode == "issue" then return #issues + 1 end
    if screenMode == "pollinators" then return #pollinatorList + 1 end
    if screenMode == "photo" then return 5 end
    if screenMode == "notes" then return 0 end
    return 1
end

function moveCursor(direction)
    local maxItems = getCurrentListLength()
    if maxItems > 0 then
        cursorIndex = cursorIndex + direction
        if cursorIndex < 1 then cursorIndex = maxItems end
        if cursorIndex > maxItems then cursorIndex = 1 end
    end
end

function activateSelection()
    if screenMode == "home" then
        local button = homeButtons[cursorIndex]
        if button.action == "site" then screenMode = "site"; cursorIndex = 1; statusMessage = "Choosing site"
        elseif button.action == "plant" then screenMode = "plant"; cursorIndex = 1; statusMessage = "Choosing plant"
        elseif button.action == "condition" then screenMode = "condition"; cursorIndex = 1; statusMessage = "Choosing veg. activity"
        elseif button.action == "moisture" then screenMode = "moisture"; cursorIndex = 1; statusMessage = "Recording moisture"
        elseif button.action == "drainage" then screenMode = "drainage"; cursorIndex = 1; statusMessage = "Recording drainage"
        elseif button.action == "cover" then screenMode = "cover"; cursorIndex = 1; statusMessage = "Recording cover"
        elseif button.action == "issue" then screenMode = "issue"; cursorIndex = 1; statusMessage = "Choosing issue"
        elseif button.action == "pollinators" then screenMode = "pollinators"; cursorIndex = 1; statusMessage = "Recording pollinators"
        elseif button.action == "photo" then screenMode = "photo"; cursorIndex = 3; statusMessage = "Set Photo ID"
        elseif button.action == "notes" then 
            screenMode = "notes"; statusMessage = "Use touch screen to type"; 
            if selectedNotes == "None" then keyboardText = "" else keyboardText = selectedNotes end
        elseif button.action == "save" then
            if selectedSite ~= "None" and selectedPlant ~= "None" then saveToCSV() else statusMessage = "Select Site & Plant!" end
        end
    elseif screenMode == "photo" then
        if cursorIndex == 1 then photoCounter = photoCounter + 1
        elseif cursorIndex == 2 then if photoCounter > 1 then photoCounter = photoCounter - 1 end
        elseif cursorIndex == 3 then selectedPhoto = string.format("RD%03d", photoCounter); screenMode = "home"; cursorIndex = 11 -- Cascades straight to Save
        elseif cursorIndex == 4 then selectedPhoto = "None"; screenMode = "home"; cursorIndex = 11 
        elseif cursorIndex == 5 then screenMode = "home"; cursorIndex = 9 end
    
    -- REORDERED CASCADE: site->plant->condition->moisture->drainage->cover->issue->pollinators->photo
    elseif screenMode == "site" then
        if cursorIndex <= #sites then selectedSite = sites[cursorIndex]; screenMode = "home"; cursorIndex = 2 else screenMode = "home"; cursorIndex = 1 end
    elseif screenMode == "plant" then
        if cursorIndex <= #plants then selectedPlant = plants[cursorIndex].name; screenMode = "home"; cursorIndex = 3 else screenMode = "home"; cursorIndex = 2 end
    elseif screenMode == "condition" then
        if cursorIndex <= #conditions then selectedCondition = conditions[cursorIndex]; screenMode = "home"; cursorIndex = 4 else screenMode = "home"; cursorIndex = 3 end
    elseif screenMode == "moisture" then
        if cursorIndex <= #moistureLevels then selectedMoisture = moistureLevels[cursorIndex]; screenMode = "home"; cursorIndex = 5 else screenMode = "home"; cursorIndex = 4 end
    elseif screenMode == "drainage" then
        if cursorIndex <= #drainageList then selectedDrainage = drainageList[cursorIndex]; screenMode = "home"; cursorIndex = 6 else screenMode = "home"; cursorIndex = 5 end
    elseif screenMode == "cover" then
        if cursorIndex <= #coverList then selectedCover = coverList[cursorIndex]; screenMode = "home"; cursorIndex = 7 else screenMode = "home"; cursorIndex = 6 end
    elseif screenMode == "issue" then
        if cursorIndex <= #issues then selectedIssue = issues[cursorIndex]; screenMode = "home"; cursorIndex = 8 else screenMode = "home"; cursorIndex = 7 end
    elseif screenMode == "pollinators" then
        if cursorIndex <= #pollinatorList then selectedPollinators = pollinatorList[cursorIndex]; screenMode = "home"; cursorIndex = 9 else screenMode = "home"; cursorIndex = 8 end
    end
end

function drawButton(label, x, y, w, h, selected)
    if selected then
        love.graphics.setColor(0.95, 0.90, 0.65)
        love.graphics.rectangle("fill", x, y, w, h)
        love.graphics.setColor(0, 0, 0) 
        love.graphics.print("> " .. label, x + 10, y + (h/2 - 7))
        love.graphics.setColor(1, 1, 1) 
    else
        love.graphics.rectangle("line", x, y, w, h)
        love.graphics.print(label, x + 10, y + (h/2 - 7))
    end
end

function love.draw(screen)
    if screen == "top" or screen == "left" or screen == "right" then
        drawBackground(0.04, 0.09, 0.06, 400, 240)
        
        setAccentColor()
        love.graphics.print(title .. " | " .. phase, 20, 10)
        
        -- ACTIVE LOG reordered to match new UI layout
        love.graphics.print("--- ACTIVE LOG ---", 20, 30)
        love.graphics.setColor(1, 1, 1) 
        love.graphics.print("Site: " .. selectedSite, 20, 45)
        love.graphics.print("Plant: " .. selectedPlant, 20, 60)
        love.graphics.print("Activity: " .. selectedCondition, 20, 75)
        love.graphics.print("Moist: " .. selectedMoisture, 20, 90)
        love.graphics.print("Drain: " .. selectedDrainage, 20, 105)
        love.graphics.print("Cover: " .. selectedCover, 20, 120)
        love.graphics.print("Issue: " .. selectedIssue, 20, 135)
        love.graphics.print("Wildlife: " .. selectedPollinators, 20, 150)
        love.graphics.print("Photo: " .. selectedPhoto, 20, 165)
        
        setAccentColor()
        love.graphics.print("Notes: " .. selectedNotes, 20, 180)
        
        love.graphics.print("--- MEMORY ---", 220, 30)
        love.graphics.setColor(1, 1, 1)
        love.graphics.print("Total Logs: " .. totalLogs, 220, 50)
        love.graphics.print("Last Saved:", 220, 70)
        setAccentColor()
        love.graphics.printf(lastLogPreview, 220, 90, 160, "left")
        
        setAccentColor()
        love.graphics.print("--- SYSTEM ---", 220, 165)
        love.graphics.setColor(1, 1, 1)
        love.graphics.print(statusMessage, 220, 180)
    end

    if screen == "bottom" then
        drawBackground(0.06, 0.11, 0.07, 320, 240)

        if screenMode == "home" then
            for i, button in ipairs(homeButtons) do drawButton(button.label, button.x, button.y, button.w, button.h, cursorIndex == i) end
        elseif screenMode == "notes" then
            setAccentColor()
            love.graphics.print("Enter Field Notes (Max 40 chars)", 10, 5)
            love.graphics.setColor(1, 1, 1)
            love.graphics.rectangle("line", 10, 25, 300, 25)
            love.graphics.print(keyboardText .. "_", 15, 30)
            
            local keys = {
                {"q","w","e","r","t","y","u","i","o","p"},
                {"a","s","d","f","g","h","j","k","l"},
                {"z","x","c","v","b","n","m"}
            }
            for r, row in ipairs(keys) do
                local startX = 10 + (r-1)*15
                for c, key in ipairs(row) do
                    local bx = startX + (c-1)*30
                    local by = 60 + (r-1)*40
                    love.graphics.rectangle("line", bx, by, 28, 35)
                    love.graphics.print(key, bx+10, by+12)
                end
            end
            
            drawButton("Clear", 10, 180, 50, 35, false)
            drawButton("Space", 70, 180, 120, 35, false)
            drawButton("Back", 200, 180, 50, 35, false)
            drawButton("DONE", 260, 180, 50, 35, true)
            
        elseif screenMode == "photo" then
            setAccentColor()
            love.graphics.print("Link Photo ID", 30, 10)
            love.graphics.setColor(1, 1, 1)
            local currentStr = string.format("RD%03d", photoCounter)
            drawButton("[ + ] Next Number", 30, 40, 260, 30, cursorIndex == 1)
            drawButton("[ - ] Prev Number", 30, 80, 260, 30, cursorIndex == 2)
            drawButton("Confirm: " .. currentStr, 30, 120, 260, 30, cursorIndex == 3)
            drawButton("Set to None", 30, 160, 260, 30, cursorIndex == 4)
            drawButton("Back", 30, 210, 260, 20, cursorIndex == 5)
        elseif screenMode == "site" then
            local y = 25; for i, site in ipairs(sites) do drawButton(site, 30, y, 260, 25, cursorIndex == i); y = y + 30 end
            drawButton("Back", 30, 210, 260, 20, cursorIndex == #sites + 1)
        elseif screenMode == "plant" then
            local y = 20; for i, plant in ipairs(plants) do drawButton(plant.name, 20, y, 280, 18, cursorIndex == i); y = y + 19 end
            drawButton("Back", 20, 215, 280, 18, cursorIndex == #plants + 1)
        elseif screenMode == "condition" then
            local y = 30; for i, condition in ipairs(conditions) do drawButton(condition, 30, y, 260, 25, cursorIndex == i); y = y + 30 end
            drawButton("Back", 30, 215, 260, 20, cursorIndex == #conditions + 1)
        elseif screenMode == "moisture" then
            local y = 30; for i, level in ipairs(moistureLevels) do drawButton(level, 30, y, 260, 30, cursorIndex == i); y = y + 35 end
            drawButton("Back", 30, 215, 260, 20, cursorIndex == #moistureLevels + 1)
        elseif screenMode == "drainage" then
            local y = 25; for i, level in ipairs(drainageList) do drawButton(level, 30, y, 260, 25, cursorIndex == i); y = y + 28 end
            drawButton("Back", 30, 210, 260, 20, cursorIndex == #drainageList + 1)
        elseif screenMode == "cover" then
            local y = 25; for i, level in ipairs(coverList) do drawButton(level, 30, y, 260, 25, cursorIndex == i); y = y + 28 end
            drawButton("Back", 30, 210, 260, 20, cursorIndex == #coverList + 1)
        elseif screenMode == "issue" then
            local y = 30; for i, issue in ipairs(issues) do drawButton(issue, 30, y, 260, 23, cursorIndex == i); y = y + 26 end
            drawButton("Back", 30, 215, 260, 20, cursorIndex == #issues + 1)
        elseif screenMode == "pollinators" then
            local y = 20; for i, level in ipairs(pollinatorList) do drawButton(level, 30, y, 260, 23, cursorIndex == i); y = y + 26 end
            drawButton("Back", 30, 210, 260, 20, cursorIndex == #pollinatorList + 1)
        end
    end
end

function love.gamepadpressed(joystick, button)
    statusMessage = "Button: " .. tostring(button)
    if button == "dpup" or button == "up" then moveCursor(-1)
    elseif button == "dpdown" or button == "down" then moveCursor(1)
    elseif button == "a" then activateSelection()
    elseif button == "b" then if screenMode ~= "home" then screenMode = "home"; statusMessage = "Back to menu" end
    elseif button == "y" then
        if selectedSite ~= "None" and selectedPlant ~= "None" then saveToCSV() else statusMessage = "Select Site & Plant!" end
    elseif button == "back" or button == "select" then
        selectedSite = "None"; selectedPlant = "None"; selectedCondition = "None"; selectedMoisture = "None"; 
        selectedDrainage = "None"; selectedCover = "None"; selectedIssue = "None"; selectedPollinators = "None"; 
        selectedPhoto = "None"; selectedNotes = "None";
        screenMode = "home"; cursorIndex = 1; statusMessage = "Observation cleared"
    elseif button == "start" then love.event.quit() end
end

function love.touchpressed(id, x, y, dx, dy, pressure)
    if screenMode == "home" then
        for i, button in ipairs(homeButtons) do if x >= button.x and x <= button.x + button.w and y >= button.y and y <= button.y + button.h then cursorIndex = i; activateSelection() end end
    
    elseif screenMode == "notes" then
        local keys = {
            {"q","w","e","r","t","y","u","i","o","p"},
            {"a","s","d","f","g","h","j","k","l"},
            {"z","x","c","v","b","n","m"}
        }
        for r, row in ipairs(keys) do
            local startX = 10 + (r-1)*15
            for c, key in ipairs(row) do
                local bx = startX + (c-1)*30
                local by = 60 + (r-1)*40
                if x >= bx and x <= bx+28 and y >= by and y <= by+35 then 
                    if string.len(keyboardText) < 40 then keyboardText = keyboardText .. key end
                end
            end
        end
        if y >= 180 and y <= 215 then
            if x >= 10 and x <= 60 then keyboardText = ""
            elseif x >= 70 and x <= 190 then if string.len(keyboardText) < 40 then keyboardText = keyboardText .. " " end
            elseif x >= 200 and x <= 250 then 
                if string.len(keyboardText) > 0 then
                    keyboardText = string.sub(keyboardText, 1, string.len(keyboardText) - 1)
                end
            elseif x >= 260 and x <= 310 then 
                selectedNotes = keyboardText; if selectedNotes == "" then selectedNotes = "None" end
                screenMode = "home"; cursorIndex = 11; statusMessage = "Notes saved"
            end
        end
        
    elseif screenMode == "photo" then
        if x >= 30 and x <= 290 then
            if y >= 40 and y <= 70 then cursorIndex = 1; activateSelection() end
            if y >= 80 and y <= 110 then cursorIndex = 2; activateSelection() end
            if y >= 120 and y <= 150 then cursorIndex = 3; activateSelection() end
            if y >= 160 and y <= 190 then cursorIndex = 4; activateSelection() end
            if y >= 210 and y <= 230 then cursorIndex = 5; activateSelection() end
        end
    elseif screenMode == "site" then
        local yStart = 25; for i, site in ipairs(sites) do local by = yStart + ((i - 1) * 30); if x >= 30 and x <= 290 and y >= by and y <= by + 25 then cursorIndex = i; activateSelection() end end
        if x >= 30 and x <= 290 and y >= 210 and y <= 230 then cursorIndex = #sites + 1; activateSelection() end
    elseif screenMode == "plant" then
        local yStart = 20; for i, plant in ipairs(plants) do local by = yStart + ((i - 1) * 19); if x >= 20 and x <= 300 and y >= by and y <= by + 18 then cursorIndex = i; activateSelection() end end
        if x >= 20 and x <= 300 and y >= 215 and y <= 233 then cursorIndex = #plants + 1; activateSelection() end
    elseif screenMode == "condition" then
        local yStart = 30; for i, condition in ipairs(conditions) do local by = yStart + ((i - 1) * 30); if x >= 30 and x <= 290 and y >= by and y <= by + 25 then cursorIndex = i; activateSelection() end end
        if x >= 30 and x <= 290 and y >= 215 and y <= 235 then cursorIndex = #conditions + 1; activateSelection() end
    elseif screenMode == "moisture" then
        local yStart = 30; for i, level in ipairs(moistureLevels) do local by = yStart + ((i - 1) * 35); if x >= 30 and x <= 290 and y >= by and y <= by + 30 then cursorIndex = i; activateSelection() end end
        if x >= 30 and x <= 290 and y >= 215 and y <= 235 then cursorIndex = #moistureLevels + 1; activateSelection() end
    elseif screenMode == "drainage" then
        local yStart = 25; for i, level in ipairs(drainageList) do local by = yStart + ((i - 1) * 28); if x >= 30 and x <= 290 and y >= by and y <= by + 25 then cursorIndex = i; activateSelection() end end
        if x >= 30 and x <= 290 and y >= 210 and y <= 230 then cursorIndex = #drainageList + 1; activateSelection() end
    elseif screenMode == "cover" then
        local yStart = 25; for i, level in ipairs(coverList) do local by = yStart + ((i - 1) * 28); if x >= 30 and x <= 290 and y >= by and y <= by + 25 then cursorIndex = i; activateSelection() end end
        if x >= 30 and x <= 290 and y >= 210 and y <= 230 then cursorIndex = #coverList + 1; activateSelection() end
    elseif screenMode == "issue" then
        local yStart = 30; for i, issue in ipairs(issues) do local by = yStart + ((i - 1) * 26); if x >= 30 and x <= 290 and y >= by and y <= by + 23 then cursorIndex = i; activateSelection() end end
        if x >= 30 and x <= 290 and y >= 215 and y <= 235 then cursorIndex = #issues + 1; activateSelection() end
    elseif screenMode == "pollinators" then
        local yStart = 20; for i, level in ipairs(pollinatorList) do local by = yStart + ((i - 1) * 26); if x >= 30 and x <= 290 and y >= by and y <= by + 23 then cursorIndex = i; activateSelection() end end
        if x >= 30 and x <= 290 and y >= 210 and y <= 230 then cursorIndex = #pollinatorList + 1; activateSelection() end
    end
end