/**
 * Базовый контракт игровой сущности: положение, столкновения, здоровье и жизненный цикл.
 * Конкретные сущности определяют обновление и отрисовку.
 */
abstract class Entity {
    public final float radius;

    public float x;
    public float y;
    public float vx = 0;
    public float vy = 0;

    public int hp;
    /** Становится false после исчерпания здоровья; сущность может ещё завершать анимацию смерти. */
    public boolean alive = true;
    /** Промежуточная фаза смерти, используемая сущностями с отдельной анимацией гибели. */
    public boolean isDying = false;

    public Entity(float x, float y, float radius, int hp) {
        this.x = x;
        this.y = y;
        this.radius = radius;
        this.hp = hp;
    }

    public abstract void update(float deltaTime);

    public abstract void render();

    /** Уменьшает здоровье и переводит сущность в состояние смерти при его исчерпании. */
    public void takeDamage(int amount) {
        hp -= amount;
        if (hp <= 0) alive = false;
    }

    /** Проверяет, завершён ли жизненный цикл сущности. */
    public boolean isDead() {
        return !alive;
    }
}
