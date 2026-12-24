/**
 * Базовый контракт игровой сущности: положение, столкновения, здоровье и жизненный цикл.
 * Конкретные сущности определяют обновление и отрисовку.
 */
abstract class Entity implements Renderable {
    // Внешние зависимости
    protected final PApplet app; // Контекст Processing для обновления и отрисовки.

    // Неизменяемые параметры
    protected final float radius; // Радиус сущности для визуализации и столкновений, пиксели.

    // Внутреннее состояние
    protected float x; // Координата центра сущности по горизонтали, пиксели.
    protected float y; // Координата центра сущности по вертикали, пиксели.
    protected int hp; // Оставшееся здоровье сущности, единицы здоровья.
    protected EntityState state = EntityState.ALIVE; // Текущее состояние жизненного цикла.

    /** Создаёт сущность с заданным положением, радиусом и запасом здоровья. */
    public Entity(PApplet app, float x, float y, float radius, int hp) {
        this.app = app;
        this.x = x;
        this.y = y;
        this.radius = radius;
        this.hp = hp;
    }

    /** Возвращает горизонтальную координату центра сущности. */
    public final float getX() { return x; }

    /** Возвращает вертикальную координату центра сущности. */
    public final float getY() { return y; }

    /** Возвращает радиус сущности для проверок столкновений. */
    public final float getRadius() { return radius; }

    /** Обновляет состояние сущности за один шаг симуляции. */
    public abstract void update(float deltaTime);

    /** Отрисовывает текущее визуальное состояние сущности. */
    public abstract void render();

    /** Уменьшает здоровье и запускает единый переход жизненного цикла при его исчерпании. */
    public final void takeDamage(int amount) {
        if (amount <= 0 || !participatesInWorld()) return;

        hp -= amount;
        if (hp <= 0) beginDying();
    }

    /** Переводит сущность в фазу завершения жизненного цикла ровно один раз. */
    protected final void beginDying() {
        if (state != EntityState.ALIVE) return;

        state = EntityState.DYING;
        onDying();
    }

    /** Реакция сущности на начало завершения жизненного цикла. По умолчанию завершает его сразу. */
    protected void onDying() {
        finishDying();
    }

    /** Завершает фазу DYING; повторный вызов не меняет состояние. */
    protected final void finishDying() {
        if (state == EntityState.DYING) state = EntityState.DEAD;
    }

    /** Запускает обычное удаление сущности без отдельной анимации смерти. */
    public final void despawn() {
        beginDying();
    }

    /** Определяет, должна ли сущность участвовать в игровой логике. */
    public final boolean participatesInWorld() {
        return state == EntityState.ALIVE;
    }

    /** Определяет, завершён ли жизненный цикл и можно ли удалить сущность из мира. */
    public final boolean isRemovalReady() {
        return state == EntityState.DEAD;
    }
}
