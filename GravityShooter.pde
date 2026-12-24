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
public Progression progression; // Постоянный прогресс игрока.

// Состояние игрового процесса
public RunState runState; // Изменяемые показатели текущего забега.
public float accumulator = 0; // Накопленное время для выполнения фиксированных шагов физики, с.
public int previousFrameMillis; // Время предыдущего кадра по millis(), мс.
public GamePhase gamePhase = GamePhase.RUNNING; // Текущая фаза игрового забега.
public int selectedEnding = -1; // Выбранный сюжетный исход: 0 — остаться, 1 — уйти.
public boolean introActive = false;
public boolean startPromptActive = false;
public float extractionTimer = 0;
public int dialogueIndex = 0;
public boolean achievementPopup = false;
public String achievementMessage = "";
public final String[] storyDialogue = {
    "Орбитальная станция «Аэгис-9» — гигантский индустриальный мегаполис, который медленно разрушается из-за сбоя гравитационных генераторов.",
    "Одному из бывших инженеров, как и многим другим, компания внушила модернизировать свои тела в пользу современных технологий, обманом заставив попасть под недоплачиваемые долги перед корпорацией.",
    "Чтобы расплатиться с долгом, безымянный инженер вынужден участвовать в симуляции — бесконечном забеге по коридорам станции, вырабатывая энергию для гравитационных генераторов.",
    "Система: Инициализация протокола „Бегун“. Ваш долг: 4 500 кредитов. Данные о ваших достижениях будут конвертированы в оплату. Удачного забега.",
    "Безымянный инженер: 4 500? Вчера сумма была в два раза меньше.",
    "Система: Ваше содержание здесь также спонсируется корпорацией. Рекомендация: увеличить свои рабочие часы и начать новый забег.",
    "Безымянный инженер: ..."
};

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

/** Возвращает вертикальное смещение логической сцены для её центрирования в окне. */
public float gameOffsetY() {
    return (height - logicalHeight() * gameScale()) / 2.0f;
}

/** Возвращает базовую ширину игровой сцены в логических пикселях. */
public float logicalWidth() { return 1280.0f; }
/** Возвращает базовую высоту игровой сцены в логических пикселях. */
public float logicalHeight() { return 720.0f; }

/** Преобразует горизонтальную координату указателя в координаты игровой сцены. */
public float logicalMouseX() {
    return (mouseX - gameOffsetX()) / gameScale();
}

/** Преобразует вертикальную координату указателя в координаты игровой сцены. */
public float logicalMouseY() {
    return (mouseY - gameOffsetY()) / gameScale();
}

/** Загружает ресурсы и инициализирует начальное состояние приложения. */
public void setup() {
    gameSettings = GameSettings.INSTANCE;
    gameSettings.initialize(this);
    gameSettings.load();
    audio = new Audio(this, gameSettings);
    progression = Progression.INSTANCE;
    progression.initialize(this);
    progression.load();
    assets = new GameAssets(this);

    frameRate(gameSettings.getFrameRate());

    int[][] presetDimensions = windowPresets.get(gameSettings.getWindowPreset());
    if (presetDimensions == null) {
        gameSettings.setWindowPreset("1280×720");
        presetDimensions = windowPresets.get("1280×720");
    }
    int[] windowDimensions = presetDimensions[0];
    int windowW = windowDimensions[0];
    int windowH = windowDimensions[1];

    // Устанавливаем размер окна
    surface.setSize(windowW, windowH);

    // Центрируем окно при каждом запуске
    int posX = (displayWidth - windowW) / 2;
    int posY = (displayHeight - windowH) / 2;

    surface.setLocation(
        Math.max(0, posX),
        Math.max(0, posY)
    );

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

/** Пересоздаёт забег в стандартном режиме бесконечной игры. */
public void resetGame() {
    resetGame(GameMode.ENDLESS);
}

/** Запускает новый забег в выбранном режиме. */
public void resetGame(GameMode mode) {
    GameMode selectedMode = mode == null ? GameMode.ENDLESS : mode;
    runState = new RunState(selectedMode);
    introActive = false;
    player = new Player(this, audio, 180, World.FLOOR_Y - 32, World.CEILING_Y, World.FLOOR_Y,
        assets.getIdleFrames(), assets.getJumpFrames(), assets.getCrouchFrames());
    applySelectedSkinToPlayer();
    inputController = new InputController(player);
    world = new World(this, player, runState, audio, assets);
    hud = new Hud(this, runState, player, assets.getHealthSprite());

    gamePhase = GamePhase.RUNNING;
    startPromptActive = false;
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

    audio.setMusicTrack(desiredMusicTrack());

    if (screen != Screen.GAME) {
        drawCurrentScreen();
        drawAchievementPopup();
        if (screen != Screen.SETTINGS) applyBrightness();
        return;
    }

    if (gamePhase == GamePhase.EXTRACTING) {
        world.updateExtraction();
        if (world.isCleared()) extractionTimer += frameTime;
        background(12, 16, 24);
        pushMatrix(); translate(gameOffsetX(), gameOffsetY()); scale(gameScale());
        world.draw(); player.render(); world.renderEntities();
        hud.draw();
        fill(0, 255, 190); textAlign(CENTER, CENTER); textSize(28);
        text("ИЗВЛЕЧЕНИЕ ДАННЫХ...", logicalWidth()/2, logicalHeight()/2);
        popMatrix(); applyBrightness();
        if (world.isCleared() && extractionTimer >= 1.2f) {
            gamePhase = GamePhase.DATA_EXTRACTION;
            extractionTimer = 3.0f;
        }
        return;
    }

    if (gamePhase == GamePhase.DATA_EXTRACTION || gamePhase == GamePhase.ENDING_SELECTION
        || gamePhase == GamePhase.POST_STORY_CHOICE || gamePhase == GamePhase.ENDING_VIEW) {
        if (gamePhase == GamePhase.DATA_EXTRACTION) {
            extractionTimer -= frameTime;
            if (extractionTimer <= 0) {
                extractionTimer = 0;
                gamePhase = GamePhase.ENDING_SELECTION;
                selectedEnding = -1;
            }
        }

        pushMatrix();
        translate(gameOffsetX(), gameOffsetY());
        scale(gameScale());
        if (gamePhase == GamePhase.DATA_EXTRACTION) drawDataExtraction();
        else if (gamePhase == GamePhase.ENDING_SELECTION) drawEndingSelection();
        else if (gamePhase == GamePhase.POST_STORY_CHOICE) drawPostStoryChoice();
        else drawStoryEndingView();
        popMatrix();
        drawAchievementPopup();
        applyBrightness();
        return;
    }

    if (gamePhase == GamePhase.GAME_OVER) {
        pushMatrix(); translate(gameOffsetX(), gameOffsetY());
        scale(gameScale());
        drawGameOver(runState);
        popMatrix();
        applyBrightness();
        return;
    }
    if (startPromptActive) {
        background(12, 16, 24);
        pushMatrix(); translate(gameOffsetX(), gameOffsetY()); scale(gameScale());
        world.draw(); player.render(); hud.drawStartControls();
        popMatrix();
        applyBrightness();
        return;
    }

    if (isStoryMode() && introActive) {
        background(12,16,24);
        pushMatrix(); translate(gameOffsetX(),gameOffsetY()); scale(gameScale());
        world.draw(); player.render(); world.renderEntities(); drawStoryIntro();
        popMatrix();
        applyBrightness();
        return;
    }

    accumulator = min(
        accumulator + frameTime,
        PHYSICS_DT * MAX_PHYSICS_STEPS_PER_FRAME
    );

    while (accumulator >= PHYSICS_DT) {
        float oldDistance = runState.getDistance();
        float scaledStep = runState.update(PHYSICS_DT);
        if (runState.shouldExtractData()) {
            gamePhase = GamePhase.EXTRACTING;
            player.setExtractionInvulnerable(true);
            player.clearTemporaryBuffs();
            runState.clearTemporaryBuffs();
            player.stopFootsteps();
            world.beginExtraction();
            extractionTimer = 0;
            accumulator = 0;
            break;
        }
        if (oldDistance < 250 && runState.getDistance() >= 250) {
            if (progression.award(2)) showAchievement("Достижение получено: Достигнуть 250 м");
        }
        player.update(scaledStep);
        world.collisionSystem.checkPlayerCollisions();
        world.update(scaledStep);
        accumulator -= PHYSICS_DT;

        if (player.getLives() <= 0) {
            gamePhase = GamePhase.GAME_OVER;
            if (!isStoryMode()) {
                progression.finishEndless(runState.getDistance(), round(runState.getScore()));
            }
            player.stopFootsteps();
            accumulator = 0;
            break;
        }
    }

    if (gamePhase == GamePhase.GAME_OVER) return;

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
    if (!isStoryMode()) {
        fill(255,220,120); textAlign(RIGHT,CENTER); textSize(18);
        text("Рекорд: " + nf(progression.getEndlessBest(),1,1) + " м", logicalWidth()-300, 77);
    }
    popMatrix();
    drawAchievementPopup();

    applyBrightness();
}

/** Выбирает музыку меню или активного игрового забега. */
private MusicTrack desiredMusicTrack() {
    boolean inGame = (screen == Screen.GAME) && (gamePhase == GamePhase.RUNNING);
    return inGame ? MusicTrack.GAME : MusicTrack.MENU;
}

/** Отрисовывает текущий экран вне игрового процесса. */
public void drawCurrentScreen() {
    background(12, 16, 24);

    if (screen == Screen.MENU) {
        drawMenu();
        return;
    }
    if (screen == Screen.SETTINGS) {
        drawSettingsScreen();
        return;
    }
    if (screen == Screen.MODES) {
        drawModesScreen();
        return;
    }
    if (screen == Screen.STORY) {
        drawStoryScreen();
        return;
    }
    if (screen == Screen.SHOP) {
        drawShopScreen();
        return;
    }
    if (screen == Screen.ACHIEVEMENTS) {
        drawAchievementsScreen();
        return;
    }
}

/** Обрабатывает системные клавиши и передаёт игровое управление контроллеру. */
public void keyPressed() {
    if (key == ESC) {
        key = 0;
        if (confirmAction != ConfirmAction.NONE) {
            confirmAction = ConfirmAction.NONE;
            return;
        }
        if (screen == Screen.GAME && (gamePhase == GamePhase.EXTRACTING
            || gamePhase == GamePhase.DATA_EXTRACTION
            || gamePhase == GamePhase.ENDING_SELECTION
            || gamePhase == GamePhase.POST_STORY_CHOICE
            || gamePhase == GamePhase.ENDING_VIEW)) return;
        if (screen == Screen.GAME) {
            settingsReturnScreen = Screen.GAME;
            inputController.reset();
            player.stopFootsteps();
            screen = Screen.SETTINGS;
        } else if (screen == Screen.SETTINGS && settingsReturnScreen == Screen.GAME) {
            screen = Screen.GAME;
        } else if (screen == Screen.SETTINGS || screen == Screen.MODES
            || screen == Screen.SHOP || screen == Screen.ACHIEVEMENTS
            || screen == Screen.STORY) {
            screen = Screen.MENU;
            confirmAction = ConfirmAction.NONE;
        }
        return;
    }

    if (screen == Screen.GAME && startPromptActive) {
        startPromptActive = false;
        world.beginRun();
        accumulator = 0;
        previousFrameMillis = millis();
        return;
    }
    if (screen == Screen.GAME && (gamePhase == GamePhase.EXTRACTING
        || gamePhase == GamePhase.DATA_EXTRACTION
        || gamePhase == GamePhase.ENDING_SELECTION
        || gamePhase == GamePhase.POST_STORY_CHOICE
        || gamePhase == GamePhase.ENDING_VIEW)) return;
    inputController.keyPressed(key, keyCode, key == CODED, gameActive());
}

/** Проверяет, разрешены ли сейчас управление и игровая симуляция. */
public boolean gameActive() {
    return screen == Screen.GAME && gamePhase == GamePhase.RUNNING && !startPromptActive && !introActive;
}

/** Передаёт отпускание клавиши контроллеру, в том числе вне игрового экрана. */
public void keyReleased() {
    inputController.keyReleased(key, keyCode, key == CODED);
}

/** Передаёт нажатие мыши обработчику текущего экрана или игровому действию. */
public void mousePressed() {
    if (achievementPopup) {
        achievementPopup = false;
        return;
    }

    if (screen == Screen.MENU) {
        handleMenuClick();
        return;
    }
    if (screen == Screen.SETTINGS) {
        handleSettingsClick();
        return;
    }
    if (screen == Screen.MODES) {
        handleModesClick();
        return;
    }
    if (screen == Screen.STORY) {
        handleStoryClick();
        return;
    }
    if (screen == Screen.SHOP) {
        handleShopClick();
        return;
    }
    if (screen == Screen.ACHIEVEMENTS) {
        if (btnBackToMenu.clicked()) screen = Screen.MENU;
        return;
    }

    if (startPromptActive || gamePhase == GamePhase.EXTRACTING
        || gamePhase == GamePhase.DATA_EXTRACTION) return;
    if (gamePhase == GamePhase.ENDING_SELECTION) {
        handleEndingSelectionClick();
        return;
    }
    if (gamePhase == GamePhase.POST_STORY_CHOICE) {
        handlePostStoryChoiceClick();
        return;
    }
    if (gamePhase == GamePhase.ENDING_VIEW) {
        handleStoryEndingViewClick();
        return;
    }
    if (gamePhase == GamePhase.GAME_OVER) {
        if (isStoryMode()) {
            if (mouseButton == LEFT) startStory();
            if (mouseButton == RIGHT) screen = Screen.MENU;
        } else {
            if (mouseButton == LEFT) { resetGame(); startEndless(); }
            if (mouseButton == RIGHT) screen = Screen.MENU;
        }
        return;
    }
    if (isStoryMode() && introActive) {
        if (mouseButton == RIGHT) {
            introActive = false;
            startPromptActive = true;
        } else if (mouseButton == LEFT) {
            dialogueIndex++;
            if (dialogueIndex >= storyDialogue.length) {
                introActive = false;
                startPromptActive = true;
            }
        }
        return;
    }

    if (mouseButton == RIGHT) {
        world.collisionSystem.useGravitySphereAt(logicalMouseX(), logicalMouseY());
    }

    if (mouseButton == LEFT) {
        world.firePlayerShot(logicalMouseX(), logicalMouseY());
    }
}


/** Создаёт новый сюжетный забег и запускает вступительный диалог. */
public void startStory() {
    resetGame(GameMode.STORY);
    screen = Screen.GAME;
    introActive = true;
    startPromptActive = false;
    dialogueIndex = 0;
}

/** Создаёт новый бесконечный забег, если режим уже открыт. */
public void startEndless() {
    if (!progression.isEndlessUnlocked()) return;
    resetGame(GameMode.ENDLESS);
    screen = Screen.GAME;
    startPromptActive = true;
}

/** Применяет к текущему игроку цвет выбранного в магазине скина. */
public void applySelectedSkinToPlayer() {
    if (player != null && progression != null) {
        player.setSkinColor(progression.getSkinColor());
    }
}

/** Проверяет режим текущего забега, не храня его копию в главном скетче. */
public boolean isStoryMode() {
    return runState != null && runState.getMode() == GameMode.STORY;
}

/** Фиксирует выбранную концовку и переводит игрока к выбору следующего шага. */
public void finishStory(int ending) {
    if (gamePhase != GamePhase.ENDING_SELECTION || ending < 0 || ending > 1) return;

    selectedEnding = ending;
    boolean alreadyEarned = progression.hasAchievement(ending);
    progression.completeStory(runState.getDistance(), ending);

    if (!alreadyEarned) {
        if (ending == 0) showAchievement("Достижение получено: Остаться на станции");
        else showAchievement("Достижение получено: Уйти со станции");
    }

    gamePhase = GamePhase.POST_STORY_CHOICE;
}
/** Показывает всплывающее уведомление о полученном достижении. */
public void showAchievement(String message) {
    achievementMessage = message;
    achievementPopup = true;
}
/** Отрисовывает уведомление о достижении поверх текущего экрана. */
public void drawAchievementPopup() {
    if (!achievementPopup) return;

    pushStyle();
    rectMode(CENTER);
    noStroke();
    fill(15, 25, 38, 235);
    rect(width / 2, height * 0.88, width * 0.55, height * 0.08, 10);

    stroke(0, 255, 190);
    noFill();
    rect(width / 2, height * 0.88, width * 0.55, height * 0.08, 10);

    noStroke();
    fill(255);
    textAlign(CENTER, CENTER);
    textSize(18);
    text(achievementMessage, width / 2, height * 0.88);
    popStyle();
}
/**
 * Отрисовывает вступительный диалог в логических координатах сцены.
 * Текст переносится по фактической ширине строки, а локальный стиль
 * не позволяет состоянию Processing влиять на остальные игровые объекты.
 */
public void drawStoryIntro() {
    pushStyle();
    rectMode(CENTER);

    final float boxWidth = logicalWidth() * 0.86f;
    final float boxHeight = 180.0f;
    final float boxX = logicalWidth() / 2.0f;
    final float boxY = logicalHeight() - boxHeight / 2.0f - 22.0f;
    final float left = boxX - boxWidth / 2.0f;
    final float top = boxY - boxHeight / 2.0f;
    final float textLeft = left + 28.0f;
    final float textWidthLimit = boxWidth - 56.0f;

    noStroke();
    fill(12, 20, 32, 245);
    rect(boxX, boxY, boxWidth, boxHeight, 12);
    stroke(0, 255, 190);
    strokeWeight(2);
    noFill();
    rect(boxX, boxY, boxWidth, boxHeight, 12);
    noStroke();

    String line = storyDialogue[constrain(dialogueIndex, 0, storyDialogue.length - 1)];
    int separator = line.indexOf(':');
    String speaker = separator > 0 ? line.substring(0, separator).trim() : "Рассказчик";
    String message = separator > 0 ? line.substring(separator + 1).trim() : line;

    textAlign(LEFT, TOP);
    fill(0, 255, 190);
    textSize(16);
    text(speaker, textLeft, top + 17.0f);

    float fontSize = 19.0f;
    float lineHeight = 23.0f;
    float messageTop = top + 47.0f;
    float messageHeight = boxHeight - 84.0f;
    String[] wrappedLines;

    textSize(fontSize);
    wrappedLines = wrapDialogueText(message, textWidthLimit);
    while (wrappedLines.length * lineHeight > messageHeight && fontSize > 15.0f) {
        fontSize -= 1.0f;
        lineHeight -= 1.0f;
        textSize(fontSize);
        wrappedLines = wrapDialogueText(message, textWidthLimit);
    }

    fill(255);
    textAlign(LEFT, TOP);
    textSize(fontSize);
    textLeading(lineHeight);
    for (int i = 0; i < wrappedLines.length; i++) {
        text(wrappedLines[i], textLeft, messageTop + i * lineHeight);
    }

    textAlign(RIGHT, BOTTOM);
    fill(180);
    textSize(13);
    text(
        "ЛКМ — продолжить | ПКМ — пропустить диалог",
        left + boxWidth - 22.0f,
        top + boxHeight - 12.0f
    );
    popStyle();
}

private String[] wrapDialogueText(String message, float maxWidth) {
    ArrayList<String> lines = new ArrayList<String>();
    StringBuilder currentLine = new StringBuilder();

    for (String word : message.split("\\s+")) {
        String candidate = currentLine.length() == 0
            ? word
            : currentLine + " " + word;

        if (currentLine.length() > 0 && textWidth(candidate) > maxWidth) {
            lines.add(currentLine.toString());
            currentLine.setLength(0);
            currentLine.append(word);
        } else {
            currentLine.setLength(0);
            currentLine.append(candidate);
        }
    }

    if (currentLine.length() > 0) lines.add(currentLine.toString());
    return lines.toArray(new String[lines.size()]);
}
