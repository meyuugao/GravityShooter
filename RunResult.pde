/** Неизменяемый снимок результата забега для передачи наружу или сериализации. */
class RunResult {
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
