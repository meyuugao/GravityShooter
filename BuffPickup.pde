/** Подбираемое временное усиление, движущееся вместе с игровым окружением. */
class BuffPickup {
    private static final float RADIUS = 15.0f;

    private float x;
    private float y;
    private final BuffType type;
    private final PApplet app;
    private final PImage rapidFireSprite;

    /** Создаёт бонус и принимает необязательный спрайт усиления скорострельности. */
    public BuffPickup(PApplet app, float x, float y, BuffType type, PImage rapidFireSprite) {
        this.app = app;
        this.x = x;
        this.y = y;
        this.type = type;
        this.rapidFireSprite = rapidFireSprite;
    }

    /** Возвращает горизонтальную координату центра бонуса. */
    public float getX() { return x; }

    /** Возвращает вертикальную координату центра бонуса. */
    public float getY() { return y; }

    /** Возвращает радиус области подбора бонуса. */
    public float getRadius() { return RADIUS; }

    /** Возвращает тип эффекта, который выдаёт бонус. */
    public BuffType getType() { return type; }

    /** Перемещает бонус влево со скоростью текущего игрового мира. */
    public void update(float deltaTime, float worldSpeed) {
        x -= worldSpeed * deltaTime;
    }

    /** Рисует спрайт ускоренной стрельбы при наличии ассета или текстовый маркер-заглушку. */
    public void render() {
        app.pushStyle();
        app.noStroke();

        int tintColor;
        String symbol;
        switch (type) {
            case HEALTH:
                tintColor = app.color(45, 210, 115);
                symbol = "+";
                break;
            case TRIPLE_SHOT:
                tintColor = app.color(180, 90, 255);
                symbol = "✦";
                break;
            case TIME_SLOW:
                tintColor = app.color(50, 190, 235);
                symbol = "◷";
                break;
            case RAPID_FIRE:
                tintColor = app.color(255, 165, 65);
                symbol = "3×";
                break;
            default:
                tintColor = app.color(200);
                symbol = "?";
                break;
        }

        app.fill(tintColor, 55);
        app.circle(x, y, 42);
        app.fill(tintColor);
        app.circle(x, y, RADIUS * 2);

        if (type == BuffType.RAPID_FIRE && rapidFireSprite != null) {
            app.imageMode(PConstants.CENTER);
            app.image(rapidFireSprite, x, y, RADIUS * 1.7f, RADIUS * 1.7f);
        } else {
            app.fill(255);
            app.textAlign(PConstants.CENTER, PConstants.CENTER);
            app.textSize(type == BuffType.RAPID_FIRE ? 12 : 15);
            app.text(symbol, x, y - 1);
        }

        app.popStyle();
    }
}
