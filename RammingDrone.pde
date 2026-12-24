/**
 * Таранящий противник: сближается и зависает как обычный Drone, затем выбирает
 * случайный момент и фиксированное направление прямого тарана.
 */
class RammingDrone extends Enemy {
    private static final float MIN_APPROACH_SPEED = 420; // Минимальная скорость сближения, пиксели/с.
    private static final float MAX_APPROACH_SPEED = 560; // Максимальная скорость сближения, пиксели/с.
    private static final float WOBBLE_MAX = 100; // Максимальный модуль скорости горизонтального рысканья, пиксели/с.
    private static final float MIN_ANCHOR_RADIUS = 100; // Минимальный радиус зоны кружения, пиксели.
    private static final float MAX_ANCHOR_RADIUS = 180; // Максимальный радиус зоны кружения, пиксели.
    private static final float SCREEN_LEFT_LIMIT = 80; // Минимальная координата X, пиксели.
    private static final float HOVER_FOLLOW_SPEED = 3.0f; // Скорость подстройки высоты, 1/с.
    private static final float MIN_HOVER_GAP = 40; // Минимальная дистанция до игрока по вертикали, пиксели.
    private static final float MAX_HOVER_GAP = 90; // Максимальная дистанция до игрока по вертикали, пиксели.
    private static final float MIN_TURN_INTERVAL = 0.8f; // Минимальный интервал рандомизации движения, с.
    private static final float MAX_TURN_INTERVAL = 2.5f; // Максимальный интервал рандомизации движения, с.
    private static final float MIN_BOB_AMPLITUDE = 10; // Минимальная амплитуда покачивания, пиксели.
    private static final float MAX_BOB_AMPLITUDE = 24; // Максимальная амплитуда покачивания, пиксели.
    private static final float MIN_BOB_SPEED = 2.5f; // Минимальная скорость фазы покачивания, рад/с.
    private static final float MAX_BOB_SPEED = 6.0f; // Максимальная скорость фазы покачивания, рад/с.
    private static final float MIN_CIRCLING_TIME = 2.0f; // Минимальное время кружения, с.
    private static final float MAX_CIRCLING_TIME = 4.5f; // Максимальное время кружения, с.
    private static final float RAM_SPEED = 760; // Скорость прямого тарана, пиксели/с.
    private static final float BOUNDARY_MARGIN = 30; // Отступ от пола и потолка, пиксели.
    private static final float OFFSCREEN_MARGIN = 80; // Допуск за границей экрана, пиксели.

    private final Player player; // Игрок, за которым противник следит до начала тарана.
    private final RunState runState; // Сложность забега для ускорения подготовки тарана.
    private final float approachSpeed; // Индивидуальная скорость сближения.
    private final float anchorRadius; // Радиус зоны кружения.
    private final float hoverGap; // Расстояние по вертикали до игрока.
    private final float screenWidth;
    private final float screenHeight;

    private Phase phase = Phase.APPROACHING; // Текущая стадия поведения.
    private float baseY; // Сглаженная целевая высота зависания.
    private float bobAmplitude; // Амплитуда вертикального покачивания.
    private float bobSpeed; // Скорость фазы покачивания.
    private float bobPhase; // Фаза покачивания.
    private float turnTimer; // Время до следующей рандомизации движения.
    private float circlingTimer; // Таймер до начала тарана.

    public RammingDrone(PApplet app, float x, float y, Player player, RunState runState,
                        PImage[] droneFrames, PImage[] droneDeathFrames,
                        float screenWidth, float screenHeight) {
        super(app, x, y, 12, 1, 0, 0, droneFrames, droneDeathFrames);
        this.player = player;
        this.runState = runState;
        this.screenWidth = screenWidth;
        this.screenHeight = screenHeight;
        approachSpeed = app.random(MIN_APPROACH_SPEED, MAX_APPROACH_SPEED);
        anchorRadius = app.random(MIN_ANCHOR_RADIUS, MAX_ANCHOR_RADIUS);
        hoverGap = app.random(MIN_HOVER_GAP, MAX_HOVER_GAP);
        baseY = y;
        bobPhase = app.random(PApplet.TWO_PI);
        circlingTimer = app.random(MIN_CIRCLING_TIME, MAX_CIRCLING_TIME);
        randomizeMovement();
        turnTimer = app.random(MIN_TURN_INTERVAL, MAX_TURN_INTERVAL);
    }

    private void randomizeMovement() {
        vx = app.random(-WOBBLE_MAX, WOBBLE_MAX);
        bobAmplitude = app.random(MIN_BOB_AMPLITUDE, MAX_BOB_AMPLITUDE);
        bobSpeed = app.random(MIN_BOB_SPEED, MAX_BOB_SPEED);
    }

    @Override
    /** Обновляет движение, подготовку атаки и состояние таранящего дрона. */
    public void update(float deltaTime) {
        if (updateDeath(deltaTime)) return;

        bobPhase += bobSpeed * deltaTime;
        updateHoverHeight(deltaTime);

        float leftBound = max(player.getX() - anchorRadius, SCREEN_LEFT_LIMIT);
        float rightBound = player.getX() + anchorRadius;

        if (phase == Phase.APPROACHING) {
            x -= approachSpeed * deltaTime;
            if (x <= rightBound) {
                x = rightBound;
                phase = Phase.CIRCLING;
            }
            y = baseY + sin(bobPhase) * bobAmplitude;
            return;
        }

        if (phase == Phase.CIRCLING) {
            updateCircling(deltaTime, leftBound, rightBound);
            // Таймер не зависит от движения игрока и положения зоны кружения.
            circlingTimer -= deltaTime * runState.getDifficulty();
            if (circlingTimer <= 0) beginRamming();
            return;
        }

        // Направление фиксируется при старте атаки и больше не корректируется.
        x += vx * deltaTime;
        y += vy * deltaTime;

        if (x < -OFFSCREEN_MARGIN || x > screenWidth + OFFSCREEN_MARGIN
            || y < -OFFSCREEN_MARGIN || y > screenHeight + OFFSCREEN_MARGIN) despawn();
    }

    private void updateCircling(float deltaTime, float leftBound, float rightBound) {
        turnTimer -= deltaTime;
        if (turnTimer <= 0) {
            randomizeMovement();
            turnTimer = app.random(MIN_TURN_INTERVAL, MAX_TURN_INTERVAL);
        }

        // Зона кружения пересчитывается каждый кадр и следует за горизонтальным движением игрока.
        if (x < leftBound) {
            x = leftBound;
            vx = abs(vx);
        } else if (x > rightBound) {
            x = rightBound;
            vx = -abs(vx);
        }

        x += vx * deltaTime;
        if (x < leftBound) {
            x = leftBound;
            vx = abs(vx);
        } else if (x > rightBound) {
            x = rightBound;
            vx = -abs(vx);
        }
        y = baseY + sin(bobPhase) * bobAmplitude;
    }

    private void updateHoverHeight(float deltaTime) {
        float side = player.getGravityDirection() == Direction.DOWN ? 1 : -1;
        float targetY = player.getY() - side * hoverGap;
        baseY += (targetY - baseY) * min(HOVER_FOLLOW_SPEED * deltaTime, 1.0f);
        baseY = constrain(baseY, World.CEILING_Y + BOUNDARY_MARGIN, World.FLOOR_Y - BOUNDARY_MARGIN);
    }

    private void beginRamming() {
        float dx = player.getX() - x;
        float dy = player.getY() - y;
        float distance = max(sqrt(dx * dx + dy * dy), 1.0f);
        vx = dx / distance * RAM_SPEED;
        vy = dy / distance * RAM_SPEED;
        phase = Phase.RAMMING;
    }
}
