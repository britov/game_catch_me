/**
 * Star - класс звездочек для сбора
 * MVP: сбор звездочек, увеличение счета
 */
class Star {
    constructor(x, y, size = 32) {
        this.x = x;
        this.y = y;
        this.size = size;
        this.width = size;
        this.height = size;
        this.active = true;
        this.collected = false;
        
        // Анимация вращения
        this.rotation = 0;
        this.rotationSpeed = 180; // градусов в секунду
        
        // Спрайт (будет загружен позже, пока null)
        this.sprite = null;
        this.spriteLoaded = false;
    }

    /**
     * Загрузить спрайт звездочки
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
     * Обновить звездочку
     * @param {number} deltaTime - время с последнего кадра
     * @param {number} cameraX - позиция камеры
     */
    update(deltaTime, cameraX) {
        if (this.collected) {
            this.active = false;
            return;
        }

        // Вращение звездочки
        this.rotation += this.rotationSpeed * deltaTime;
        if (this.rotation >= 360) {
            this.rotation -= 360;
        }

        // Проверка, вышла ли звездочка за экран
        if (this.x + this.size < cameraX - 100) {
            this.active = false;
        }
    }

    /**
     * Отрисовать звездочку
     * @param {CanvasRenderingContext2D} ctx - контекст canvas
     * @param {number} cameraX - позиция камеры
     */
    render(ctx, cameraX) {
        if (this.collected) {
            return;
        }

        const screenX = this.x - cameraX;
        
        // Не рисуем, если за пределами экрана
        if (screenX + this.size < 0 || screenX > ctx.canvas.width) {
            return;
        }

        const centerX = screenX + this.size / 2;
        const centerY = this.y + this.size / 2;

        ctx.save();
        ctx.translate(centerX, centerY);
        ctx.rotate((this.rotation * Math.PI) / 180);

        if (this.spriteLoaded && this.sprite) {
            // Отрисовка спрайта
            ctx.drawImage(
                this.sprite,
                -this.size / 2,
                -this.size / 2,
                this.size,
                this.size
            );
        } else {
            // Заглушка: желтая звезда
            this.drawStar(ctx, 0, 0, this.size / 2, this.size / 4, 5);
        }

        ctx.restore();
    }

    /**
     * Нарисовать звезду (вспомогательный метод)
     * @param {CanvasRenderingContext2D} ctx - контекст canvas
     * @param {number} cx - центр X
     * @param {number} cy - центр Y
     * @param {number} outerRadius - внешний радиус
     * @param {number} innerRadius - внутренний радиус
     * @param {number} spikes - количество лучей
     */
    drawStar(ctx, cx, cy, outerRadius, innerRadius, spikes) {
        ctx.fillStyle = '#FFD700';
        ctx.strokeStyle = '#FFA500';
        ctx.lineWidth = 2;
        
        ctx.beginPath();
        let rot = Math.PI / 2 * 3;
        let x = cx;
        let y = cy;
        const step = Math.PI / spikes;

        ctx.moveTo(cx, cy - outerRadius);
        for (let i = 0; i < spikes; i++) {
            x = cx + Math.cos(rot) * outerRadius;
            y = cy + Math.sin(rot) * outerRadius;
            ctx.lineTo(x, y);
            rot += step;

            x = cx + Math.cos(rot) * innerRadius;
            y = cy + Math.sin(rot) * innerRadius;
            ctx.lineTo(x, y);
            rot += step;
        }
        ctx.lineTo(cx, cy - outerRadius);
        ctx.closePath();
        ctx.fill();
        ctx.stroke();
    }

    /**
     * Собрать звездочку
     */
    collect() {
        if (!this.collected) {
            this.collected = true;
            this.active = false;
            return true;
        }
        return false;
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
     * Получить границы звездочки для коллизий
     * Увеличиваем область коллизии для более легкого сбора
     * @returns {Object} объект с x, y, width, height
     */
    getBounds() {
        // Увеличиваем зону сбора на 20 пикселей с каждой стороны для более легкого сбора
        const padding = 20;
        return {
            x: this.x - padding,
            y: this.y - padding,
            width: this.width + padding * 2,
            height: this.height + padding * 2
        };
    }
}

