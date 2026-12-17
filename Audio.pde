/** Аудиоресурсы игры и единая точка управления воспроизведением звуковых эффектов. */
class Audio {
    public static final float EXPLOSION_VOLUME = 0.8f;
    public static final float HIT_VOLUME = 0.9f;
    public static final float EXPLOSION_RATE_MIN = 0.8f;
    public static final float EXPLOSION_RATE_MAX = 1.0f;
    public static final float HIT_RATE_MIN = 0.9f;
    public static final float HIT_RATE_MAX = 1.0f;
    public final SoundFile footsteps;
    public final SoundFile explosion;
    public final SoundFile hit;

    public Audio(PApplet app) {
        footsteps = new SoundFile(app, "footsteps.MP3");
        explosion = new SoundFile(app, "explosion.wav");
        hit = new SoundFile(app, "explosion.wav");
        explosion.amp(EXPLOSION_VOLUME);
        hit.amp(HIT_VOLUME);
    }

    public void playExplosion() {
        explosion.rate(random(EXPLOSION_RATE_MIN, EXPLOSION_RATE_MAX));
        explosion.play();
    }

    public void playHit() {
        hit.rate(random(HIT_RATE_MIN, HIT_RATE_MAX));
        hit.play();
    }

    public void startFootsteps() {
        footsteps.loop();
    }

    public void stopFootsteps() {
        footsteps.stop();
    }
}
