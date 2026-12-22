/** Изменяемое состояние текущего забега и источник данных для его представления. */
class RunState {
    // Константы прогрессии
    private static final float BASE_WORLD_SPEED = 220; // Начальная скорость мира, пиксели/с.
    private static final float DIFFICULTY_RAMP_START = 150; // Дистанция начала роста сложности, м.
    private static final float DIFFICULTY_RAMP_END = 1500; // Дистанция достижения максимальной сложности, м.
    private static final float MAX_WORLD_SPEED = 480; // Максимальная скорость мира, пиксели/с.
    private static final float DISTANCE_SCORE_SCALE = 0.02f; // Коэффициент начисления очков за дистанцию.
    private static final float HIT_SLOWDOWN_TIME = 0.5f; // Длительность замедления после получения урона, с.
    private static final float HIT_SLOWDOWN_FACTOR = 0.55f; // Минимальная доля игрового времени при замедлении.
    private static final float COMBO_WINDOW = 2.5f; // Окно между убийствами для продолжения серии, с.

    // Внутреннее состояние забега
    private float distance; // Пройденная дистанция, м.
    private float score; // Накопленные очки.
    private float hitSlowTimer; // Оставшееся время замедления после урона, с.
    private float comboTimer; // Оставшееся время для продолжения серии убийств, с.
    private float timeSlowTimer; // Remaining time for the temporary world slowdown.
    private float difficulty; // Текущий множитель сложности.
    private float worldSpeed; // Текущая скорость движения мира, пиксели/с.
    private int combo; // Текущая серия последовательных убийств.
    private int killCount; // Общее количество уничтоженных противников.

    public RunState() {

        reset();

    }
    public void reset() {
        distance = 0;
        score = 0;
        hitSlowTimer = 0;
        comboTimer = 0;
        timeSlowTimer = 0;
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
        timeSlowTimer = Math.max(0, timeSlowTimer - frameTime);
        if (comboTimer == 0) combo = 0;

        float slowFactor = 1.0f;
        if (hitSlowTimer > 0) {
            float progress = hitSlowTimer / HIT_SLOWDOWN_TIME;
            slowFactor = 1.0f - (1.0f - HIT_SLOWDOWN_FACTOR)
                * (float) Math.sin(progress * Math.PI / 2.0);
        }

        float scaledFrameTime = frameTime * slowFactor;
        float distanceDelta = getWorldSpeed() * scaledFrameTime * DISTANCE_SCORE_SCALE;
        float oldDistance = distance;
        distance += distanceDelta;
        score += scoreForDistance(oldDistance, distance, getComboMultiplier());

        updateDifficulty();
        return scaledFrameTime;
    }

    private void updateDifficulty() {
        float progress = Math.max(0.0f, Math.min(1.0f,
            (distance - DIFFICULTY_RAMP_START) / (DIFFICULTY_RAMP_END - DIFFICULTY_RAMP_START)));
        difficulty = 1.0f + 2.0f * progress;
        worldSpeed = BASE_WORLD_SPEED + (MAX_WORLD_SPEED - BASE_WORLD_SPEED) * progress;
    }

    public void onPlayerDamaged() {
        hitSlowTimer = HIT_SLOWDOWN_TIME;
        combo = Math.max(0, combo - 1);
        comboTimer = combo > 0 ? COMBO_WINDOW : 0;
    }

    /** Начисляет очки за каждый пройденный метр с ростом базовой награды
     * на 1 очко после каждой полной тысячи метров. */
    private float scoreForDistance(float from, float to, int multiplier) {
        float total = 0;
        float cursor = from;
        while (cursor < to) {
            int thousandBand = (int)Math.floor(cursor / 1000.0f);
            float nextBoundary = (thousandBand + 1) * 1000.0f;
            float segmentEnd = Math.min(to, nextBoundary);
            float pointsPerMeter = 1 + thousandBand;
            total += (segmentEnd - cursor) * pointsPerMeter * multiplier;
            cursor = segmentEnd;
        }
        return total;
    }

    public void registerKill() {
        combo = comboTimer > 0 ? Math.min(2, combo + 1) : 1;
        comboTimer = COMBO_WINDOW;
        killCount++;
        score += 5 * getComboMultiplier();
    }

    /** Множитель отображается и применяется в диапазоне x1–x3. */
    public int getComboMultiplier() {
        return Math.min(3, 1 + combo);
    }
    public void resetCombo() {
        combo = 0;
        comboTimer = 0;
    }

    public float getDistance() {

        return distance;

    }
    public float getScore() {
        return score;
    }
    public int getCombo() {
        return combo;
    }
    public int getKillCount() {
        return killCount;
    }
    public float getDifficulty() {
        return difficulty;
    }
    public float getWorldSpeed() {
        return worldSpeed * (timeSlowTimer > 0 ? 0.95f : 1.0f);
    }
    public void activateTimeSlow() {
        timeSlowTimer = 5.0f;
    }
    public float getTimeSlowRemaining() {
        return timeSlowTimer;
    }
    public void clearTemporaryBuffs() {
        timeSlowTimer = 0;
    }
}
