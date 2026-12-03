---------------------------
-- Condition checking whether the player is in any of the given weathers.
-- @class module
-- @name WeatherCondition
local serializer_util = require('cylibs/util/serializer_util')

local Condition = require('cylibs/conditions/condition')
local GroupConfigItem = require('ui/settings/editors/config/GroupConfigItem')
local localization_util = require('cylibs/util/localization_util')
local MultiPickerConfigItem = require('ui/settings/editors/config/MultiPickerConfigItem')
local PickerConfigItem = require('ui/settings/editors/config/PickerConfigItem')
local WeatherCondition = setmetatable({}, { __index = Condition })
WeatherCondition.__index = WeatherCondition
WeatherCondition.__type = "WeatherCondition"
WeatherCondition.__class = "WeatherCondition"

function WeatherCondition.new(element_id)
    local self = setmetatable(Condition.new(), WeatherCondition)
    self.element_id = element_id or 15
    self.weather_intensity = weather_intensity or "Either"
    return self
end

function WeatherCondition:is_satisfied(target_index)
    local current_weather_id = windower.ffxi.get_info().weather
    local weather_info = res.weather[current_weather_id]
    local current_element_id = weather_info and weather_info.element or 15
    if self.element_id == 15 then
        return self.element_id == current_element_id
    elseif self.weather_intensity == "High" then
        return current_weather_id % 2 == 1 and current_element_id == self.element_id
    elseif self.weather_intensity == "Low" then
        return current_weather_id % 2 == 0 and current_element_id == self.element_id
    else
        return current_element_id == self.element_id
    end
end

function WeatherCondition:get_config_items()
    local all_element_ids = L{}
    for id, element in pairs(res.elements) do
        if id ~= -1 then
            all_element_ids:append(id)
        end
    end

    all_element_ids:sort()

    local all_weather_intensities = L{"Either", "High", "Low"}

    return L{
        PickerConfigItem.new('element_id', self.element_id or -1, all_element_ids, function(element_id)
                return res.elements[element_id].en
            end, "Weather"),
        PickerConfigItem.new('weather_intensity', self.weather_intensity or all_weather_intensities[1], all_weather_intensities, nil, "Weather Intensity"),
    }
end

function WeatherCondition:tostring()
    return "Current Weather Element: ".. res.elements[self.element_id].en
end

function WeatherCondition.description()
    return "Current Weather Element and Intensity. High is double weather. Low is single weather. Either just checks the element."
end

function WeatherCondition.valid_targets()
    return S{ Condition.TargetType.Self }
end

function WeatherCondition:serialize()
    return "WeatherCondition.new(" .. serializer_util.serialize_args(self.element_id) .. ")"
end

return WeatherCondition




