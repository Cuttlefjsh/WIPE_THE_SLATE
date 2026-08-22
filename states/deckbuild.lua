local deckbuild = {}

-- Размеры элементов интерфейса
local bWidth, bHeight = 90, 250 
local arrowW, arrowH = 90, 120
local btnW, btnH = 260, 80

-- Координаты и настройки отображения
local selectedSlots = nil 
local topY, bottomY
local topScale = 0.5    
local bottomScale = 0.35 
local rightArrow, leftArrow 

local currentMode = "full" 

-- Вспомогательная функция подсчета заряженных пуль
local function getEquippedCount()
    local count = 0
    for i = 1, 6 do 
        if player.equipped[i] ~= nil then count = count + 1 end 
    end
    return count
end

-- Проверка попадания курсора в прямоугольную область
local function isMouseOver(mx, my, x, y, w, h)
    return mx >= x and mx <= x + w and my >= y and my <= y + h
end

function deckbuild:enter(from, mode)
    selectedSlots = nil 
    currentMode = mode or "full"

    -- Расчет координат относительно глобальных centerX и centerY
    leftArrow = centerX - 320
    rightArrow = centerX + 205
    topY = centerY - 100       
    bottomY = centerY + 100   
end

function deckbuild:mousepressed(mx, my, button)
    if button ~= 1 then return end 

    local tw, th = bWidth * topScale, bHeight * topScale
    local sw, sh = bWidth * bottomScale, bHeight * bottomScale
    local arrowY = topY + (th * 0.5) - (arrowH * 0.5)
    
    -- Стрелки прокрутки барабана (работают всегда)
    if isMouseOver(mx, my, leftArrow, arrowY, arrowW, arrowH) then 
        revolver.shift(player.equipped, "left")
        selectedSlots = nil
        return 
    end
    if isMouseOver(mx, my, rightArrow, arrowY, arrowW, arrowH) then 
        revolver.shift(player.equipped, "right") 
        selectedSlots = nil
        return 
    end

    if currentMode == "spin_only" then 
        if isMouseOver(mx, my, centerX - btnW*0.5, height - btnH - 30, btnW, btnH) then
            gamestate.switch(require("states.showdown")) 
        end
        return 
    end

    -- 1. КЛИК ПО ИНВЕНТАРЮ (НИЖНИЙ РЯД):
    if clickedStoredIdx then
        local totalInRevolver = 0
        for k = 1, 6 do if player.equipped[k] ~= nil then totalInRevolver = totalInRevolver + 1 end end

        local newBullet = player.stored[clickedStoredIdx]

        if totalInRevolver < 6 then
            -- Идет стадия наполнения: пуля гарантированно летит в конец плотного ряда
            local nextEmptySlot = totalInRevolver + 1
            newBullet.equipped = true
            player.equipped[nextEmptySlot] = newBullet
            table.remove(player.stored, clickedStoredIdx)
            selectedSlots = nil
        else
            -- Идет стадия замены (работает только если сверху заранее выбрана пуля для замены)
            if selectedSlots ~= nil then
                local topIdx = selectedSlots
                local oldBullet = player.equipped[topIdx]

                oldBullet.equipped = false
                newBullet.equipped = true

                player.equipped[topIdx] = newBullet
                player.stored[clickedStoredIdx] = oldBullet
                selectedSlots = nil
            end
        end
        return
    end

    -- 2. КЛИК ПО БАРАБАНУ (ВЕРХНИЙ РЯД):
    for i = 1, 6 do
        local x = centerX - 200 + (i - 1) * 70
        if isMouseOver(mx, my, x, topY, tw, th) then
            -- ЗАПРЕТ: Если кликнули по пустому слоту, ничего не делаем
            if player.equipped[i] == nil then return end

            if selectedSlots == i then
                selectedSlots = nil -- Снятие выделения
            elseif selectedSlots == nil then
                selectedSlots = i   -- Выделяем пулю для перестановки или замены
            else
                -- Меняем пули местами (работает только между живыми пулями)
                local firstIdx = selectedSlots
                player.equipped[firstIdx], player.equipped[i] = player.equipped[i], player.equipped[firstIdx]
                selectedSlots = nil 
            end
            return
        end
    end

    -- Кнопка перехода в Showdown
    if isMouseOver(mx, my, centerX - btnW*0.5, height - btnH - 30, btnW, btnH) then
        gamestate.switch(require("states.showdown"), "bandit") 
    end
end

function deckbuild:draw()
    local mx, my = love.mouse.getPosition()

    local tw, th = bWidth * topScale, bHeight * topScale
    local sw, sh = bWidth * bottomScale, bHeight * bottomScale
    local arrowY = topY + (th * 0.5) - (arrowH * 0.5)

    -- Текстовые заголовки
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("Equipped", 0, topY - 40, width, "center")
    
    if currentMode == "full" then
        love.graphics.printf("Stored", 0, bottomY + sh + 20, width, "center")
    end

    -- Определение спрайтов стрелок при наведении ховера
    local leftArrowKey = isMouseOver(mx, my, leftArrow, arrowY, arrowW, arrowH) and "arrow_l_h" or "arrow_l"
    local rightArrowKey = isMouseOver(mx, my, rightArrow, arrowY, arrowW, arrowH) and "arrow_r_h" or "arrow_r"

    -- Отрисовка стрелок из глобального модуля assets
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(assets.sprites[leftArrowKey], leftArrow, arrowY) 
    love.graphics.draw(assets.sprites[rightArrowKey], rightArrow, arrowY)

    -- Декоративная линия под барабаном
    love.graphics.setColor(1, 1, 1, 0.3)
    love.graphics.line(centerX - 180, topY + th*0.5, centerX + 180, topY + th*0.5)

    -- Отрисовка 6 слотов барабана
    for i = 1, 6 do
        local x = centerX - 200 + (i - 1) * 70
        local bullet = player.equipped[i]

        if bullet then
            local data = bulletsDB[bullet.type]
            local sprite = assets.sprites[bullet.type]
            
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.draw(sprite, x, topY, 0, topScale, topScale)
            
            -- Вывод урона пули
            love.graphics.setColor(0, 0, 0)
            love.graphics.print(tostring(data.dmg), x + tw/2 - 4, topY + 25)
            
            -- Подсветка выбранного слота
            if currentMode == "full" and selectedSlots == i then
                love.graphics.setColor(1, 1, 0) 
                love.graphics.rectangle("line", x - 2, topY - 2, tw + 4, th + 4, 4, 4)
            end
        else
            -- Отрисовка пустого слота барабана
            love.graphics.setColor(0.3, 0.3, 0.3, 0.4)
            love.graphics.rectangle("line", x, topY, tw, th, 6, 6)
        end
        
        -- Римские цифры под барабаном
        local numerals = {"I", "II", "III", "IV", "V", "VI"}
        love.graphics.setColor(1, 1, 1, 0.5)
        love.graphics.print(numerals[i], x + tw/2 - 5, topY + th + 8)
    end

    -- Отрисовка пулек в инвентаре (Stored)
    if currentMode == "full" then
        for i, bullet in ipairs(player.stored) do
            local x = centerX - 200 + (i - 1) * 50
            local data = bulletsDB[bullet.type]
            local sprite = assets.sprites[bullet.type]

            if bullet.equipped then
                -- Затемненная пуля, если она уже заряжена в барабан
                love.graphics.setColor(1, 1, 1, 0.15)
                love.graphics.draw(sprite, x, bottomY, 0, bottomScale, bottomScale)
            else
                -- Доступная пуля
                love.graphics.setColor(1, 1, 1, 1)
                love.graphics.draw(sprite, x, bottomY, 0, bottomScale, bottomScale)
                
                love.graphics.setColor(0, 0, 0)
                love.graphics.print(tostring(data.dmg), x + sw/2 - 4, bottomY + 20)
            end
        end
    end

    -- Отрисовка кнопки перехода в Showdown
    local btnX = centerX - btnW * 0.5
    local btnY = height - btnH - 30
    local isOverBtn = isMouseOver(mx, my, btnX, btnY, btnW, btnH)

    if isOverBtn then 
        love.graphics.setColor(1, 1, 1, 1) 
    else 
        love.graphics.setColor(0.8, 0.8, 0.8, 0.9) 
    end

    love.graphics.draw(assets.sprites.btn_showdown, btnX, btnY)
end

return deckbuild
