/**
 * Player - класс игрока
 * MVP: базовый прыжок, физика, отрисовка заглушки
 */
class Player {
    constructor(x, y, width = 64, height = 64) {
        this.startX = x;
        this.startY = y;
        this.x = x;
        this.y = y;
        this.width = width;
        this.height = height;
        
        // Физика
        this.velocityY = 0;
        this.gravity = 1200; // пикселей в секунду²
        this.jumpPower = -600; // скорость прыжка (отрицательная = вверх)
        this.isJumping = false;
        this.isOnGround = false;
        
        // Позиция на земле (Y координата земли)
        this.groundY = y;
        
        // Спрайт (будет загружен позже, пока null)
        this.sprite = null;
        this.spriteLoaded = false;
    }

    /**
     * Загрузить спрайт игрока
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
     * Прыгнуть
     */
    jump() {
        if (this.isOnGround) {
            this.velocityY = this.jumpPower;
            this.isJumping = true;
            this.isOnGround = false;
        }
    }

    /**
     * Обновить позицию игрока
     * @param {number} deltaTime - время с последнего кадра в секундах
     */
    update(deltaTime) {
        // Применяем гравитацию
        this.velocityY += this.gravity * deltaTime;
        
        // Обновляем позицию
        this.y += this.velocityY * deltaTime;
        
        // Проверка земли
        if (this.y >= this.groundY) {
            this.y = this.groundY;
            this.velocityY = 0;
            this.isJumping = false;
            this.isOnGround = true;
        }
    }

    /**
     * Отрисовать игрока
     * @param {CanvasRenderingContext2D} ctx - контекст canvas
     */
    render(ctx) {
        if (this.spriteLoaded && this.sprite) {
            // Отрисовка спрайта
            ctx.drawImage(this.sprite, this.x, this.y, this.width, this.height);
        } else {
            // Заглушка: синий прямоугольник с закругленными углами
            ctx.fillStyle = '#4A90E2';
            if (ctx.roundRect) {
                ctx.beginPath();
                ctx.roundRect(this.x, this.y, this.width, this.height, 8);
                ctx.fill();
            } else {
                // Полифилл для старых браузеров
                this.drawRoundedRect(ctx, this.x, this.y, this.width, this.height, 8);
            }
            
            // Глаза для персонажа
            ctx.fillStyle = '#FFFFFF';
            ctx.fillRect(this.x + 15, this.y + 20, 8, 8);
            ctx.fillRect(this.x + 41, this.y + 20, 8, 8);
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
     * Сбросить позицию игрока
     */
    reset() {
        this.x = this.startX;
        this.y = this.startY;
        this.velocityY = 0;
        this.isJumping = false;
        this.isOnGround = true;
    }

    /**
     * Получить границы игрока для коллизий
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

    /**
     * Нарисовать прямоугольник с закругленными углами (полифилл)
     * @param {CanvasRenderingContext2D} ctx - контекст canvas
     * @param {number} x - координата X
     * @param {number} y - координата Y
     * @param {number} width - ширина
     * @param {number} height - высота
     * @param {number} radius - радиус скругления
     */
    drawRoundedRect(ctx, x, y, width, height, radius) {
        ctx.beginPath();
        ctx.moveTo(x + radius, y);
        ctx.lineTo(x + width - radius, y);
        ctx.quadraticCurveTo(x + width, y, x + width, y + radius);
        ctx.lineTo(x + width, y + height - radius);
        ctx.quadraticCurveTo(x + width, y + height, x + width - radius, y + height);
        ctx.lineTo(x + radius, y + height);
        ctx.quadraticCurveTo(x, y + height, x, y + height - radius);
        ctx.lineTo(x, y + radius);
        ctx.quadraticCurveTo(x, y, x + radius, y);
        ctx.closePath();
        ctx.fill();
    }
}

