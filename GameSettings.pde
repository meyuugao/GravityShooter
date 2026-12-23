/** Единственный экземпляр настроек приложения с JSON-персистентностью. */
public enum GameSettings {
    INSTANCE; // Единственный экземпляр настроек приложения.

    // Константы хранения и значений по умолчанию
    private static final String FILE_NAME = "data/settings.json";
    private static final float DEFAULT_BRIGHTNESS = 1.0f;
    private static final float DEFAULT_VOLUME = 0.7f;
    public enum WindowPreset {
        HD_1280_720("1280×720"),
        FULL_HD_1920_1080("1920×1080"),
        WXGA_1366_768("1366×768"),
        HD_PLUS_1600_900("1600×900"),
        QHD_2560_1440("2560×1440");

        public final String label;

        WindowPreset(String label) { this.label = label; }

        public static WindowPreset fromLabel(String label) {
            for (WindowPreset preset : values()) {
                if (preset.label.equals(label)) return preset;
            }
            return HD_1280_720;
        }
    }

    private static final WindowPreset DEFAULT_WINDOW_PRESET = WindowPreset.HD_1280_720;
    private static final int DEFAULT_FRAME_RATE = 60;

    // Внешние зависимости
    private PApplet app;

    // Внутреннее изменяемое состояние настроек
    private float brightness = DEFAULT_BRIGHTNESS;
    private float volume = DEFAULT_VOLUME;
    private WindowPreset windowPreset = DEFAULT_WINDOW_PRESET;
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
        setWindowPreset(WindowPreset.fromLabel(savedPreset instanceof String ? (String) savedPreset : DEFAULT_WINDOW_PRESET.label));
        setFrameRate(data.getInt("frameRate", DEFAULT_FRAME_RATE));
    }

    public void save() {
        ensureInitialized();
        JSONObject data = new JSONObject();
        data.setFloat("brightness", brightness);
        data.setFloat("volume", volume);
        data.setString("windowPreset", windowPreset.label);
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

    public WindowPreset getWindowPreset() {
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

    public void setWindowPreset(WindowPreset value) {
        windowPreset = value == null ? DEFAULT_WINDOW_PRESET : value;
    }

    public void setFrameRate(int value) {
        frameRate = Math.max(30, Math.min(240, value));
    }
}
