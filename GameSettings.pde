/** Единственный экземпляр настроек приложения с JSON-персистентностью. */
public enum GameSettings {
    INSTANCE; // Единственный экземпляр настроек приложения.

    // Константы хранения и значений по умолчанию
    private static final String FILE_NAME = "data/settings.json";
    private static final float MIN_BRIGHTNESS = 0.4f;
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

    /** Привязывает настройки к контексту Processing; повторная привязка к другому приложению запрещена. */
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

    /** Загружает сохранённые настройки и проверяет допустимость значений. */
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

    /** Сохраняет текущие настройки в файл конфигурации. */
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

    /** Возвращает фактическую яркость экрана в диапазоне от 0.4 до 1.0. */
    public float getBrightness() {
        return brightness;
    }

    /** Возвращает положение ползунка яркости в диапазоне от нуля до единицы. */
    public float getBrightnessSliderValue() {
        return (brightness - MIN_BRIGHTNESS) / (1.0f - MIN_BRIGHTNESS);
    }

    /** Устанавливает яркость по нормализованному значению ползунка от нуля до единицы. */
    public void setBrightnessSliderValue(float value) {
        float sliderValue = clamp(value, 0.0f, 1.0f, 1.0f);
        setBrightness(MIN_BRIGHTNESS + sliderValue * (1.0f - MIN_BRIGHTNESS));
    }

    /** Возвращает текущую громкость в диапазоне от нуля до единицы. */
    public float getVolume() {
        return volume;
    }

    /** Возвращает имя выбранного пресета размера окна. */
    public String getWindowPreset() {
        return windowPreset;
    }

    /** Возвращает целевую частоту кадров. */
    public int getFrameRate() {
        return frameRate;
    }

    /** Устанавливает яркость с ограничением допустимого диапазона. */
    public void setBrightness(float value) {
        brightness = clamp(value, MIN_BRIGHTNESS, 1.0f, DEFAULT_BRIGHTNESS);
    }

    /** Устанавливает громкость с ограничением допустимого диапазона. */
    public void setVolume(float value) {
        volume = clamp(value, 0, 1, DEFAULT_VOLUME);
    }

    /** Выбирает пресет размера окна. */
    public void setWindowPreset(String value) {
        if (value == null || value.trim().isEmpty()) {
            windowPreset = DEFAULT_WINDOW_PRESET;
            return;
        }
        windowPreset = value;
    }

    /** Устанавливает целевую частоту кадров в поддерживаемом диапазоне. */
    public void setFrameRate(int value) {
        frameRate = Math.max(30, Math.min(240, value));
    }
}
