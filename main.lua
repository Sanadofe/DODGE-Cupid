require("menu")

function love.load()
  love.window.setMode(800,600)
  love.window.setTitle("DEFENCE")
  playerImage = love.graphics.newImage("Sprites/DEFENCE fighter jet.png")
  bombImage = love.graphics.newImage("Sprites/DEFENCE bomb.png")
  asteroidImage = love.graphics.newImage("Sprites/DEFENCE asteroid.png")
  earthImage = love.graphics.newImage("Sprites/DEFENCE earth full.png")
  titleImage = love.graphics.newImage("Sprites/DEFENCE title 350,100 canvas scale.png")
  heartImage = love.graphics.newImage("Sprites/DEFENCE heart (1).png")
  backgroundImage = love.graphics.newImage("Sprites/DEFENCE sprite sheet background black-frames.png")

  backgroundFrames = {}

  for i = 0, 2 do
    backgroundFrames[i + 1] = love.graphics.newQuad(
      i * 400, 0,
      400, 300,
      backgroundImage:getDimensions()
    )
  end

  backgroundFrame = 1
  backgroundTimer = 0
  backgroundSpeed = 1.5





  titleFont = love.graphics.newFont("FONTS/DEFENCE font.ttf", 40 )
  uiFont = love.graphics.newFont("FONTS/DEFENCE font.ttf", 20)
  smallFont = love.graphics.newFont("FONTS/DEFENCE font.ttf", 25)

  sounds = {}
  sounds.shoot = love.audio.newSource("SOUNDS/laserShoot.wav", "static")
  sounds.hit = love.audio.newSource("SOUNDS/hit.wav", "static")
  sounds.explosionBomb = love.audio.newSource("SOUNDS/explosionBOMB.wav", "static")
  sounds.explosionAsteroid = love.audio.newSource("SOUNDS/explosionASTEROID.wav", "static")
  sounds.gameOver = love.audio.newSource("SOUNDS/GAME OVER 1.wav", "static")

  gameState = "menu"
  sounds.theme = love.audio.newSource("SOUNDS/DEFENCE theme 1.wav", "stream")
  sounds.theme: setLooping(true)
  sounds.theme: setVolume(0.3)
  sounds.theme: play()




  gameState = "menu"
  highscore = 0

  menuTimer = 0
  showPlayText = true


  player = {
    x = 30,
    y = 300,
    width = 45,
    height = 35,
    speed = 300
  }

  obstacles = {

   {
      x = 800,
      y = 500,
      width = 64,
      height = 64,
      speed = 250
    },

    {
      x = 1100,
      y = 300,
      width = 64,
      height = 64,
      speed = 250
    }
  }

 bomb = {
    x = 1200,
    y = 200,
    width = 48,
    height = 48,
    speed = 280
  }

  gameOver = false
  score = 0
  lives = 3
  earthRotation = 0
  earthSpeed = 0.1
  bullets = {}

end

function resetGame()
  score = 0
  lives = 3
  gameOver = false
  bullets= {}

  player.x = 30
  player.y = 300
  bomb.x = 1200
  bomb.y = math.random(0, 540)

  for i, obstacle in ipairs(obstacles) do
    obstacle.speed = 250
    obstacle.x = 800 + (i -1) * 300
    obstacle.y = math.random(0, 540)
  end

end

function love.update(dt)
  -- Runs every frame. dt is the time since the last frame, in seconds.
 backgroundTimer = backgroundTimer + dt

  if backgroundTimer >= backgroundSpeed then
    backgroundFrame = backgroundFrame + 1

    if backgroundFrame > 3 then
      backgroundFrame = 1
    end

    backgroundTimer = 0
  end




  if gameState == "menu" then
    menuTimer = menuTimer + dt

    if menuTimer >= 1 then
      showPlayText = not showPlayText
      menuTimer = 0
    end

    earthRotation = earthRotation + earthSpeed * dt

    return
  end

  if gameState ~= "playing" then
    return
  end

  if gameOver then
    return
  end

  if love.keyboard.isDown("w") then
    player.y = player.y - player.speed * dt
  end

  if love.keyboard.isDown("s") then
    player.y = player.y + player.speed * dt
  end

  if player.y <0 then
    player.y = 0
  end

  if player.y >550 then
    player.y = 550
  end

   local playerHitbox = {
    x = player.x + 10,
    y = player.y + 14,
    width = 45,
    height = 35
  }

  for i, obstacle in ipairs(obstacles) do
    if playerHitbox.x + playerHitbox.width > obstacle.x
      and playerHitbox.x < obstacle.x + obstacle.width
      and playerHitbox.y + playerHitbox.height > obstacle.y
      and playerHitbox.y < obstacle.y + obstacle.height
    then
      lives = lives - 1
      sounds.hit: stop()
      sounds.hit: play()

      obstacle.x = 800
      obstacle.y = math.random(0, 540)

      if lives <= 0 then
        gameOver = true
        sounds.gameOver: stop()
        sounds.gameOver: play()
      end
      break

    end
  end

  if playerHitbox.x + playerHitbox.width > bomb.x
    and playerHitbox.x < bomb.x + bomb.width
    and playerHitbox.y + playerHitbox.height > bomb.y
    and playerHitbox.y < bomb.y + bomb.height
  then
    gameOver = true
    sounds.explosionBomb: stop()
    sounds.explosionBomb: play()
  end

  for i, obstacle in ipairs(obstacles) do
    obstacle.x = obstacle.x - obstacle.speed * dt
    if obstacle.x + obstacle.width < 0 then
      obstacle.x = 800
      obstacle.y = math.random(0, 540)
    end
  end

bomb.x = bomb.x - bomb.speed * dt

  if bomb.x + bomb.width < 0 then
    bomb.x = 1200
    bomb.y = math.random(0, 540)
  end


  for i = #bullets, 1, -1 do
    local bullet = bullets[i]
    bullet.x = bullet.x + bullet.speed * dt

    if bullet.x + bullet.width > bomb.x
      and bullet.x < bomb.x + bomb.width
      and bullet.y + bullet.height > bomb.y
      and bullet.y < bomb.y + bomb.height
    then
      gameOver = true
      sounds.explosionBomb: stop()
      sounds.explosionBomb: play()
    end


    for j = #obstacles, 1, -1 do
      local obstacle = obstacles[j]

      if bullet.x + bullet.width > obstacle.x
        and bullet.x < obstacle.x + obstacle.width
        and bullet.y + bullet.height > obstacle.y
        and bullet.y < obstacle.y + obstacle.height
      then
        sounds.explosionAsteroid: stop()
        sounds.explosionAsteroid: play()

        obstacle.x = 800
        obstacle.y = math.random(0,540)
        obstacle.speed = obstacle.speed + 20
        score = score + 1

        if score > highscore then
          highscore = score
      end
        break
      end
    end


    if bullets[i] and bullets[i].x > 800 then
      table.remove(bullets, i)
    end
  end

  if gameOver == true then
    sounds.gameOver: stop()
    sounds.gameOver: play()
  end

  earthRotation = earthRotation + earthSpeed * dt
end

function love.keypressed(key)

  if key == "escape" then
    resetGame()
    gameState = "menu"
    sounds.theme: stop()
    sounds.theme: play()
    return
  end

if gameState == "menu" then
    if key == "space" then
      gameState = "playing"
      sounds.theme: stop()
    end
    return
  end

  if gameOver == true then
    if key == "r" then
      score = 0
      lives = 3
      player.x = 30
      player.y = 300
      gameOver = false
      bullets = {}
      bomb.x = 1200
      bomb.y = math.random(0, 540)

        for i, obstacle in ipairs(obstacles) do
          obstacle.speed = 250
          obstacle.x = 800 + (i - 1) * 300
          obstacle.y = math.random(0,540)
      end
    end
  else
    if key == "space" then
      table.insert(bullets, {
          x = player.x + 60,
          y = player.y + 30,
          width = 12,
          height = 5,
          speed = 600
        })
      sounds.shoot:stop()
      sounds.shoot:play()
    end
  end
end

function love.draw()
  -- Runs every frame after update. Draw everything here.
if gameState == "menu" then
    drawMenu()
    return
  end

  love.graphics.setColor(1, 1, 1)
  love.graphics.draw(
    backgroundImage,
    backgroundFrames[backgroundFrame],
    0, 0,
    0,
    2, 2
  )



  love.graphics.draw(earthImage, 200, 610, -earthRotation, 1.5, 1.5, 341.5, 192)
  love.graphics.draw(playerImage, player.x, player.y, 0, 0.5, 0.5)

  love.graphics.setFont(smallFont)
  love.graphics.print("Score:" .. math.floor(score), 640, 35)
  love.graphics.print("High Score: " .. highscore, 640, 10)

  for i = 1, lives do
    love.graphics.draw(heartImage, 670 + (i - 1) * 40, 550)
  end


  love.graphics.draw(titleImage, 255, 0, 0, 0.3, 0.3)

  love.graphics.draw(bombImage, bomb.x, bomb.y)





  for i, obstacle in ipairs(obstacles) do
    if i == 1 then
     love.graphics.draw(
        asteroidImage,
        obstacle.x + 32,
        obstacle.y + 32,
        math.rad(90),
        1, 1,
        32, 32
      )

    else
      love.graphics.draw(
        asteroidImage,
        obstacle.x + 32,
        obstacle.y + 32,
        math.rad(90),
        1, 1,
        32, 32
      )
   end
  end


  if gameOver == true then
    love.graphics.setFont(smallFont)
    love.graphics.printf("Game Over", 0, 280, 800, "center")
    love.graphics.printf("R to Reset Game ", 0,  317, 800, "center")
   end

  for i, bullet in ipairs(bullets) do
    love.graphics.setColor(1, 0, 0)
    love.graphics.rectangle(
      "fill",
      bullet.x,
      bullet.y,
      bullet.width,
      bullet.height
    )
  end
  love.graphics.setColor (1, 1, 1)
end
