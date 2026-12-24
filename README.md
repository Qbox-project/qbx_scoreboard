# qbx_scoreboard
Scoreboard for Qbox

## Activity requirements
An activity shows as available when enough players are on duty. `minimumPolice` counts on-duty police. Use `requiredServices` to require any job `type` from `qbx_core/shared/jobs.lua` instead:

```lua
pacific = {
    label = 'Pacific Bank',
    requiredServices = { leo = 5, ems = 1 },
},
```

This only changes what the scoreboard shows. The resource behind the activity still enforces its own requirements.

## Server exports
### RegisterActivity
Adds an activity from another resource. It is removed when that resource stops. Returns `false` if the name is already used by the config or another resource.

```lua
local function registerActivity()
    if GetResourceState('qbx_scoreboard') ~= 'started' then return end

    exports.qbx_scoreboard:RegisterActivity('art_gallery', {
        label = 'Art Gallery',
        requiredServices = { leo = 4, ems = 1 },
    })
end

registerActivity()

AddEventHandler('onServerResourceStart', function(resource)
    if resource == 'qbx_scoreboard' then registerActivity() end
end)
```

### SetActivityBusy
Shows an activity as busy or no longer busy.

```lua
exports.qbx_scoreboard:SetActivityBusy('art_gallery', true)
```
