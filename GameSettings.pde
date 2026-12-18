/** Единственный экземпляр настроек приложения с JSON-персистентностью. */
public enum GameSettings {
    INSTANCE; // Единственный экземпляр настроек приложения.

    // Константы хранения и значений по умолчанию
    private static final String FILE_NAME = "data/settings.json"; // Путь к файлу сохранения настроек.
    private static final float DEFAULT_BRIGHTNESS = 1.0f; // Яркость при отсутствии сохранённого значения.
    private static final float DEFAULT_VOLUME = 0.7f; // Громкость при отсутствии сохранённого значения.
    private static final int DEFAULT_WINDOW_PRESET = 0; // Индекс разрешения окна по умолчанию.
    private static final int DEFAULT_FRAME_RATE = 60; // Частота кадров по умолчанию, кадры/с.

    // Внешняя зависимость
    private PApplet app; // Контекст Processing для чтения и записи JSON-файла.

    // Внутреннее изменяемое состояние настроек
    private float brightness = DEFAULT_BRIGHTNESS; // Текущий уровень яркости в диапазоне 0–1.
    private float volume = DEFAULT_VOLUME; // Текущий уровень громкости в диапазоне 0–1.
    private int windowPreset = DEFAULT_WINDOW_PRESET; // Индекс выбранного разрешения окна.
    private int frameRate = DEFAULT_FRAME_RATE; // Целевая частота кадров, кадры/с.


    public void initialize(PApplet app) {
        if (app == null) throw new IllegalArgumentException("PApplet must not be null");
        if (this.app != null && this.app != app) {
            throw new IllegalStateException("GameSettings is already initialized");
        }
        this.app = app;
    }

    public void load() {
        ensureInitialized();
        JSONObject data = app.loadJSONObject(FILE_NAME);
        if (data == null) {
            save();
            return;
        }

        setBrightness(data.getFloat("brightness", DEFAULT_BRIGHTNESS));
        setVolume(data.getFloat("volume", DEFAULT_VOLUME));
        setWindowPreset(data.getInt("windowPreset", DEFAULT_WINDOW_PRESET));
        setFrameRate(data.getInt("frameRate", DEFAULT_FRAME_RATE));
    }

    public void save() {
        ensureInitialized();
        JSONObject data = new JSONObject();
        data.setFloat("brightness", brightness);
        data.setFloat("volume", volume);
        data.setInt("windowPreset", windowPreset);
        data.setInt("frameRate", frameRate);
        app.saveJSONObject(data, FILE_NAME);
    }

    private void ensureInitialized() {
        if (app == null) throw new IllegalStateException("GameSettings must be initialized first");
    }

    private float clamp(float value, float min, float max, float fallback) {
        if (Float.isNaN(value) || Float.isInfinite(value)) return fallback;
        return Math.max(min, Math.min(max, value));
    }

    public float getBrightness() { return brightness; }
    public float getVolume() { return volume; }
    public int getWindowPreset() { return windowPreset; }
    public int getFrameRate() { return frameRate; }

    public void setBrightness(float value) {
        brightness = clamp(value, 0, 1, DEFAULT_BRIGHTNESS);
    }

    public void setVolume(float value) {
        volume = clamp(value, 0, 1, DEFAULT_VOLUME);
    }

    public void setWindowPreset(int value) {
        windowPreset = Math.max(0, Math.min(4, value));
    }

    public void setFrameRate(int value) {
        frameRate = Math.max(30, Math.min(240, value));
    }
}
