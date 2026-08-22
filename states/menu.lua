local menu = {}

function menu:draw()
    love.graphics.printf("MENU", 0, centerY - 40, width, "center")
    love.graphics.printf("press SPACE to start", 0, centerY, width, "center")
end

function menu:keypressed(key)
    if key == "space" then
        gamestate.switch(game)
    end
end

return menu
