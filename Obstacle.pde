/** Препятствие фиксированного размера, перемещающееся вместе с игровым миром. */
class Obstacle {
    // Внешние зависимости
    private final PApplet app; // Контекст Processing для отрисовки и анимации.
    private final RunState runState; // Состояние забега для получения скорости мира.

    // Неизменяемые геометрические параметры
    private final float y; // Координата центра стены по вертикали, пиксели.
    private final float w; // Толщина стены, пиксели.
    private final float h; // Высота стены, пиксели.

    // Внутренние ресурсы
    private final Animator animator; // Анимация электрического эффекта стены.

    // Изменяемое состояние
    private float x; // Координата центра стены по горизонтали, пиксели.

    /** Создаёт препятствие с заданной геометрией и необязательной анимацией. */
    public Obstacle(PApplet app, float x, float y, float w, float h, RunState runState, PImage[] obstacleFrames) {
        this.app = app;
        this.runState = runState;
        this.x = x;
        this.y = y;
        this.w = w;
        this.h = h;
        animator = obstacleFrames == null ? null : new Animator(app, obstacleFrames, 60);
    }

    /** Возвращает горизонтальную координату центра препятствия. */
    public float getX() { return x; }

    /** Возвращает вертикальную координату центра препятствия. */
    public float getY() { return y; }

    /** Возвращает ширину препятствия. */
    public float getWidth() { return w; }

    /** Возвращает высоту препятствия. */
    public float getHeight() { return h; }

    /** Перемещает препятствие вместе с игровым миром. */
    public void update(float deltaTime) {
        x -= runState.getWorldSpeed() * deltaTime; //Стена едет влево вместе с миром
        if (animator != null) {
            animator.update();   // крутим кадры
        }
    }

    /** Проверяет пересечение прямоугольников препятствия и игрока. */
    public boolean overlaps(Player p) { //Наложение прямоугольника стены и прямоугольника игрока
        float px = p.getX() - Player.BODY_WIDTH / 2;
        float py = p.getY() - p.bodyHeight() / 2;

        return px < x + w / 2 && px + Player.BODY_WIDTH > x - w / 2
            && py < y + h / 2 && py + p.bodyHeight() > y - h / 2;
    }

    /** Проверяет, полностью ли препятствие покинуло игровую область. */
    public boolean isOffScreen() { //Стена полностью уехала за левый край
        return x + w / 2 < 0;
    }

    /** Отрисовывает препятствие и его анимацию. */
    public void render() {
        if (animator != null && animator.getCurrentFrame() != null) {
            app.noStroke();
            app.fill(100, 200, 255, 60);
            app.rect(x, y, w + 8, h + 8, 6);
            app.imageMode(PConstants.CENTER);
            app.image(animator.getCurrentFrame(), x, y, w, h);
            return;
        }

        app.noStroke();
        app.fill(110, 85, 60);
        app.rect(x, y, w, h);
    }
}
