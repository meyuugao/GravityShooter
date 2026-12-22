/** Сохранение валюты, рекорда бесконечного режима, скина и достижений. */
class Progression {
    private static final String FILE = "data/progress.json";
    private PApplet app;
    private int coins = 0;
    private float endlessBest = 0;
    private int completedRuns = 0;
    private boolean endlessUnlocked = false;
    private int selectedSkin = 0;
    private boolean[] ownedSkins = {true, false, false, false};
    private boolean[] achievements = {false, false, false};

    public Progression(PApplet app) { this.app = app; load(); }
    public void load() {
        JSONObject d = app.loadJSONObject(FILE);
        if (d == null) { save(); return; }
        coins = max(0, d.getInt("coins", 0));
        endlessBest = max(0, d.getFloat("endlessBest", 0));
        completedRuns = max(0, d.getInt("completedRuns", d.getBoolean("endlessUnlocked", false) ? 1 : 0));
        endlessUnlocked = d.getBoolean("endlessUnlocked", false);
        selectedSkin = constrain(d.getInt("selectedSkin", 0), 0, 3);
        JSONArray skins = d.getJSONArray("ownedSkins");
        if (skins != null) for (int i=0; i<min(4, skins.size()); i++) ownedSkins[i] = skins.getBoolean(i);
        JSONArray ach = d.getJSONArray("achievements");
        if (ach != null) for (int i=0; i<min(3, ach.size()); i++) achievements[i] = ach.getBoolean(i);
        if (!ownedSkins[selectedSkin]) selectedSkin = 0;
    }
    public void save() {
        JSONObject d = new JSONObject();
        d.setInt("coins", coins); d.setFloat("endlessBest", endlessBest); d.setInt("completedRuns", completedRuns);
        d.setBoolean("endlessUnlocked", endlessUnlocked); d.setInt("selectedSkin", selectedSkin);
        JSONArray skins = new JSONArray(), ach = new JSONArray();
        for (boolean v: ownedSkins) skins.append(v);
        for (boolean v: achievements) ach.append(v);
        d.setJSONArray("ownedSkins", skins); d.setJSONArray("achievements", ach);
        app.saveJSONObject(d, FILE);
    }
    public int getCoins() {
        return coins;
    }
    public float getEndlessBest() {
        return endlessBest;
    }
    public int getCompletedRuns() {
        return completedRuns;
    }
    public boolean isEndlessUnlocked() {
        return endlessUnlocked;
    }
    public int getSelectedSkin() {
        return selectedSkin;
    }
    public int getSkinColor() {
        int[] colors={app.color(220,230,240),app.color(0,220,190),app.color(170,100,255),app.color(255,190,40)};
        return colors[selectedSkin];
    }
    public boolean isSkinOwned(int i) {
        return i>=0 && i<4 && ownedSkins[i];
    }
    public boolean hasAchievement(int i) {
        return i>=0 && i<3 && achievements[i];
    }
    public boolean award(int i) { if (i<0 || i>=3 || achievements[i]) return false; achievements[i]=true; save(); return true; }
    public void addCoins(int value) { coins += max(0,value); save(); }
    public boolean buyOrSelectSkin(int i) {
        if (i<0 || i>=4) return false;
        int[] prices = {0, 100, 250, 500};
        if (!ownedSkins[i]) { if (coins < prices[i]) return false; coins -= prices[i]; ownedSkins[i]=true; }
        selectedSkin=i; save(); return true;
    }
    public void completeStory(float distance, int ending) {
        completedRuns++;
        endlessUnlocked=true;
        addCoins(round(max(0, distance * 0.4f)));
        if (ending==0) award(0); else award(1);
        if (distance>=250) award(2);
        save();
    }

    /** Полностью сбрасывает сохранённый прогресс по подтверждению игрока. */
    public void resetAll() {
        coins = 0;
        endlessBest = 0;
        completedRuns = 0;
        endlessUnlocked = false;
        selectedSkin = 0;
        for (int i = 0; i < ownedSkins.length; i++) ownedSkins[i] = (i == 0);
        for (int i = 0; i < achievements.length; i++) achievements[i] = false;
        save();
    }

    public void finishEndless(float distance, int earned) {
        completedRuns++;
        endlessBest=max(endlessBest,distance);
        addCoins(earned);
        if (distance>=250) award(2);
        save();
    }
}
