local assets = {
    sprites = {}
}

function assets.load()
    local paths = {
        normal = "assets/sprites/bulletBased.png",
        red = "assets/sprites/bulletRed.png",
        arrow_l = "assets/sprites/leftArrow.png",
        arrow_l_h = "assets/sprites/leftArrowHovered.png",
        arrow_r = "assets/sprites/rightArrow.png",
        arrow_r_h = "assets/sprites/rightArrowHovered.png",
        btn_showdown = "assets/sprites/showdownButton.png"
    }

    for key, path in pairs(paths) do
        if love.filesystem.getInfo(path) then
            assets.sprites[key] = love.graphics.newImage(path)
        else
            print("WARNING! Asset not found: " .. path)
            local id = love.image.newImageData(1, 1)
            assets.sprites[key] = love.graphics.newImage(id)
        end
    end
end

return assets
