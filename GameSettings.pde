/** Единственный экземпляр настроек приложения с JSON-персистентностью. */
class GameSettings {
    private static final String FILE_NAME = "settings.json";
    private static final float DEFAULT_BRIGHTNESS = 1.0f;
    private static final float DEFAULT_VOLUME = 0.7f;
    private static final int DEFAULT_WINDOW_PRESET = 0;
    private static final int DEFAULT_FRAME_RATE = 60;

    private final PApplet app;
    private float brightness = DEFAULT_BRIGHTNESS;
    private float volume = DEFAULT_VOLUME;
    private int windowPreset = DEFAULT_WINDOW_PRESET;
    private int frameRate = DEFAULT_FRAME_RATE;

    public GameSettings(PApplet app) {
        if (app == null) throw new IllegalArgumentException("PApplet must not be null");
        this.app = app;
    }

    public void load() {
        JSONObject data = app.loadJSONObject(FILE_NAME);
        if (data == null) return;

        setBrightness(data.getFloat("brightness", DEFAULT_BRIGHTNESS));
        setVolume(data.getFloat("volume", DEFAULT_VOLUME));
        setWindowPreset(data.getInt("windowPreset", DEFAULT_WINDOW_PRESET));
        setFrameRate(data.getInt("frameRate", DEFAULT_FRAME_RATE));
    }

    public void save() {
        JSONObject data = new JSONObject();
        data.setFloat("brightness", brightness);
        data.setFloat("volume", volume);
        data.setInt("windowPreset", windowPreset);
        data.setInt("frameRate", frameRate);
        app.saveJSONObject(data, FILE_NAME);
    }

    public float getBrightness() { return brightness; }
    public float getVolume() { return volume; }
    public int getWindowPreset() { return windowPreset; }
    public int getFrameRate() { return frameRate; }

    public void setBrightness(float value) {
        brightness = constrain(value, 0, 1);
    }

    public void setVolume(float value) {
        volume = constrain(value, 0, 1);
    }

    public void setWindowPreset(int value) {
        windowPreset = constrain(value, 0, 4);
    }

    public void setFrameRate(int value) {
        frameRate = constrain(value, 30, 240);
    }
}
