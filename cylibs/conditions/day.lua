---------------------------
-- Condition checking whether it is currently any of the given days.
-- @class module
-- @name DayCondition
local serializer_util = require('cylibs/util/serializer_util')

local Condition = require('cylibs/conditions/condition')
local GroupConfigItem = require('ui/settings/editors/config/GroupConfigItem')
local localization_util = require('cylibs/util/localization_util')
local MultiPickerConfigItem = require('ui/settings/editors/config/MultiPickerConfigItem')
local PickerConfigItem = require('ui/settings/editors/config/PickerConfigItem')
local DayCondition = setmetatable({}, { __index = Condition })
DayCondition.__index = DayCondition
DayCondition.__type = "DayCondition"
DayCondition.__class = "DayCondition"

function DayCondition.new(day_ids)
    local self = setmetatable(Condition.new(), DayCondition)
    self.day_id = day_id or windower.ffxi.get_info().day
    return self
end

function DayCondition:is_satisfied(target_index)
    local current_day_id = windower.ffxi.get_info().day
    return self.day_id == current_day_id
end

function DayCondition:get_config_items()
    local all_day_ids = L{}
    for i = 1, #res.days do
        if res.days[i] then
            all_day_ids:append(res.days[i].en)
        end
    end
    all_day_ids:sort()
    all_day_ids = all_day_ids:map(function(day_name) return res.days:with('en', day_name).id  end)

    return L{
        PickerConfigItem.new('day_id', self.day_id or windower.ffxi.get_info().day, all_day_ids, function(day_id)
                return res.days[day_id].en
            end, "Day"),
    }
end

function DayCondition:tostring()
    return "Current Day: "..localization_util.commas(L(self.day_ids):map(function(day_id) return res.days[day_id].en end))
end

function DayCondition.description()
    return "Current Day."
end

function DayCondition.valid_targets()
    return S{ Condition.TargetType.Self }
end

function DayCondition:serialize()
    return "DayCondition.new(" .. serializer_util.serialize_args(self.day_ids) .. ")"
end

return DayCondition




