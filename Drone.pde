/** Противник, который перемещается относительно игрока, удерживает высоту и периодически стреляет. */
class Drone extends Entity {
    public static final float MIN_DRIFT_SPEED = 160; //Минимальная скорость подлёта справа
    public static final float MAX_DRIFT_SPEED = 280; //Максимальная скорость подлёта справа
    public static final float WOBBLE_MAX = 100; //Размах рысканья влево-вправо в зоне кружения
    public static final float MIN_ANCHOR_RADIUS = 100; //Минимальный горизонтальный радиус кружения над игроком
    public static final float MAX_ANCHOR_RADIUS = 180; //Максимальный горизонтальный радиус кружения над игроком
    public static final float SCREEN_LEFT_LIMIT = 80; //Ближайшая к левому краю позиция дрона
    public static final float HOVER_FOLLOW_SPEED = 3.0f; //Скорость слежения дрона за высотой игрока
    public static final float FIRE_MIN_INTERVAL = 2.2; //Минимальная пауза между выстрелами дрона, сек
    public static final float FIRE_MAX_INTERVAL = 3.6; //Максимальная пауза между выстрелами дрона, сек

    public final float driftSpeed; // Скорость подлёта вместе с миром
    public final float anchorRadius; // Персональный горизонтальный радиус кружения
    public final float hoverGap; // На сколько дрон держится выше игрока относительно гравитации
    public final Animator deathAnimator;
    private final Player player;
    private final RunState runState;
    private final World world;

    public Animator animator;

    public float baseY; // Средняя высота, вокруг неё покачивание
    public float bobAmplitude; // Амплитуда покачивания по вертикали
    public float bobSpeed; // Скорость фазы покачивания
    public float bobPhase; // Текущая фаза покачивания
    public float turnTimer; // Таймер до перегенерации параметров движения
    public float fireTimer; // Таймер до следующего выстрела

    public Drone(PApplet app, float x, float y, Player player, RunState runState, World world, PImage[] droneFrames, PImage[] droneDeathFrames) {
        super(app, x, y, 12, 1);
        this.player = player;
        this.runState = runState;
        this.world = world;

        driftSpeed = random(MIN_DRIFT_SPEED, MAX_DRIFT_SPEED);
        anchorRadius = random(MIN_ANCHOR_RADIUS, MAX_ANCHOR_RADIUS);
        hoverGap = random(40, 90); //Дистанция зависания над игроком

        baseY = y;
        bobPhase = random(TWO_PI);
        fireTimer = random(FIRE_MIN_INTERVAL, FIRE_MAX_INTERVAL);

        randomizeMovement();

        turnTimer = random(0.8, 2.5);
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

    public void randomizeMovement() { //Разовая перегенерация параметров движения
        vx = random(-WOBBLE_MAX, WOBBLE_MAX);
        bobAmplitude = random(10, 24);
        bobSpeed = random(2.5, 6.0);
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
            turnTimer = random(0.8, 2.5);
        }

        float leftBound = max(player.getX() - anchorRadius, SCREEN_LEFT_LIMIT);
        float rightBound = player.getX() + anchorRadius;

        if (x > rightBound) {
            x -= driftSpeed * deltaTime;
        } else {
            x += vx * deltaTime;
            if (x < leftBound) { x = leftBound; vx = abs(vx); }
            if (x > rightBound) { x = rightBound; vx = -abs(vx); }
        }

        bobPhase += bobSpeed * deltaTime; //Покачивание вверх-вниз по фазе
        y = baseY + sin(bobPhase) * bobAmplitude;

        fireTimer -= deltaTime;
        if (fireTimer <= 0) { //Дрон стреляет в игрока
            fireTimer = random(FIRE_MIN_INTERVAL, FIRE_MAX_INTERVAL) / runState.getDifficulty(); //Частота выстрелов растёт со сложностью

            fireAtPlayer();
        }

        float targetY = player.getY() - gravityDirectionSide() * hoverGap; //Цель по вертикали: над или под игроком относительно гравитации
        baseY += (targetY - baseY) * min(HOVER_FOLLOW_SPEED * deltaTime, 1.0f); //Плавно тянем высоту дрона к игроку

        baseY = constrain(baseY, CEILING_Y + 30, FLOOR_Y - 30); //Дрон не прижимается к линиям пола и потолка
    }

    public float gravityDirectionSide() { //Знак стороны зависания: при обычной гравитации дрон сверху, при перевёрнутой снизу
        return player.getGravityDirection() == Direction.DOWN ? 1 : -1;
    }

    public void fireAtPlayer() { //Выстрел по игроку: скорость растёт со сложностью
        float dx = player.getX() - x;
        float dy = player.getY() - y;
        float len = max(dist(x, y, player.getX(), player.getY()), 1.0f); //Защита от нулевой дистанции

        float speed = World.ENEMY_BULLET_BASE_SPEED * runState.getDifficulty(); //Скорость пули врага растёт со сложностью
        world.addBullet(new Bullet(app, x, y, dx / len * speed, dy / len * speed, BulletOwner.ENEMY));
    }

    public void render() {
        noStroke();

        if (animator != null && animator.getCurrentFrame() != null) {
            pushMatrix();
            translate(x, y);
            imageMode(CENTER);

            // Если дрон сейчас умирает, включаем эффект растворения
            if (state == EntityState.DYING) {
                float progress = 0;
                // Вычисляем прогресс от 0.0 (начало) до 1.0 (конец)
                if (deathAnimator != null && deathAnimator.frames != null && deathAnimator.frames.length > 1) {
                    progress = (float) deathAnimator.frameIndex / (deathAnimator.frames.length - 1);
                } else {
                    progress = 1.0; // Если кадр всего один, сразу исчезает
                }

                // Переводим прогресс в альфа-канал: 255 -> 0
                float alpha = 255 * (1.0 - progress);

                // Накладываем прозрачность (Белый цвет, заданная альфа)
                tint(255, alpha);
            }

            image(animator.getCurrentFrame(), 0, 0, radius * 4, radius * 4);

            // ВАЖНО: Сбрасываем прозрачность, чтобы следующие объекты рисовались нормально
            noTint();

            popMatrix();
        } else {
            // Запасной вариант, если спрайт не загрузился
            fill(255, 90, 90);
            ellipse(x, y, radius * 2, radius * 2);
        }
    }
}
