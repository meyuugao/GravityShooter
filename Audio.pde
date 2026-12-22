import ddf.minim.*;
import ddf.minim.ugens.*;

/** Аудиоресурсы игры и единая точка управления воспроизведением звуковых эффектов. */
class Audio {
    // Константы
    public static final float EXPLOSION_VOLUME = 0.8f; // Базовая громкость звука взрыва.
    public static final float HIT_VOLUME = 0.9f; // Базовая громкость звука попадания.
    public static final float EXPLOSION_RATE_MIN = 0.8f; // Минимальная скорость воспроизведения взрыва.
    public static final float EXPLOSION_RATE_MAX = 1.0f; // Максимальная скорость воспроизведения взрыва.
    public static final float HIT_RATE_MIN = 0.9f; // Минимальная скорость воспроизведения попадания.
    public static final float HIT_RATE_MAX = 1.0f; // Максимальная скорость воспроизведения попадания.
    private static final int EFFECT_VOICES = 8; // Максимальное число одновременных воспроизведений одного эффекта.

    // Внешние зависимости
    private final PApplet app; // Контекст Processing для случайных значений.
    private final GameSettings settings; // Настройки приложения, содержащие общую громкость.

    // Внутренние ресурсы
    private final Minim minim; // Аудиодвижок Minim.
    private final AudioOutput output; // Общий выход для всех звуков.
    private final Sampler footsteps; // Зацикленный звук шагов игрока.
    private final Sampler explosion; // Звук взрыва с поддержкой наложения.
    private final Sampler hit; // Звук получения урона с поддержкой наложения.
    private boolean closed = false; // Защита от повторного освобождения аудиоресурсов.

    public Audio(PApplet app, GameSettings settings) {
        this.app = app;
        this.settings = settings;

        minim = new Minim(app);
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

    /** Применяет общую громкость и индивидуальные уровни звуков. */
    public void applyVolume() {
        float volume = settings.getVolume();
        footsteps.amplitude.setLastValue(volume);
        explosion.amplitude.setLastValue(EXPLOSION_VOLUME * volume);
        hit.amplitude.setLastValue(HIT_VOLUME * volume);
    }

    public void playExplosion() {
        explosion.rate.setLastValue(app.random(EXPLOSION_RATE_MIN, EXPLOSION_RATE_MAX));
        explosion.trigger();
    }

    public void playHit() {
        hit.rate.setLastValue(app.random(HIT_RATE_MIN, HIT_RATE_MAX));
        hit.trigger();
    }

    public void startFootsteps() {
        footsteps.trigger();
    }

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
        output.close();
        minim.stop();
    }
}
