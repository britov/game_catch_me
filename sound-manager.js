/**
 * SoundManager - интерфейс для системы звуков
 * В MVP это заглушка, методы пустые
 */
class SoundManager {
    constructor() {
        this.sounds = new Map();
        this.musicEnabled = true;
        this.soundEnabled = true;
    }

    /**
     * Загрузить звук
     * @param {string} name - название звука
     * @param {string} path - путь к файлу
     */
    loadSound(name, path) {
        // Заглушка для будущей реализации
    }

    /**
     * Воспроизвести звук прыжка
     */
    playJump() {
        // Заглушка для будущей реализации
    }

    /**
     * Воспроизвести звук сбора звездочки
     */
    playStarCollect() {
        // Заглушка для будущей реализации
    }

    /**
     * Воспроизвести звук удара по боссу
     */
    playBossHit() {
        // Заглушка для будущей реализации
    }

    /**
     * Воспроизвести фоновую музыку
     */
    playBackgroundMusic() {
        // Заглушка для будущей реализации
    }

    /**
     * Остановить фоновую музыку
     */
    stopBackgroundMusic() {
        // Заглушка для будущей реализации
    }

    /**
     * Включить/выключить звуки
     * @param {boolean} enabled - включить или выключить
     */
    setSoundEnabled(enabled) {
        this.soundEnabled = enabled;
    }

    /**
     * Включить/выключить музыку
     * @param {boolean} enabled - включить или выключить
     */
    setMusicEnabled(enabled) {
        this.musicEnabled = enabled;
    }
}

