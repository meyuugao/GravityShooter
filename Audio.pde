/** Аудиоресурсы игры и единая точка управления воспроизведением звуковых эффектов. */
class Audio {
    public static final float EXPLOSION_VOLUME = 0.8f;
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
        applyVolume();
        explosion.play();
    }

    public void playHit() {
        hit.rate(app.random(HIT_RATE_MIN, HIT_RATE_MAX));
        applyVolume();
        hit.play();
    }

    public void startFootsteps() {
        applyVolume();
        footsteps.loop();
    }

    public void stopFootsteps() {
        footsteps.stop();
    }
}
