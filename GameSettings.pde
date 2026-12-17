/** Единственный владелец пользовательских настроек с JSON-персистентностью. */
enum GameSettings {
    INSTANCE;

    private static final String FILE_NAME = "settings.json";
    private static final float DEFAULT_BRIGHTNESS = 1.0f;
    private static final float DEFAULT_VOLUME = 0.7f;
    private static final int DEFAULT_WINDOW_PRESET = 0;
    private static final int DEFAULT_FRAME_RATE = 60;

    private float brightness = DEFAULT_BRIGHTNESS;
    private float volume = DEFAULT_VOLUME;
    private int windowPreset = DEFAULT_WINDOW_PRESET;
    private int frameRate = DEFAULT_FRAME_RATE;
    private PApplet app;

    public void load(PApplet app) {
        this.app = app;
        JSONObject data = app.loadJSONObject(FILE_NAME);
        if (data == null) return;

        brightness = app.constrain(data.getFloat("brightness", DEFAULT_BRIGHTNESS), 0, 1);
        volume = app.constrain(data.getFloat("volume", DEFAULT_VOLUME), 0, 1);
        windowPreset = app.constrain(
            data.getInt("windowPreset", DEFAULT_WINDOW_PRESET), 0, 4
        );
        frameRate = app.constrain(data.getInt("frameRate", DEFAULT_FRAME_RATE), 30, 240);
    }

    public void save() {
        if (app == null) return;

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
        brightness = app == null ? value : app.constrain(value, 0, 1);
    }

    public void setVolume(float value) {
        volume = app == null ? value : app.constrain(value, 0, 1);
    }

    public void setWindowPreset(int value) {
        windowPreset = app == null ? value : app.constrain(value, 0, 4);
    }

    public void setFrameRate(int value) {
        frameRate = app == null ? value : app.constrain(value, 30, 240);
    }
}
