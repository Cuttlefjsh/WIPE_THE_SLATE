local revolver = {}

-- Сдвиг барабана (крутит только реально заряженные пули)
function revolver.shift(equippedTable, direction)
    -- Считаем, сколько реально пуль сейчас в барабане (без дыр)
    local count = 0
    for i = 1, 6 do
        if equippedTable[i] ~= nil then count = count + 1 end
    end

    -- Если пуля одна или их нет, крутить нечего
    if count <= 1 then return end 

    if direction == "left" then
        -- Берем первую пулю, смещаем остальные влево, и вставляем её в конец обитаемой зоны
        local first = table.remove(equippedTable, 1)
        table.insert(equippedTable, count, first)
    elseif direction == "right" then
        -- Забираем пулю с конца обитаемой зоны и вставляем в самое начало
        local last = table.remove(equippedTable, count)
        table.insert(equippedTable, 1, last)
    end
end

-- Логика ведения боя (Фаннинг)
function revolver.executeFanning(equipped, enemySlots)
    local targetIdx = 1

    -- Идем строго по реально существующим пулям
    for i = 1, 6 do
        local bullet = equipped[i]
        if bullet == nil then break end -- Как только встретили nil, значит пули кончились

        if #enemySlots == 0 then 
            print("ПОБЕДА! Все слоты врага уничтожены во время залпа!")
            break 
        end

        if targetIdx > #enemySlots then
            targetIdx = 1
        end

        local bulletType = bullet.type
        local damage = bulletsDB[bulletType] and bulletsDB[bulletType].dmg or 1
        
        -- Наносим урон слоту противника
        enemySlots[targetIdx] = enemySlots[targetIdx] - damage
        print(string.format("Пуля %d (%s, урон %d) бьет в слот врага %d. Осталось ХП слота: %d", 
            i, bulletType, damage, targetIdx, enemySlots[targetIdx]))

        -- Схлопывание слотов врага при уничтожении
        if enemySlots[targetIdx] <= 0 then
            table.remove(enemySlots, targetIdx)
            if targetIdx > #enemySlots then
                targetIdx = 1
            end
        else
            targetIdx = targetIdx + 1
        end
    end
end

return revolver