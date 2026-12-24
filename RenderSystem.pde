/** Координирует отрисовку игровых объектов поверх окружения мира. */
class RenderSystem {
    private final Player player;
    private final ArrayList<Entity> entities;
    private final ArrayList<BuffPickup> pickups;
    private final ArrayList<Renderable> renderables = new ArrayList<Renderable>();

    public RenderSystem(Player player, ArrayList<Entity> entities,
                        ArrayList<BuffPickup> pickups) {
        this.player = player;
        this.entities = entities;
        this.pickups = pickups;
    }

    /** Собирает актуальные игровые объекты и отрисовывает их в заданном порядке. */
    public void render() {
        render(true);
    }

    /** Отрисовывает игровой слой; trail можно отключить для сюжетных переходов. */
    public void render(boolean renderTrail) {
        if (renderTrail) player.renderTrail();

        renderables.clear();
        renderables.add(player);
        renderables.addAll(entities);
        renderables.addAll(pickups);

        for (Renderable renderable : renderables) {
            if (renderable instanceof Entity
                && ((Entity) renderable).isRemovalReady()) {
                continue;
            }
            renderable.render();
        }
    }
}
