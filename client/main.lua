local config = require 'config.client'
local isScoreboardOpen, onDutyAdmins
local openRequest = 0

local function shouldShowPlayerId(targetServerId)
    if config.idVisibility == 'all' then return true end
    if onDutyAdmins[cache.serverId] then return true end
    if config.idVisibility == 'admin_only' then return false end
    if config.idVisibility == 'admin_excluded' and onDutyAdmins[targetServerId] then return false end
    return true
end

local function drawPlayerNumbers()
    CreateThread(function()
        while isScoreboardOpen do
            local players = cache('nearbyPlayers', function()
                local p = lib.getNearbyPlayers(GetEntityCoords(cache.ped), config.visibilityDistance, true)

                for i = #p, 1, -1 do
                    p[i].serverId = GetPlayerServerId(p[i].id)

                    if not shouldShowPlayerId(p[i].serverId) then
                        p[i] = p[#p]
                        p[#p] = nil
                    end
                end

                return p
            end, 1000)

            for i = 1, #players do
                local player = players[i]
                local pedCoords = GetEntityCoords(player.ped)
                qbx.drawText3d({
                    text = '['..player.serverId..']',
                    coords = vec3(pedCoords.x, pedCoords.y, pedCoords.z + 1.0),
                })
            end
            Wait(0)
        end
    end)
end

-- Command

local function openScoreboard()
    isScoreboardOpen = true
    openRequest += 1
    local request = openRequest
    local players, _, admins, services = lib.callback.await('qbx_scoreboard:server:getScoreboardData')
    if not isScoreboardOpen or request ~= openRequest then return end

    if not players then
        isScoreboardOpen = false
        return
    end

    onDutyAdmins = admins

    SendNUIMessage({
        action = 'open',
        players = players,
        maxPlayers = config.maxPlayers,
        activities = GlobalState.illegalActions,
        services = services
    })

    drawPlayerNumbers()
end

local function closeScoreboard()
    SendNUIMessage({
        action = 'close',
    })

    isScoreboardOpen = false
end

-- ox_lib ignores a key release while the pause menu is active
local function closeOnPause()
    CreateThread(function()
        repeat
            Wait(0)
            if IsPauseMenuActive() then
                closeScoreboard()
            end
        until not isScoreboardOpen
    end)
end

if config.toggle then
    lib.addKeybind({
        name = 'scoreboard',
        description = 'Open Scoreboard',
        defaultKey = config.openKey,
        onPressed = function()
            if isScoreboardOpen then
                closeScoreboard()
            else
                openScoreboard()
            end
        end,
    })
else
    lib.addKeybind({
        name = 'scoreboard',
        description = 'Open Scoreboard',
        defaultKey = config.openKey,
        onPressed = function()
            closeOnPause()
            openScoreboard()
        end,
        onReleased = closeScoreboard
    })
end
