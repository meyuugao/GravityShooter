/** Управляет боевыми действиями: выстрелами, попаданиями и уничтожением врагов. */
class CombatSystem {
    private static final float PLAYER_SHOT_INTERVAL = 0.35f;
    private static final float PLAYER_BULLET_SPEED = 900.0f;
    private static final float MIN_BULLET_TARGET_DISTANCE = 1.0f;

    private final GravityShooter app;
    private final Player player;
    private final RunState runState;
    private final Audio audio;
    private final GameAssets assets;
    private final ArrayList<Entity> entities;
    private final ArrayList<Entity> pendingEntities;

    private float playerShotCooldown;

    public CombatSystem(GravityShooter app, Player player, RunState runState,
                        Audio audio, GameAssets assets, ArrayList<Entity> entities,
                        ArrayList<Entity> pendingEntities) {
        this.app = app;
        this.player = player;
        this.runState = runState;
        this.audio = audio;
        this.assets = assets;
        this.entities = entities;
        this.pendingEntities = pendingEntities;
    }

    /** Обновляет перезарядку игрока. */
    public void update(float deltaTime) {
        playerShotCooldown = max(0, playerShotCooldown - deltaTime);
    }

    /** Создаёт снаряд из заданной точки в направлении цели и ставит его в очередь мира. */
    public void fireBullet(float x, float y, float targetX, float targetY,
                           float speed, BulletOwner owner) {
        float dx = targetX - x;
        float dy = targetY - y;
        float length = max(dist(x, y, targetX, targetY), MIN_BULLET_TARGET_DISTANCE);

        PImage sprite = owner == BulletOwner.PLAYER
            ? assets.getPlayerBulletSprite()
            : assets.getEnemyBulletSprite();

        pendingEntities.add(new Bullet(
            app, x, y, dx / length * speed, dy / length * speed, owner, sprite
        ));
    }

    /** Выпускает обычную пулю или веер из трёх пуль при активном усилении. */
    public void firePlayerShot(float targetX, float targetY) {
        if (playerShotCooldown > 0) return;
        playerShotCooldown = PLAYER_SHOT_INTERVAL;

        float dx = targetX - player.getX();
        float dy = targetY - player.getY();
        float angle = (float) Math.atan2(dy, dx);

        firePlayerBulletAtAngle(angle);
        if (player.hasTripleShot()) {
            float spread = 0.18f;
            firePlayerBulletAtAngle(angle - spread);
            firePlayerBulletAtAngle(angle + spread);
        }
    }

    private void firePlayerBulletAtAngle(float angle) {
        float x = player.getX();
        float y = player.getY();
        fireBullet(x, y, x + (float) Math.cos(angle) * 100,
            y + (float) Math.sin(angle) * 100, PLAYER_BULLET_SPEED, BulletOwner.PLAYER);
    }

    /** Обрабатывает попадания пуль и помечает использованные снаряды для удаления. */
    public void updateBullets() {
        for (int i = entities.size() - 1; i >= 0; i--) {
            Entity entity = entities.get(i);
            if (!(entity instanceof Bullet)) continue;

            Bullet bullet = (Bullet) entity;
            if (bullet.isRemovalReady() || bullet.isOffScreen()) {
                bullet.despawn();
                continue;
            }

            if (bullet.owner == BulletOwner.PLAYER) {
                hitEnemyWithPlayerBullet(bullet);
            } else {
                hitPlayerWithEnemyBullet(bullet);
            }
        }
    }

    private void hitEnemyWithPlayerBullet(Bullet bullet) {
        for (Entity entity : entities) {
            if (!(entity instanceof Enemy) || !entity.participatesInWorld()) continue;

            if (dist(bullet.getX(), bullet.getY(), entity.getX(), entity.getY())
                > entity.getRadius() + bullet.getRadius()) continue;

            Enemy enemy = (Enemy) entity;
            enemy.takeDamage(1);
            if (!enemy.participatesInWorld()) onEnemyKilled(enemy);
            bullet.despawn();
            return;
        }
    }

    private void hitPlayerWithEnemyBullet(Bullet bullet) {
        if (dist(bullet.getX(), bullet.getY(), player.getX(), player.getY())
            > bullet.getRadius() + 14) return;

        if (player.takeDamage(1)) runState.onPlayerDamaged();
        bullet.despawn();
    }

    private void onEnemyKilled(Enemy enemy) {
        pendingEntities.add(new Explosion(
            app, enemy.getX(), enemy.getY(), assets.getExplosionFrames()
        ));
        audio.playExplosion();
        runState.registerKill();
    }
}
