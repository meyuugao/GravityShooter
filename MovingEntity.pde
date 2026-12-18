/**
 * Базовый класс сущностей, перемещающихся с помощью вектора скорости.
 */
abstract class MovingEntity extends Entity {
    // Внутреннее состояние движения
    protected float vx; // Скорость перемещения по горизонтали, пиксели/с.
    protected float vy; // Скорость перемещения по вертикали, пиксели/с.

    public MovingEntity(PApplet app, float x, float y, float radius, int hp, float vx, float vy) {
        super(app, x, y, radius, hp);
        this.vx = vx;
        this.vy = vy;
    }
}
