/**
 * Базовый класс сущностей, перемещающихся с помощью вектора скорости.
 */
abstract class MovingEntity extends Entity {
    protected float vx;
    protected float vy;

    public MovingEntity(PApplet app, float x, float y, float radius, int hp, float vx, float vy) {
        super(app, x, y, radius, hp);
        this.vx = vx;
        this.vy = vy;
    }
}
