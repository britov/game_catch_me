/**
 * ParticleSystem - интерфейс для системы эффектов
 * В MVP это заглушка, методы пустые
 */
class ParticleSystem {
    constructor(canvas) {
        this.canvas = canvas;
        this.particles = [];
    }

    /**
     * Создать эффект при сборе звездочки
     * @param {number} x - координата X
     * @param {number} y - координата Y
     */
    createStarCollectEffect(x, y) {
        // Заглушка для будущей реализации
    }

    /**
     * Создать эффект при ударе по боссу
     * @param {number} x - координата X
     * @param {number} y - координата Y
     */
    createBossHitEffect(x, y) {
        // Заглушка для будущей реализации
    }

    /**
     * Создать эффект при столкновении
     * @param {number} x - координата X
     * @param {number} y - координата Y
     */
    createCollisionEffect(x, y) {
        // Заглушка для будущей реализации
    }

    /**
     * Обновить все частицы
     * @param {number} deltaTime - время с последнего кадра
     */
    update(deltaTime) {
        // Заглушка для будущей реализации
    }

    /**
     * Отрисовать все частицы
     * @param {CanvasRenderingContext2D} ctx - контекст canvas
     */
    render(ctx) {
        // Заглушка для будущей реализации
    }
}

