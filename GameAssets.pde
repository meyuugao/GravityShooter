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
    private final PImage playerBulletSprite; // Спрайт снаряда игрока.
    private final PImage enemyBulletSprite;  // Спрайт снаряда врага.
    private final PImage rapidFireBuffSprite; // Ассет усиления скорострельности; ожидается data/buff_rapid_fire.png.

    public GameAssets(PApplet app) {
        gravitySphereSprite = loadImageLogged(app, "gravity_sphere.png");
        healthSprite = loadImageLogged(app, "health.png");
        playerBulletSprite = loadImageLogged(app, "bullet_player.png");
        enemyBulletSprite  = loadImageLogged(app, "bullet_enemy.png");
        rapidFireBuffSprite = null; // TODO: загрузить buff_rapid_fire.png после добавления изображения в data/.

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
            println("Не удалось загрузить изображение: " + identifier);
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

    /** Возвращает спрайт гравитационной сферы. */
    public PImage getGravitySphereSprite() { return gravitySphereSprite; }
    /** Возвращает спрайт индикатора здоровья. */
    public PImage getHealthSprite() { return healthSprite; }
    /** Возвращает спрайт снаряда игрока. */
    public PImage getPlayerBulletSprite() { return playerBulletSprite; }
    /** Возвращает спрайт снаряда противника. */
    public PImage getEnemyBulletSprite()  { return enemyBulletSprite; }
    /** Возвращает спрайт ускоренной стрельбы или null, пока ассет не добавлен. */
    public PImage getRapidFireBuffSprite() { return rapidFireBuffSprite; }
    /** Возвращает копию массива кадров анимации спокойного состояния игрока. */
    public PImage[] getIdleFrames() { return idleFrames == null ? null : idleFrames.clone(); }
    /** Возвращает копию массива кадров анимации прыжка игрока. */
    public PImage[] getJumpFrames() { return jumpFrames == null ? null : jumpFrames.clone(); }
    /** Возвращает копию массива кадров анимации приседания игрока. */
    public PImage[] getCrouchFrames() { return crouchFrames == null ? null : crouchFrames.clone(); }
    /** Возвращает копию массива кадров анимации дрона. */
    public PImage[] getDroneFrames() { return droneFrames == null ? null : droneFrames.clone(); }
    /** Возвращает копию массива кадров уничтожения дрона. */
    public PImage[] getDroneDeathFrames() { return droneDeathFrames == null ? null : droneDeathFrames.clone(); }
    /** Возвращает копию массива кадров анимации взрыва. */
    public PImage[] getExplosionFrames() { return explosionFrames == null ? null : explosionFrames.clone(); }
    /** Возвращает копию массива кадров анимации препятствия. */
    public PImage[] getObstacleFrames() { return obstacleFrames == null ? null : obstacleFrames.clone(); }
    /** Возвращает копию массива спрайтов декоративных объектов. */
    public PImage[] getPropSprites() { return propSprites == null ? null : propSprites.clone(); }

    /**
     * Нарезает кадры персонажа из спрайтового листа с фиксированной сеткой.
     * startX и y задают левый верхний угол первого кадра; шаг 32 пикселя
     * учитывает промежуток между кадрами, а get() вырезает область 25x30.
     */
    private PImage[] sliceCharacterFrames(PImage sheet, int startX, int y, int count) {
        if (sheet == null) return null;

        PImage[] frames = new PImage[count];
        for (int i = 0; i < count; i++) {
            // Каждый следующий кадр смещён по X на ширину ячейки сетки.
            int frameX = startX + i * 32;
            frames[i] = sheet.get(frameX, y, 25, 30);
        }
        return frames;
    }

    /**
     * Делит спрайтовый лист на count равных вертикальных полос.
     * Каждый полученный фрагмент становится отдельным кадром на всю высоту листа.
     */
    private PImage[] sliceHorizontal(PImage sheet, int count) {
        if (sheet == null || sheet.width < count) return null;

        // Целочисленное деление задаёт ширину одного кадра.
        int frameWidth = sheet.width / count;
        PImage[] frames = new PImage[count];
        for (int i = 0; i < count; i++) {
            // Начало каждого фрагмента сдвигается на ширину предыдущих кадров.
            int frameX = i * frameWidth;
            frames[i] = sheet.get(frameX, 0, frameWidth, sheet.height);
        }
        return frames;
    }
}
