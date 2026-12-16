final float CEILING_Y = 100;
final float FLOOR_Y = 500;

final float GRAVITY = 1800;
final float JUMP_SPEED = 650;

final float WORLD_BASE_SPEED = 220; //Базовая скорость скролла мира, px/сек
final float OBSTACLE_IMMUNITY_TIME = 0.5; //Время иммунитета после врезания в стену, сек
final float HIT_SLOWDOWN_TIME = 0.5; //Время замедления игры после врезания, сек
final float HIT_SLOWDOWN_FACTOR = 0.55; //Во сколько раз замедляется игра при врезании
final int DRONE_CONTACT_DAMAGE = 1; //Урон от столкновения с дроном
final float DRONE_CONTACT_RADIUS = 24.0f; //Радиус касания дрона: 12 + 24 = 36 px от центра ≈ визуальное касание спрайтов

// ---- Сложность и прогрессия ----
final float DIFFICULTY_RAMP_START = 150; //Дистанция, с которой сложность начинает расти (м)
final float DIFFICULTY_RAMP_END = 1500; //Дистанция полной «зрелости» сложности (м)
final float MAX_WORLD_SPEED = 480; //Верхняя граница скорости мира, px/сек
final float PLAYER_BULLET_SPEED = 900; //Скорость пуль игрока, px/сек
final float ENEMY_BULLET_BASE_SPEED = 260; //Базовая скорость пуль врагов, px/сек

final float PHYSICS_DT = 1.0f / 60.0f;
final int MAX_PHYSICS_STEPS_PER_FRAME = 5;

// Синглтоны
Player player;
World world;
Hud hud;
Audio audio;

PImage characterSheet;
PImage droneSheet;
PImage droneDeathSheet;
PImage gravitySphereSprite;
PImage healthSprite;

PImage[] idleFrames;
PImage[] jumpFrames;
PImage[] crouchFrames;
PImage[] droneFrames;
PImage[] droneDeathFrames;
PImage[] explosionFrames;
PImage[] obstacleFrames;
PImage[] propSprites;

float worldSpeed;         // Скорость скролла мира (пикс/кадр)
float distance;           // Пройденная дистанция в "метрах"
float score = 0; //Накопитель очков (float — начисление по времени, в HUD выводится целым)
float comboTimer = 0;
float hitSlowTimer = 0; //Оставшееся время слоу-мо после врезания в стену
float gravityFlash = 0;
float difficulty = 1.0f; //Множитель сложности: 1 = база, растёт с дистанцией (см. updateDifficulty)
float accumulator = 0;

int frameRateSetting = 60;
int combo = 1;
int lives = 3;
int previousFrameMillis;

boolean gameOver = false;
boolean paused = false;
boolean jumpKeyHeld = false;

void settings() {
    size(1280, 720, P2D); //Установка размера окна
}

void setup() {
    audio = new Audio(this); //Единая точка звука (класс Audio вместо globals)
    if (audio == null) {
        println("Не удалось инициализировать аудио");
    }

    gravitySphereSprite = loadImageLogged("gravity_sphere.png");
    healthSprite = loadImageLogged("health.png");
    characterSheet = loadImageLogged("AnimationSheet_Character.png"); //загрузка спрайт листа
    if (characterSheet != null) {
        idleFrames = new PImage[]{ //анимация бега
            characterSheet.get(0, 100, 25, 30), // кадр 1
            characterSheet.get(32, 100, 25, 30), // кадр 2
            characterSheet.get(64, 100, 25, 30), // кадр 3
            characterSheet.get(96, 100, 25, 30), // кадр 4
            characterSheet.get(128, 100, 25, 30), // кадр 5
            characterSheet.get(160, 100, 25, 30), // кадр 6
            characterSheet.get(192, 100, 25, 30), // кадр 7
            characterSheet.get(224, 100, 25, 30), // кадр 8
        };
        jumpFrames = new PImage[]{ //анимация прыжка
            characterSheet.get(0, 162, 25, 30), // кадр 1
            characterSheet.get(32, 162, 25, 30), // кадр 2
            characterSheet.get(64, 162, 25, 30), // кадр 3
            characterSheet.get(96, 162, 25, 30), // кадр 4
            characterSheet.get(128, 162, 25, 30), // кадр 5
            characterSheet.get(160, 162, 25, 30), // кадр 6
            characterSheet.get(192, 162, 25, 30), // кадр 7
            characterSheet.get(224, 162, 25, 30), // кадр 8
        };
        crouchFrames = new PImage[]{ //анимация присяда
            characterSheet.get(32, 131, 25, 30), // кадр 1
            characterSheet.get(64, 131, 25, 30), // кадр 2
            characterSheet.get(96, 131, 25, 30), // кадр 3
            characterSheet.get(128, 131, 25, 30), // кадр 4
        };
    }
    
    propSprites = new PImage[8];
    for (int i = 0; i < 8; i++) {
        propSprites[i] = loadImageLogged("decor_" + (i + 1) + ".png");
    }
    
    obstacleFrames = new PImage[6];
    for (int i = 0; i < 6; i++) {
        obstacleFrames[i] = loadImageLogged("Lightning_cycle" + (i + 1) + ".png");
    }
    
    explosionFrames = new PImage[10];
    for (int i = 0; i < 10; i++) {
        explosionFrames[i] = loadImageLogged("Circle_explosion" + (i + 1) + ".png");
    }
    
    droneSheet = loadImageLogged("Walk_scan.png");
    if (droneSheet != null) {
        int totalFrames = 8;
        int frameW = droneSheet.width / totalFrames;
        int frameH = droneSheet.height;

        droneFrames = new PImage[totalFrames];
        for (int i = 0; i < totalFrames; i++) {
            droneFrames[i] = droneSheet.get(i * frameW, 0, frameW, frameH);
        }
    }
    
    droneDeathSheet = loadImage("Death.png");
    if (droneDeathSheet != null) {
        int totalDeathFrames = 6;
        int frameW = droneDeathSheet.width / totalDeathFrames;
        int frameH = droneDeathSheet.height;

        droneDeathFrames = new PImage[totalDeathFrames];
        for (int i = 0; i < totalDeathFrames; i++) {
            droneDeathFrames[i] = droneDeathSheet.get(i * frameW, 0, frameW, frameH);
        }
    }

    frameRate(frameRateSetting); //Установка максимальной частоты кадров
    rectMode(CENTER); //Координаты RECT (точка отсчёта) - центр, а не угол
    textAlign(CENTER, CENTER);

    screen = "menu";
    resetGame();
}

PImage loadImageLogged(String identifier) {
    PImage image = loadImage(identifier);
    if (image == null) {
        println("Не удалось загрузить изображение: " + identifier);
    }
    
    return image;
}

void resetGame() {
    player = new Player(180, FLOOR_Y - 32); //Создание нового экземпляра Player
    world = new World(); //Создание нового экземпляра World
    hud = new Hud(); //Создание нового экземпляра Hud
    gravityFlash = 0;

    worldSpeed = WORLD_BASE_SPEED; //Скорость скролла мира
    distance = 0; //Сброс дистанции забега
    score = 0;
    combo = 1;
    comboTimer = 0;
    hitSlowTimer = 0; //Сброс слоу-мо
    lives = 3; //Сброс жизней
    difficulty = 1.0f; //Сброс сложности

    gameOver = false;
    paused = false;

    previousFrameMillis = millis(); //Запись времени начала отрисовки первого кадра
}

void updateDifficulty() { //Прогрессия сложности по Ivan: плавный рост с дистанцией, верхняя граница скорости
    float t = constrain(
        (distance - DIFFICULTY_RAMP_START) / (DIFFICULTY_RAMP_END - DIFFICULTY_RAMP_START),
        0.0f, 1.0f
    );

    difficulty = 1.0f + 4.0f * t; //1.0 -> 3.0 к дистанции DIFFICULTY_RAMP_END

    worldSpeed = min(WORLD_BASE_SPEED * (1.0f + t), MAX_WORLD_SPEED); //Плавное ускорение мира с потолком
}

void onPlayerDamaged() { //Контракт урона: любое повреждение игрока включает слоу-мо
    hitSlowTimer = HIT_SLOWDOWN_TIME;
}

void draw() {
    //Время кадра считается на каждом экране (меню, пауза, игра) — иначе после возврата из паузы/меню
    //первый игровой кадр получает гигантский frameTime и телепортирует мир/дистанцию
    int currentTime = millis(); //Сохраняем текущее время начала отрисовки кадра для рассчёта frameTime
    float frameTime = (currentTime - previousFrameMillis) / 1000.0f;

    previousFrameMillis = currentTime; //Обновляем в конце расчёта на каждом экране без исключений

    final float MAX_FRAMETIME = 0.1f; //Предохранитель: кадр дольше 100 мс — лаг/пауза, время не копится
    if (frameTime > MAX_FRAMETIME) frameTime = MAX_FRAMETIME;

    if (!screen.equals("game")) { //В меню физика и рендер игры не выполняются
        drawCurrentScreen();
        return;
    }

    if (gameOver) { //Забег окончен, мир заморожен, остаётся только экран Game Over
        drawGameOver(); //Экран конца забега поверх
        return;
    }

    if (hitSlowTimer > 0) { //Полсекунды после врезания вся игра замедляется
        hitSlowTimer -= frameTime;

        if (hitSlowTimer < 0) hitSlowTimer = 0;
    }

    float slowFactor = 1.0f; //По умолчанию игра идёт на полной скорости

    if (hitSlowTimer > 0) { //Полсекунды после врезания игра плавно замедлена и восстанавливается
        float t = hitSlowTimer / HIT_SLOWDOWN_TIME; //1 сразу после врезания, 0 в конце замедления
        slowFactor = 1.0f - (1.0f - HIT_SLOWDOWN_FACTOR) * sin(t * HALF_PI); //Замедление сильнее в момент удара, дальше плавно отпускает без рывка
    }

    float scaledFrameTime = frameTime * slowFactor; //Время кадра с учётом слоу-мо

    worldSpeed = WORLD_BASE_SPEED; //Мир едет с базовой скоростью (обновляется в updateDifficulty)
    distance += worldSpeed * scaledFrameTime * 0.02; //Набираем дистанцию забега

    updateDifficulty(); //Прогрессия: сложность и скорость мира растут с дистанцией

    accumulator = min(
        accumulator + scaledFrameTime, //Добавляем прошедшее время в аккумулятор
        PHYSICS_DT * MAX_PHYSICS_STEPS_PER_FRAME //Ограничиваем накопленное время
    );

    while (accumulator >= PHYSICS_DT) { //Проверяем накопилось ли время для обновления физики
        player.update(PHYSICS_DT); //Обновляем физику с фиксированным временным шагом
        checkObstacleCollisions(); //Проверяем врезания игрока в стены
        checkDroneCollisions(); //Проверяем столкновения с дронами
        world.update(PHYSICS_DT); //Обновляем мир и всех сущностей в нём
        accumulator -= PHYSICS_DT; //Вычитаем обработанное время из аккумулятора
    }

    if (lives <= 0) { //Жизни кончились, забег провален
        gameOver = true;
        combo = 1;
        return;
    }
    
    background(12, 16, 24); //Заливаем бекграунд

    world.draw(); //Отрисовка мира
    player.renderTrail(); //отрисовка следа
    player.render(); //Рендер игрока   
    
   if (gravityFlash > 0) {
        noStroke();
        color flashColor = (player.gravityDirection == Direction.UP)
            ? color(255, 220, 140)   // оранжевая — теперь летим вверх
            : color(140, 220, 255);  // голубая — теперь летим вниз
        fill(red(flashColor), green(flashColor), blue(flashColor), gravityFlash);
        rect(width / 2, height / 2, width, height);
        gravityFlash = max(0, gravityFlash - 400 * frameTime);
    }
    
    hud.draw(); //Отрисовка худа
    world.renderEntities(); //Сущности рисуются поверх всех слоёв
    applyBrightness();    // Вызов изменения Яркости

    score += worldSpeed * scaledFrameTime * 0.02; //Очки по времени (сек), а не по кадрам — независимы от frameRate

    // ---- Комбо ----
    //comboTimer без реализации: мёртвый декремент удалён, заглушка addCombo() в Hud.pde
    //Точка расширения: вызывать hud.addCombo() при убийстве дрона (см. TODO в mousePressed)
}

void drawCurrentScreen() {    //Маршрутизация меню-экранов, физика игры в них не выполняется
    background(12, 16, 24);    //Заливаем бекграунд

    if (screen.equals("menu"))     { drawMenu(); return; }
    if (screen.equals("settings")) { drawSettingsScreen(); return; }
    if (screen.equals("modes"))    { drawModesScreen(); return; }
    if (screen.equals("training")) { drawTrainingScreen(); return; }
    if (screen.equals("shop"))     { drawShopScreen(); return; }
}

void checkObstacleCollisions() { //Врезание в стену: урон, иммунитет, проход насквозь и слоу-мо
    if (player.isImmune()) return;

    for (Obstacle o : world.getObstacles()) {
        if (o.overlaps(player)) {
            player.takeDamage(1); //Урон ДО включения иммунитета: иммунитет не блокирует сам удар
            onPlayerDamaged(); //Контракт: замедление времени от любого урона
            player.hitObstacle(); //Полсекунды иммунитета и проход насквозь — после урона
            break;
        }
    }
}

void checkDroneCollisions() { //Столкновение с дроном: урон по жизням игрока
    if (player.isImmune()) return;

    for (Entity e : world.getEntities()) {
        if (e.isDead() || e.isDying || !(e instanceof Drone)) continue; //isDying: труп с анимацией безвреден

        if (dist(player.x, player.y, e.x, e.y) <= e.radius + DRONE_CONTACT_RADIUS) {
            onPlayerDamaged(); //Контракт: замедление времени от любого урона
            player.takeDamage(DRONE_CONTACT_DAMAGE); //Уменьшение жизней с кулдауном
            break;
        }
    }
}

void keyPressed() {
    if (key == ESC) {
        key = 0;   // Отключаем стандартное поведение Processing (выход по Esc)
        if (!confirmAction.equals("")) {
            confirmAction = "";      // закрыть диалог
            return;
        }
        if (screen.equals("game")) {
            settingsReturnScreen = "game";
            paused = true;
            screen = "settings";
        } else if (screen.equals("settings") && settingsReturnScreen.equals("game")) {
            paused = false;
            screen = "game";
        }
        return;
    }

    if (gameActive()) { //Игровой ввод только в живом забеге (не в пауза/меню/gameOver)
        if (isJumpKey() && !jumpKeyHeld) {
            player.jump();
            jumpKeyHeld = true;
        }

        if (isCrouchKey()) {
            player.crouchKeyPressed();
        }

        if (isLeftKey()) {
            player.moveLeft = true; //Зажали движение влево
        }

        if (isRightKey()) {
            player.moveRight = true; //Зажали движение вправо
        }
    }
}

boolean gameActive() { //Живой забег: игровой ввод и апдейты разрешены
    return screen.equals("game") && !paused && !gameOver;
}

void keyReleased() {
    if (isJumpKey()) {
        jumpKeyHeld = false;
    }

    //Без гейта: отпускание только сбрасывает флаги; гейт залип бы, если клавишу отпустили в паузе
    if (isLeftKey()) {
        player.moveLeft = false; //Отпустили движение влево
    }

    if (isRightKey()) {
        player.moveRight = false; //Отпустили движение вправо
    }
}

boolean isJumpKey() {
    return key == 'w' || key == 'W' || key == 'ц' || key == 'Ц' || key == ' ' || (key == CODED && keyCode == UP);
}

boolean isCrouchKey() {
    return key == 's' || key == 'S' || key == 'ы' || key == 'Ы' || (key == CODED && keyCode == DOWN);
}

boolean isLeftKey() {
    return key == 'a' || key == 'A' || key == 'ф' || key == 'Ф' || (key == CODED && keyCode == LEFT);
}

boolean isRightKey() {
    return key == 'd' || key == 'D' || key == 'в' || key == 'В' || (key == CODED && keyCode == RIGHT);
}

void mousePressed() {
    // --- Экраны меню ---
    if (screen.equals("menu"))     { handleMenuClick(); return; }
    if (screen.equals("settings")) { handleSettingsClick(); return; }
    if (screen.equals("modes"))    { handleModesClick(); return; }
    if (screen.equals("training")) { handleTrainingClick(); return; }
    if (screen.equals("shop"))     { handleShopClick(); return; }

    // --- Игровой экран ---
    if (gameOver) {
        if (mouseButton == LEFT) { resetGame(); }  // перезапуск
        if (mouseButton == RIGHT) { resetGame(); screen = "menu"; }
        return;
    }
    
    if (mouseButton == RIGHT) {
        // Переворот гравитации только при попадании ПКМ по гравитационной сфере
        GravitySphere sphere = null;

        for (Entity e : world.getEntities()) { //Ищем сферу под курсором
            if (e instanceof GravitySphere && !e.isDead()
                && dist(mouseX, mouseY, e.x, e.y) <= e.radius + 8) {
                sphere = (GravitySphere) e;
                break;
            }
        }

        if (sphere != null) { //Сфера применена и исчезла
            sphere.use();
            player.flipGravity();
        }
    }

    if (mouseButton == LEFT) {
        world.firePlayerBullet(mouseX, mouseY); //Пуля игрока: ЛКМ запускает быструю пулю в сторону клика
    }
}
