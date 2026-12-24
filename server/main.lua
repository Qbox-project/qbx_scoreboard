local config = require 'config.server'
local activityOwners = {}
GlobalState.illegalActions = config.illegalActions

lib.callback.register('qbx_scoreboard:server:getScoreboardData', function()
    local totalPlayers = 0
    local onDutyServices = {}
    local onDutyAdmins = {}

    for _, v in pairs(exports.qbx_core:GetQBPlayers()) do
        if v then
            totalPlayers += 1

            local service = v.PlayerData.job.type
            if service and v.PlayerData.job.onduty then
                onDutyServices[service] = (onDutyServices[service] or 0) + 1
            end

            onDutyAdmins[v.PlayerData.source] = IsPlayerAceAllowed(v.PlayerData.source, 'admin') and v.PlayerData.metadata.optin and true or nil
        end
    end

    return totalPlayers, onDutyServices.leo or 0, onDutyAdmins, onDutyServices
end)

local function setActivityBusy(name, bool)
    if type(name) ~= 'string' or type(bool) ~= 'boolean' then return end

    local illegalActions = GlobalState.illegalActions
    if not illegalActions[name] then return end

    illegalActions[name].busy = bool
    GlobalState.illegalActions = illegalActions
end

---@deprecated use the setActivityBusy export instead
AddEventHandler('qb-scoreboard:server:SetActivityBusy', setActivityBusy)
exports('SetActivityBusy', setActivityBusy)

---Adds an activity until the calling resource stops. Registering it again updates it.
---@param name string
---@param activity { label: string, minimumPolice?: integer, requiredServices?: table<string, integer> }
---@return boolean success false if the name belongs to the config or another resource
local function registerActivity(name, activity)
    if type(name) ~= 'string' or type(activity) ~= 'table' or type(activity.label) ~= 'string' then return false end

    local owner = GetInvokingResource()
    local illegalActions = GlobalState.illegalActions
    local current = illegalActions[name]
    if current and activityOwners[name] ~= owner then return false end

    activityOwners[name] = owner
    illegalActions[name] = {
        label = activity.label,
        minimumPolice = activity.minimumPolice,
        requiredServices = activity.requiredServices,
        busy = current?.busy,
    }
    GlobalState.illegalActions = illegalActions
    return true
end

exports('RegisterActivity', registerActivity)

AddEventHandler('onResourceStop', function(resource)
    local illegalActions = GlobalState.illegalActions
    local hasChanged = false
    for name, owner in pairs(activityOwners) do
        if owner == resource then
            activityOwners[name] = nil
            illegalActions[name] = nil
            hasChanged = true
        end
    end

    if hasChanged then GlobalState.illegalActions = illegalActions end
end)
