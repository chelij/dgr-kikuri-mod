-- Lower only the character plane as the shot-selection camera moves into place.
-- Coordinates in Unreal units for the main table in build 1.0.1.
local drop = 14
local cam, plane, home
local cooldown, pending, reported = 0, false, false
local function valid(obj)
    return obj and obj:IsValid()
end
local function restore()
    if home and valid(plane) then
        plane:K2_SetWorldLocation(home, false, {}, true)
    end
    home = nil
end
local function update()
    if not valid(cam) then
        restore()
        local pc = FindFirstOf("PlayerController")
        cam = valid(pc) and pc.PlayerCameraManager or nil
        if not valid(cam) then cooldown = 30 return end
    end
    local pos = cam:GetCameraLocation()
    local x, y, z = pos.X, pos.Y, pos.Z
    -- Selection ends at (0,-18,145). The toast holds at (0,2,165).
    if math.abs(x)>3 or z>=164 or z<142 or y< -21 or y>21 then
        restore()
        return
    end
    if not valid(plane) then
        home = nil
        local actor = FindFirstOf("BP_BT0000_C")
        plane = valid(actor) and actor.PlaneMovie or nil
        if not valid(plane) then cooldown = 8 return end
    end
    local p = plane:K2_GetComponentLocation()
    if not home then
        if math.abs(p.Y+200)>0.5 or math.abs(p.Z-170.1)>0.5 then return end
        home = {X=p.X,Y=p.Y,Z=p.Z}
    end
    local fraction = math.min(1,(164-z)/19)
    local target = home.Z - drop * fraction
    if math.abs(p.Z-target)>0.01 then
        plane:K2_SetWorldLocation({X=home.X,Y=home.Y,Z=target}, false, {}, true)
    end
end
LoopAsync(10, function()
    if pending then return false end
    if cooldown>0 then cooldown=cooldown-1 return false end
    pending=true
    ExecuteInGameThread(function()
        local ok,err=pcall(update)
        if not ok then
            pcall(restore)
            cam,plane,home=nil,nil,nil
            cooldown=50
            if not reported then print("[KikuriSelection] "..tostring(err).."\n") reported=true end
        end
        pending=false
    end)
    return false
end)
print("[KikuriSelection] Loaded\n")
