/**
 * Базовый контракт игровой сущности: положение, столкновения, здоровье и жизненный цикл.
 * Конкретные сущности определяют обновление и отрисовку.
 */
abstract class Entity {
    float x;
    float y;
    float vx = 0;
    float vy = 0;
    final float radius;
    int hp;
    boolean alive = true;
    boolean isDying = false;

    Entity(float x, float y, float radius, int hp) {
        this.x = x;
        this.y = y;
        this.radius = radius;
        this.hp = hp;
    }

    abstract void update(float deltaTime);

    abstract void render();

    /** Уменьшает здоровье и переводит сущность в состояние смерти при его исчерпании. */
    void takeDamage(int amount) {
        hp -= amount;
        if (hp <= 0) alive = false;
    }

    /** Проверяет, завершён ли жизненный цикл сущности. */
    boolean isDead() {
        return !alive;
    }
}
