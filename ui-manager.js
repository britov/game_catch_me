/**
 * UIManager - менеджер пользовательского интерфейса
 * В MVP реализован счетчик звездочек и индикатор здоровья босса
 * Остальные функции - заглушки для будущего
 */
class UIManager {
    constructor(canvas) {
        this.canvas = canvas;
        this.ctx = canvas.getContext('2d');
        this.starsCount = 0;
        this.bossHealth = 0;
        this.bossMaxHealth = 0;
        this.showBossHealth = false;
    }

    /**
     * Установить количество звездочек
     * @param {number} count - количество звездочек
     */
    setStarsCount(count) {
        this.starsCount = count;
    }

    /**
     * Установить здоровье босса
     * @param {number} health - текущее здоровье
     * @param {number} maxHealth - максимальное здоровье
     */
    setBossHealth(health, maxHealth) {
        this.bossHealth = health;
        this.bossMaxHealth = maxHealth;
        this.showBossHealth = true;
    }

    /**
     * Скрыть индикатор здоровья босса
     */
    hideBossHealth() {
        this.showBossHealth = false;
    }

    /**
     * Отрисовать UI
     */
    render() {
        // Отрисовка счетчика звездочек
        this.ctx.fillStyle = '#FFFFFF';
        this.ctx.font = 'bold 32px Arial';
        this.ctx.textAlign = 'left';
        this.ctx.textBaseline = 'top';
        this.ctx.fillText(`⭐ ${this.starsCount}/10`, 20, 20);

        // Отрисовка здоровья босса (если босс активен)
        if (this.showBossHealth && this.bossMaxHealth > 0) {
            const barWidth = 300;
            const barHeight = 30;
            const barX = (this.canvas.width - barWidth) / 2;
            const barY = 20;

            // Фон полоски здоровья
            this.ctx.fillStyle = '#333333';
            this.ctx.fillRect(barX, barY, barWidth, barHeight);

            // Полоска здоровья
            const healthPercent = this.bossHealth / this.bossMaxHealth;
            this.ctx.fillStyle = '#FF0000';
            this.ctx.fillRect(barX, barY, barWidth * healthPercent, barHeight);

            // Рамка
            this.ctx.strokeStyle = '#FFFFFF';
            this.ctx.lineWidth = 2;
            this.ctx.strokeRect(barX, barY, barWidth, barHeight);

            // Текст здоровья
            this.ctx.fillStyle = '#FFFFFF';
            this.ctx.font = 'bold 20px Arial';
            this.ctx.textAlign = 'center';
            this.ctx.fillText(
                `Босс: ${this.bossHealth}/${this.bossMaxHealth}`,
                this.canvas.width / 2,
                barY + barHeight + 10
            );
        }
    }

    /**
     * Показать экран победы (заглушка для будущего)
     */
    showVictoryScreen() {
        // В MVP используем простой alert
        // В будущем будет полноценный экран с кнопкой перезапуска
    }

    /**
     * Показать экран поражения (заглушка для будущего)
     */
    showGameOverScreen() {
        // В будущем будет полноценный экран
    }

    /**
     * Показать меню начала игры (заглушка для будущего)
     */
    showStartMenu() {
        // В будущем будет полноценное меню
    }

    /**
     * Показать настройки (заглушка для будущего)
     */
    showSettings() {
        // В будущем будет экран настроек
    }
}

