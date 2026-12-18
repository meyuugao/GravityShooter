/**
 * Базовый контракт игровой сущности: положение, столкновения, здоровье и жизненный цикл.
 * Конкретные сущности определяют обновление и отрисовку.
 */
abstract class Entity {
    // Внешние зависимости
    protected final PApplet app; // Контекст Processing для обновления и отрисовки.

    // Неизменяемые параметры
    public final float radius; // Радиус сущности для визуализации и столкновений, пиксели.

    // Внутреннее состояние
    public float x; // Координата центра сущности по горизонтали, пиксели.
    public float y; // Координата центра сущности по вертикали, пиксели.
    public int hp; // Оставшееся здоровье сущности, единицы здоровья.
    public EntityState state = EntityState.ALIVE; // Текущее состояние жизненного цикла.

    public final float radius;

    public float x;
    public float y;

    public int hp;
    /** Текущее состояние жизненного цикла сущности. */
    public EntityState state = EntityState.ALIVE;

    public Entity(PApplet app, float x, float y, float radius, int hp) {
        this.app = app;
        this.x = x;
        this.y = y;
        this.radius = radius;
        this.hp = hp;
    }

    public abstract void update(float deltaTime);

    public abstract void render();

    /** Уменьшает здоровье и переводит сущность в состояние смерти при его исчерпании. */
    public void takeDamage(int amount) {
        if (amount <= 0 || state != EntityState.ALIVE) return;
        hp -= amount;
        if (hp <= 0) state = EntityState.DEAD;
    }

    /** Проверяет, завершён ли жизненный цикл сущности. */
    public boolean isDead() {
        return state == EntityState.DEAD;
    }
}
