/**
 * Enemy - базовый класс врагов
 * В MVP это интерфейс, не используется в игре
 * Будет реализован в будущих версиях
 */
class Enemy {
    constructor(x, y, width, height) {
        this.x = x;
        this.y = y;
        this.width = width;
        this.height = height;
        this.speed = 0;
        this.active = true;
    }

    /**
     * Обновить позицию врага
     * @param {number} deltaTime - время с последнего кадра
     * @param {number} cameraX - позиция камеры
     */
    update(deltaTime, cameraX) {
        // Будет реализовано в будущем
    }

    /**
     * Отрисовать врага
     * @param {CanvasRenderingContext2D} ctx - контекст canvas
     * @param {number} cameraX - позиция камеры
     */
    render(ctx, cameraX) {
        // Будет реализовано в будущем
    }

    /**
     * Проверить коллизию с другим объектом
     * @param {Object} other - другой объект с x, y, width, height
     * @returns {boolean} есть ли коллизия
     */
    checkCollision(other) {
        return (
            this.x < other.x + other.width &&
            this.x + this.width > other.x &&
            this.y < other.y + other.height &&
            this.y + this.height > other.y
        );
    }
}

