function drawMenu()
  love.graphics.clear(0.106, 0.043, 0.141)

  love.graphics.draw(
    earthImage, 
    200, 600,
    -earthRotation, 
    1.5, 1.5, 
    341.5, 192
  )
  love.graphics.setColor(1, 1, 1)

  love.graphics.draw(titleImage, 160, 100, 0, 0.5, 0.5)

  love.graphics.setFont(uiFont)
  love.graphics.printf(
  "PROTECT THE PLANET",
    0, 230, 800, "center"
  )

  if showPlayText then 
  love.graphics.setFont (titleFont)
  love.graphics.printf(
    "PRESS SPACE TO PLAY",
    0, 380, 800, "center"
  )
  end 

  love.graphics.setFont(smallFont)
  love.graphics.printf(
    "W / S : MOVE          SPACE : SHOOT",
    0, 500, 800, "center"
  )
end

