/**
 * Постоянный прогресс игрока.
 * Хранит экономику, рекорд, разблокировки, выбранный скин и достижения.
 */
public enum Progression {
    INSTANCE;

    private static final String FILE_NAME = "data/progress.json";
    private static final int SKIN_COUNT = 4;
    private static final int ACHIEVEMENT_COUNT = 3;

    private PApplet app;

    private int coins;
    private float endlessBest;
    private int completedRuns;
    private boolean endlessUnlocked;
    private int selectedSkin;
    private int lastStoryEnding = -1;

    private boolean skinStandardOwned;
    private boolean skinCyanOwned;
    private boolean skinPurpleOwned;
    private boolean skinGoldOwned;

    private boolean achievementStay;
    private boolean achievementLeave;
    private boolean achievement250Meters;

    /** Инициализирует singleton контекстом Processing ровно один раз. */
    public void initialize(PApplet app) {
        if (app == null) throw new IllegalArgumentException("PApplet must not be null");
        if (this.app != null && this.app != app) {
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
        lastStoryEnding = data.getInt("lastStoryEnding", -1);
        if (lastStoryEnding < 0 || lastStoryEnding > 1) lastStoryEnding = -1;

        skinStandardOwned = true;
        skinCyanOwned = data.getBoolean("skinCyanOwned", false);
        skinPurpleOwned = data.getBoolean("skinPurpleOwned", false);
        skinGoldOwned = data.getBoolean("skinGoldOwned", false);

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

        data.setBoolean("skinStandardOwned", true);
        data.setBoolean("skinCyanOwned", skinCyanOwned);
        data.setBoolean("skinPurpleOwned", skinPurpleOwned);
        data.setBoolean("skinGoldOwned", skinGoldOwned);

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

        skinStandardOwned = true;
        skinCyanOwned = false;
        skinPurpleOwned = false;
        skinGoldOwned = false;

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

    /** Возвращает цвет выбранного скина в формате Processing color. */
    public int getSkinColor() {
        return getSkinColor(selectedSkin);
    }

    /** Возвращает цвет скина по идентификатору; неизвестный идентификатор означает стандартный цвет. */
    public int getSkinColor(int skinId) {
        switch (skinId) {
            case 1: return app.color(0, 220, 190);
            case 2: return app.color(170, 100, 255);
            case 3: return app.color(255, 190, 40);
            default: return app.color(220, 230, 240);
        }
    }

    /** Проверяет, принадлежит ли игроку скин с указанным идентификатором. */
    public boolean isSkinOwned(int id) {
        switch (id) {
            case 0: return skinStandardOwned;
            case 1: return skinCyanOwned;
            case 2: return skinPurpleOwned;
            case 3: return skinGoldOwned;
            default: return false;
        }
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

    /** Покупает скин либо выбирает уже открытый. */
    public boolean buyOrSelectSkin(int id) {
        if (id < 0 || id >= SKIN_COUNT) return false;

        int[] prices = {0, 100, 250, 500};
        if (!isSkinOwned(id)) {
            if (coins < prices[id]) return false;
            coins -= prices[id];
            setSkinOwned(id);
        }

        selectedSkin = id;
        save();
        return true;
    }

    private void setSkinOwned(int id) {
        if (id == 0) skinStandardOwned = true;
        else if (id == 1) skinCyanOwned = true;
        else if (id == 2) skinPurpleOwned = true;
        else if (id == 3) skinGoldOwned = true;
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
