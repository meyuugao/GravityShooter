/** Аудиоресурсы игры и единая точка управления воспроизведением звуковых эффектов. */
class Audio {
    // Константы
    public static final float EXPLOSION_VOLUME = 0.8f; // Базовая громкость звука взрыва.
    public static final float HIT_VOLUME = 0.9f; // Базовая громкость звука попадания.
    public static final float EXPLOSION_RATE_MIN = 0.8f; // Минимальная скорость воспроизведения взрыва.
    public static final float EXPLOSION_RATE_MAX = 1.0f; // Максимальная скорость воспроизведения взрыва.
    public static final float HIT_RATE_MIN = 0.9f; // Минимальная скорость воспроизведения попадания.
    public static final float HIT_RATE_MAX = 1.0f; // Максимальная скорость воспроизведения попадания.

    // Внешние зависимости
    private final PApplet app; // Контекст Processing для случайных значений и аудиоресурсов.
    private final GameSettings settings; // Настройки приложения, содержащие общую громкость.

    // Внутренние ресурсы
    private final SoundFile footsteps; // Звуковой файл шагов игрока.
    private final SoundFile explosion; // Звуковой файл взрыва.
    private final SoundFile hit; // Звуковой файл получения урона.

    public static final float HIT_VOLUME = 0.9f;
    public static final float EXPLOSION_RATE_MIN = 0.8f;
    public static final float EXPLOSION_RATE_MAX = 1.0f;
    public static final float HIT_RATE_MIN = 0.9f;
    public static final float HIT_RATE_MAX = 1.0f;
    private final SoundFile footsteps;
    private final SoundFile explosion;
    private final SoundFile hit;
    private final PApplet app;
    private final GameSettings settings;

    public Audio(PApplet app, GameSettings settings) {
        this.app = app;
        this.settings = settings;
        footsteps = new SoundFile(app, "footsteps.MP3");
        explosion = new SoundFile(app, "explosion.wav");
        hit = new SoundFile(app, "hit.wav");
        applyVolume();
    }

    public void applyVolume() {
        footsteps.amp(settings.getVolume());
        explosion.amp(EXPLOSION_VOLUME * settings.getVolume());
        hit.amp(HIT_VOLUME * settings.getVolume());
    }

    public void playExplosion() {
        explosion.rate(app.random(EXPLOSION_RATE_MIN, EXPLOSION_RATE_MAX));
        explosion.play();
    }

    public void playHit() {
        hit.rate(app.random(HIT_RATE_MIN, HIT_RATE_MAX));
        hit.play();
    }

    public void startFootsteps() {
        footsteps.loop();
    }

    public void stopFootsteps() {
        footsteps.stop();
    }
}
