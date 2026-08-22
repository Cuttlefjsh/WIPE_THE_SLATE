local showdown = {}

local currentEnemy = nil
-- Фазы боя: "player_turn", "fanning_animation", "enemy_turn", "victory"
local combatPhase = "player_turn" 

function showdown:enter(from, enemyType)
    combatPhase = "player_turn"
    -- Используем глобальный модуль enemy (из enemy.lua) и передаем тип врага
    currentEnemy = enemy.create(enemyType or "tutorial")
end

function showdown:keypressed(key)
    -- Запрещаем любой ввод, если сейчас не ход игрока
    if combatPhase ~= "player_turn" then return end

    if key == "left" or key == "a" then
        revolver.shift(player.equipped, "left")
    elseif key == "right" or key == "d" then
        revolver.shift(player.equipped, "right")
    elseif key == "f" then
        combatPhase = "fanning_animation"
        
        -- Выстрел
        revolver.executeFanning(player.equipped, currentEnemy.slots)
        
        -- Проверка исхода залпа
        if #currentEnemy.slots == 0 then
            combatPhase = "victory"
            -- Игрок победил! Здесь можно сделать переход на экран наград:
            -- gamestate.switch(deckbuild, "victory_reward")
        else
            combatPhase = "enemy_turn"
            self:enemyAttack()
        end
    end
end

function showdown:enemyAttack()
    -- ИСПРАВЛЕНО: вызываем через точку, чтобы не ломать аргументы в enemy.lua
    local enemyDmg = currentEnemy.attack(currentEnemy.slots)
    player.hp = player.hp - enemyDmg
    print(string.format("%s attacks and deals %d dmg! player's HP: %d", currentEnemy.name, enemyDmg, player.hp))
    
    if player.hp <= 0 then
        print("You died.")
        -- Сюда позже добавим экран GameOver или сброс прогресса
    else
        -- Возвращаем ход игроку, снова разрешая нажимать кнопки
        combatPhase = "player_turn"
    end
end

function showdown:draw()
    -- Используем глобальные width и height из main.lua
    love.graphics.setColor(1, 1, 1)
    love.graphics.print(string.format("PLAYER HP: %d / %d", player.hp, player.maxHp), 20, 20)
    love.graphics.print("[A][D] - spin the cylinder, [F] - FANNING", 20, height - 40)
    
    -- Красиво собираем строку барабана для отладки
    local bulletOrder = {}
    for i = 1, 6 do
        table.insert(bulletOrder, player.equipped[i] and player.equipped[i].type or "empty")
    end
    love.graphics.print("Cylinder: " .. table.concat(bulletOrder, " | "), 20, height - 80)

    if currentEnemy then
        love.graphics.printf(currentEnemy.name, 0, 150, width, "center")
        
        local slotsStr = #currentEnemy.slots > 0 and table.concat(currentEnemy.slots, " : ") or "Destroyed"
        love.graphics.printf("Slots HP: [ " .. slotsStr .. " ]", 0, 180, width, "center")
        love.graphics.printf("Attack pattern: " .. currentEnemy.patternName, 0, 210, width, "center")
    end
    
    love.graphics.setColor(1, 1, 0)
    love.graphics.printf("BATTLE PHASE: " .. combatPhase, 0, 50, width, "center")
end

return showdown


