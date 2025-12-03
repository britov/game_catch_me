/**
 * SaveManager - интерфейс для системы сохранений
 * В MVP это заглушка, методы пустые
 */
class SaveManager {
    constructor() {
        this.storageKey = 'zahvatiMena_save';
    }

    /**
     * Сохранить лучший счет
     * @param {number} score - счет для сохранения
     */
    saveBestScore(score) {
        // Заглушка для будущей реализации
        try {
            localStorage.setItem(`${this.storageKey}_bestScore`, score.toString());
        } catch (e) {
            // Игнорируем ошибки localStorage
        }
    }

    /**
     * Загрузить лучший счет
     * @returns {number} лучший счет
     */
    loadBestScore() {
        // Заглушка для будущей реализации
        try {
            const score = localStorage.getItem(`${this.storageKey}_bestScore`);
            return score ? parseInt(score, 10) : 0;
        } catch (e) {
            return 0;
        }
    }

    /**
     * Разблокировать достижение
     * @param {string} achievementId - ID достижения
     */
    unlockAchievement(achievementId) {
        // Заглушка для будущей реализации
    }

    /**
     * Проверить, разблокировано ли достижение
     * @param {string} achievementId - ID достижения
     * @returns {boolean} разблокировано ли достижение
     */
    isAchievementUnlocked(achievementId) {
        // Заглушка для будущей реализации
        return false;
    }

    /**
     * Очистить все сохранения
     */
    clearAll() {
        // Заглушка для будущей реализации
        try {
            localStorage.removeItem(`${this.storageKey}_bestScore`);
        } catch (e) {
            // Игнорируем ошибки
        }
    }
}

