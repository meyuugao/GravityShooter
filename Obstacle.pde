/** Препятствие фиксированного размера, перемещающееся вместе с игровым миром. */
class Obstacle {
    // Внешние зависимости
    private final PApplet app; // Контекст Processing для отрисовки и анимации.
    private final RunState runState; // Состояние забега для получения скорости мира.

    // Неизменяемые геометрические параметры
    public final float y; // Координата центра стены по вертикали, пиксели.
    public final float w; // Толщина стены, пиксели.
    public final float h; // Высота стены, пиксели.

    // Внутренние ресурсы
    private final Animator animator; // Анимация электрического эффекта стены.

    // Изменяемое состояние
    public float x; // Координата центра стены по горизонтали, пиксели.

    private final PApplet app;
    public final float y; // Центр стены по Y
    public final float w; // Толщина стены
    public final float h; // Высота стены
    private final Animator animator;
    private final RunState runState;

    public float x; // Центр стены по X

    public Obstacle(PApplet app, float x, float y, float w, float h, RunState runState, PImage[] obstacleFrames) {
        this.app = app;
        this.runState = runState;
        this.x = x;
        this.y = y;
        this.w = w;
        this.h = h;
        animator = obstacleFrames == null ? null : new Animator(app, obstacleFrames, 60);
    }

    public void update(float deltaTime) {
        x -= runState.getWorldSpeed() * deltaTime; //Стена едет влево вместе с миром
        if (animator != null) {
            animator.update();   // крутим кадры
        }
    }

    public boolean overlaps(Player p) { //Наложение прямоугольника стены и прямоугольника игрока
        float px = p.getX() - Player.BODY_WIDTH / 2;
        float py = p.getY() - p.bodyHeight() / 2;

        return px < x + w / 2 && px + Player.BODY_WIDTH > x - w / 2
            && py < y + h / 2 && py + p.bodyHeight() > y - h / 2;
    }

    public boolean isOffScreen() { //Стена полностью уехала за левый край
        return x + w / 2 < 0;
    }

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
