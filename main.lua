function love.load()
  love.window.setMode(800,600)
  love.window.setTitle("DODGE")
  playerImage = love.graphics.newImage("Sprites/stealth jet.png")
  brickRed = love.graphics.newImage("Sprites/brick red.png")
  brickBrown = love.graphics.newImage("Sprites/brick brown.png")
  

  player = { 
    x = 30,
    y = 300, 
    width = 30, 
    height = 50, 
    speed = 300
  }

  obstacles = { 
    
   {
      x = 800, 
      y = 500,
      width = 30,
      height = 60, 
      speed = 250
    }, 
    
    {
      x = 1100, 
      y = 300,
      width = 30,
      height = 60, 
      speed = 250
    }
  }

  gameOver = false

  score = 0
end

function love.update(dt)
  -- Runs every frame. dt is the time since the last frame, in seconds.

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

  for i, obstacle in ipairs(obstacles) do 
if  player.x + player.width > obstacle.x
    and player.x < obstacle.x + obstacle.width 
    and player.y + player.height > obstacle.y
    and player.y < obstacle.y + obstacle.height
      then gameOver = true
    end
  end

  for i, obstacle in ipairs(obstacles) do 
    obstacle.x = obstacle.x - obstacle.speed * dt 
    if obstacle.x + obstacle.width < 0 then
      obstacle.x = 800
      obstacle.y = math.random(0, 540)
      score = score + 1
      obstacle.speed = obstacle.speed + 20 
    end
  end 
      
end 

function love.keypressed(key)
  if gameOver == true then 
    if key == "r" then
      score = 0 
      player.x = 30
      player.y = 300
      gameOver = false

        for i, obstacle in ipairs(obstacles) do 
          obstacle.speed = 250 
          obstacle.x = 800 + (i - 1) * 300
          obstacle.y = math.random(0,540)
        end 
    end 
  end 
end

function love.draw()
  -- Runs every frame after update. Draw everything here.
  love.graphics.setColor(1, 1, 1)
  love.graphics.draw(playerImage, player.x, player.y)
  love.graphics.print("Score:" .. math.floor(score), 20, 20)

  for i, obstacle in ipairs(obstacles) do 
    if i == 1 then 
     love.graphics.draw(brickRed, obstacle.x, obstacle.y, math.rad(90))
    else
      love.graphics.draw(brickBrown, obstacle.x, obstacle.y, math.rad(90))
   end
  end 
    
  if gameOver == true then
    love.graphics.print("GameOver", 350, 280)
    love.graphics.print("Press R To Reset", 330, 300)
   end
end
