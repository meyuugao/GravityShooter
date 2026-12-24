/** Координирует состояние и жизненный цикл игрового забега. */
class GameController {
    private static final float PHYSICS_DT = 1.0f / 60.0f;
    private static final int MAX_PHYSICS_STEPS_PER_FRAME = 5;
    private static final float MAX_FRAMETIME = 0.1f;
    private final String[] STORY_DIALOGUE = {
        "Орбитальная станция «Аэгис-9» — гигантский индустриальный мегаполис, который медленно разрушается из-за сбоя гравитационных генераторов.",
        "Одному из бывших инженеров, как и многим другим, компания внушила модернизировать свои тела в пользу современных технологий, обманом заставив попасть под недоплачиваемые долги перед корпорацией.",
        "Чтобы расплатиться с долгом, безымянный инженер вынужден участвовать в симуляции — бесконечном забеге по коридорам станции, вырабатывая энергию для гравитационных генераторов.",
        "Система: Инициализация протокола „Бегун“. Ваш долг: 4 500 кредитов. Данные о ваших достижениях будут конвертированы в оплату. Удачного забега.",
        "Безымянный инженер: 4 500? Вчера сумма была в два раза меньше.",
        "Система: Ваше содержание здесь также спонсируется корпорацией. Рекомендация: увеличить свои рабочие часы и начать новый забег.",
        "Безымянный инженер: ..."
    };

    private final GravityShooter app;
    private final Audio audio;
    private final GameAssets assets;
    private final Progression progression;

    private Player player;
    private InputController inputController;
    private World world;
    private Hud hud;
    private RunState runState;

    private float accumulator;
    private int previousFrameMillis;
    private int selectedEnding = -1;
    private boolean introActive;
    private boolean startPromptActive;
    private float extractionTimer;
    private int dialogueIndex;

    public GameController(GravityShooter app, Audio audio, GameAssets assets,
                          Progression progression) {
        this.app = app;
        this.audio = audio;
        this.assets = assets;
        this.progression = progression;
    }

    public void resetGame() { resetGame(GameMode.ENDLESS); }

    /** Пересоздаёт состав объектов и состояние выбранного режима. */
    public void resetGame(GameMode mode) {
        GameMode selectedMode = mode == null ? GameMode.ENDLESS : mode;
        runState = new RunState(selectedMode);
        introActive = false;
        player = new Player(app, audio, 180, World.FLOOR_Y - 32, World.CEILING_Y, World.FLOOR_Y,
            app.logicalWidth(), assets.getIdleFrames(), assets.getJumpFrames(), assets.getCrouchFrames(),
            assets.getUniqueSkinIdleFrames(), assets.getUniqueSkinJumpFrames(),
            assets.getUniqueSkinCrouchFrames());
        player.setSkin(progression.getSelectedSkin());
        inputController = new InputController(player);
        world = new World(app, player, runState, audio, assets, progression,
            app.logicalWidth(), app.logicalHeight());
        hud = new Hud(app, runState, player, assets.getHealthSprite());
        app.applicationState.transitionTo(GamePhase.RUNNING);
        startPromptActive = false;
        extractionTimer = 0;
        selectedEnding = -1;
        accumulator = 0;
        previousFrameMillis = app.millis();
        dialogueIndex = 0;
    }

    public void startStory() {
        resetGame(GameMode.STORY);
        app.applicationState.showScreen(Screen.GAME);
        introActive = true;
        startPromptActive = false;
    }

    public void startEndless() {
        if (!progression.isEndlessUnlocked()) return;
        resetGame(GameMode.ENDLESS);
        app.applicationState.showScreen(Screen.GAME);
        startPromptActive = true;
    }

    /** Начинает симуляцию после экрана ожидания старта. */
    public void beginRun() {
        if (!startPromptActive || world == null) return;
        startPromptActive = false;
        world.beginRun();
        accumulator = 0;
        previousFrameMillis = app.millis();
    }

    /** Рассчитывает время кадра и обновляет фазы и игровую симуляцию. */
    public void update(boolean gameScreenActive) {
        int currentTime = app.millis();
        float frameTime = (currentTime - previousFrameMillis) / 1000.0f;
        previousFrameMillis = currentTime;
        frameTime = PApplet.min(frameTime, MAX_FRAMETIME);
        if (!gameScreenActive) return;

        if (app.applicationState.isPhase(GamePhase.EXTRACTING)) {
            world.updateExtraction();
            if (world.isCleared()) extractionTimer += frameTime;
            if (world.isCleared() && extractionTimer >= 1.2f) {
                app.applicationState.transitionTo(GamePhase.DATA_EXTRACTION);
                extractionTimer = 3.0f;
            }
            return;
        }

        if (app.applicationState.isPhase(GamePhase.DATA_EXTRACTION)) {
            extractionTimer -= frameTime;
            if (extractionTimer <= 0) {
                extractionTimer = 0;
                app.applicationState.transitionTo(GamePhase.ENDING_SELECTION);
                selectedEnding = -1;
            }
            return;
        }

        if (!app.applicationState.isPhase(GamePhase.RUNNING) || startPromptActive || introActive) return;

        accumulator = PApplet.min(
            accumulator + frameTime,
            PHYSICS_DT * MAX_PHYSICS_STEPS_PER_FRAME
        );

        while (accumulator >= PHYSICS_DT) {
            float oldDistance = runState.getDistance();
            float scaledStep = runState.update(PHYSICS_DT);

            if (runState.shouldExtractData()) {
                app.applicationState.transitionTo(GamePhase.EXTRACTING);
                player.setExtractionInvulnerable(true);
                player.clearTemporaryBuffs();
                runState.clearTemporaryBuffs();
                player.stopFootsteps();
                world.beginExtraction();
                extractionTimer = 0;
                accumulator = 0;
                break;
            }

            if (oldDistance < 250 && runState.getDistance() >= 250
                && progression.award(2)) {
                app.showAchievement("Достижение получено: Достигнуть 250 м");
            }

            player.update(scaledStep);
            world.checkPlayerCollisions();
            world.update(scaledStep);
            accumulator -= PHYSICS_DT;

            if (player.getLives() <= 0) {
                app.applicationState.transitionTo(GamePhase.GAME_OVER);
                if (!isStoryMode()) {
                    progression.finishEndless(runState.getDistance(),
                        PApplet.round(runState.getScore()));
                }
                player.stopFootsteps();
                accumulator = 0;
                break;
            }
        }
    }

    public void advanceIntro(int mouseButton) {
        if (!introActive) return;
        if (mouseButton == PConstants.RIGHT) {
            introActive = false;
            startPromptActive = true;
        } else if (mouseButton == PConstants.LEFT) {
            dialogueIndex++;
            if (dialogueIndex >= STORY_DIALOGUE.length) {
                introActive = false;
                startPromptActive = true;
            }
        }
    }

    public void finishStory(int ending) {
        if (!app.applicationState.isPhase(GamePhase.ENDING_SELECTION) || ending < 0 || ending > 1) return;
        selectedEnding = ending;
        boolean alreadyEarned = progression.hasAchievement(ending);
        progression.completeStory(runState.getDistance(), ending);
        if (!alreadyEarned) {
            app.showAchievement(ending == 0
                ? "Достижение получено: Остаться на станции"
                : "Достижение получено: Уйти со станции");
        }
        app.applicationState.transitionTo(GamePhase.POST_STORY_CHOICE);
    }

    public boolean isStoryMode() {
        return runState != null && runState.getMode() == GameMode.STORY;
    }

    public boolean gameActive() {
        return app.applicationState.isScreen(Screen.GAME) && app.applicationState.isPhase(GamePhase.RUNNING)
            && !startPromptActive && !introActive;
    }

    /** Проверяет, должен ли главный цикл отрисовывать экранный интерфейс. */
    public boolean isMenuVisible() {
        return !app.applicationState.isScreen(Screen.GAME);
    }

    public Player getPlayer() { return player; }
    public InputController getInputController() { return inputController; }
    public World getWorld() { return world; }
    public Hud getHud() { return hud; }
    public RunState getRunState() { return runState; }
    public GamePhase getGamePhase() { return app.applicationState.getGamePhase(); }
    public int getSelectedEnding() { return selectedEnding; }
    public boolean isIntroActive() { return introActive; }
    public boolean isStartPromptActive() { return startPromptActive; }
    public float getExtractionTimer() { return extractionTimer; }
    public String getCurrentDialogue() {
        return STORY_DIALOGUE[PApplet.constrain(dialogueIndex, 0, STORY_DIALOGUE.length - 1)];
    }
    /** Переводит сюжетный экран к просмотру выбранной концовки. */
    public void showEndingView() {
        if (app.applicationState.isPhase(GamePhase.POST_STORY_CHOICE)) {
            app.applicationState.transitionTo(GamePhase.ENDING_VIEW);
        }
    }
}
