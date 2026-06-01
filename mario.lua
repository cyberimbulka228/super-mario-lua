-- ============================================
-- SUPER MARIO BROS для CC:Tweaked (терминал)
-- 1 уровень, текстовый режим
-- Запуск: wget run <url>
-- ============================================

-- Отключаем курсор
term.setCursorBlink(false)
term.clear()
term.setCursorPos(1, 1)

-- ============================================
-- КОНСТАНТЫ
-- ============================================

local WIDTH, HEIGHT = term.getSize()
local GRAVITY = 0.8
local JUMP_POWER = -11
local GROUND_Y = HEIGHT - 2
local MAX_FPS = 20
local FRAME_TIME = 0.05

-- ============================================
-- ПЕРЕМЕННЫЕ ИГРОКА
-- ============================================

local player = {
    x = 3,
    y = GROUND_Y - 1,
    vx = 0,
    vy = 0,
    onGround = true,
    facing = 1,
    score = 0,
    lives = 3,
    invincible = 0,
    animationFrame = 0
}

-- ============================================
-- МИР
-- ============================================

local worldWidth = 80
local cameraX = 0

local blocks = {}
local enemies = {}
local coins = {}

-- ============================================
-- ГЕНЕРАЦИЯ УРОВНЯ
-- ============================================

function generateLevel()
    blocks = {}
    enemies = {}
    coins = {}
    
    -- Земля
    for x = 1, worldWidth do
        table.insert(blocks, {x = x, y = GROUND_Y, type = "ground"})
        table.insert(blocks, {x = x, y = GROUND_Y + 1, type = "ground"})
    end
    
    -- Платформы в начале
    for x = 8, 12 do
        table.insert(blocks, {x = x, y = GROUND_Y - 2, type = "brick"})
    end
    
    -- Вопрос-блок с монетой
    table.insert(blocks, {x = 15, y = GROUND_Y - 2, type = "question", coin = true})
    
    -- Лестница из блоков
    for i = 1, 4 do
        table.insert(blocks, {x = 22 + i, y = GROUND_Y - i, type = "brick"})
    end
    
    -- Труба
    for y = GROUND_Y - 3, GROUND_Y do
        table.insert(blocks, {x = 40, y = y, type = "pipe"})
        table.insert(blocks, {x = 41, y = y, type = "pipe"})
    end
    
    -- Монеты
    for i = 1, 5 do
        table.insert(coins, {x = 50 + i, y = GROUND_Y - 3, collected = false})
    end
    
    -- Платформа с врагом
    for x = 60, 64 do
        table.insert(blocks, {x = x, y = GROUND_Y - 3, type = "brick"})
    end
    table.insert(enemies, {x = 62, y = GROUND_Y - 4, type = "goomba", alive = true})
    
    -- Ещё монеты
    for i = 1, 3 do
        table.insert(coins, {x = 70 + i, y = GROUND_Y - 4, collected = false})
    end
    
    -- Финишная труба
    for y = GROUND_Y - 4, GROUND_Y do
        table.insert(blocks, {x = worldWidth - 5, y = y, type = "pipe"})
        table.insert(blocks, {x = worldWidth - 4, y = y, type = "pipe"})
    end
    
    -- Флаг
    table.insert(blocks, {x = worldWidth - 3, y = GROUND_Y - 5, type = "flagpole"})
    table.insert(blocks, {x = worldWidth - 3, y = GROUND_Y - 4, type = "flag"})
end

-- ============================================
-- ОТРИСОВКА ТЕРМИНАЛА
-- ============================================

local symbols = {
    ground = "#",
    brick = "█",
    pipe = "O",
    question = "?",
    flagpole = "|",
    flag = "▼",
    goomba = "◉",
    coin = "$"
}

function draw()
    term.clear()
    
    -- Рисуем блоки
    for _, block in ipairs(blocks) do
        local screenX = block.x - cameraX
        if screenX >= 1 and screenX <= WIDTH then
            term.setCursorPos(screenX, block.y)
            
            if block.type == "ground" then
                term.setTextColor(colors.brown)
                term.write(symbols.ground)
            elseif block.type == "brick" then
                term.setTextColor(colors.orange)
                term.write(symbols.brick)
            elseif block.type == "pipe" then
                term.setTextColor(colors.green)
                term.write(symbols.pipe)
            elseif block.type == "question" then
                term.setTextColor(colors.yellow)
                term.write(symbols.question)
            elseif block.type == "flag" then
                term.setTextColor(colors.red)
                term.write(symbols.flag)
            elseif block.type == "flagpole" then
                term.setTextColor(colors.white)
                term.write(symbols.flagpole)
            end
        end
    end
    
    -- Рисуем монеты
    for _, coin in ipairs(coins) do
        if not coin.collected then
            local screenX = coin.x - cameraX
            if screenX >= 1 and screenX <= WIDTH then
                term.setCursorPos(screenX, coin.y)
                term.setTextColor(colors.yellow)
                term.write(symbols.coin)
            end
        end
    end
    
    -- Рисуем врагов
    for _, enemy in ipairs(enemies) do
        if enemy.alive then
            local screenX = enemy.x - cameraX
            if screenX >= 1 and screenX <= WIDTH then
                term.setCursorPos(screenX, enemy.y)
                term.setTextColor(colors.brown)
                term.write(symbols.goomba)
            end
        end
    end
    
    -- Рисуем игрока (Марио)
    local screenX = math.floor(player.x - cameraX)
    if screenX >= 1 and screenX <= WIDTH then
        term.setCursorPos(screenX, math.floor(player.y))
        
        if player.invincible > 0 and math.floor(os.clock() * 10) % 2 == 0 then
            term.setTextColor(colors.white)
        else
            term.setTextColor(colors.red)
        end
        
        if player.onGround then
            if player.animationFrame < 4 then
                term.write("M")
            else
                term.write("m")
            end
        else
            term.write("Λ")
        end
    end
    
    -- UI панель
    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.white)
    term.setCursorPos(1, 1)
    term.write(string.format("SCORE: %06d  LIVES: %d  COINS: %d", 
              player.score, player.lives, getCoinCount()))
    term.setCursorPos(WIDTH - 12, 1)
    term.write("WORLD 1-1")
    
    -- Полоска здоровья (если бессмертие)
    if player.invincible > 0 then
        term.setCursorPos(1, HEIGHT)
        term.setTextColor(colors.red)
        term.write("★ INVINCIBLE ★")
    end
    
    term.setCursorPos(1, HEIGHT)
    term.setTextColor(colors.gray)
    term.write(string.rep("-", WIDTH))
end

function getCoinCount()
    local count = 0
    for _, coin in ipairs(coins) do
        if coin.collected then count = count + 1 end
    end
    return count
end

-- ============================================
-- ФИЗИКА И СТОЛКНОВЕНИЯ
-- ============================================

function getBlockAt(x, y)
    for _, block in ipairs(blocks) do
        if block.x == math.floor(x) and block.y == math.floor(y) then
            return block
        end
        if block.type == "question" and block.coin and not block.used then
            if math.abs(x - block.x) < 0.9 and math.abs(y - block.y) < 0.9 then
                block.used = true
                player.score = player.score + 200
                table.insert(coins, {x = block.x, y = block.y - 1, collected = false})
            end
        end
    end
    return nil
end

function updatePhysics()
    -- Сохраняем старую позицию
    local oldX = player.x
    local oldY = player.y
    
    -- Горизонтальное движение
    player.x = player.x + player.vx * 0.05
    
    -- Проверка столкновений по X
    for _, block in ipairs(blocks) do
        if math.abs(player.x - block.x) < 0.8 and 
           math.abs(player.y - block.y) < 0.8 then
            if player.x > oldX then
                player.x = block.x - 0.8
            elseif player.x < oldX then
                player.x = block.x + 0.8
            end
        end
    end
    
    -- Вертикальное движение
    player.vy = player.vy + GRAVITY
    player.y = player.y + player.vy * 0.05
    player.onGround = false
    
    -- Проверка столкновений по Y
    for _, block in ipairs(blocks) do
        if math.abs(player.x - block.x) < 0.8 and 
           math.abs(player.y - block.y) < 0.7 then
            if player.y > oldY then
                player.y = block.y - 0.7
                player.onGround = true
                player.vy = 0
            elseif player.y < oldY then
                player.y = block.y + 0.7
                player.vy = 0
                -- Разрушение блока при прыжке снизу
                if block.type == "brick" then
                    block.type = nil
                    player.score = player.score + 50
                end
            end
        end
    end
    
    -- Сбор монет
    for i, coin in ipairs(coins) do
        if not coin.collected then
            if math.abs(player.x - coin.x) < 0.8 and 
               math.abs(player.y - coin.y) < 0.8 then
                coin.collected = true
                player.score = player.score + 100
            end
        end
    end
    
    -- Столкновение с врагами
    for _, enemy in ipairs(enemies) do
        if enemy.alive then
            if math.abs(player.x - enemy.x) < 0.7 and 
               math.abs(player.y - enemy.y) < 0.7 then
                if player.vy > 0 and player.y < enemy.y then
                    enemy.alive = false
                    player.score = player.score + 200
                    player.vy = -6
                elseif player.invincible == 0 then
                    player.lives = player.lives - 1
                    player.invincible = 60
                    player.x = 3
                    player.y = GROUND_Y - 1
                    if player.lives <= 0 then
                        return "gameover"
                    end
                end
            end
        end
    end
    
    -- Обновление invincible-таймера
    if player.invincible > 0 then
        player.invincible = player.invincible - 1
    end
    
    -- Падение в яму
    if player.y > GROUND_Y + 2 then
        player.lives = player.lives - 1
        player.x = 3
        player.y = GROUND_Y - 1
        if player.lives <= 0 then
            return "gameover"
        end
    end
    
    -- Победа (достигли флага)
    if player.x >= worldWidth - 5 then
        return "win"
    end
    
    return "playing"
end

-- ============================================
-- УПРАВЛЕНИЕ
-- ============================================

local keys = {
    left = false,
    right = false,
    jump = false
}

function handleInput()
    while true do
        local event, key = os.pullEvent("key")
        
        if event == "key" then
            -- Лево
            if key == keys.left then
                keys.left = true
            -- Право
            elseif key == keys.right then
                keys.right = true
            -- Прыжок (пробел, вверх, Z)
            elseif key == keys.space or key == keys.up or key == keys.z then
                keys.jump = true
            end
        elseif event == "key_up" then
            if key == keys.left then
                keys.left = false
            elseif key == keys.right then
                keys.right = false
            elseif key == keys.space or key == keys.up or key == keys.z then
                keys.jump = false
            end
        end
        
        -- Важно: yield для предотвращения "too long without yielding"
        coroutine.yield()
    end
end

-- ============================================
-- АНИМАЦИЯ ИГРОКА
-- ============================================

function updateAnimation()
    player.animationFrame = (player.animationFrame + 1) % 8
end

-- ============================================
-- ЭКРАН ПОБЕДЫ / GAME OVER
-- ============================================

function showWinScreen()
    term.clear()
    term.setCursorPos(WIDTH // 2 - 6, HEIGHT // 2 - 2)
    term.setTextColor(colors.yellow)
    term.write("★ COURSE CLEAR! ★")
    
    term.setCursorPos(WIDTH // 2 - 5, HEIGHT // 2)
    term.setTextColor(colors.white)
    term.write(string.format("SCORE: %d", player.score))
    
    term.setCursorPos(WIDTH // 2 - 4, HEIGHT // 2 + 2)
    term.setTextColor(colors.gray)
    term.write("PRESS ANY KEY")
    
    os.pullEvent("key")
end

function showGameOver()
    term.clear()
    term.setCursorPos(WIDTH // 2 - 4, HEIGHT // 2 - 1)
    term.setTextColor(colors.red)
    term.write("GAME OVER")
    
    term.setCursorPos(WIDTH // 2 - 5, HEIGHT // 2 + 1)
    term.setTextColor(colors.white)
    term.write(string.format("FINAL SCORE: %d", player.score))
    
    term.setCursorPos(WIDTH // 2 - 4, HEIGHT // 2 + 3)
    term.setTextColor(colors.gray)
    term.write("PRESS ANY KEY")
    
    os.pullEvent("key")
end

-- ============================================
-- ОСНОВНОЙ ИГРОВОЙ ЦИКЛ
-- ============================================

function gameLoop()
    local running = true
    local gameState = "playing"
    local lastTime = os.clock()
    
    while running do
        -- Обработка ввода с корутиной для yield
        local event = os.pullEvent()
        
        if event == "key" then
            local key = select(2, ...)
            if key == keys.left then
                player.vx = -3
                player.facing = -1
            elseif key == keys.right then
                player.vx = 3
                player.facing = 1
            elseif key == keys.space or key == keys.up or key == keys.z then
                if player.onGround then
                    player.vy = JUMP_POWER
                    player.onGround = false
                end
            elseif key == keys.q then
                running = false
            end
        elseif event == "key_up" then
            local key = select(2, ...)
            if key == keys.left or key == keys.right then
                player.vx = 0
            end
        end
        
        -- Обновление физики
        gameState = updatePhysics()
        
        -- Обновление камеры
        cameraX = math.max(0, math.min(player.x - WIDTH // 2, worldWidth - WIDTH))
        
        -- Анимация
        updateAnimation()
        
        -- Отрисовка
        draw()
        
        -- Проверка состояния игры
        if gameState == "win" then
            showWinScreen()
            running = false
        elseif gameState == "gameover" then
            showGameOver()
            running = false
        end
        
        -- FPS контроль + предотвращение "too long without yielding"
        local currentTime = os.clock()
        local elapsed = currentTime - lastTime
        if elapsed < FRAME_TIME then
            sleep(FRAME_TIME - elapsed)
        end
        lastTime = os.clock()
    end
end

-- ============================================
-- ЗАПУСК ИГРЫ
-- ============================================

function main()
    term.clear()
    
    print("=== SUPER MARIO BROS ===")
    print()
    print("УПРАВЛЕНИЕ:")
    print("  ← →  - движение")
    print("  ↑ / SPACE / Z - прыжок")
    print("  Q - выход")
    print()
    print("Нажмите любую клавишу для начала...")
    
    os.pullEvent("key")
    
    generateLevel()
    gameLoop()
    
    term.setTextColor(colors.white)
    term.setCursorPos(1, HEIGHT)
    print()
    print("Спасибо за игру!")
end

-- Запускаем
main()
