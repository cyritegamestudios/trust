---------------------------
-- Job file for Ninja.
-- @class module
-- @name Ninja

local ConditionalCondition = require('cylibs/conditions/conditional')

local Job = require('cylibs/entity/jobs/job')
local Ninja = setmetatable({}, {__index = Job })
Ninja.__index = Ninja

-------
-- Default initializer for a new Ninja.
-- @treturn NIN A Ninja
function Ninja.new()
    local self = setmetatable(Job.new('NIN'), Ninja)
    return self
end

-------
-- Returns all AOE spells.
-- @treturn list List of AOE spell names
function Ninja:get_aoe_spells()
    return L{}
end

-------
-- Returns whether the player has any copy images.
-- @tparam list player_buff_ids List of active player buffs
-- @treturn boolean True if the player has at least one copy image remaining
function Ninja:has_shadows(player_buff_ids)
    player_buff_ids = L(windower.ffxi.get_player().buffs)
    return buff_util.is_any_buff_active(L{ 66, 444, 445, 446 }, player_buff_ids)
end

-------
-- Returns whether an Utsusemi spell overrides another Utsusemi spell.
-- @tparam number current_spell_id Spell id of current shadows
-- @tparam number new_spell_id Spell id of new shadows
-- @treturn boolean True if the new spell overrides the current spell
function Ninja:should_cancel_shadows(current_spell_id, new_spell_id)
    if current_spell_id == nil then
        return true
    elseif current_spell_id == 338 then
        return false--L{ 339, 340 }:contains(new_spell_id)
    elseif current_spell_id == 339 then
        return L{ 338 }:contains(new_spell_id)
    elseif current_spell_id == 340 then
        return L{ 338, 339 }:contains(new_spell_id)
    else
        return false
    end
end

-------
-- Returns a list of conditions for an ability.
-- @tparam Spell|JobAbility ability The ability
-- @treturn list List of conditions
function Ninja:get_conditions_for_ability(ability)
    local conditions = Job.get_conditions_for_ability(self, ability)
    local tools = self:get_tools_for_spell(ability)
    if tools:length() > 0 then
        local item_conditions = tools:map(function(tool_name)
            return ItemCountCondition.new(tool_name, 1, Condition.Operator.GreaterThanOrEqualTo)
        end)
        conditions:append(ConditionalCondition.new(item_conditions, Condition.LogicalOperator.Or))
    end
    return conditions
end

local Ninjutsu = {}

Ninjutsu.Buffing = {
    ['Tonko']    = 'Shinobi-Tabi',
    ['Utsusemi'] = 'Shihei',
    ['Monomi']   = 'Sanjaku-Tenugui',
    ['Myoshu']   = 'Kabenro',
    ['Migawari'] = 'Mokujin',
    ['Gekka']    = 'Ranka',
    ['Yain']     = 'Furusumi',
    ['Kakka']    = 'Ryuno',
}

Ninjutsu.Enfeebling = {
    ['Kurayami'] = 'Sairui-Ran',
    ['Hojo']     = 'Kaginawa',
    ['Dokumori'] = 'Kodoku',
    ['Jubaku']   = 'Jusatsu',
    ['Aisha']    = 'Soshi',
    ['Yurin']    = 'Jinko',
}

Ninjutsu.Elemental = {
    ['Katon']  = 'Uchitake',
    ['Suiton'] = 'Mizu-Deppo',
    ['Raiton'] = 'Hiraishin',
    ['Doton']  = 'Makibishi',
    ['Huton']  = 'Kawahori-Ogi',
    ['Hyoton'] = 'Tsurara',
}

function Ninja:get_tools_for_spell(spell)
    local spell_name = spell:get_name()
    local find_specific_tool = function(map)
        for prefix, tool in pairs(map) do
            if string.match(spell_name, prefix) then
                return tool
            end
        end
        return nil
    end

    local buff_tool = find_specific_tool(Ninjutsu.Buffing)
    if buff_tool then
        return L{ buff_tool, 'Shikanofuda' }
    end

    local enfeeble_tool = find_specific_tool(Ninjutsu.Enfeebling)
    if enfeeble_tool then
        return L{ enfeeble_tool, 'Chonofuda' }
    end

    local elemental_tool = find_specific_tool(Ninjutsu.Elemental)
    if elemental_tool then
        return L{ elemental_tool, 'Inoshishinofuda' }
    end

    return L{}
end

return Ninja
