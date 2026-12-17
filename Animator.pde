class Animator {
    final PImage[] frames;
    final int frameDelay;
    final boolean loop;

    int frameIndex = 0;
    int animationTimer = 0;
    boolean isPlaying = true;

    Animator(PImage[] frames, int frameDelay) {
        this(frames, frameDelay, true);
    }

    Animator(PImage[] frames, int frameDelay, boolean loop) {
        this.frames = frames;
        this.frameDelay = frameDelay;
        this.loop = loop;
        this.animationTimer = millis();
    }

    /**
     * Advances at most one frame when its delay has elapsed.
     * The timer is reset to the current time, so a slow frame does not trigger
     * a burst of animation-frame advances on the next update.
     */
    void update() {
        if (!isPlaying || frames == null || frames.length == 0) return;
        if (!loop && frameIndex == frames.length - 1) return;

        if (millis() - animationTimer >= frameDelay) {
            if (loop) {
                frameIndex = (frameIndex + 1) % frames.length;
            } else {
                frameIndex = min(frameIndex + 1, frames.length - 1);
            }
            animationTimer = millis();
        }
    }

    PImage getCurrentFrame() {
        if (frames == null || frames.length == 0) return null;
        return frames[frameIndex];
    }

    void reset() {
        frameIndex = 0;
        animationTimer = millis();
    }

    boolean isFinished() {
        if (frames == null || frames.length == 0) return true;
        return !loop && frameIndex == frames.length - 1;
    }
}
