class Audio {
    final SoundFile footsteps;
    final SoundFile explosion;
    final SoundFile hit;

    Audio(PApplet app) {
        footsteps = new SoundFile(app, "footsteps.MP3");
        explosion = new SoundFile(app, "explosion.wav");
        hit = new SoundFile(app, "explosion.wav");
        explosion.amp(0.8);
        hit.amp(0.9);
    }

    void playExplosion() {
        {
            explosion.rate(random(0.8, 1));
            explosion.play();
        }
    }

    void playHit() {
        hit.rate(random(0.9, 1.00));
        hit.play();
    }

    void startFootsteps() {
        footsteps.loop();
    }

    void stopFootsteps() {
        if (footsteps == null) return;

        footsteps.stop();
    }
}
