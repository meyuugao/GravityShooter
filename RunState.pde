/** Изменяемое состояние текущего забега и источник данных для его представления. */
class RunState {
    private static final float BASE_WORLD_SPEED = 220;
    private static final float DIFFICULTY_RAMP_START = 150;
    private static final float DIFFICULTY_RAMP_END = 1500;
    private static final float MAX_WORLD_SPEED = 480;
    private static final float DISTANCE_SCORE_SCALE = 0.02f;
    private static final float HIT_SLOWDOWN_TIME = 0.5f;
    private static final float HIT_SLOWDOWN_FACTOR = 0.55f;
    private static final float COMBO_WINDOW = 2.5f;

    private float distance;
    private float score;
    private float hitSlowTimer;
    private float comboTimer;
    private float difficulty;
    private float worldSpeed;
    private int combo;
    private int killCount;

    public RunState() { reset(); }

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
        updateDifficulty();

        float distanceDelta = worldSpeed * scaledFrameTime * DISTANCE_SCORE_SCALE;
        distance += distanceDelta;
        score += distanceDelta;

        updateDifficulty();
        return scaledFrameTime;
    }

    private void updateDifficulty() {
        float progress = Math.max(0.0f, Math.min(1.0f,
            (distance - DIFFICULTY_RAMP_START) / (DIFFICULTY_RAMP_END - DIFFICULTY_RAMP_START)));
        difficulty = 1.0f + 2.0f * progress;
        worldSpeed = BASE_WORLD_SPEED + (MAX_WORLD_SPEED - BASE_WORLD_SPEED) * progress;
    }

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

    public RunResult createResult() {
        return new RunResult(distance, score, combo, killCount);
    }
}
