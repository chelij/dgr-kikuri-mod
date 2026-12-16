-- Kikuri for Fam, build 1.0.1. Only the dialogue camera overlaps the bar sprite.
local camera, hidden, pending, cooldown, warned = nil, nil, false, 0, false
local function valid(o)
    return o and o:IsValid()
end

-- Relative to the shared movie plane in the bar dialogue shot.
local zoom, lift = 1.29, 9.4
local portrait, originalScale, originalPosition

local function framePortrait()
    if valid(portrait) then return end
    local actor = FindFirstOf("BP_BT0000_C")
    local plane = valid(actor) and actor.PlaneMovie or nil
    if not valid(plane) then return end
    local pos = plane:K2_GetComponentLocation()
    if math.abs(pos.Y+200)>0.5 or math.abs(pos.Z-170.1)>0.5 then return end
    originalPosition = {X=pos.X,Y=pos.Y,Z=pos.Z}
    local s = plane:K2_GetComponentScale()
    originalScale = {X=s.X,Y=s.Y,Z=s.Z}
    portrait = plane
    plane:SetWorldScale3D({X=s.X*zoom,Y=s.Y*zoom,Z=s.Z*zoom})
    plane:K2_SetWorldLocation({X=originalPosition.X,Y=originalPosition.Y,Z=originalPosition.Z+lift},false,{},true)
    print("[KikuriDialogue] Framed portrait\n")
end

local function restore()
    if valid(portrait) then
        portrait:SetWorldScale3D(originalScale)
        portrait:K2_SetWorldLocation(originalPosition,false,{},true)
        print("[KikuriDialogue] Restored movie plane\n")
    end
    portrait,originalScale,originalPosition = nil,nil,nil
    if valid(hidden) then
        hidden:SetHiddenInGame(false, false)
        print("[KikuriDialogue] Restored bar sprite\n")
    end
    hidden = nil
end

local function update()
    if not valid(camera) then
        restore()
        local pc = FindFirstOf("PlayerController")
        camera = valid(pc) and pc.PlayerCameraManager or nil
        if not valid(camera) then cooldown = 20 return end
    end
    local p = camera:GetCameraLocation()
    if math.abs(p.X + 60) > 0.5 or math.abs(p.Y + 90) > 0.5 or math.abs(p.Z - 196.15) > 0.5 then
        if hidden or portrait then restore() end
        return
    end
    framePortrait()
    if valid(hidden) then return end
    for _, actor in ipairs(FindAllOf("BP_LookPlayerCamera_C") or {}) do
        if valid(actor) and actor:GetFullName():find("LV_Sandbox_SearchMode_Fam.", 1, true) then
            local plane = actor.Plane
            if valid(plane) and not plane.bHiddenInGame and plane:IsVisible() then
                plane:SetHiddenInGame(true, false)
                hidden = plane
                print("[KikuriDialogue] Hid bar sprite\n")
                return
            end
        end
    end
    cooldown = 5
end

LoopAsync(10, function()
    if pending then return false end
    if cooldown > 0 then cooldown = cooldown - 1 return false end
    pending = true
    ExecuteInGameThread(function()
        local ok,err = pcall(update)
        if not ok then
            pcall(restore)
            camera, cooldown = nil, 50
            if not warned then print("[KikuriDialogue] "..tostring(err).."\n") warned = true end
        end
        pending = false
    end)
    return false
end)
print("[KikuriDialogue] Loaded\n")
