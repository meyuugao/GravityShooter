/** Подбираемый объект, позволяющий игроку изменить направление гравитации. */
class GravitySphere extends Entity {
    public static final float ROTATION_SPEED = 2.2f;
    public float spin;
    private final RunState runState;
    private final PImage sprite;

    public GravitySphere(PApplet app, float x, float y, RunState runState, PImage sprite) {
        super(app, x, y, 16, 1);
        this.runState = runState;
        this.sprite = sprite;
        spin = app.random(PApplet.TWO_PI);
    }

    public void update(float deltaTime) {
        x -= runState.getWorldSpeed() * deltaTime;
        spin += ROTATION_SPEED * deltaTime;
    }

    /** Помечает сферу использованной, чтобы мир удалил её при очистке сущностей. */
    public void use() {
        state = EntityState.DEAD;
    }

    public void render() {
        if (sprite != null) {
            noStroke();
            fill(120, 180, 255, 70);
            circle(x, y, radius * 3.2f);
            float size = radius * 2.6f;

            pushMatrix();
            translate(x, y);
            rotate(spin);
            imageMode(CENTER);
            image(sprite, 0, 0, size, size);
            popMatrix();
            return;
        }

        noStroke();
        fill(150, 120, 255);
        ellipse(x, y, radius * 2, radius * 2);

        noFill();
        stroke(190, 170, 255, 110);
        strokeWeight(3);
        ellipse(x, y, radius * 2 + 12, radius * 2 + 12);
        noStroke();
    }
}
