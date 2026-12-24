/** Главный скетч: ресурсы, состояние забега, игровой цикл и обработка ввода. */
// Сервисы приложения и координатор игрового процесса
public Audio audio;
public GameAssets assets;
public GameSettings gameSettings;
public Progression progression;
public GameController gameController;
public boolean achievementPopup = false;
public String achievementMessage = "";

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
    gameController = new GameController(this, audio, assets, progression);
    resetGame();
}

/** Освобождает аудиоресурсы перед остановкой скетча. */
public void stop() {
    if (audio != null) audio.close();
    super.stop();
}

/** Делегирует создание игрового состояния контроллеру. */
public void resetGame() {
    gameController.resetGame();
}

public void resetGame(GameMode mode) {
    gameController.resetGame(mode);
}

/** Отрисовывает кадр; игровая логика обновляется в GameController. */
public void draw() {
    GamePhase phaseBeforeUpdate = gameController.getGamePhase();
    audio.setMusicTrack(desiredMusicTrack());
    gameController.update(screen == Screen.GAME);

    if (screen != Screen.GAME) {
        drawCurrentScreen();
        drawAchievementPopup();
        if (screen != Screen.SETTINGS) applyBrightness();
        return;
    }

    GamePhase phase = gameController.getGamePhase();
    if (phaseBeforeUpdate == GamePhase.EXTRACTING && phase == GamePhase.DATA_EXTRACTION) {
        phase = GamePhase.EXTRACTING;
    } else if (phaseBeforeUpdate == GamePhase.RUNNING && phase == GamePhase.EXTRACTING) {
        phase = GamePhase.RUNNING;
    } else if (phaseBeforeUpdate == GamePhase.RUNNING && phase == GamePhase.GAME_OVER) {
        return;
    }
    Player player = gameController.getPlayer();
    World world = gameController.getWorld();
    Hud hud = gameController.getHud();
    RunState runState = gameController.getRunState();

    if (phase == GamePhase.EXTRACTING) {
        background(12, 16, 24);
        pushMatrix(); translate(gameOffsetX(), gameOffsetY()); scale(gameScale());
        world.draw(); player.render(); world.renderEntities();
        hud.draw();
        fill(0, 255, 190); textAlign(CENTER, CENTER); textSize(28);
        text("ИЗВЛЕЧЕНИЕ ДАННЫХ...", logicalWidth()/2, logicalHeight()/2);
        popMatrix(); applyBrightness();
        return;
    }

    if (phase == GamePhase.DATA_EXTRACTION || phase == GamePhase.ENDING_SELECTION
        || phase == GamePhase.POST_STORY_CHOICE || phase == GamePhase.ENDING_VIEW) {
        pushMatrix();
        translate(gameOffsetX(), gameOffsetY());
        scale(gameScale());
        if (phase == GamePhase.DATA_EXTRACTION) drawDataExtraction();
        else if (phase == GamePhase.ENDING_SELECTION) drawEndingSelection();
        else if (phase == GamePhase.POST_STORY_CHOICE) drawPostStoryChoice();
        else drawStoryEndingView();
        popMatrix();
        drawAchievementPopup();
        applyBrightness();
        return;
    }

    if (phase == GamePhase.GAME_OVER) {
        pushMatrix(); translate(gameOffsetX(), gameOffsetY());
        scale(gameScale());
        drawGameOver(runState);
        popMatrix();
        applyBrightness();
        return;
    }

    if (gameController.isStartPromptActive()) {
        background(12, 16, 24);
        pushMatrix(); translate(gameOffsetX(), gameOffsetY()); scale(gameScale());
        world.draw(); player.render(); hud.drawStartControls();
        popMatrix();
        applyBrightness();
        return;
    }

    if (gameController.isIntroActive()) {
        background(12,16,24);
        pushMatrix(); translate(gameOffsetX(),gameOffsetY()); scale(gameScale());
        world.draw(); player.render(); world.renderEntities(); drawStoryIntro();
        popMatrix();
        applyBrightness();
        return;
    }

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
    if (!gameController.isStoryMode()) {
        fill(255,220,120); textAlign(RIGHT,CENTER); textSize(18);
        text("Рекорд: " + nf(progression.getEndlessBest(),1,1) + " м", logicalWidth()-300, 77);
    }
    popMatrix();
    drawAchievementPopup();
    applyBrightness();
}

/** Выбирает музыку меню или активного игрового забега. */
private MusicTrack desiredMusicTrack() {
    boolean inGame = (screen == Screen.GAME) && (gameController.getGamePhase() == GamePhase.RUNNING);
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
        if (screen == Screen.GAME && isStoryTransitionLocked()) return;
        if (screen == Screen.GAME) {
            settingsReturnScreen = Screen.GAME;
            gameController.getInputController().reset();
            gameController.getPlayer().stopFootsteps();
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

    if (screen == Screen.GAME && gameController.isStartPromptActive()) {
        gameController.beginRun();
        return;
    }
    if (screen == Screen.GAME && isStoryTransitionLocked()) return;
    gameController.getInputController().keyPressed(key, keyCode, key == CODED, gameActive());
}

/** Проверяет, разрешены ли сейчас управление и игровая симуляция. */
public boolean gameActive() {
    return gameController.gameActive();
}

/** Передаёт отпускание клавиши контроллеру, в том числе вне игрового экрана. */
public void keyReleased() {
    gameController.getInputController().keyReleased(key, keyCode, key == CODED);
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

    if (gameController.isStartPromptActive() || gameController.getGamePhase() == GamePhase.EXTRACTING
        || gameController.getGamePhase() == GamePhase.DATA_EXTRACTION) return;
    if (gameController.getGamePhase() == GamePhase.ENDING_SELECTION) {
        handleEndingSelectionClick();
        return;
    }
    if (gameController.getGamePhase() == GamePhase.POST_STORY_CHOICE) {
        handlePostStoryChoiceClick();
        return;
    }
    if (gameController.getGamePhase() == GamePhase.ENDING_VIEW) {
        handleStoryEndingViewClick();
        return;
    }
    if (gameController.getGamePhase() == GamePhase.GAME_OVER) {
        if (isStoryMode()) {
            if (mouseButton == LEFT) startStory();
            if (mouseButton == RIGHT) screen = Screen.MENU;
        } else {
            if (mouseButton == LEFT) { resetGame(); startEndless(); }
            if (mouseButton == RIGHT) screen = Screen.MENU;
        }
        return;
    }
    if (isStoryMode() && gameController.isIntroActive()) {
        gameController.advanceIntro(mouseButton);
        return;
    }

    if (mouseButton == RIGHT) {
        gameController.getWorld().useGravitySphereAt(logicalMouseX(), logicalMouseY());
    }

    if (mouseButton == LEFT) {
        gameController.getWorld().firePlayerShot(logicalMouseX(), logicalMouseY());
    }
}


/** Создаёт новый сюжетный забег. */
public void startStory() {
    gameController.startStory();
}

/** Создаёт новый бесконечный забег. */
public void startEndless() {
    gameController.startEndless();
}

/** Применяет к текущему игроку цвет выбранного в магазине скина. */
public void applySelectedSkinToPlayer() {
    if (gameController != null && gameController.getPlayer() != null && progression != null) {
        gameController.getPlayer().setSkinColor(progression.getSkinColor());
    }
}

/** Проверяет режим текущего забега. */
public boolean isStoryMode() {
    return gameController != null && gameController.isStoryMode();
}

public void finishStory(int ending) {
    gameController.finishStory(ending);
}

private boolean isStoryTransitionLocked() {
    GamePhase phase = gameController.getGamePhase();
    return phase == GamePhase.EXTRACTING || phase == GamePhase.DATA_EXTRACTION
        || phase == GamePhase.ENDING_SELECTION || phase == GamePhase.POST_STORY_CHOICE
        || phase == GamePhase.ENDING_VIEW;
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

    String line = gameController.getCurrentDialogue();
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
