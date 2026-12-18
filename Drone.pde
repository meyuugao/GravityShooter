/** Противник, который перемещается относительно игрока, удерживает высоту и периодически стреляет. */
class Drone extends MovingEntity {
    // Константы движения и поведения
    public static final float MIN_DRIFT_SPEED = 160; // Минимальная скорость сближения с игроком, пиксели/с.
    public static final float MAX_DRIFT_SPEED = 280; // Максимальная скорость сближения с игроком, пиксели/с.
    public static final float WOBBLE_MAX = 100; // Максимальный модуль скорости горизонтального рысканья, пиксели/с.
    public static final float MIN_ANCHOR_RADIUS = 100; // Минимальный радиус горизонтальной зоны кружения, пиксели.
    public static final float MAX_ANCHOR_RADIUS = 180; // Максимальный радиус горизонтальной зоны кружения, пиксели.
    public static final float SCREEN_LEFT_LIMIT = 80; // Минимальная координата X дрона, пиксели.
    public static final float HOVER_FOLLOW_SPEED = 3.0f; // Коэффициент скорости подстройки высоты, 1/с.
    public static final float FIRE_MIN_INTERVAL = 2.2f; // Минимальный интервал между выстрелами, с.
    public static final float FIRE_MAX_INTERVAL = 3.6f; // Максимальный интервал между выстрелами, с.
    public static final float ENEMY_BULLET_BASE_SPEED = 320.0f; // Базовая скорость вражеского снаряда, пиксели/с.
    private static final float MIN_HOVER_GAP = 40; // Минимальная дистанция до игрока по вертикали, пиксели.
    private static final float MAX_HOVER_GAP = 90; // Максимальная дистанция до игрока по вертикали, пиксели.
    private static final float MIN_TURN_INTERVAL = 0.8f; // Минимальный интервал смены характера движения, с.
    private static final float MAX_TURN_INTERVAL = 2.5f; // Максимальный интервал смены характера движения, с.
    private static final float MIN_BOB_AMPLITUDE = 10; // Минимальная амплитуда вертикального покачивания, пиксели.
    private static final float MAX_BOB_AMPLITUDE = 24; // Максимальная амплитуда вертикального покачивания, пиксели.
    private static final float MIN_BOB_SPEED = 2.5f; // Минимальная угловая скорость фазы покачивания, рад/с.
    private static final float MAX_BOB_SPEED = 6.0f; // Максимальная угловая скорость фазы покачивания, рад/с.
    private static final float DYING_FALL_SPEED = 150; // Скорость падения дрона после уничтожения, пиксели/с.
    private static final float BOUNDARY_MARGIN = 30; // Отступ допустимой высоты от пола и потолка, пиксели.
    private static final float MIN_TARGET_DISTANCE = 1.0f; // Минимальная длина вектора при расчёте выстрела, пиксели.

    // Внешние зависимости
    private final Player player; // Игрок, за которым дрон следит и в которого стреляет.
    private final RunState runState; // Состояние забега для получения текущей сложности.
    private final World world; // Игровой мир, принимающий созданные снаряды.

    // Неизменяемые параметры экземпляра
    private final float driftSpeed; // Индивидуальная скорость сближения, пиксели/с.
    private final float anchorRadius; // Индивидуальный радиус горизонтальной зоны кружения, пиксели.
    private final float hoverGap; // Индивидуальное расстояние по вертикали до игрока, пиксели.
    private final Animator deathAnimator; // Одноразовая анимация уничтожения дрона.

    // Внутренние ресурсы и состояние анимации
    private Animator animator; // Текущая анимация движения или уничтожения.

    // Внутреннее состояние движения
    private float baseY; // Сглаженная целевая высота, вокруг которой происходит покачивание, пиксели.
    private float bobAmplitude; // Текущая амплитуда вертикального покачивания, пиксели.
    private float bobSpeed; // Текущая скорость фазы вертикального покачивания, рад/с.
    private float bobPhase; // Текущая фаза вертикального покачивания, рад.
    private float turnTimer; // Время до следующей рандомизации движения, с.
    private float fireTimer; // Время до следующего выстрела, с.

    public Drone(PApplet app, float x, float y, Player player, RunState runState, World world, PImage[] droneFrames, PImage[] droneDeathFrames) {
        super(app, x, y, 12, 1, 0, 0);
        this.player = player;
        this.runState = runState;
        this.world = world;

        driftSpeed = app.random(MIN_DRIFT_SPEED, MAX_DRIFT_SPEED);
        anchorRadius = app.random(MIN_ANCHOR_RADIUS, MAX_ANCHOR_RADIUS);
        hoverGap = app.random(MIN_HOVER_GAP, MAX_HOVER_GAP);

        baseY = y;
        bobPhase = app.random(PApplet.TWO_PI);
        fireTimer = app.random(FIRE_MIN_INTERVAL, FIRE_MAX_INTERVAL);

        randomizeMovement();

        turnTimer = app.random(MIN_TURN_INTERVAL, MAX_TURN_INTERVAL);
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

    /** Случайно задаёт горизонтальное рысканье и параметры синусоидального покачивания. */
    private void randomizeMovement() {
        vx = app.random(-WOBBLE_MAX, WOBBLE_MAX);
        bobAmplitude = app.random(MIN_BOB_AMPLITUDE, MAX_BOB_AMPLITUDE);
        bobSpeed = app.random(MIN_BOB_SPEED, MAX_BOB_SPEED);
    }

    public void update(float deltaTime) {
        if (animator != null) {
            animator.update();
        }
        if (state == EntityState.DYING) {
            y += DYING_FALL_SPEED * deltaTime;
            return;
        }

        // По истечении интервала меняется скорость рысканья и параметры вертикальной волны, чтобы траектория не повторялась.
        turnTimer -= deltaTime;
        if (turnTimer <= 0) { //Периодически освежаем характер движения
            randomizeMovement();
            turnTimer = app.random(MIN_TURN_INTERVAL, MAX_TURN_INTERVAL);
        }

        // Зона кружения следует за игроком, но её левая граница ограничена безопасным отступом экрана.
        float leftBound = app.max(player.getX() - anchorRadius, SCREEN_LEFT_LIMIT);
        float rightBound = player.getX() + anchorRadius;

        // Дрон сначала сближается с правой границей зоны, затем рыщет внутри неё с отражением скорости от границ.
        if (x > rightBound) {
            x -= driftSpeed * deltaTime;
        } else {
            x += vx * deltaTime;
            if (x < leftBound) { x = leftBound; vx = app.abs(vx); }
            if (x > rightBound) { x = rightBound; vx = -app.abs(vx); }
        }

        // Синусоидальное смещение считается от baseY, поэтому вертикальная ошибка не накапливается.
        bobPhase += bobSpeed * deltaTime;
        y = baseY + app.sin(bobPhase) * bobAmplitude;

        fireTimer -= deltaTime;
        if (fireTimer <= 0) { //Дрон стреляет в игрока
            fireTimer = app.random(FIRE_MIN_INTERVAL, FIRE_MAX_INTERVAL) / runState.getDifficulty(); //Частота выстрелов растёт со сложностью

            fireAtPlayer();
        }

        // Дрон держится с нужной стороны игрока; baseY плавно догоняет целевую высоту с ограничением шага коэффициента.
        float targetY = player.getY() - gravityDirectionSide() * hoverGap;
        baseY += (targetY - baseY) * app.min(HOVER_FOLLOW_SPEED * deltaTime, 1.0f); //Плавно тянем высоту дрона к игроку

        baseY = app.constrain(baseY, World.CEILING_Y + BOUNDARY_MARGIN, World.FLOOR_Y - BOUNDARY_MARGIN); //Дрон не прижимается к линиям пола и потолка
    }

    private float gravityDirectionSide() { //Знак стороны зависания: при обычной гравитации дрон сверху, при перевёрнутой снизу
        return player.getGravityDirection() == Direction.DOWN ? 1 : -1;
    }

    private void fireAtPlayer() { //Выстрел по игроку: скорость растёт со сложностью
        float dx = player.getX() - x;
        float dy = player.getY() - y;
        float len = app.max(app.dist(x, y, player.getX(), player.getY()), MIN_TARGET_DISTANCE); //Защита от нулевой дистанции

        float speed = ENEMY_BULLET_BASE_SPEED * runState.getDifficulty(); //Скорость пули врага растёт со сложностью
        world.addBullet(new Bullet(app, x, y, dx / len * speed, dy / len * speed, BulletOwner.ENEMY));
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
