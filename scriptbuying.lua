-- ================================================
-- 📱 MOBILE INTELLIGENT BYPASS v4.0
-- ⚡ FULLY OPTIMIZED FOR: loadstring(game:HttpGet(""))()
-- 👆 TOUCH-FRIENDLY UI WITH FINGER CONTROL
-- ================================================

-- First, check if we're on mobile
local isMobile = false
pcall(function()
    isMobile = game:GetService("UserInputService").TouchEnabled
end)

print("📱 Mobile Mode:", isMobile)

-- Use safe service getting
local function getService(serviceName)
    local success, service = pcall(function()
        return game:GetService(serviceName)
    end)
    return success and service or nil
end

-- Get services safely
local Players = getService("Players")
local ReplicatedStorage = getService("ReplicatedStorage")
local UserInputService = getService("UserInputService") or {TouchEnabled = false}

if not Players or not ReplicatedStorage then
    print("❌ Essential services not available")
    return
end

local plr = Players.LocalPlayer
if not plr then
    print("❌ Player not found")
    return
end

-- ================================================
-- 🧠 INTELLIGENT ATTACK MEMORY SYSTEM
-- ================================================

local AttackMemory = {
    -- RemoteEvents that worked before
    successfulRemotes = {},
    
    -- Patterns that failed (avoid repeating)
    failedPatterns = {},
    
    -- Remotes in cooldown
    cooldownRemotes = {},
    
    -- Last attack time (global cooldown)
    lastAttackTime = 0,
    
    -- Success counter
    totalSuccesses = 0
}

-- Mobile configuration
local MOBILE_CONFIG = {
    Version = "INTELLIGENT_v4.0",
    MaxRuntime = 45, -- Shorter for mobile battery
    MaxAttempts = 4, -- Smarter, not harder
    CooldownTime = 35, -- Base cooldown
    UseFingerControl = true
}

-- Attack state
local attackActive = false
local attackStartTime = 0

-- ================================================
-- 🧠 SMART FUNCTIONS
-- ================================================

-- Generate VARIED payloads (not predictable)
local function generateSmartPayloads(productId)
    local allPayloads = {}
    
    -- Different payload structures
    local baseStructures = {
        -- Structure 1: Simple ID
        function(id) return id end,
        
        -- Structure 2: Table with id
        function(id) return {id = id} end,
        
        -- Structure 3: Table with productId
        function(id) return {productId = id} end,
        
        -- Structure 4: With player info
        function(id) return {
            assetId = id,
            playerId = plr.UserId,
            playerName = plr.Name
        } end,
        
        -- Structure 5: String format
        function(id) return tostring(id) end,
        
        -- Structure 6: Nested purchase
        function(id) return {
            purchaseData = {
                itemId = id,
                price = 0,
                currency = "Robux"
            }
        } end,
        
        -- Structure 7: With timestamp
        function(id) return {
            id = id,
            timestamp = os.time(),
            source = "Mobile"
        } end,
        
        -- Structure 8: Minimal
        function(id) return {i = id} end
    }
    
    -- Shuffle structures randomly
    local shuffled = {}
    for i = 1, #baseStructures do
        table.insert(shuffled, baseStructures[i])
    end
    
    -- Fisher-Yates shuffle
    for i = #shuffled, 2, -1 do
        local j = math.random(1, i)
        shuffled[i], shuffled[j] = shuffled[j], shuffled[i]
    end
    
    -- Generate payloads with RANDOM noise
    for i, structFunc in ipairs(shuffled) do
        local payload = structFunc(productId)
        
        -- Add random noise 30% of the time
        if math.random(1, 10) <= 3 and type(payload) == "table" then
            payload["_r"] = math.random(1000, 9999)
            payload["_t"] = os.time() + math.random(-10, 10)
        end
        
        table.insert(allPayloads, payload)
        
        -- Limit for mobile (less is more)
        if #allPayloads >= 6 then break end
    end
    
    return allPayloads
end

-- Find RELEVANT remotes intelligently
local function findRelevantRemotes()
    local relevant = {}
    
    if not ReplicatedStorage then return relevant end
    
    -- First pass: collect all remotes
    local allRemotes = {}
    for _, remote in pairs(ReplicatedStorage:GetDescendants()) do
        if remote:IsA("RemoteEvent") then
            table.insert(allRemotes, remote)
        end
    end
    
    -- Score each remote based on relevance
    for _, remote in ipairs(allRemotes) do
        local name = remote.Name:lower()
        local score = 0
        
        -- Skip if in cooldown
        if AttackMemory.cooldownRemotes[remote.Name] then
            local cooldownEnd = AttackMemory.cooldownRemotes[remote.Name]
            if os.time() - cooldownEnd < 60 then
                -- Still in cooldown, skip
                goto continue
            else
                -- Cooldown expired, remove
                AttackMemory.cooldownRemotes[remote.Name] = nil
            end
        end
        
        -- Score based on keywords
        local keywords = {
            buy = 20, purchase = 20, gamepass = 15, 
            product = 15, item = 10, shop = 10,
            acquire = 10, get = 5, unlock = 10
        }
        
        for keyword, points in pairs(keywords) do
            if name:find(keyword) then
                score = score + points
            end
        end
        
        -- Bonus for previously successful remotes
        if AttackMemory.successfulRemotes[remote.Name] then
            score = score + 30
        end
        
        -- Penalty for recently failed
        if AttackMemory.failedPatterns[remote.Name] then
            score = score - 5
        end
        
        if score > 0 then
            table.insert(relevant, {
                remote = remote,
                score = score,
                name = remote.Name
            })
        end
        
        ::continue::
    end
    
    -- Sort by score (highest first)
    table.sort(relevant, function(a, b)
        return a.score > b.score
    end)
    
    -- Limit for mobile performance
    if #relevant > 8 then
        for i = 9, #relevant do
            relevant[i] = nil
        end
    end
    
    return relevant
end

-- Safe mobile request with delays
local function mobileSafeRequest(func)
    if not attackActive then return nil end
    
    -- Random delay (human-like)
    local delay = 0.3 + (math.random() * 0.4)
    task.wait(delay)
    
    local success, result = pcall(func)
    return success and result
end

-- Cleanup after attack
local function cleanupAfterAttack()
    print("🧹 Cleaning up attack traces...")
    
    -- Reset attack state
    attackActive = false
    attackStartTime = 0
    
    -- Clear temporary UI if exists
    pcall(function()
        local gui = plr.PlayerGui:FindFirstChild("AttackStatus")
        if gui then gui:Destroy() end
    end)
    
    -- Reduce memory usage on mobile
    if isMobile then
        -- Keep only recent successes
        local recentTime = os.time() - 300 -- 5 minutes
        for name, data in pairs(AttackMemory.successfulRemotes) do
            if data.timestamp and data.timestamp < recentTime then
                AttackMemory.successfulRemotes[name] = nil
            end
        end
    end
    
    print("✅ Cleanup complete")
end

-- Simulate normal player activity (stealth)
local function simulateNormalActivity()
    if not isMobile then return end
    
    print("🎮 Simulating normal activity...")
    
    -- Just wait randomly (simulates AFK or thinking)
    local activities = {
        function() task.wait(math.random(2, 5)) end,
        function() task.wait(math.random(1, 3)) end,
        function() task.wait(math.random(3, 6)) end
    }
    
    -- Do 1-3 random "activities"
    for i = 1, math.random(1, 3) do
        activities[math.random(1, #activities)]()
        print("  . Activity " .. i .. " complete")
    end
end

-- ================================================
-- 🧠 INTELLIGENT MOBILE ATTACK
-- ================================================

local function INTELLIGENT_MOBILE_ATTACK(productId)
    -- Check if already attacking
    if attackActive then
        return {"❌ Attack already running"}
    end
    
    -- Check global cooldown
    local timeSinceLast = os.time() - AttackMemory.lastAttackTime
    if timeSinceLast < MOBILE_CONFIG.CooldownTime then
        local waitTime = MOBILE_CONFIG.CooldownTime - timeSinceLast
        return {"⏳ Please wait " .. waitTime .. "s (cooldown)"}
    end
    
    -- Start attack
    attackActive = true
    attackStartTime = os.time()
    local results = {}
    
    print("\n" .. string.rep("=", 40))
    print("🎯 INTELLIGENT ATTACK STARTED")
    print("📱 Mobile Optimized | Touch Controls")
    print(string.rep("=", 40))
    
    -- Auto-stop timer
    task.spawn(function()
        while attackActive do
            task.wait(1)
            if os.time() - attackStartTime >= MOBILE_CONFIG.MaxRuntime then
                print("⏰ Auto-stopping (time limit)")
                cleanupAfterAttack()
                break
            end
        end
    end)
    
    -- Main attack in background
    task.spawn(function()
        -- PHASE 1: Normal activity (stealth)
        simulateNormalActivity()
        
        -- PHASE 2: Intelligent targeting
        print("🔍 Finding relevant targets...")
        local relevantRemotes = findRelevantRemotes()
        print("🎯 Targeting " .. #relevantRemotes .. " relevant remotes")
        
        -- PHASE 3: Generate smart payloads
        local payloads = generateSmartPayloads(productId)
        print("💾 Generated " .. #payloads .. " varied payloads")
        
        -- PHASE 4: Execute attack
        local attempts = 0
        local maxAttempts = MOBILE_CONFIG.MaxAttempts
        
        for _, remoteData in ipairs(relevantRemotes) do
            if not attackActive or attempts >= maxAttempts then break end
            
            local remote = remoteData.remote
            print("  Trying: " .. remoteData.name .. " (score: " .. remoteData.score .. ")")
            
            -- Try different payloads on this remote
            for payloadIndex, payload in ipairs(payloads) do
                if not attackActive or attempts >= maxAttempts then break end
                
                attempts = attempts + 1
                
                local result = mobileSafeRequest(function()
                    local success = pcall(function()
                        remote:FireServer(payload)
                    end)
                    return success
                end)
                
                if result == true then
                    -- SUCCESS!
                    table.insert(results, "✅ " .. remoteData.name)
                    
                    -- Remember this success
                    AttackMemory.successfulRemotes[remote.Name] = {
                        payloadIndex = payloadIndex,
                        timestamp = os.time(),
                        remoteName = remote.Name
                    }
                    
                    AttackMemory.totalSuccesses = AttackMemory.totalSuccesses + 1
                    print("    ✓ Success with payload #" .. payloadIndex)
                    
                    -- Break to next remote
                    break
                else
                    -- Failure, remember pattern
                    AttackMemory.failedPatterns[remote.Name] = os.time()
                    print("    ✗ Failed with payload #" .. payloadIndex)
                    
                    -- Small delay between attempts
                    task.wait(0.15 + math.random() * 0.1)
                end
            end
            
            -- Delay between different remotes
            if attackActive then
                task.wait(0.3 + math.random() * 0.2)
            end
        end
        
        -- PHASE 5: Post-attack
        AttackMemory.lastAttackTime = os.time()
        
        -- Update cooldown based on results
        if #results > 0 then
            MOBILE_CONFIG.CooldownTime = math.min(120, 35 + (#results * 10))
            print("✅ Attack successful! Increased cooldown to " .. MOBILE_CONFIG.CooldownTime .. "s")
        else
            print("❌ No successes this round")
        end
        
        -- Cleanup
        cleanupAfterAttack()
        
        print("\n" .. string.rep("=", 40))
        print("📊 ATTACK SUMMARY")
        print("Successes: " .. #results)
        print("Total Successes: " .. AttackMemory.totalSuccesses)
        print("Next cooldown: " .. MOBILE_CONFIG.CooldownTime .. "s")
        print(string.rep("=", 40))
    end)
    
    -- Wait for results
    local waitTime = 0
    while attackActive and waitTime < MOBILE_CONFIG.MaxRuntime do
        task.wait(1)
        waitTime = waitTime + 1
    end
    
    return results
end

-- ================================================
-- 👆 TOUCH-FRIENDLY MOBILE UI
-- ================================================

local function CREATE_TOUCH_UI()
    -- Remove old UI
    pcall(function()
        plr.PlayerGui:FindFirstChild("TouchBypassUI"):Destroy()
    end)
    
    -- Create touch-friendly UI
    local gui = Instance.new("ScreenGui")
    gui.Name = "TouchBypassUI"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.IgnoreGuiInset = true  -- Full screen for touch
    
    -- Background (semi-transparent)
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    bg.BackgroundTransparency = 0.3
    bg.BorderSizePixel = 0
    
    -- Main container (centered, touch-friendly size)
    local main = Instance.new("Frame")
    main.Size = UDim2.new(0.85, 0, 0.5, 0)
    main.Position = UDim2.new(0.075, 0, 0.25, 0)
    main.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    main.BorderSizePixel = 0
    main.ClipsDescendants = true
    
    -- Rounded corners for modern look
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0.05, 0)
    corner.Parent = main
    
    -- Title (BIG for touch)
    local title = Instance.new("TextLabel")
    title.Text = "📱 INTELLIGENT BYPASS"
    title.Size = UDim2.new(1, 0, 0.15, 0)
    title.Position = UDim2.new(0, 0, 0.05, 0)
    title.BackgroundTransparency = 1
    title.TextColor3 = Color3.fromRGB(0, 200, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 20
    title.TextScaled = true
    
    -- ID Input (BIG for fingers)
    local input = Instance.new("TextBox")
    input.PlaceholderText = "Enter GamePass ID..."
    input.Text = ""
    input.Size = UDim2.new(0.8, 0, 0.18, 0)
    input.Position = UDim2.new(0.1, 0, 0.25, 0)
    input.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    input.TextColor3 = Color3.new(1, 1, 1)
    input.Font = Enum.Font.Gotham
    input.TextSize = 18
    input.TextScaled = true
    input.ClearTextOnFocus = false
    
    local inputCorner = Instance.new("UICorner")
    inputCorner.CornerRadius = UDim.new(0.2, 0)
    inputCorner.Parent = input
    
    -- Big touch button
    local button = Instance.new("TextButton")
    button.Text = "🚀 START ATTACK"
    button.Size = UDim2.new(0.8, 0, 0.25, 0)
    button.Position = UDim2.new(0.1, 0, 0.5, 0)
    button.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 18
    button.TextScaled = true
    button.AutoButtonColor = true
    button.Modal = true  -- Prevents clicking through
    
    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(0.2, 0)
    buttonCorner.Parent = button
    
    -- Status display
    local status = Instance.new("TextLabel")
    status.Text = "Ready for mobile attack"
    status.Size = UDim2.new(0.8, 0, 0.15, 0)
    status.Position = UDim2.new(0.1, 0, 0.8, 0)
    status.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
    status.TextColor3 = Color3.new(1, 1, 1)
    status.Font = Enum.Font.Gotham
    status.TextSize = 14
    status.TextScaled = true
    
    local statusCorner = Instance.new("UICorner")
    statusCorner.CornerRadius = UDim.new(0.2, 0)
    statusCorner.Parent = status
    
    -- Close button (top-right, touch size)
    local close = Instance.new("TextButton")
    close.Text = "✕"
    close.Size = UDim2.new(0.12, 0, 0.12, 0)
    close.Position = UDim2.new(0.85, 0, 0.02, 0)
    close.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    close.TextColor3 = Color3.new(1, 1, 1)
    close.Font = Enum.Font.GothamBold
    close.TextSize = 16
    
    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0.3, 0)
    closeCorner.Parent = close
    
    -- Assemble UI
    title.Parent = main
    input.Parent = main
    button.Parent = main
    status.Parent = main
    close.Parent = main
    main.Parent = gui
    bg.Parent = gui
    gui.Parent = plr.PlayerGui
    
    -- ================================================
    -- 👆 TOUCH CONTROLS & FUNCTIONALITY
    -- ================================================
    
    -- Make UI draggable with touch
    local dragging = false
    local dragInput, dragStart, startPos
    
    local function updateInput(input)
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale, 
            startPos.X.Offset + delta.X,
            startPos.Y.Scale, 
            startPos.Y.Offset + delta.Y
        )
    end
    
    -- Title is draggable area
    title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    
    title.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch and dragging then
            updateInput(input)
        end
    end)
    
    -- Button functionality
    button.MouseButton1Click:Connect(function()
        if attackActive then
            status.Text = "Please wait..."
            task.wait(1)
            status.Text = "Attack in progress"
            return
        end
        
        local targetId = tonumber(input.Text)
        if not targetId then
            status.Text = "Enter valid number!"
            status.BackgroundColor3 = Color3.fromRGB(200, 100, 0)
            task.wait(1.5)
            status.Text = "Ready"
            status.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
            return
        end
        
        -- Visual feedback
        button.Text = "⏳ RUNNING..."
        button.BackgroundColor3 = Color3.fromRGB(255, 150, 0)
        status.Text = "Intelligent attack started"
        status.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
        
        -- Run attack in background
        task.spawn(function()
            local results = INTELLIGENT_MOBILE_ATTACK(targetId)
            
            -- Update status based on results
            if #results > 0 then
                status.Text = "✅ " .. #results .. " successes!"
                status.BackgroundColor3 = Color3.fromRGB(0, 180, 0)
                
                -- Show results briefly
                for i, r in ipairs(results) do
                    print("[SUCCESS] " .. r)
                    if i <= 3 then  -- Show first 3
                        task.wait(0.5)
                    end
                end
            else
                status.Text = "❌ No successes"
                status.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
            end
            
            -- Reset button
            button.Text = "🚀 START ATTACK"
            button.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
            
            -- Return to ready state
            task.wait(3)
            status.Text = "Ready for mobile attack"
            status.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
        end)
    end)
    
    -- Close button
    close.MouseButton1Click:Connect(function()
        gui:Destroy()
        print("📱 UI closed")
    end)
    
    -- Touch feedback for buttons
    local function touchFeedback(buttonObj)
        local originalColor = buttonObj.BackgroundColor3
        buttonObj.BackgroundColor3 = Color3.fromRGB(
            math.min(255, originalColor.R * 255 + 40),
            math.min(255, originalColor.G * 255 + 40),
            math.min(255, originalColor.B * 255 + 40)
        )
        
        task.wait(0.1)
        buttonObj.BackgroundColor3 = originalColor
    end
    
    button.MouseButton1Down:Connect(function() touchFeedback(button) end)
    close.MouseButton1Down:Connect(function() touchFeedback(close) end)
    
    print("✅ Touch UI created (drag with title)")
    return gui
end

-- ================================================
-- 📱 INITIALIZATION
-- ================================================

-- Wait for game to load
task.wait(2)

print("\n" .. string.rep("=", 50))
print("🧠 INTELLIGENT MOBILE BYPASS v4.0")
print("👆 Touch-friendly | Smart learning")
print("⚡ Optimized for: loadstring(game:HttpGet(''))()")
print(string.rep("=", 50))

-- Create UI if possible
if plr and plr.PlayerGui then
    CREATE_TOUCH_UI()
    
    -- Welcome notification
    task.spawn(function()
        local notify = Instance.new("TextLabel")
        notify.Text = "👆 Touch UI Ready - Drag to move"
        notify.Size = UDim2.new(0.8, 0, 0.06, 0)
        notify.Position = UDim2.new(0.1, 0, 0.02, 0)
        notify.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
        notify.TextColor3 = Color3.new(1, 1, 1)
        notify.Font = Enum.Font.GothamBold
        notify.TextSize = 14
        notify.TextScaled = true
        notify.Parent = plr.PlayerGui
        
        task.wait(5)
        pcall(function() notify:Destroy() end)
    end)
else
    print("⚠️ Could not create UI - using console mode")
    print("Usage: IntelligentAttack(123)")
end

-- Export functions globally
_G.IntelligentAttack = INTELLIGENT_MOBILE_ATTACK
_G.ResetMemory = function()
    AttackMemory = {
        successfulRemotes = {},
        failedPatterns = {},
        cooldownRemotes = {},
        lastAttackTime = 0,
        totalSuccesses = 0
    }
    print("🧠 Memory reset")
end
_G.GetStats = function()
    return {
        successes = AttackMemory.totalSuccesses,
        rememberedRemotes = #AttackMemory.successfulRemotes,
        isMobile = isMobile,
        cooldown = MOBILE_CONFIG.CooldownTime
    }
end

print("\n✅ SYSTEM READY!")
print("Commands:")
print("  IntelligentAttack(ID) - Start smart attack")
print("  GetStats() - View statistics")
print("  ResetMemory() - Clear learning memory")
print("\n📱 Use on mobile with: loadstring(game:HttpGet('URL'))()")

return "🧠 Intelligent Mobile Bypass v4.0 Loaded"
