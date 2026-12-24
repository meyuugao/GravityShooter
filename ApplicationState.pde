/** Единый владелец состояния приложения; экран и фаза забега остаются независимыми измерениями. */
class ApplicationState {
    private Screen screen = Screen.MENU;
    private GamePhase gamePhase = GamePhase.RUNNING;

    public Screen getScreen() { return screen; }
    public GamePhase getGamePhase() { return gamePhase; }

    /** Переключает внешний экран приложения. */
    public void showScreen(Screen next) {
        if (next != null) screen = next;
    }

    /** Переводит текущий забег в следующую фазу. */
    public void transitionTo(GamePhase next) {
        if (next != null) gamePhase = next;
    }

    public boolean isScreen(Screen expected) { return screen == expected; }
    public boolean isPhase(GamePhase expected) { return gamePhase == expected; }
}
