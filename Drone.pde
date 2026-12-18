/** Противник, который перемещается относительно игрока, удерживает высоту и периодически стреляет. */
class Drone extends MovingEntity {
    public static final float MIN_DRIFT_SPEED = 160; //Минимальная скорость подлёта справа
    public static final float MAX_DRIFT_SPEED = 280; //Максимальная скорость подлёта справа
    public static final float WOBBLE_MAX = 100; //Размах рысканья влево-вправо в зоне кружения
    public static final float MIN_ANCHOR_RADIUS = 100; //Минимальный горизонтальный радиус кружения над игроком
    public static final float MAX_ANCHOR_RADIUS = 180; //Максимальный горизонтальный радиус кружения над игроком
    public static final float SCREEN_LEFT_LIMIT = 80; //Ближайшая к левому краю позиция дрона
    public static final float HOVER_FOLLOW_SPEED = 3.0f; //Скорость слежения дрона за высотой игрока
    public static final float FIRE_MIN_INTERVAL = 2.2; //Минимальная пауза между выстрелами дрона, сек
    public static final float FIRE_MAX_INTERVAL = 3.6; //Максимальная пауза между выстрелами дрона, сек
    public static final float ENEMY_BULLET_BASE_SPEED = 320.0f;

    private final float driftSpeed; // Скорость подлёта вместе с миром
    private final float anchorRadius; // Персональный горизонтальный радиус кружения
    private final float hoverGap; // На сколько дрон держится выше игрока относительно гравитации
    private final Animator deathAnimator;
    private final Player player;
    private final RunState runState;
    private final BulletSink bulletSink;

    private Animator animator;

    private float baseY; // Средняя высота, вокруг неё покачивание
    private float bobAmplitude; // Амплитуда покачивания по вертикали
    private float bobSpeed; // Скорость фазы покачивания
    private float bobPhase; // Текущая фаза покачивания
    private float turnTimer; // Таймер до перегенерации параметров движения
    private float fireTimer; // Таймер до следующего выстрела

    public Drone(PApplet app, float x, float y, Player player, RunState runState, BulletSink bulletSink, PImage[] droneFrames, PImage[] droneDeathFrames) {
        super(app, x, y, 12, 1, 0, 0);
        this.player = player;
        this.runState = runState;
        this.bulletSink = bulletSink;

        driftSpeed = app.random(MIN_DRIFT_SPEED, MAX_DRIFT_SPEED);
        anchorRadius = app.random(MIN_ANCHOR_RADIUS, MAX_ANCHOR_RADIUS);
        hoverGap = app.random(40, 90); //Дистанция зависания над игроком

        baseY = y;
        bobPhase = app.random(PApplet.TWO_PI);
        fireTimer = app.random(FIRE_MIN_INTERVAL, FIRE_MAX_INTERVAL);

        randomizeMovement();

        turnTimer = app.random(0.8, 2.5);
        if (droneFrames != null) {
            animator = new Animator(app, droneFrames, 100);
        }
        deathAnimator = droneDeathFrames == null ? null : new Animator(app, droneDeathFrames, 80, false);
    }
    @Override
    public void takeDamage(int amount) {
        if (state != EntityState.ALIVE) return;

        super.takeDamage(amount);
        if (state == EntityState.DEAD) {
            state = EntityState.DYING;
            if (deathAnimator != null) {
                animator = deathAnimator;
                animator.reset();
            }
        }
    }

    @Override
    public boolean isDead() {
        return state == EntityState.DEAD
            || (state == EntityState.DYING && (deathAnimator == null || deathAnimator.isFinished()));
    }

    private void randomizeMovement() { //Разовая перегенерация параметров движения
        vx = app.random(-WOBBLE_MAX, WOBBLE_MAX);
        bobAmplitude = app.random(10, 24);
        bobSpeed = app.random(2.5, 6.0);
    }

    public void update(float deltaTime) {
        if (animator != null) {
            animator.update();
        }
        if (state == EntityState.DYING) {
            y += 150 * deltaTime;
            return;
        }

        turnTimer -= deltaTime;
        if (turnTimer <= 0) { //Периодически освежаем характер движения
            randomizeMovement();
            turnTimer = app.random(0.8, 2.5);
        }

        float leftBound = app.max(player.getX() - anchorRadius, SCREEN_LEFT_LIMIT);
        float rightBound = player.getX() + anchorRadius;

        if (x > rightBound) {
            x -= driftSpeed * deltaTime;
        } else {
            x += vx * deltaTime;
            if (x < leftBound) { x = leftBound; vx = app.abs(vx); }
            if (x > rightBound) { x = rightBound; vx = -app.abs(vx); }
        }

        bobPhase += bobSpeed * deltaTime; //Покачивание вверх-вниз по фазе
        y = baseY + app.sin(bobPhase) * bobAmplitude;

        fireTimer -= deltaTime;
        if (fireTimer <= 0) { //Дрон стреляет в игрока
            fireTimer = app.random(FIRE_MIN_INTERVAL, FIRE_MAX_INTERVAL) / runState.getDifficulty(); //Частота выстрелов растёт со сложностью

            fireAtPlayer();
        }

        float targetY = player.getY() - gravityDirectionSide() * hoverGap; //Цель по вертикали: над или под игроком относительно гравитации
        baseY += (targetY - baseY) * app.min(HOVER_FOLLOW_SPEED * deltaTime, 1.0f); //Плавно тянем высоту дрона к игроку

        baseY = app.constrain(baseY, World.CEILING_Y + 30, World.FLOOR_Y - 30); //Дрон не прижимается к линиям пола и потолка
    }

    private float gravityDirectionSide() { //Знак стороны зависания: при обычной гравитации дрон сверху, при перевёрнутой снизу
        return player.getGravityDirection() == Direction.DOWN ? 1 : -1;
    }

    private void fireAtPlayer() { //Выстрел по игроку: скорость растёт со сложностью
        float dx = player.getX() - x;
        float dy = player.getY() - y;
        float len = app.max(app.dist(x, y, player.getX(), player.getY()), 1.0f); //Защита от нулевой дистанции

        float speed = ENEMY_BULLET_BASE_SPEED * runState.getDifficulty(); //Скорость пули врага растёт со сложностью
        bulletSink.addBullet(new Bullet(app, x, y, dx / len * speed, dy / len * speed, BulletOwner.ENEMY));
    }

    public void render() {
        app.noStroke();

        if (animator != null && animator.getCurrentFrame() != null) {
            app.pushMatrix();
            app.translate(x, y);
            app.imageMode(PConstants.CENTER);

            // Если дрон сейчас умирает, включаем эффект растворения
            if (state == EntityState.DYING) {
                float progress = 0;
                // Вычисляем прогресс от 0.0 (начало) до 1.0 (конец)
                if (deathAnimator != null && deathAnimator.getFrameCount() > 1) {
                    progress = (float) deathAnimator.getFrameIndex() / (deathAnimator.getFrameCount() - 1);
                } else {
                    progress = 1.0; // Если кадр всего один, сразу исчезает
                }

                // Переводим прогресс в альфа-канал: 255 -> 0
                float alpha = 255 * (1.0 - progress);

                // Накладываем прозрачность (Белый цвет, заданная альфа)
                app.tint(255, alpha);
            }

            app.image(animator.getCurrentFrame(), 0, 0, radius * 4, radius * 4);

            // ВАЖНО: Сбрасываем прозрачность, чтобы следующие объекты рисовались нормально
            app.noTint();

            app.popMatrix();
        } else {
            // Запасной вариант, если спрайт не загрузился
            app.fill(255, 90, 90);
            app.ellipse(x, y, radius * 2, radius * 2);
        }
    }
}
