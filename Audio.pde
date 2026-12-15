class Audio {
    SoundFile footsteps;
    SoundFile explosion;

    Audio(PApplet app) {
        footsteps = new SoundFile(app, "footsteps.MP3");
        explosion = new SoundFile(app, "explosion.wav");
        if (explosion != null) explosion.amp(0.8);
    }

    void playExplosion() {
        if (explosion != null) {
            explosion.rate(random(0.9, 1.1));
            explosion.play();
        }
    }
}

Audio audio;
