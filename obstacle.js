/**
 * Obstacle - класс препятствий
 * MVP: один тип препятствий, статичные блоки
 */
class Obstacle {
    constructor(x, y, width = 64, height = 64) {
        this.x = x;
        this.y = y;
        this.width = width;
        this.height = height;
        this.active = true;
        
        // Спрайт (будет загружен позже, пока null)
        this.sprite = null;
        this.spriteLoaded = false;
    }

    /**
     * Загрузить спрайт препятствия
     * @param {string} imagePath - путь к изображению
     */
    loadSprite(imagePath) {
        this.sprite = new Image();
        this.sprite.onload = () => {
            this.spriteLoaded = true;
        };
        this.sprite.src = imagePath;
    }

    /**
     * Обновить препятствие
     * @param {number} deltaTime - время с последнего кадра
     * @param {number} cameraX - позиция камеры (для движения справа налево)
     */
    update(deltaTime, cameraX) {
        // Препятствия статичны, но движутся вместе с камерой
        // Проверка, вышло ли препятствие за экран
        if (this.x + this.width < cameraX - 100) {
            this.active = false;
        }
    }

    /**
     * Отрисовать препятствие
     * @param {CanvasRenderingContext2D} ctx - контекст canvas
     * @param {number} cameraX - позиция камеры
     */
    render(ctx, cameraX) {
        const screenX = this.x - cameraX;
        
        // Не рисуем, если за пределами экрана
        if (screenX + this.width < 0 || screenX > ctx.canvas.width) {
            return;
        }

        if (this.spriteLoaded && this.sprite) {
            // Отрисовка спрайта
            ctx.drawImage(this.sprite, screenX, this.y, this.width, this.height);
        } else {
            // Заглушка: коричневый/серый прямоугольник
            ctx.fillStyle = '#8B4513';
            ctx.fillRect(screenX, this.y, this.width, this.height);
            
            // Текстура для реалистичности
            ctx.fillStyle = '#654321';
            ctx.fillRect(screenX + 5, this.y + 5, this.width - 10, this.height - 10);
        }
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

    /**
     * Получить границы препятствия для коллизий
     * @returns {Object} объект с x, y, width, height
     */
    getBounds() {
        return {
            x: this.x,
            y: this.y,
            width: this.width,
            height: this.height
        };
    }
}

