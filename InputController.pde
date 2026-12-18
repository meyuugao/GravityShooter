/** Преобразует события клавиатуры в игровые команды игрока. */
class InputController {
    // Внешние зависимости
    private final Player player; // Игрок, которому передаются команды управления.

    // Внутреннее состояние ввода
    private boolean jumpHeld; // Удерживается ли клавиша прыжка.
    private boolean crouchHeld; // Удерживается ли клавиша приседания.

    private final Player player;

    private boolean jumpHeld;
    private boolean crouchHeld;

    public InputController(Player player) {
        this.player = player;
    }

    /** Обрабатывает нажатие игровой клавиши, если управление сейчас разрешено. */
    public void keyPressed(char key, int keyCode, boolean coded, boolean gameActive) {
        if (!gameActive) return;

        if (isJumpKey(key, keyCode, coded)) {
            if (!jumpHeld) {
                player.jump();
                jumpHeld = true;
            }
            return;
        }

        if (isCrouchKey(key, keyCode, coded)) {
            if (!crouchHeld) {
                player.crouchKeyPressed();
                crouchHeld = true;
            }
            return;
        }

        if (isLeftKey(key, keyCode, coded)) {
            player.setMovingLeft(true);
        }

        if (isRightKey(key, keyCode, coded)) {
            player.setMovingRight(true);
        }
    }

    /** Освобождает соответствующую команду независимо от текущего экрана. */
    public void keyReleased(char key, int keyCode, boolean coded) {
        if (isJumpKey(key, keyCode, coded)) {
            jumpHeld = false;
        }

        if (isCrouchKey(key, keyCode, coded)) {
            crouchHeld = false;
        }

        if (isLeftKey(key, keyCode, coded)) {
            player.setMovingLeft(false);
        }

        if (isRightKey(key, keyCode, coded)) {
            player.setMovingRight(false);
        }
    }

    /** Сбрасывает все состояния удержания, например перед новым забегом. */
    public void reset() {
        jumpHeld = false;
        crouchHeld = false;
        player.setMovingLeft(false);
        player.setMovingRight(false);
    }

    private boolean isJumpKey(char key, int keyCode, boolean coded) {
        return key == 'w' || key == 'W' || key == 'ц' || key == 'Ц'
            || key == ' ' || (coded && keyCode == PConstants.UP);
    }

    private boolean isCrouchKey(char key, int keyCode, boolean coded) {
        return key == 's' || key == 'S' || key == 'ы' || key == 'Ы'
            || (coded && keyCode == PConstants.DOWN);
    }

    private boolean isLeftKey(char key, int keyCode, boolean coded) {
        return key == 'a' || key == 'A' || key == 'ф' || key == 'Ф'
            || (coded && keyCode == PConstants.LEFT);
    }

    private boolean isRightKey(char key, int keyCode, boolean coded) {
        return key == 'd' || key == 'D' || key == 'в' || key == 'В'
            || (coded && keyCode == PConstants.RIGHT);
    }
}
