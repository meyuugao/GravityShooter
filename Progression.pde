/**
 * Заглушка прогрессии.
 * Хранение прогресса будет реализовано отдельно через пары ключ-значение.
 * Неименованные массивы скинов и достижений намеренно удалены.
 */
class Progression {
    public Progression(PApplet app) {
        // TODO: Реализовать хранение и загрузку прогресса.
    }

    public void save() { }
    public int getCoins() { return 0; }
    public float getEndlessBest() { return 0; }
    public int getCompletedRuns() { return 0; }
    public boolean isEndlessUnlocked() { return false; }
    public int getSelectedSkin() { return 0; }
    public int getSkinColor() { return 0xFFDCE6F0; }
    public boolean isSkinOwned(int id) { return false; }
    public boolean hasAchievement(int id) { return false; }
    public boolean award(int id) { return false; }
    public void addCoins(int value) { }
    public boolean buyOrSelectSkin(int id) { return false; }
    public void completeStory(float distance, int ending) { }
    public void resetAll() { }
    public void finishEndless(float distance, int earned) { }
}
