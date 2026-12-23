/** Единственный экземпляр настроек приложения с JSON-персистентностью. */
public enum GameSettings {
    INSTANCE; // Единственный экземпляр настроек приложения.

    // Константы хранения и значений по умолчанию
    private static final String FILE_NAME = "data/settings.json";
    private static final float DEFAULT_BRIGHTNESS = 1.0f;
    private static final float DEFAULT_VOLUME = 0.7f;
    private static final String DEFAULT_WINDOW_PRESET = "1280×720";
    private static final int DEFAULT_FRAME_RATE = 60;

    // Внешние зависимости
    private PApplet app;

    // Внутреннее изменяемое состояние настроек
    private float brightness = DEFAULT_BRIGHTNESS;
    private float volume = DEFAULT_VOLUME;
    private String windowPreset = DEFAULT_WINDOW_PRESET;
    private int frameRate = DEFAULT_FRAME_RATE;

    public void initialize(PApplet app) {
        if (app == null) {
            throw new IllegalArgumentException("PApplet must not be null");
        }

        if (this.app != null) {
            throw new IllegalStateException("GameSettings has already been initialized");
        }

        // Инициализация разрешена только один раз за жизненный цикл приложения.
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
        Object savedPreset = data.get("windowPreset");
        setWindowPreset(savedPreset instanceof String ? (String) savedPreset : DEFAULT_WINDOW_PRESET);
        setFrameRate(data.getInt("frameRate", DEFAULT_FRAME_RATE));
    }

    public void save() {
        ensureInitialized();
        JSONObject data = new JSONObject();
        data.setFloat("brightness", brightness);
        data.setFloat("volume", volume);
        data.setString("windowPreset", windowPreset);
        data.setInt("frameRate", frameRate);
        app.saveJSONObject(data, FILE_NAME);
    }

    private void ensureInitialized() {
        if (app == null) {
            throw new IllegalStateException("GameSettings must be initialized first");
        }
    }

    private float clamp(float value, float min, float max, float fallback) {
        if (Float.isNaN(value) || Float.isInfinite(value)) {
            return fallback;
        }
        return Math.max(min, Math.min(max, value));
    }

    public float getBrightness() {
        return brightness;
    }

    public float getVolume() {
        return volume;
    }

    public String getWindowPreset() {
        return windowPreset;
    }

    public int getFrameRate() {
        return frameRate;
    }

    public void setBrightness(float value) {
        brightness = clamp(value, 0, 1, DEFAULT_BRIGHTNESS);
    }

    public void setVolume(float value) {
        volume = clamp(value, 0, 1, DEFAULT_VOLUME);
    }

    public void setWindowPreset(String value) {
        if (value == null || value.trim().isEmpty()) {
            windowPreset = DEFAULT_WINDOW_PRESET;
            return;
        }
        windowPreset = value;
    }

    public void setFrameRate(int value) {
        frameRate = Math.max(30, Math.min(240, value));
    }
}
