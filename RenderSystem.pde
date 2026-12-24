/** Координирует отрисовку игровых объектов поверх окружения мира. */
class RenderSystem {
    private final Player player;
    private final ArrayList<Entity> entities;
    private final ArrayList<BuffPickup> pickups;

    public RenderSystem(Player player, ArrayList<Entity> entities,
                        ArrayList<BuffPickup> pickups) {
        this.player = player;
        this.entities = entities;
        this.pickups = pickups;
    }

    /** Отрисовывает след, игрока, активные сущности и подбираемые усиления. */
    public void render() {
        render(true);
    }

    /** Отрисовывает игровой слой; trail можно отключить для сюжетных переходов. */
    public void render(boolean renderTrail) {
        if (renderTrail) player.renderTrail();
        player.render();

        for (Renderable renderable : entities) {
            Entity entity = (Entity) renderable;
            if (!entity.isRemovalReady()) renderable.render();
        }

        for (Renderable renderable : pickups) {
            renderable.render();
        }
    }
}
