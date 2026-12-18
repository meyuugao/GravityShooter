/** Централизованная загрузка и хранение графических ресурсов игры. */
class GameAssets {
    // Внутренние графические ресурсы
    private final PImage gravitySphereSprite; // Изображение гравитационной сферы.
    private final PImage healthSprite; // Изображение индикатора здоровья.

    // Наборы кадров анимации
    private final PImage[] idleFrames; // Кадры анимации спокойного состояния игрока.
    private final PImage[] jumpFrames; // Кадры анимации прыжка игрока.
    private final PImage[] crouchFrames; // Кадры анимации приседания игрока.
    private final PImage[] droneFrames; // Кадры анимации движения дрона.
    private final PImage[] droneDeathFrames; // Кадры анимации уничтожения дрона.
    private final PImage[] explosionFrames; // Кадры анимации взрыва.
    private final PImage[] obstacleFrames; // Кадры анимации препятствия.
    private final PImage[] propSprites; // Изображения декоративных объектов.

    private final PImage gravitySphereSprite;
    private final PImage healthSprite;

    private final PImage[] idleFrames;
    private final PImage[] jumpFrames;
    private final PImage[] crouchFrames;
    private final PImage[] droneFrames;
    private final PImage[] droneDeathFrames;
    private final PImage[] explosionFrames;
    private final PImage[] obstacleFrames;
    private final PImage[] propSprites;

    public GameAssets(PApplet app) {
        gravitySphereSprite = loadImageLogged(app, "gravity_sphere.png");
        healthSprite = loadImageLogged(app, "health.png");

        PImage characterSheet = loadImageLogged(app, "AnimationSheet_Character.png");
        idleFrames = sliceCharacterFrames(characterSheet, 0, 100, 8);
        jumpFrames = sliceCharacterFrames(characterSheet, 0, 162, 8);
        crouchFrames = sliceCharacterFrames(characterSheet, 32, 131, 4);

        propSprites = loadSequence(app, "decor_", 1, 8, ".png");
        obstacleFrames = loadSequence(app, "Lightning_cycle", 1, 6, ".png");
        explosionFrames = loadSequence(app, "Circle_explosion", 1, 10, ".png");

        PImage droneSheet = loadImageLogged(app, "Walk_scan.png");
        droneFrames = sliceHorizontal(droneSheet, 8);

        PImage droneDeathSheet = loadImageLogged(app, "Death.png");
        droneDeathFrames = sliceHorizontal(droneDeathSheet, 6);
    }

    private PImage loadImageLogged(PApplet app, String identifier) {
        PImage image = app.loadImage(identifier);
        if (image == null) {
            app.println("Не удалось загрузить изображение: " + identifier);
        }
        return image;
    }

    private PImage[] loadSequence(PApplet app, String prefix, int first, int count, String suffix) {
        PImage[] frames = new PImage[count];
        for (int i = 0; i < count; i++) {
            frames[i] = loadImageLogged(app, prefix + (first + i) + suffix);
        }
        return frames;
    }

    public PImage getGravitySphereSprite() { return gravitySphereSprite; }
    public PImage getHealthSprite() { return healthSprite; }
    public PImage[] getIdleFrames() { return idleFrames == null ? null : idleFrames.clone(); }
    public PImage[] getJumpFrames() { return jumpFrames == null ? null : jumpFrames.clone(); }
    public PImage[] getCrouchFrames() { return crouchFrames == null ? null : crouchFrames.clone(); }
    public PImage[] getDroneFrames() { return droneFrames == null ? null : droneFrames.clone(); }
    public PImage[] getDroneDeathFrames() { return droneDeathFrames == null ? null : droneDeathFrames.clone(); }
    public PImage[] getExplosionFrames() { return explosionFrames == null ? null : explosionFrames.clone(); }
    public PImage[] getObstacleFrames() { return obstacleFrames == null ? null : obstacleFrames.clone(); }
    public PImage[] getPropSprites() { return propSprites == null ? null : propSprites.clone(); }

    private PImage[] sliceCharacterFrames(PImage sheet, int startX, int y, int count) {
        if (sheet == null) return null;

        PImage[] frames = new PImage[count];
        for (int i = 0; i < count; i++) {
            frames[i] = sheet.get(startX + i * 32, y, 25, 30);
        }
        return frames;
    }

    private PImage[] sliceHorizontal(PImage sheet, int count) {
        if (sheet == null || sheet.width < count) return null;

        int frameWidth = sheet.width / count;
        PImage[] frames = new PImage[count];
        for (int i = 0; i < count; i++) {
            frames[i] = sheet.get(i * frameWidth, 0, frameWidth, sheet.height);
        }
        return frames;
    }
}
