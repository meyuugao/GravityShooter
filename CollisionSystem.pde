/** Обрабатывает столкновения игрока с объектами игрового мира. */
class CollisionSystem {
    private static final float ENEMY_CONTACT_RADIUS = 24.0f;
    private static final int ENEMY_CONTACT_DAMAGE = 1;

    private final GravityShooter app;
    private final Player player;
    private final RunState runState;
    private final ArrayList<Entity> entities;
    private final ArrayList<Obstacle> obstacles;

    public CollisionSystem(GravityShooter app, Player player, RunState runState,
                           ArrayList<Entity> entities, ArrayList<Obstacle> obstacles) {
        this.app = app;
        this.player = player;
        this.runState = runState;
        this.entities = entities;
        this.obstacles = obstacles;
    }

    /** Перемещает усиления и применяет их эффекты при подборе игроком. */
    public void updatePickups(ArrayList<BuffPickup> pickups, float dt) {
        for (int i = pickups.size() - 1; i >= 0; i--) {
            BuffPickup pickup = pickups.get(i);
            pickup.update(dt, runState.getWorldSpeed());
            boolean overlapsPlayer = dist(
                player.getX(), player.getY(), pickup.getX(), pickup.getY()
            ) <= pickup.getRadius() + 22.0f;

            if (overlapsPlayer) {
                boolean collected;
                switch (pickup.getType()) {
                    case HEALTH:
                        collected = player.healOne();
                        break;
                    case TRIPLE_SHOT:
                        player.activateTripleShot();
                        collected = true;
                        break;
                    case TIME_SLOW:
                        runState.activateTimeSlow();
                        collected = true;
                        break;
                    default:
                        collected = false;
                        break;
                }

                if (collected) pickups.remove(i);
            } else if (pickup.getX() < -40.0f) {
                pickups.remove(i);
            }
        }
    }
    /** Проверяет столкновения игрока с препятствиями, электрическими шарами и врагами. */
    public void checkPlayerCollisions() {
        if (player.isImmune()) return;

        for (Obstacle obstacle : obstacles) {
            if (!obstacle.overlaps(player)) continue;

            if (player.takeDamage(1)) {
                runState.onPlayerDamaged();
                player.hitObstacle();
            }
            return;
        }

        for (Entity entity : entities) {
            if (!(entity instanceof ElectricalOrb) || !entity.participatesInWorld()) continue;
            ElectricalOrb orb = (ElectricalOrb) entity;
            if (!orb.overlaps(player)) continue;
            if (player.takeDamage(1)) runState.onPlayerDamaged();
            orb.despawn();
            return;
        }

        for (Entity entity : entities) {
            if (!(entity instanceof Enemy) || !entity.participatesInWorld()) continue;

            if (dist(player.getX(), player.getY(), entity.getX(), entity.getY())
                <= entity.getRadius() + ENEMY_CONTACT_RADIUS) {
                if (player.takeDamage(ENEMY_CONTACT_DAMAGE)) {
                    runState.onPlayerDamaged();
                    return;
                }
            }
        }
    }

    /** Использует гравитационную сферу в указанной точке, если она там есть. */
    public boolean useGravitySphereAt(float x, float y) {
        for (Entity entity : entities) {
            if (!(entity instanceof GravitySphere) || !entity.participatesInWorld()) continue;
            if (dist(x, y, entity.getX(), entity.getY()) > entity.getRadius() + 8) continue;

            ((GravitySphere) entity).use();
            player.flipGravity();
            return true;
        }

        return false;
    }
}
