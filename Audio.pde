class Audio {
    final float EXPLOSION_VOLUME = 0.8f;
    final float HIT_VOLUME = 0.9f;
    final float EXPLOSION_RATE_MIN = 0.8f;
    final float EXPLOSION_RATE_MAX = 1.0f;
    final float HIT_RATE_MIN = 0.9f;
    final float HIT_RATE_MAX = 1.0f;
    final SoundFile footsteps;
    final SoundFile explosion;
    final SoundFile hit;

    Audio(PApplet app) {
        footsteps = new SoundFile(app, "footsteps.MP3");
        explosion = new SoundFile(app, "explosion.wav");
        hit = new SoundFile(app, "explosion.wav");
        explosion.amp(EXPLOSION_VOLUME);
        hit.amp(HIT_VOLUME);
    }

    void playExplosion() {
        explosion.rate(random(EXPLOSION_RATE_MIN, EXPLOSION_RATE_MAX));
        explosion.play();
    }

    void playHit() {
        hit.rate(random(HIT_RATE_MIN, HIT_RATE_MAX));
        hit.play();
    }

    void startFootsteps() {
        footsteps.loop();
    }

    void stopFootsteps() {
        footsteps.stop();
    }
}
