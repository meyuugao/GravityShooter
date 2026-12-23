/** Изменяемое состояние текущего забега и источник данных для его представления. */
class RunState {
    // Пороги сюжетной прогрессии — настраиваются независимо от формул.
    public static final float STORY_LOCATION_SCORE = 180.0f; // Очки до перехода во вторую локацию.
    public static final float STORY_EXTRACTION_SCORE = 340.0f; // Очки до начала извлечения данных.

    // Константы прогрессии
    private static final float BASE_WORLD_SPEED = 220; // Начальная скорость мира, пиксели/с.
    private static final float DIFFICULTY_RAMP_START = 150; // Дистанция начала роста сложности в бесконечном режиме, м.
    private static final float DIFFICULTY_RAMP_END = 1500; // Дистанция достижения максимальной сложности в бесконечном режиме, м.
    private static final float MAX_WORLD_SPEED = 480; // Максимальная скорость мира, пиксели/с.
    private static final float DISTANCE_SCORE_SCALE = 0.02f; // Коэффициент начисления очков за дистанцию.
    private static final float HIT_SLOWDOWN_TIME = 0.5f; // Длительность замедления после получения урона, с.
    private static final float HIT_SLOWDOWN_FACTOR = 0.55f; // Минимальная доля игрового времени при замедлении.
    private static final float COMBO_WINDOW = 2.5f; // Окно между убийствами для продолжения серии, с.

    private final GameMode mode; // Режим, определяющий правила прогрессии.
    private float distance;
    private float score;
    private float hitSlowTimer;
    private float comboTimer;
    private float difficulty;
    private float worldSpeed;
    private int combo;
    private int killCount;

    public RunState() {
        this(GameMode.ENDLESS);
    }

    public RunState(GameMode mode) {
        this.mode = mode == null ? GameMode.ENDLESS : mode;
        reset();
    }

    public void reset() {
        distance = 0;
        score = 0;
        hitSlowTimer = 0;
        comboTimer = 0;
        difficulty = 1.0f;
        worldSpeed = BASE_WORLD_SPEED;
        combo = 0;
        killCount = 0;
    }

    /** Обновляет таймеры и прогрессию, возвращая игровое время с учётом замедления. */
    public float update(float frameTime) {
        if (frameTime <= 0 || Float.isNaN(frameTime) || Float.isInfinite(frameTime)) return 0;

        hitSlowTimer = Math.max(0, hitSlowTimer - frameTime);
        comboTimer = Math.max(0, comboTimer - frameTime);
        if (comboTimer == 0) combo = 0;

        float slowFactor = 1.0f;
        if (hitSlowTimer > 0) {
            float progress = hitSlowTimer / HIT_SLOWDOWN_TIME;
            slowFactor = 1.0f - (1.0f - HIT_SLOWDOWN_FACTOR)
                * (float) Math.sin(progress * Math.PI / 2.0);
        }

        float scaledFrameTime = frameTime * slowFactor;
        float distanceDelta = worldSpeed * scaledFrameTime * DISTANCE_SCORE_SCALE;
        distance += distanceDelta;
        score += distanceDelta;

        updateDifficulty();
        return scaledFrameTime;
    }

    private void updateDifficulty() {
        float progress;
        if (mode == GameMode.STORY) {
            // В сюжетном режиме сложность достигает максимума к финальному порогу.
            progress = constrain(score / STORY_EXTRACTION_SCORE, 0.0f, 1.0f);
        } else {
            progress = constrain(
                (distance - DIFFICULTY_RAMP_START) / (DIFFICULTY_RAMP_END - DIFFICULTY_RAMP_START),
                0.0f, 1.0f
            );
        }

        difficulty = 1.0f + 2.0f * progress;
        worldSpeed = BASE_WORLD_SPEED + (MAX_WORLD_SPEED - BASE_WORLD_SPEED) * progress;
    }

    public boolean isSecondLocation() {
        return mode == GameMode.STORY && score >= STORY_LOCATION_SCORE;
    }

    public boolean shouldExtractData() {
        return mode == GameMode.STORY && score >= STORY_EXTRACTION_SCORE;
    }

    public boolean hasAdvancedContent() {
        return mode == GameMode.ENDLESS || isSecondLocation();
    }

    public GameMode getMode() { return mode; }
    public void onPlayerDamaged() { hitSlowTimer = HIT_SLOWDOWN_TIME; }

    public void registerKill() {
        combo = comboTimer > 0 ? combo + 1 : 1;
        comboTimer = COMBO_WINDOW;
        killCount++;
    }

    public void resetCombo() {
        combo = 0;
        comboTimer = 0;
    }

    public float getDistance() { return distance; }
    public float getScore() { return score; }
    public int getCombo() { return combo; }
    public int getKillCount() { return killCount; }
    public float getDifficulty() { return difficulty; }
    public float getWorldSpeed() { return worldSpeed; }
}