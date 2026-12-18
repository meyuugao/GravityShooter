/** Неизменяемый снимок результата забега для передачи наружу или сериализации. */
class RunResult {
    // Неизменяемые данные результата
    private final float distance; // Пройденная дистанция, м.
    private final float score; // Итоговое количество очков.
    private final int combo; // Значение серии уничтожений на момент завершения.
    private final int killCount; // Количество уничтоженных противников.

    private final float distance;
    private final float score;
    private final int combo;
    private final int killCount;

    public RunResult(float distance, float score, int combo, int killCount) {
        this.distance = distance;
        this.score = score;
        this.combo = combo;
        this.killCount = killCount;
    }

    public float getDistance() { return distance; }
    public float getScore() { return score; }
    public int getCombo() { return combo; }
    public int getKillCount() { return killCount; }
}
