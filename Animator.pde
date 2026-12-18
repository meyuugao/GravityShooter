class Animator {
    // Константы
    private static final int INITIAL_TIMER = -1; // Значение таймера до первого обновления, мс.

    // Внешние зависимости
    private final PApplet app; // Контекст Processing для времени и вспомогательных операций.
    private final PImage[] frames; // Кадры анимации в исходном порядке.

    // Неизменяемые параметры
    private final int frameDelay; // Интервал переключения кадров, мс.
    private final boolean loop; // Нужно ли начинать анимацию заново после последнего кадра.

    // Внутреннее состояние
    private int frameIndex = 0; // Индекс текущего кадра.
    private int animationTimer = INITIAL_TIMER; // Время последнего переключения кадра, мс.

    private final PImage[] frames;
    private final int frameDelay;
    private final boolean loop;

    /** Индекс кадра, который сейчас должен отображаться. */
    private int frameIndex = 0;
    /** Значение millis() в момент последнего переключения кадра. */
    private int animationTimer = -1;

    public Animator(PApplet app, PImage[] frames, int frameDelay) {
        this(app, frames, frameDelay, true);
    }

    /**
     * Создаёт анимацию из непустого массива кадров.
     * @param frames кадры анимации; массив не должен быть null или пустым
     * @param frameDelay задержка между кадрами в миллисекундах
     * @param loop true для циклического воспроизведения
     */
    public Animator(PApplet app, PImage[] frames, int frameDelay, boolean loop) {
        if (app == null) throw new IllegalArgumentException("PApplet must not be null");
        this.app = app;
        if (frames == null || frames.length == 0) {
            throw new IllegalArgumentException("Animation frames must not be empty");
        }
        if (frameDelay <= 0) {
            throw new IllegalArgumentException("Frame delay must be positive");
        }
        this.frames = frames.clone();
        this.frameDelay = frameDelay;
        this.loop = loop;
    }

    /**
     * Переключает не более одного кадра за вызов.
     * Отсчёт следующей задержки начинается с момента переключения, поэтому
     * просадка FPS не вызывает ускоренного проигрывания пропущенных кадров.
     */
    public void update() {
        if (animationTimer == -1) {
            animationTimer = app.millis();
            return;
        }

        if (!loop && frameIndex == frames.length - 1) return;

        if (app.millis() - animationTimer >= frameDelay) {
            if (loop) {
                frameIndex = (frameIndex + 1) % frames.length;
            } else {
                frameIndex = app.min(frameIndex + 1, frames.length - 1);
            }
            animationTimer = app.millis();
        }
    }

    public int getFrameCount() { return frames.length; }
    public int getFrameIndex() { return frameIndex; }

    public PImage getCurrentFrame() {
        return frames[frameIndex];
    }

    public void reset() {
        frameIndex = 0;
        animationTimer = -1;
    }

    public boolean isFinished() {
        return !loop && frameIndex == frames.length - 1;
    }
}
