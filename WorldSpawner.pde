/** Отвечает за создание игровых сущностей, препятствий и фоновых объектов. */
class WorldSpawner {
    private static final float RAMMING_SPAWN_MIN_INTERVAL = 3.0f;
    private static final float RAMMING_SPAWN_MAX_INTERVAL = 5.0f;
    public static final float RAMMING_DRONE_CHANCE = 0.25f;
    private static final float ORB_MIN_INTERVAL = 4.5f;
    private static final float ORB_MAX_INTERVAL = 6.5f;
    private static final float ORB_CROUCH_RADIUS =
        Player.BODY_WIDTH * 1.05f
            > (Player.MAX_JUMP_HEIGHT - Player.CROUCH_HEIGHT) / 2.0f + 1.0f
        ? Player.BODY_WIDTH * 1.05f
        : (Player.MAX_JUMP_HEIGHT - Player.CROUCH_HEIGHT) / 2.0f + 1.0f;
    private static final float ORB_JUMP_RADIUS = Player.BODY_WIDTH * 0.7f;
    private static final float ORB_CROUCH_CLEARANCE = 1.0f;
    private static final float ORB_SPAWN_CLEARANCE = 28.0f;
    private static final int ORB_SPAWN_ATTEMPTS = 16;
    private static final int STAR_COUNT = 80;

    private final PApplet app;
    private final float logicalWidth;
    private final float logicalHeight;
    private final World world;
    private final Player player;
    private final RunState runState;
    private final GameAssets assets;
    private final ArrayList<Entity> entities;
    private final ArrayList<Obstacle> obstacles;
    private final ArrayList<Prop> props;
    private final ArrayList<Star> stars;
    private final ArrayList<BuffPickup> pickups;

    public WorldSpawner(PApplet app, World world, Player player, RunState runState, GameAssets assets,
                        float logicalWidth, float logicalHeight,
                        ArrayList<Entity> entities, ArrayList<Obstacle> obstacles,
                        ArrayList<Prop> props, ArrayList<Star> stars, ArrayList<BuffPickup> pickups) {
        this.app = app;
        this.world = world;
        this.player = player;
        this.runState = runState;
        this.assets = assets;
        this.logicalWidth = logicalWidth;
        this.logicalHeight = logicalHeight;
        this.entities = entities;
        this.obstacles = obstacles;
        this.props = props;
        this.stars = stars;
        this.pickups = pickups;
    }

    /** Создаёт начальный набор фоновых звёзд. */
    public void spawnStars() {
        float lw = logicalWidth;
        float lh = logicalHeight;
        for (int i = 0; i < STAR_COUNT; i++) stars.add(new Star(app, lw, lh));
    }

    /** Создаёт декоративный объект с параллаксным смещением. */
    public void spawnProp() {
        PImage[] sprites = assets.getPropSprites();
        if (sprites == null || sprites.length == 0) return;

        PImage sprite = sprites[(int) app.random(sprites.length)];
        if (sprite == null || sprite.width == 0) return;   // ← защита от NPE

        float baseSize = 70;
        float scale = app.random(0.80, 1.15);

        // ▶ Сначала решаем эшелон, потом считаем размеры
        boolean isFar = app.random(1) < 0.5;
        float sizeMul = isFar ? 0.6 : 1.1;
        float parallax = isFar ? app.random(0.25, 0.4) : app.random(0.55, 0.75);

        float w = baseSize * scale * sizeMul;
        float h = w * ((float) sprite.height / sprite.width);   // ← h от финального w

        // ▶ y считаем ПОСЛЕ финальных w,h
        boolean toFloor = app.random(1) < 0.5;
        float y = toFloor
            ? World.FLOOR_Y - h / 2
            : World.CEILING_Y + h / 2;

        float x = logicalWidth + w;

        // ▶ flipY = true для потолка
        props.add(new Prop(app, x, y, sprite, w, h, parallax, !toFloor, isFar, runState));
    }

    /** Создаёт обычного дрона за правой границей игровой области. */
    public void spawnDrone() { //Создание дрона за правым краем экрана
        float x = logicalWidth + World.SPAWN_OFFSET_X;
        float y = app.random(World.CEILING_Y + World.SPAWN_MARGIN_Y, World.FLOOR_Y - World.SPAWN_MARGIN_Y);

        entities.add(new Drone(app, x, y, player, runState, world, assets.getDroneFrames(), assets.getDroneDeathFrames()));
    }

    /** Создаёт таранящего дрона за правой границей игровой области. */
    public void spawnRammingDrone() {
        float x = logicalWidth + World.SPAWN_OFFSET_X;
        float y = app.random(World.CEILING_Y + World.SPAWN_MARGIN_Y, World.FLOOR_Y - World.SPAWN_MARGIN_Y);
        entities.add(new RammingDrone(app, x, y, player, runState,
            assets.getDroneFrames(), assets.getDroneDeathFrames(), logicalWidth, logicalHeight));
    }

    /** Создаёт электрический шар в свободной позиции; возвращает false, если место не найдено. */
    public boolean spawnElectricalOrb() {
        boolean crouchRequired = app.random(1) < 0.5f;
        boolean gravityDown = player.getGravityDirection() == Direction.DOWN;
        float gravitySign = gravityDown ? 1.0f : -1.0f;
        float supportY = gravityDown ? World.FLOOR_Y : World.CEILING_Y;

        // Шар для приседания висит над игроком: стоя он задевает тело,
        // а прыжка не хватает, чтобы полностью перелететь его.
        // Шар для прыжка касается опорной поверхности и обходится прыжком.
        float radius = crouchRequired ? ORB_CROUCH_RADIUS : ORB_JUMP_RADIUS;
        float supportOffset = crouchRequired
            ? Player.CROUCH_HEIGHT + radius + ORB_CROUCH_CLEARANCE
            : radius;
        float y = supportY - gravitySign * supportOffset;
        float baseX = logicalWidth + World.SPAWN_OFFSET_X;

        for (int attempt = 0; attempt < ORB_SPAWN_ATTEMPTS; attempt++) {
            float x = baseX + app.random(-World.SPHERE_X_RADIUS, World.SPHERE_X_RADIUS);
            if (!isOrbSpawnPositionFree(x, y, radius)) continue;

            entities.add(new ElectricalOrb(
                app, x, y, runState, radius, assets.getElectricalOrbFrames()
            ));
            return true;
        }
        return false;
    }

    private boolean isOrbSpawnPositionFree(float x, float y, float radius) {
        float safeRadius = radius + ORB_SPAWN_CLEARANCE;

        for (Obstacle obstacle : obstacles) {
            float left = obstacle.getX() - obstacle.getWidth() / 2;
            float right = obstacle.getX() + obstacle.getWidth() / 2;
            float top = obstacle.getY() - obstacle.getHeight() / 2;
            float bottom = obstacle.getY() + obstacle.getHeight() / 2;

            float closestX = constrain(x, left, right);
            float closestY = constrain(y, top, bottom);
            float dx = x - closestX;
            float dy = y - closestY;
            if (dx * dx + dy * dy < safeRadius * safeRadius) return false;
        }

        for (Entity entity : entities) {
            if (!entity.participatesInWorld()) continue;
            if (!(entity instanceof ElectricalOrb) && !(entity instanceof GravitySphere)) continue;

            float minimumDistance = radius + entity.getRadius() + ORB_SPAWN_CLEARANCE;
            float dx = x - entity.getX();
            float dy = y - entity.getY();
            if (dx * dx + dy * dy < minimumDistance * minimumDistance) return false;
        }

        return true;
    }

    /** Рассчитывает интервал появления следующего противника с учётом сложности. */
    public float nextEnemyInterval(boolean ramming) {
        float minInterval = ramming ? RAMMING_SPAWN_MIN_INTERVAL : World.SPAWN_MIN_INTERVAL;
        float maxInterval = ramming ? RAMMING_SPAWN_MAX_INTERVAL : World.SPAWN_MAX_INTERVAL;
        float locationPressure = runState.isSecondLocation() ? 1.25f : 1.0f;
        float difficultyScale = 1.0f + (runState.getDifficulty() - 1.0f) * 0.55f * locationPressure;
        return app.random(minInterval, maxInterval) / difficultyScale;
    }

    /** Рассчитывает интервал появления следующего электрического шара. */
    public float nextOrbInterval() {
        float difficultyScale = 1.0f + (runState.getDifficulty() - 1.0f) * 0.45f;
        return app.random(ORB_MIN_INTERVAL, ORB_MAX_INTERVAL) / difficultyScale;
    }

    /** Создаёт препятствие и, для высокой стены, связанную с ней гравитационную сферу. */
    public void spawnObstacle() { //Процедурная генерация стены: приклеена к полу или потолку
        float h = app.random(1) < 0.5 //Половина стен перепрыгивается, половина нет
            ? app.random(World.OBSTACLE_JUMPABLE_MIN_H, World.OBSTACLE_JUMPABLE_MAX_H)
            : app.random(World.OBSTACLE_TALL_MIN_H, World.OBSTACLE_TALL_MAX_H);

        boolean tall = h >= World.OBSTACLE_TALL_MIN_H; //Неперепрыгиваемая стена
        boolean toFloor = app.random(1) < 0.5; //Крепим стену к полу или к потолку

        float y = toFloor
            ? World.FLOOR_Y - h / 2 //Стена стоит на полу
            : World.CEILING_Y + h / 2; //Стена свисает с потолка

        float x = logicalWidth + World.SPAWN_OFFSET_X;

        obstacles.add(new Obstacle(app, x, y, World.OBSTACLE_WIDTH, h, runState, assets.getObstacleFrames()));

        if (tall) { //С неперепрыгиваемой стеной всегда идёт гравитационная сфера
            float sx = x + app.random(-World.SPHERE_X_RADIUS, World.SPHERE_X_RADIUS); //Разброс сферы только по X
            float sy = toFloor ? World.CEILING_Y - World.SPHERE_OFFSET : World.FLOOR_Y + World.SPHERE_OFFSET; //Сфера строго под полом или над потолком, вне поля забега

            entities.add(new GravitySphere(app, sx, sy, runState, assets.getGravitySphereSprite()));
        }
    }
    /** Создаёт доступное усиление с учётом числа завершённых забегов. */
    public void spawnPickup(int completedRuns) {
        ArrayList<BuffType> available = new ArrayList<BuffType>();
        if (completedRuns >= 2) available.add(BuffType.HEALTH);
        if (completedRuns >= 3) available.add(BuffType.TRIPLE_SHOT);
        if (completedRuns >= 4 && runState.getWorldSpeed() >= 231.8f) available.add(BuffType.TIME_SLOW);
        if (available.isEmpty()) return;
        BuffType type = available.get((int) app.random(available.size()));
        float y = app.random(150, 455);
        pickups.add(new BuffPickup(
            app, logicalWidth + 35, y, type
        ));
    }
}
