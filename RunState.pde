/** Изменяемое состояние текущего забега и источник данных для его представления. */
class RunState {
    private static final float BASE_WORLD_SPEED = 220;
    private static final float DIFFICULTY_RAMP_START = 150;
    private static final float DIFFICULTY_RAMP_END = 1500;
    private static final float MAX_WORLD_SPEED = 480;
    private static final float DISTANCE_SCORE_SCALE = 0.02f;
    private static final float HIT_SLOWDOWN_TIME = 0.5f;
    private static final float HIT_SLOWDOWN_FACTOR = 0.55f;

    private float distance;
    private float score;
    private float hitSlowTimer;
    private float difficulty;
    private float worldSpeed;
    private int combo;
    private int killCount;

    public RunState() { reset(); }

    public void reset() {
        distance = 0;
        score = 0;
        hitSlowTimer = 0;
        difficulty = 1.0f;
        worldSpeed = BASE_WORLD_SPEED;
        combo = 1;
        killCount = 0;
    }

    /** Обновляет замедление, дистанцию и сложность; возвращает масштабированное время кадра. */
    public float update(float frameTime) {
        hitSlowTimer = Math.max(0, hitSlowTimer - frameTime);
        float slowFactor = 1.0f;
        if (hitSlowTimer > 0) {
            float progress = hitSlowTimer / HIT_SLOWDOWN_TIME;
            slowFactor = 1.0f - (1.0f - HIT_SLOWDOWN_FACTOR) * (float) Math.sin(progress * Math.PI / 2.0);
        }
        float scaledFrameTime = frameTime * slowFactor;
        worldSpeed = BASE_WORLD_SPEED;
        distance += worldSpeed * scaledFrameTime * DISTANCE_SCORE_SCALE;
        updateDifficulty();
        return scaledFrameTime;
    }

    private void updateDifficulty() {
        float progress = Math.max(0.0f, Math.min(1.0f,
            (distance - DIFFICULTY_RAMP_START) / (DIFFICULTY_RAMP_END - DIFFICULTY_RAMP_START)));
        difficulty = 1.0f + 4.0f * progress;
        worldSpeed = Math.min(BASE_WORLD_SPEED * (1.0f + progress), MAX_WORLD_SPEED);
    }

    public void addScore(float scaledFrameTime) {
        score += worldSpeed * scaledFrameTime * DISTANCE_SCORE_SCALE;
    }

    public void onPlayerDamaged() { hitSlowTimer = HIT_SLOWDOWN_TIME; }
    public void registerKill() { killCount++; }
    public void resetCombo() { combo = 1; }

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
