final float CEILING_Y = 100;
final float FLOOR_Y = 500;

final float GRAVITY = 1800;
final float JUMP_SPEED = 650;

final float WORLD_BASE_SPEED = 220;
final float OBSTACLE_IMMUNITY_TIME = 0.5;
final float HIT_SLOWDOWN_TIME = 0.5;
final float HIT_SLOWDOWN_FACTOR = 0.55;
final int DRONE_CONTACT_DAMAGE = 1;
final float DRONE_CONTACT_RADIUS = 24.0f;

final float DIFFICULTY_RAMP_START = 150;
final float DIFFICULTY_RAMP_END = 1500;
final float MAX_WORLD_SPEED = 480;
final float PLAYER_BULLET_SPEED = 900;
final float ENEMY_BULLET_BASE_SPEED = 260;

final float PHYSICS_DT = 1.0f / 60.0f;
final int MAX_PHYSICS_STEPS_PER_FRAME = 5;
final float MAX_FRAMETIME = 0.1f;
final float DISTANCE_SCORE_SCALE = 0.02f;
final float GRAVITY_FLASH_FADE_SPEED = 400.0f;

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

float worldSpeed;
float distance;
float score = 0;
float comboTimer = 0;
float hitSlowTimer = 0;
float gravityFlash = 0;
float difficulty = 1.0f;
float accumulator = 0;

int frameRateSetting = 60;
int combo = 1;
int lives = 3;
int previousFrameMillis;

boolean gameOver = false;
boolean paused = false;
boolean jumpKeyHeld = false;

/** Настраивает окно приложения и графический рендерер. */
void settings() {
    size(1280, 720, P2D);
}

/** Загружает ресурсы и инициализирует начальное состояние приложения. */
void setup() {
    audio = new Audio(this);

    gravitySphereSprite = loadImageLogged("gravity_sphere.png");
    healthSprite = loadImageLogged("health.png");
    characterSheet = loadImageLogged("AnimationSheet_Character.png");
    if (characterSheet != null) {
        idleFrames = new PImage[]{
            characterSheet.get(0, 100, 25, 30),
            characterSheet.get(32, 100, 25, 30),
            characterSheet.get(64, 100, 25, 30),
            characterSheet.get(96, 100, 25, 30),
            characterSheet.get(128, 100, 25, 30),
            characterSheet.get(160, 100, 25, 30),
            characterSheet.get(192, 100, 25, 30),
            characterSheet.get(224, 100, 25, 30),
        };
        jumpFrames = new PImage[]{
            characterSheet.get(0, 162, 25, 30),
            characterSheet.get(32, 162, 25, 30),
            characterSheet.get(64, 162, 25, 30),
            characterSheet.get(96, 162, 25, 30),
            characterSheet.get(128, 162, 25, 30),
            characterSheet.get(160, 162, 25, 30),
            characterSheet.get(192, 162, 25, 30),
            characterSheet.get(224, 162, 25, 30),
        };
        crouchFrames = new PImage[]{
            characterSheet.get(32, 131, 25, 30),
            characterSheet.get(64, 131, 25, 30),
            characterSheet.get(96, 131, 25, 30),
            characterSheet.get(128, 131, 25, 30),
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

    frameRate(frameRateSetting);
    rectMode(CENTER);
    textAlign(CENTER, CENTER);

    screen = Screen.MENU;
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
    player = new Player(180, FLOOR_Y - 32);
    world = new World();
    hud = new Hud();
    gravityFlash = 0;

    worldSpeed = WORLD_BASE_SPEED;
    distance = 0;
    score = 0;
    combo = 1;
    comboTimer = 0;
    hitSlowTimer = 0;
    lives = 3;
    difficulty = 1.0f;

    gameOver = false;
    paused = false;

    previousFrameMillis = millis();
}

/**
 * Плавно увеличивает сложность и скорость мира в заданном диапазоне дистанции.
 * Ограничение прогресса не позволяет параметрам выйти за пределы после разгона.
 */
void updateDifficulty() {
    float t = constrain(
        (distance - DIFFICULTY_RAMP_START) / (DIFFICULTY_RAMP_END - DIFFICULTY_RAMP_START),
        0.0f, 1.0f
    );

    difficulty = 1.0f + 4.0f * t;

    worldSpeed = min(WORLD_BASE_SPEED * (1.0f + t), MAX_WORLD_SPEED);
}

void onPlayerDamaged() {
    hitSlowTimer = HIT_SLOWDOWN_TIME;
}

/**
 * Обновляет игру с фиксированным шагом физики независимо от частоты отрисовки.
 * Аккумулятор накапливает прошедшее время, а лимит шагов ограничивает догоняющие
 * обновления после долгой задержки кадра.
 */
void draw() {

    int currentTime = millis();
    float frameTime = (currentTime - previousFrameMillis) / 1000.0f;

    previousFrameMillis = currentTime;

    if (frameTime > MAX_FRAMETIME) frameTime = MAX_FRAMETIME;

    if (screen != Screen.GAME) {
        drawCurrentScreen();
        return;
    }

    if (gameOver) {
        drawGameOver();
        return;
    }

    if (hitSlowTimer > 0) {
        hitSlowTimer -= frameTime;

        if (hitSlowTimer < 0) hitSlowTimer = 0;
    }

    float slowFactor = 1.0f;

    if (hitSlowTimer > 0) {
        float t = hitSlowTimer / HIT_SLOWDOWN_TIME;
        slowFactor = 1.0f - (1.0f - HIT_SLOWDOWN_FACTOR) * sin(t * HALF_PI);
    }

    float scaledFrameTime = frameTime * slowFactor;

    worldSpeed = WORLD_BASE_SPEED;
    distance += worldSpeed * scaledFrameTime * DISTANCE_SCORE_SCALE;

    updateDifficulty();

    accumulator = min(
        accumulator + scaledFrameTime,
        PHYSICS_DT * MAX_PHYSICS_STEPS_PER_FRAME
    );

    while (accumulator >= PHYSICS_DT) {
        player.update(PHYSICS_DT);
        checkObstacleCollisions();
        checkDroneCollisions();
        world.update(PHYSICS_DT);
        accumulator -= PHYSICS_DT;
    }

    if (lives <= 0) {
        gameOver = true;
        combo = 1;
        return;
    }

    background(12, 16, 24);

    world.draw();
    player.renderTrail();
    player.render();

   if (gravityFlash > 0) {
        noStroke();
        color flashColor = (player.gravityDirection == Direction.UP)
            ? color(255, 220, 140)
            : color(140, 220, 255);
        fill(red(flashColor), green(flashColor), blue(flashColor), gravityFlash);
        rect(width / 2, height / 2, width, height);
        gravityFlash = max(0, gravityFlash - GRAVITY_FLASH_FADE_SPEED * frameTime);
    }

    hud.draw();
    world.renderEntities();
    applyBrightness();

    score += worldSpeed * scaledFrameTime * 0.02;

}

/** Отрисовывает текущий экран вне игрового процесса. */
void drawCurrentScreen() {
    background(12, 16, 24);

    if (screen == Screen.MENU)     { drawMenu(); return; }
    if (screen == Screen.SETTINGS) { drawSettingsScreen(); return; }
    if (screen == Screen.MODES)    { drawModesScreen(); return; }
    if (screen == Screen.TRAINING) { drawTrainingScreen(); return; }
    if (screen == Screen.SHOP)     { drawShopScreen(); return; }
}

/** Обрабатывает столкновение с препятствием и включает временную неуязвимость. */
void checkObstacleCollisions() {
    if (player.isImmune()) return;

    for (Obstacle o : world.getObstacles()) {
        if (o.overlaps(player)) {
            player.takeDamage(1);
            onPlayerDamaged();
            player.hitObstacle();
            break;
        }
    }
}

/** Проверяет контакт с дронами, игнорируя погибших и уже умирающих врагов. */
void checkDroneCollisions() {
    if (player.isImmune()) return;

    for (Entity e : world.getEntities()) {
        if (e.isDead() || e.isDying || !(e instanceof Drone)) continue;

        if (dist(player.x, player.y, e.x, e.y) <= e.radius + DRONE_CONTACT_RADIUS) {
            onPlayerDamaged();
            player.takeDamage(DRONE_CONTACT_DAMAGE);
            break;
        }
    }
}

void keyPressed() {
    if (key == ESC) {
        key = 0;
        if (!confirmAction.equals("")) {
            confirmAction = "";
            return;
        }
        if (screen == Screen.GAME) {
            settingsReturnScreen = Screen.GAME;
            paused = true;
            screen = Screen.SETTINGS;
        } else if (screen == Screen.SETTINGS && settingsReturnScreen == Screen.GAME) {
            paused = false;
            screen = Screen.GAME;
        }
        return;
    }

    if (gameActive()) {
        if (isJumpKey() && !jumpKeyHeld) {
            player.jump();
            jumpKeyHeld = true;
        }

        if (isCrouchKey()) {
            player.crouchKeyPressed();
        }

        if (isLeftKey()) {
            player.moveLeft = true;
        }

        if (isRightKey()) {
            player.moveRight = true;
        }
    }
}

/** Проверяет, разрешены ли сейчас управление и игровая симуляция. */
boolean gameActive() {
    return screen == Screen.GAME && !paused && !gameOver;
}

/** Сбрасывает состояние удерживаемых клавиш при отпускании. */
void keyReleased() {
    if (isJumpKey()) {
        jumpKeyHeld = false;
    }

    if (isLeftKey()) {
        player.moveLeft = false;
    }

    if (isRightKey()) {
        player.moveRight = false;
    }
}

/** Проверяет клавишу прыжка в обеих раскладках и на стрелке вверх. */
boolean isJumpKey() {
    return key == 'w' || key == 'W' || key == 'ц' || key == 'Ц' || key == ' ' || (key == CODED && keyCode == UP);
}

/** Проверяет клавишу приседания в обеих раскладках и на стрелке вниз. */
boolean isCrouchKey() {
    return key == 's' || key == 'S' || key == 'ы' || key == 'Ы' || (key == CODED && keyCode == DOWN);
}

/** Проверяет клавишу движения влево в обеих раскладках и на стрелке. */
boolean isLeftKey() {
    return key == 'a' || key == 'A' || key == 'ф' || key == 'Ф' || (key == CODED && keyCode == LEFT);
}

/** Проверяет клавишу движения вправо в обеих раскладках и на стрелке. */
boolean isRightKey() {
    return key == 'd' || key == 'D' || key == 'в' || key == 'В' || (key == CODED && keyCode == RIGHT);
}

/** Передаёт нажатие мыши обработчику текущего экрана или игровому действию. */
void mousePressed() {

    if (screen == Screen.MENU)     { handleMenuClick(); return; }
    if (screen == Screen.SETTINGS) { handleSettingsClick(); return; }
    if (screen == Screen.MODES)    { handleModesClick(); return; }
    if (screen == Screen.TRAINING) { handleTrainingClick(); return; }
    if (screen == Screen.SHOP)     { handleShopClick(); return; }

    if (gameOver) {
        if (mouseButton == LEFT) { resetGame(); }
        if (mouseButton == RIGHT) { resetGame(); screen = Screen.MENU; }
        return;
    }

    if (mouseButton == RIGHT) {

        GravitySphere sphere = null;

        for (Entity e : world.getEntities()) {
            if (e instanceof GravitySphere && !e.isDead()
                && dist(mouseX, mouseY, e.x, e.y) <= e.radius + 8) {
                sphere = (GravitySphere) e;
                break;
            }
        }

        if (sphere != null) {
            sphere.use();
            player.flipGravity();
        }
    }

    if (mouseButton == LEFT) {
        world.firePlayerBullet(mouseX, mouseY);
    }
}
