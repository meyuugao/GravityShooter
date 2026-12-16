final float CEILING_Y = 100;
final float FLOOR_Y = 500;

final float GRAVITY = 1800;
final float JUMP_SPEED = 650;

final float WORLD_BASE_SPEED = 220; //Базовая скорость скролла мира, px/сек
final float OBSTACLE_IMMUNITY_TIME = 0.5; //Время иммунитета после врезания в стену, сек
final float HIT_SLOWDOWN_TIME = 0.5; //Время замедления игры после врезания, сек
final float HIT_SLOWDOWN_FACTOR = 0.55; //Во сколько раз замедляется игра при врезании
final int DRONE_CONTACT_DAMAGE = 1; //Урон от столкновения с дроном
final float DRONE_CONTACT_RADIUS = 20.0f; //Радиус попадания дрона вокруг его центра

Player player;
World world;
Hud hud;
PImage characterSheet;
PImage[] idleFrames;
PImage[] jumpFrames;
PImage[] crouchFrames;
PImage droneSheet;
PImage[] droneFrames;
PImage droneDeathSheet;
PImage[] droneDeathFrames;
PImage[] explosionFrames;
PImage[] obstacleFrames;
PImage gravitySphereSprite;
PImage healthSprite;
PImage[] propSprites;

float worldSpeed;         // Скорость скролла мира (пикс/кадр)
float distance;           // Пройденная дистанция в "метрах"
int score = 0;
int combo = 1;
int lives = 3;
float comboTimer = 0;

float hitSlowTimer = 0; //Оставшееся время слоу-мо после врезания в стену
float gravityFlash = 0;

boolean gameOver = false;
boolean paused = false;
boolean jumpKeyHeld = false;

int previousFrameMillis;

final float PHYSICS_DT = 1.0f / 60.0f;
final int MAX_PHYSICS_STEPS_PER_FRAME = 5;

float accumulator = 0;

void settings() {
    size(1280, 720, P2D); //Установка размера окна
}

void setup() {
    explosionSound = new SoundFile(this, "explosion.wav");   // ← новое
    if (explosionSound == null) {
    println("Не удалось загрузить explosion.wav");
}
    footstepSound = new SoundFile(this, "footsteps.MP3");
    if (footstepSound == null) {
        println("Не удалось загрузить footsteps.mp3");
}
    hitSound = new SoundFile(this, "explosion.wav");
if (hitSound == null) {
    println("Не удалось загрузить explosion.mp3");
}
gravitySphereSprite = loadImage("gravity_sphere.png");
if (gravitySphereSprite == null) {
    println("Не удалось загрузить gravity_sphere.png");
}
healthSprite = loadImage("health.png");
if (healthSprite == null) {
    println("Не удалось загрузить health.png");
}
if (hitSound != null) hitSound.amp(0.9);
  characterSheet = loadImage("AnimationSheet_Character.png"); //загрузка спрайт листа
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
  propSprites = new PImage[8];
    for (int i = 0; i < 8; i++) {
    propSprites[i] = loadImage("decor_" + (i + 1) + ".png");
    }
  obstacleFrames = new PImage[6];
    for (int i = 0; i < 6; i++) {
    obstacleFrames[i] = loadImage("Lightning_cycle" + (i + 1) + ".png");
    }
  droneSheet = loadImage("Walk_scan.png"); 
  explosionFrames = new PImage[10];
for (int i = 0; i < 10; i++) {
    explosionFrames[i] = loadImage("Circle_explosion" + (i + 1) + ".png");
}

if (droneSheet != null) {
    int totalFrames = 8;
    int frameW = droneSheet.width / totalFrames; 
    int frameH = droneSheet.height; 
    
    droneFrames = new PImage[totalFrames];
    for (int i = 0; i < totalFrames; i++) {
        droneFrames[i] = droneSheet.get(i * frameW, 0, frameW, frameH);
    }
} else {
    println("ОШИБКА: Не удалось загрузить drone_sheet.png");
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

    frameRate(180); //Установка максимальной частоты кадров
    
    rectMode(CENTER); //Координаты RECT (точка отсчёта) - центр, а не угол
    textAlign(CENTER, CENTER);

    screen = "menu";
    resetGame();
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

    gameOver = false;
    paused = false;

    worldSpeed = WORLD_BASE_SPEED; //Скорость скролла мира
    distance = 0; //Сброс дистанции забега
    score = 0;
    combo = 1;
    comboTimer = 0;
    hitSlowTimer = 0; //Сброс слоу-мо
    lives = 3; //Сброс жизней

    gameOver = false;
    paused = false;

    previousFrameMillis = millis(); //Запись времени начала отрисовки первого кадра
}

void draw() {    
    if (!screen.equals("game")) { //В меню физика и рендер игры не выполняются
        drawCurrentScreen();
        return;
    }

    if (gameOver) { //Забег окончен, мир заморожен, остаётся только экран Game Over
        world.draw(); //Отрисовка мира
        player.render(); //Рендер игрока
        hud.draw(); //Отрисовка худа
        world.renderEntities(); //Сущности рисуются поверх всех слоёв
        drawGameOver(); //Экран конца забега поверх
        return;
    }

    int currentTime = millis(); //Сохраняем текущее время начала отрисовки кадра для рассчёта frameTime
    float frameTime = (currentTime - previousFrameMillis) / 1000.0f; //Рассчёт времени на кадр

    previousFrameMillis = currentTime; //Обновляем время начала отрисовки предыдущего кадра на текущий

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

    worldSpeed = WORLD_BASE_SPEED; //Мир едет с базовой скоростью
    distance += worldSpeed * scaledFrameTime * 0.02; //Набираем дистанцию забега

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
    
    // --- Маршрутизация по экранам ---
    if (screen.equals("menu"))     { drawMenu();  applyBrightness(); return; }
    if (screen.equals("settings")) { drawSettingsScreen(); applyBrightness(); return; }
    if (screen.equals("modes"))    { drawModesScreen(); applyBrightness(); return; }
    if (screen.equals("training")) { drawTrainingScreen(); applyBrightness(); return; }
    if (screen.equals("shop"))     { drawShopScreen(); applyBrightness(); return; }

    score += (int)(worldSpeed * 0.02); // Начисление очков за дистанцию
    
    // ---- Комбо-таймер ----
    if (comboTimer > 0) { comboTimer--; }
    else { combo = 1; }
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
            player.hitObstacle(); //Полсекунды иммунитета и проход насквозь
            hitSlowTimer = HIT_SLOWDOWN_TIME; //Полсекунды замедления всей игры
            lives -= 1; //Врезание в стену отнимает жизнь
            break;
        }
    }
}

void checkDroneCollisions() { //Столкновение с дроном: урон по жизням игрока
    if (player.isImmune()) return;

    for (Entity e : world.getEntities()) {
        if (e.isDead() || !(e instanceof Drone)) continue;

        if (dist(player.x, player.y, e.x, e.y) <= e.radius + DRONE_CONTACT_RADIUS) {
            player.takeDamage(DRONE_CONTACT_DAMAGE); //Уменьшение жизней с кулдауном
            break;
        }
    }
}

void drawCurrentScreen() { //Маршрутизация меню-экранов, физика игры в них не выполняется
    background(12, 16, 24); //Заливаем бекграунд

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
            player.hitObstacle(); //Полсекунды иммунитета и проход насквозь
            hitSlowTimer = HIT_SLOWDOWN_TIME; //Полсекунды замедления всей игры
            lives -= 1; //Врезание в стену отнимает жизнь
            break;
        }
    }
}

void checkDroneCollisions() { //Столкновение с дроном: урон по жизням игрока
    if (player.isImmune()) return;

    for (Entity e : world.getEntities()) {
        if (e.isDead() || !(e instanceof Drone)) continue;

        if (dist(player.x, player.y, e.x, e.y) <= e.radius + DRONE_CONTACT_RADIUS) {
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

void keyReleased() {
    if (isJumpKey()) {
        jumpKeyHeld = false;
    }

    if (isLeftKey()) {
        player.moveLeft = false; //Отпустили движение влево
    }

    if (isRightKey()) {
        player.moveRight = false; //Отпустили движение вправо
    }
}

boolean isJumpKey() {
    return key == 'w' || key == 'W' || key == 'ц' || key == 'Ц' || key == ' ';
}

boolean isCrouchKey() {
    return key == 's' || key == 'S' || key == 'ы' || key == 'Ы';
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
        if (world.shootAt(mouseX, mouseY)) hud.addKill(); //Костыль для проверки взаимодействия
    }
}

class GravitySphere extends Entity {
    float spin = 0;   // угол вращения спрайта

    GravitySphere(float x, float y) {
        super(x, y, 16, 1);
        spin = random(TWO_PI);   // у каждой сферы — свой случайный старт
    }

    void update(float deltaTime) {
        x -= worldSpeed * deltaTime;
        spin += 2.2 * deltaTime;   // медленно вращается (≈0.35 об/сек)
    }

    void use() {           // сфера исчезает после применения
        alive = false;
    }

    void render() {
        if (gravitySphereSprite != null) {
            noStroke();
            fill(120, 180, 255, 70);
            circle(x, y, radius * 3.2);
            float size = radius * 2.6;

            pushMatrix();
            translate(x, y);
            rotate(spin);
            imageMode(CENTER);
            image(gravitySphereSprite, 0, 0, size, size);
            popMatrix();
            return;
        }

        // ▶ Запасной вариант — старый фиолетовый кружок с ореолом
        noStroke();
        fill(150, 120, 255);
        ellipse(x, y, radius * 2, radius * 2);

        noFill();
        stroke(190, 170, 255, 110);
        strokeWeight(3);
        ellipse(x, y, radius * 2 + 12, radius * 2 + 12);
        noStroke();
    }
}
