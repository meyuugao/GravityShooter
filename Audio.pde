class Audio {
    final SoundFile footsteps;
    final SoundFile explosion;
    final SoundFile hit;

    Audio(PApplet app) {
        footsteps = new SoundFile(app, "footsteps.MP3");
        explosion = new SoundFile(app, "explosion.wav");
        hit = new SoundFile(app, "explosion.wav");
        if (explosion != null) explosion.amp(0.8);
        if (hit != null) hit.amp(0.9);
    }

    void playExplosion() {
        if (explosion != null) {
            explosion.rate(random(0.8, 1));
            explosion.play();
        }
    }

    void playHit() {
        if (hit == null) return;

        hit.rate(random(0.9, 1.00));
        hit.play();
    }

    void startFootsteps() {
        if (footsteps == null) return;

        footsteps.loop();
    }

    void stopFootsteps() {
        if (footsteps == null) return;

        footsteps.stop();
    }
}
