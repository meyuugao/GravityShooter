/** Главный скетч: ресурсы, состояние забега, игровой цикл и обработка ввода. */
// Константы игрового цикла
public final float PHYSICS_DT = 1.0f / 60.0f; // Фиксированный шаг симуляции, с.
public final int MAX_PHYSICS_STEPS_PER_FRAME = 5; // Максимальное число шагов физики за кадр.
public final float MAX_FRAMETIME = 0.1f; // Максимальное учитываемое время одного кадра, с.

// Игровые зависимости и сервисы
public Player player; // Текущий игрок.
public InputController inputController; // Обработчик клавиатурного управления игроком.
public World world; // Игровой мир и его сущности.
public Hud hud; // Интерфейс игровых показателей.
public Audio audio; // Система воспроизведения звуков.
public GameAssets assets; // Загруженные графические ресурсы.
public GameSettings gameSettings; // Единственный экземпляр настроек приложения.

// Состояние игрового процесса
public RunState runState; // Изменяемые показатели текущего забега.
public float accumulator = 0; // Накопленное время для выполнения фиксированных шагов физики, с.
public int previousFrameMillis; // Время предыдущего кадра по millis(), мс.
public GamePhase gamePhase = GamePhase.RUNNING; // Текущая фаза игрового забега.
public GameMode gameMode = GameMode.ENDLESS; // Режим текущего забега.
public float extractionTimer = 0; // Время отображения экрана извлечения данных, с.
public int selectedEnding = -1; // Выбранная заглушка концовки; -1 означает отсутствие выбора.

/** Настраивает окно приложения и графический рендерер. */
public void settings() {
    size(1280, 720, P2D);
}

/** Масштабирует игровую сцену относительно базового разрешения 1280×720. */
public float gameScale() {
    return min(width / 1280.0f, height / 720.0f);
}

/** Смещение сцены для центрирования при несовпадении пропорций окна. */
public float gameOffsetX() {
    return (width - logicalWidth() * gameScale()) / 2.0f;
}

public float gameOffsetY() {
    return (height - logicalHeight() * gameScale()) / 2.0f;
}

public float logicalWidth() { return 1280.0f; }
public float logicalHeight() { return 720.0f; }

public float logicalMouseX() {
    return (mouseX - gameOffsetX()) / gameScale();
}

public float logicalMouseY() {
    return (mouseY - gameOffsetY()) / gameScale();
}

/** Загружает ресурсы и инициализирует начальное состояние приложения. */
public void setup() {
    gameSettings = GameSettings.INSTANCE;
    gameSettings.initialize(this);
    gameSettings.load();
    audio = new Audio(this, gameSettings);
    assets = new GameAssets(this);

    frameRate(gameSettings.getFrameRate());
    surface.setSize(windowPresets[gameSettings.getWindowPreset()][0], windowPresets[gameSettings.getWindowPreset()][1]);
    rectMode(CENTER);
    textAlign(CENTER, CENTER);

    screen = Screen.MENU;
    resetGame();
}

/** Освобождает аудиоресурсы перед остановкой скетча. */
public void stop() {
    if (audio != null) audio.close();
    super.stop();
}

public void resetGame() {
    resetGame(GameMode.ENDLESS);
}

/** Запускает новый забег в заданном режиме; используется точка входа для будущего сюжетного меню. */
public void resetGame(GameMode mode) {
    gameMode = mode == null ? GameMode.ENDLESS : mode;
    runState = new RunState(gameMode);
    player = new Player(this, audio, 180, World.FLOOR_Y - 32, World.CEILING_Y, World.FLOOR_Y,
        assets.getIdleFrames(), assets.getJumpFrames(), assets.getCrouchFrames());
    inputController = new InputController(player);
    world = new World(this, player, runState, audio, assets);
    hud = new Hud(this, runState, player, assets.getHealthSprite());

    gamePhase = GamePhase.RUNNING;
    extractionTimer = 0;
    selectedEnding = -1;
    accumulator = 0;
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
        if (screen != Screen.SETTINGS) applyBrightness();
        return;
    }

    if (gamePhase == GamePhase.DATA_EXTRACTION || gamePhase == GamePhase.ENDING_SELECTION) {
        if (gamePhase == GamePhase.DATA_EXTRACTION) {
            extractionTimer -= frameTime;
            if (extractionTimer <= 0) {
                extractionTimer = 0;
                gamePhase = GamePhase.ENDING_SELECTION;
            }
        }

        pushMatrix();
        translate(gameOffsetX(), gameOffsetY());
        scale(gameScale());
        if (gamePhase == GamePhase.DATA_EXTRACTION) drawDataExtraction();
        else drawEndingSelection();
        popMatrix();
        applyBrightness();
        return;
    }

    if (gamePhase == GamePhase.GAME_OVER) {
        pushMatrix();
        translate(gameOffsetX(), gameOffsetY());
        scale(gameScale());
        drawGameOver(runState);
        popMatrix();
        applyBrightness();
        return;
    }

    accumulator = min(
        accumulator + frameTime,
        PHYSICS_DT * MAX_PHYSICS_STEPS_PER_FRAME
    );

    while (accumulator >= PHYSICS_DT) {
        float scaledStep = runState.update(PHYSICS_DT);
        player.update(scaledStep);
        world.checkPlayerCollisions();
        world.update(scaledStep);
        accumulator -= PHYSICS_DT;

        if (player.getLives() <= 0) {
            gamePhase = GamePhase.GAME_OVER;
            player.stopFootsteps();
            accumulator = 0;
            break;
        }

        if (runState.shouldExtractData()) {
            gamePhase = GamePhase.DATA_EXTRACTION;
            extractionTimer = 3.0f;
            player.stopFootsteps();
            accumulator = 0;
            break;
        }
    }

    if (gamePhase != GamePhase.RUNNING) return;

    background(12, 16, 24);

    pushMatrix();
    translate(gameOffsetX(), gameOffsetY());
    scale(gameScale());

    world.draw();
    player.renderTrail();
    player.render();
    world.renderEntities();

    if (player.getGravityFlash() > 0) {
        noStroke();
        color flashColor = (player.getGravityDirection() == Direction.UP)
            ? color(255, 220, 140)
            : color(140, 220, 255);
        fill(red(flashColor), green(flashColor), blue(flashColor), player.getGravityFlash());
        rect(logicalWidth() / 2, logicalHeight() / 2, logicalWidth(), logicalHeight());
    }

    hud.draw();
    popMatrix();

    applyBrightness();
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

public void keyPressed() {
    if (key == ESC) {
        key = 0;
        if (confirmAction != ConfirmAction.NONE) {
            confirmAction = ConfirmAction.NONE;
            return;
        }
        if (screen == Screen.GAME && (gamePhase == GamePhase.DATA_EXTRACTION || gamePhase == GamePhase.ENDING_SELECTION)) return;
        if (screen == Screen.GAME) {
            settingsReturnScreen = Screen.GAME;
            inputController.reset();
            player.stopFootsteps();
            screen = Screen.SETTINGS;
        } else if (screen == Screen.SETTINGS && settingsReturnScreen == Screen.GAME) {
            screen = Screen.GAME;
        }
        return;
    }

    inputController.keyPressed(key, keyCode, key == CODED, gameActive());
}

/** Проверяет, разрешены ли сейчас управление и игровая симуляция. */
public boolean gameActive() {
    return screen == Screen.GAME && gamePhase == GamePhase.RUNNING;
}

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

    if (gamePhase == GamePhase.DATA_EXTRACTION) return;

    if (gamePhase == GamePhase.ENDING_SELECTION) {
        handleEndingSelectionClick();
        return;
    }

    if (gamePhase == GamePhase.GAME_OVER) {
        if (mouseButton == LEFT) { resetGame(gameMode); }
        if (mouseButton == RIGHT) { resetGame(gameMode); screen = Screen.MENU; }
        return;
    }

    if (mouseButton == RIGHT) {
        world.useGravitySphereAt(logicalMouseX(), logicalMouseY());
    }

    if (mouseButton == LEFT) {
        world.fireBullet(player.getX(), player.getY(), logicalMouseX(), logicalMouseY(), World.PLAYER_BULLET_SPEED, BulletOwner.PLAYER);
    }
}