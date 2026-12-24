import ddf.minim.*;
import ddf.minim.ugens.*;

/** Аудиоресурсы игры и единая точка управления воспроизведением звуковых эффектов. */
class Audio {
    // Константы
    public static final float EXPLOSION_VOLUME = 0.8f; // Базовая громкость звука взрыва.
    public static final float HIT_VOLUME = 0.2f; // Базовая громкость звука попадания.
    public static final float EXPLOSION_RATE_MIN = 0.8f; // Минимальная скорость воспроизведения взрыва.
    public static final float EXPLOSION_RATE_MAX = 1.0f; // Максимальная скорость воспроизведения взрыва.
    public static final float HIT_RATE_MIN = 0.9f; // Минимальная скорость воспроизведения попадания.
    public static final float HIT_RATE_MAX = 1.0f; // Максимальная скорость воспроизведения попадания.
    private static final int EFFECT_VOICES = 8; // Максимум одновременных воспроизведений одного эффекта.
    private static final float MUSIC_BASE_VOLUME = 0.12f; // Доля от общей громкости.
    private static final float MENU_MUSIC_BASE_VOLUME = 0.05f; // Доля от общей громкости.

    // Внешние зависимости
    private final PApplet app; // Контекст Processing для случайных значений.
    private final GameSettings settings; // Настройки приложения, содержащие общую громкость.

    // Внутренние ресурсы
    private final Minim minim; // Аудиодвижок Minim.
    private final AudioOutput output; // Общий выход для всех звуков.
    private final AudioPlayer bgMusic; // Фоновая музыка забега.
    private final AudioPlayer menuMusic; // Музыка меню и неигровых экранов.
    private final Sampler footsteps; // Зацикленный звук шагов игрока.
    private final Sampler explosion; // Звук взрыва с поддержкой наложения.
    private final Sampler hit; // Звук получения урона с поддержкой наложения.

    // Состояние воспроизведения
    private MusicTrack currentTrack = MusicTrack.NONE; // Текущий музыкальный трек.
    private boolean closed = false; // Защита от повторного освобождения аудиоресурсов.

    /** Создаёт аудиодвижок, загружает ресурсы и применяет текущую громкость. */
    public Audio(PApplet app, GameSettings settings) {
        this.app = app;
        this.settings = settings;
        minim = new Minim(app);

        AudioPlayer loadedMenuMusic = null;
        try {
            loadedMenuMusic = minim.loadFile("menu_music.wav");
        } catch (Exception e) {
            println("Не удалось загрузить menu_music.wav: " + e.getMessage());
        }
        menuMusic = loadedMenuMusic;

        AudioPlayer loadedGameMusic = null;
        try {
            loadedGameMusic = minim.loadFile("bg_music.wav");
        } catch (Exception e) {
            println("Не удалось загрузить bg_music.wav: " + e.getMessage());
        }
        bgMusic = loadedGameMusic;

        output = minim.getLineOut();
        footsteps = new Sampler("footsteps.wav", 1, minim);
        explosion = new Sampler("explosion.wav", EFFECT_VOICES, minim);
        hit = new Sampler("hit.wav", EFFECT_VOICES, minim);

        footsteps.looping = true;
        footsteps.patch(output);
        explosion.patch(output);
        hit.patch(output);

        applyVolume();
    }

    /** Переключает музыку на указанный трек; текущий трек повторно не запускается. */
    public void setMusicTrack(MusicTrack track) {
        if (track == null) track = MusicTrack.NONE;
        if (track == currentTrack) return;

        currentTrack = track;
        if (bgMusic != null && bgMusic.isPlaying()) bgMusic.pause();
        if (menuMusic != null && menuMusic.isPlaying()) menuMusic.pause();

        switch (track) {
            case GAME:
                if (bgMusic != null) {
                    bgMusic.rewind();
                    bgMusic.loop();
                }
                break;
            case MENU:
                if (menuMusic != null) {
                    menuMusic.rewind();
                    menuMusic.loop();
                }
                break;
            case NONE:
            default:
                break;
        }

        applyVolume();
    }

    /** Возвращает трек, выбранный последним вызовом setMusicTrack(). */
    public MusicTrack getCurrentTrack() {
        return currentTrack;
    }

    /** Применяет общую громкость к музыке и всем звуковым эффектам. */
    public void applyVolume() {
        float volume = settings.getVolume();
        footsteps.amplitude.setLastValue(volume);
        explosion.amplitude.setLastValue(EXPLOSION_VOLUME * volume);
        hit.amplitude.setLastValue(HIT_VOLUME * volume);

        if (bgMusic != null) {
            float effective = volume * MUSIC_BASE_VOLUME;
            float decibels = effective <= 0.01f
                ? -80.0f
                : 20.0f * (float) Math.log10(effective);
            bgMusic.setGain(decibels);
        }

        if (menuMusic != null) {
            float effective = volume * MENU_MUSIC_BASE_VOLUME;
            float decibels = effective <= 0.01f
                ? -80.0f
                : 20.0f * (float) Math.log10(effective);
            menuMusic.setGain(decibels);
        }
    }

    /** Воспроизводит взрыв со случайной скоростью в заданном диапазоне. */
    public void playExplosion() {
        explosion.rate.setLastValue(app.random(EXPLOSION_RATE_MIN, EXPLOSION_RATE_MAX));
        explosion.trigger();
    }

    /** Воспроизводит звук получения урона со случайной скоростью. */
    public void playHit() {
        hit.rate.setLastValue(app.random(HIT_RATE_MIN, HIT_RATE_MAX));
        hit.trigger();
    }

    /** Запускает зацикленный звук шагов игрока. */
    public void startFootsteps() {
        footsteps.trigger();
    }

    /** Останавливает звук шагов игрока. */
    public void stopFootsteps() {
        footsteps.stop();
    }

    /** Останавливает воспроизведение и освобождает аудиоресурсы Minim. */
    public void close() {
        if (closed) return;

        closed = true;
        footsteps.stop();
        explosion.stop();
        hit.stop();

        if (bgMusic != null) {
            bgMusic.pause();
            bgMusic.close();
        }

        if (menuMusic != null) {
            menuMusic.pause();
            menuMusic.close();
        }

        output.close();
        minim.stop();
    }
}
