/**
 * Постоянный прогресс игрока.
 * Хранит экономику, рекорд, разблокировки, выбранный скин и достижения.
 */
public enum Progression {
    INSTANCE;

    private static final String FILE_NAME = "data/progress.json";
    private static final int SKIN_COUNT = 2;
    private static final int ACHIEVEMENT_COUNT = 3;

    private PApplet app;

    private int coins;
    private float endlessBest;
    private int completedRuns;
    private boolean endlessUnlocked;
    private int selectedSkin;
    private int lastStoryEnding = -1;

    private boolean uniqueSkinOwned;

    private boolean achievementStay;
    private boolean achievementLeave;
    private boolean achievement250Meters;

    /** Инициализирует singleton контекстом Processing ровно один раз. */
    public void initialize(PApplet app) {
        if (app == null) throw new IllegalArgumentException("PApplet must not be null");
        if (this.app != null) {
            throw new IllegalStateException("Progression has already been initialized");
        }
        this.app = app;
    }

    /** Загружает сохранение; при его отсутствии создаёт файл со значениями по умолчанию. */
    public void load() {
        ensureInitialized();
        JSONObject data = app.loadJSONObject(FILE_NAME);
        if (data == null) {
            resetValues();
            save();
            return;
        }

        coins = Math.max(0, data.getInt("coins", 0));
        endlessBest = nonNegativeFinite(data.getFloat("endlessBest", 0));
        completedRuns = Math.max(0, data.getInt(
            "completedRuns", data.getBoolean("endlessUnlocked", false) ? 1 : 0
        ));
        endlessUnlocked = data.getBoolean("endlessUnlocked", false);
        selectedSkin = data.getInt("selectedSkin", 0);
        if (selectedSkin != 1) selectedSkin = 0;
        lastStoryEnding = data.getInt("lastStoryEnding", -1);
        if (lastStoryEnding < 0 || lastStoryEnding > 1) lastStoryEnding = -1;

        uniqueSkinOwned = data.getBoolean("uniqueSkinOwned", false);

        achievementStay = data.getBoolean("achievementStay", false);
        achievementLeave = data.getBoolean("achievementLeave", false);
        achievement250Meters = data.getBoolean("achievement250Meters", false);

        if (selectedSkin < 0 || selectedSkin >= SKIN_COUNT || !isSkinOwned(selectedSkin)) {
            selectedSkin = 0;
        }
    }

    /** Сохраняет прогресс в JSON с именованными ключами. */
    public void save() {
        ensureInitialized();

        JSONObject data = new JSONObject();
        data.setInt("coins", coins);
        data.setFloat("endlessBest", endlessBest);
        data.setInt("completedRuns", completedRuns);
        data.setBoolean("endlessUnlocked", endlessUnlocked);
        data.setInt("selectedSkin", selectedSkin);
        data.setInt("lastStoryEnding", lastStoryEnding);

        data.setBoolean("uniqueSkinOwned", uniqueSkinOwned);

        data.setBoolean("achievementStay", achievementStay);
        data.setBoolean("achievementLeave", achievementLeave);
        data.setBoolean("achievement250Meters", achievement250Meters);

        app.saveJSONObject(data, FILE_NAME);
    }

    private void ensureInitialized() {
        if (app == null) throw new IllegalStateException("Progression must be initialized first");
    }

    private float nonNegativeFinite(float value) {
        if (Float.isNaN(value) || Float.isInfinite(value)) return 0;
        return Math.max(0, value);
    }

    private void resetValues() {
        coins = 0;
        endlessBest = 0;
        completedRuns = 0;
        endlessUnlocked = false;
        selectedSkin = 0;
        lastStoryEnding = -1;

        uniqueSkinOwned = false;

        achievementStay = false;
        achievementLeave = false;
        achievement250Meters = false;
    }

    /** Возвращает доступное количество игровой валюты. */
    public int getCoins() { return coins; }
    /** Возвращает лучший результат в бесконечном режиме. */
    public float getEndlessBest() { return endlessBest; }
    /** Возвращает количество завершённых забегов. */
    public int getCompletedRuns() { return completedRuns; }
    /** Проверяет, открыт ли бесконечный режим. */
    public boolean isEndlessUnlocked() { return endlessUnlocked; }
    /** Возвращает идентификатор выбранного скина. */
    public int getSelectedSkin() { return selectedSkin; }
    /** Возвращает идентификатор последней выбранной сюжетной концовки. */
    public int getLastStoryEnding() { return lastStoryEnding; }

    /** Проверяет, принадлежит ли игроку скин с указанным идентификатором. */
    public boolean isSkinOwned(int id) {
        return id == 0 || (id == 1 && uniqueSkinOwned);
    }

    /** Проверяет, получено ли достижение с указанным идентификатором. */
    public boolean hasAchievement(int id) {
        switch (id) {
            case 0: return achievementStay;
            case 1: return achievementLeave;
            case 2: return achievement250Meters;
            default: return false;
        }
    }

    /** Открывает достижение, возвращая true только при первом получении. */
    public boolean award(int id) {
        if (id < 0 || id >= ACHIEVEMENT_COUNT || hasAchievement(id)) return false;
        setAchievement(id);
        save();
        return true;
    }

    private void setAchievement(int id) {
        if (id == 0) achievementStay = true;
        else if (id == 1) achievementLeave = true;
        else if (id == 2) achievement250Meters = true;
    }

    private void addCoinsWithoutSaving(int value) {
        if (value <= 0) return;
        coins = (int) Math.min(Integer.MAX_VALUE, (long) coins + value);
    }

    /** Начисляет положительное количество игровой валюты и сохраняет прогресс. */
    public void addCoins(int value) {
        addCoinsWithoutSaving(value);
        save();
    }

    /** Покупает уникальный скин за 500 коинов либо выбирает доступный скин. */
    public boolean buyOrSelectSkin(int id) {
        if (id < 0 || id >= SKIN_COUNT) return false;
        if (id == 1 && !uniqueSkinOwned) {
            if (coins < 500) return false;
            coins -= 500;
            uniqueSkinOwned = true;
        }
        selectedSkin = id;
        save();
        return true;
    }

    /** Фиксирует завершение сюжета, открывает бесконечный режим и начисляет награду. */
    public void completeStory(float distance, int ending) {
        if (ending < 0 || ending > 1) return;

        if (completedRuns < Integer.MAX_VALUE) completedRuns++;
        endlessUnlocked = true;
        lastStoryEnding = ending;
        addCoinsWithoutSaving(Math.round(nonNegativeFinite(distance) * 0.4f));
        setAchievement(ending);
        if (distance >= 250) setAchievement(2);
        save();
    }

    /** Полностью сбрасывает постоянный прогресс после подтверждения игрока. */
    public void resetAll() {
        resetValues();
        save();
    }

    /** Фиксирует завершённый бесконечный забег и сохраняет рекорд и валюту. */
    public void finishEndless(float distance, int earned) {
        if (completedRuns < Integer.MAX_VALUE) completedRuns++;
        endlessBest = Math.max(endlessBest, nonNegativeFinite(distance));
        addCoinsWithoutSaving(Math.max(0, earned));
        if (distance >= 250) setAchievement(2);
        save();
    }
}
