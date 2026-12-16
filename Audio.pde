class Audio {
    SoundFile footsteps;
    SoundFile explosion;
    SoundFile hit;

    Audio(PApplet app) {
        footsteps = new SoundFile(app, "footsteps.MP3");
        explosion = new SoundFile(app, "explosion.wav");
        hit = new SoundFile(app, "explosion.wav"); //Удар по игроку — тот же файл, вариация высоты в playHit()
        if (explosion != null) explosion.amp(0.8);
        if (hit != null) hit.amp(0.9);
    }

    void playExplosion() {
        if (explosion != null) {
            explosion.rate(random(0.9, 1.1));
            explosion.play();
        }
    }

    void playHit() {
        if (hit == null) return;

        hit.rate(random(0.95, 1.05));  // лёгкая вариативность высоты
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

Audio audio;
