class Animator {
    final PImage[] frames;
    final int frameDelay;
    final boolean loop;

    int frameIndex = 0;
    int animationTimer = 0;

    Animator(PImage[] frames, int frameDelay) {
        this(frames, frameDelay, true);
    }

    /**
     * Создаёт анимацию из непустого массива кадров.
     * @param frames кадры анимации; массив не должен быть null или пустым
     * @param frameDelay задержка между кадрами в миллисекундах
     * @param loop true для циклического воспроизведения
     */
    Animator(PImage[] frames, int frameDelay, boolean loop) {
        this.frames = frames;
        this.frameDelay = frameDelay;
        this.loop = loop;
        this.animationTimer = millis();
    }

    /**
     * Переключает не более одного кадра за вызов.
     * Отсчёт следующей задержки начинается с момента переключения, поэтому
     * просадка FPS не вызывает ускоренного проигрывания пропущенных кадров.
     */
    void update() {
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
        return frames[frameIndex];
    }

    void reset() {
        frameIndex = 0;
        animationTimer = millis();
    }

    boolean isFinished() {
        return !loop && frameIndex == frames.length - 1;
    }
}
