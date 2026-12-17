/**
 * Базовый контракт игровой сущности: положение, столкновения, здоровье и жизненный цикл.
 * Конкретные сущности определяют обновление и отрисовку.
 */
abstract class Entity {
    protected final PApplet app;
    public final float radius;

    public float x;
    public float y;
    public float vx = 0;
    public float vy = 0;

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
