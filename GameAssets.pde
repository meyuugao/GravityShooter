/** Централизованная загрузка и хранение графических ресурсов игры. */
class GameAssets {
    public final PImage gravitySphereSprite;
    public final PImage healthSprite;

    public final PImage[] idleFrames;
    public final PImage[] jumpFrames;
    public final PImage[] crouchFrames;
    public final PImage[] droneFrames;
    public final PImage[] droneDeathFrames;
    public final PImage[] explosionFrames;
    public final PImage[] obstacleFrames;
    public final PImage[] propSprites;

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

    private PImage[] sliceCharacterFrames(PImage sheet, int startX, int y, int count) {
        if (sheet == null) return null;

        int[] xOffsets = new int[count];
        for (int i = 0; i < count; i++) {
            xOffsets[i] = startX + i * 32;
        }

        PImage[] frames = new PImage[count];
        for (int i = 0; i < count; i++) {
            frames[i] = sheet.get(xOffsets[i], y, 25, 30);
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
