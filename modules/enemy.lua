local enemyModule = {}

local attackPatterns = {
    max_slot = function(slots)

        local maxVal = 0
        for _, val in ipairs(slots) do
            if val > maxVal then maxVal = val end
        end
        return maxVal
    end,
    
    min_and_right = function(slots)

        if #slots == 0 then return 0 end
        local minVal = math.huge
        local minIdx = 1
        for i, val in ipairs(slots) do
            if val < minVal then
                minVal = val
                minIdx = i
            end
        end

        local rightIdx = (minIdx % #slots) + 1
        local rightVal = slots[rightIdx] or 0
        return minVal + rightVal
    end
}

function enemyModule.create(enemyType)
    local enemy = {
        name = "Monster",
        slots = {},
        patternName = "max_slot",
        spriteName = "placeholder_enemy.png"
    }

    if enemyType == "tutorial" then
        enemy.name = "Scrap Hound"
        enemy.slots = {5, 1, 5}
        enemy.patternName = "max_slot"
    elseif enemyType == "bandit" then
        enemy.name = "Desperado"
        enemy.slots = {8, 12, 5, 6}
        enemy.patternName = "min_and_right"
    end

    enemy.attack = attackPatterns[enemy.patternName]

    return enemy
end

return enemyModule
