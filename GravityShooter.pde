/** Главный скетч: ресурсы, состояние забега, игровой цикл и обработка ввода. */
public final float CEILING_Y = 100;
public final float FLOOR_Y = 500;

public final int DRONE_CONTACT_DAMAGE = 1;
public final float DRONE_CONTACT_RADIUS = 24.0f;

public final float PLAYER_BULLET_SPEED = 900;
public final float ENEMY_BULLET_BASE_SPEED = 260;

public final float PHYSICS_DT = 1.0f / 60.0f;
public final int MAX_PHYSICS_STEPS_PER_FRAME = 5;
public final float MAX_FRAMETIME = 0.1f;

public Player player;
public InputController inputController;
public World world;
public Hud hud;
public Audio audio;
public GameAssets assets;

public RunState runState;
public float accumulator = 0;

public int frameRateSetting = 60;
public int previousFrameMillis; //<>//

public boolean gameOver = false;
public boolean paused = false;

/** Настраивает окно приложения и графический рендерер. */
public void settings() {
    size(1280, 720, P2D);
}

/** Загружает ресурсы и инициализирует начальное состояние приложения. */
public void setup() {
    audio = new Audio(this);
    assets = new GameAssets(this);

    frameRate(frameRateSetting);
    rectMode(CENTER);
    textAlign(CENTER, CENTER);

    screen = Screen.MENU;
    resetGame();
}

public void resetGame() {
    runState = new RunState();
    player = new Player(this, audio, 180, FLOOR_Y - 32, CEILING_Y, FLOOR_Y,
        assets.idleFrames, assets.jumpFrames, assets.crouchFrames);
    inputController = new InputController(player);
    world = new World(player, runState, audio, assets);
    hud = new Hud(runState, player, assets.healthSprite);

    gameOver = false;
    paused = false;

    previousFrameMillis = millis();
}

/**
 * Обновляет игру с фиксированным шагом физики независимо от частоты отрисовки.
 * Аккумулятор накапливает прошедшее время, а лимит шагов ограничивает догоняющие
 * обновления после долгой задержки кадра.
 */
public void draw() {

    int currentTime = millis();
    float frameTime = (currentTime - previousFrameMillis) / 1000.0f;

    previousFrameMillis = currentTime;

    if (frameTime > MAX_FRAMETIME) frameTime = MAX_FRAMETIME;

    if (screen != Screen.GAME) {
        drawCurrentScreen();
        return;
    }

    if (gameOver) {
        drawGameOver(runState);
        return;
    }

    float scaledFrameTime = runState.update(frameTime);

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

    if (player.getLives() <= 0) {
        gameOver = true;
        runState.resetCombo();
        return;
    }

    background(12, 16, 24);

    world.draw();
    player.renderTrail();
    player.render();

   if (player.getGravityFlash() > 0) {
        noStroke();
        color flashColor = (player.getGravityDirection() == Direction.UP)
            ? color(255, 220, 140)
            : color(140, 220, 255);
        fill(red(flashColor), green(flashColor), blue(flashColor), player.getGravityFlash());
        rect(width / 2, height / 2, width, height);
        player.updateGravityFlash(frameTime);
    }

    hud.draw();
    world.renderEntities();
    applyBrightness();

    runState.addScore(scaledFrameTime);

}

/** Отрисовывает текущий экран вне игрового процесса. */
public void drawCurrentScreen() {
    background(12, 16, 24);

    if (screen == Screen.MENU)     { drawMenu(); return; }
    if (screen == Screen.SETTINGS) { drawSettingsScreen(); return; }
    if (screen == Screen.MODES)    { drawModesScreen(); return; }
    if (screen == Screen.TRAINING) { drawTrainingScreen(); return; }
    if (screen == Screen.SHOP)     { drawShopScreen(); return; }
}

/** Обрабатывает столкновение с препятствием и включает временную неуязвимость. */
public void checkObstacleCollisions() {
    if (player.isImmune()) return;

    for (Obstacle o : world.getObstacles()) {
        if (o.overlaps(player)) {
            player.takeDamage(1);
            runState.onPlayerDamaged();
            player.hitObstacle();
            break;
        }
    }
}

/** Проверяет контакт с дронами, игнорируя погибших и уже умирающих врагов. */
public void checkDroneCollisions() {
    if (player.isImmune()) return;

    for (Entity e : world.getEntities()) {
        if (!(e instanceof Drone) || e.state != EntityState.ALIVE) continue;

        if (dist(player.getX(), player.getY(), e.x, e.y) <= e.radius + DRONE_CONTACT_RADIUS) {
            runState.onPlayerDamaged();
            player.takeDamage(DRONE_CONTACT_DAMAGE);
            break;
        }
    }
}

public void keyPressed() {
    if (key == ESC) {
        key = 0;
        if (confirmAction != ConfirmAction.NONE) {
            confirmAction = ConfirmAction.NONE;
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

    inputController.keyPressed(key, keyCode, key == CODED, gameActive());
}

/** Проверяет, разрешены ли сейчас управление и игровая симуляция. */
public boolean gameActive() {
    return screen == Screen.GAME && !paused && !gameOver;
}

/** Сбрасывает состояние удерживаемых клавиш при отпускании. */
/** Передаёт отпускание клавиши контроллеру, в том числе вне игрового экрана. */
public void keyReleased() {
    inputController.keyReleased(key, keyCode, key == CODED);
}

/** Передаёт нажатие мыши обработчику текущего экрана или игровому действию. */
public void mousePressed() {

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
