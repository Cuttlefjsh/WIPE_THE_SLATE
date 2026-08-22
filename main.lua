width, height = 0, 0
centerX, centerY = 0, 0

gamestate = require("libs.gamestate")
deckbuild = require("states.deckbuild")
bulletsDB = require("modules.bullets")
revolver = require("modules.revolver")
assets = require("modules.assets")
player = require("modules.player")
enemy = require("modules.enemy")

function updateDimensions(w, h)
    width, height = w, h
    centerX = width * 0.5
    centerY = height * 0.5
end 

function love.load()
    updateDimensions(love.graphics.getDimensions())
    assets.load()
    gamestate.registerEvents() 
    gamestate.switch(deckbuild)
end

function love.resize(w, h)
    updateDimensions(w, h)
end

function love.keypressed(key)
    if key == "escape" then love.event.quit() end
end
