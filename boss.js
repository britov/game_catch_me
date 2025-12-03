/**
 * Boss - класс финального босса
 * MVP: появляется при 10 звездочках, требует 10 нажатий для победы
 */
class Boss {
    constructor(x, y, width = 128, height = 128) {
        this.x = x;
        this.y = y;
        this.width = width;
        this.height = height;
        this.active = false;
        
        // Здоровье
        this.maxHealth = 10;
        this.health = this.maxHealth;
        
        // Анимация получения урона
        this.hurtTimer = 0;
        this.hurtDuration = 0.2; // секунды
        
        // Спрайт (будет загружен позже, пока null)
        this.sprite = null;
        this.spriteLoaded = false;
    }

    /**
     * Загрузить спрайт босса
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
     * Активировать босса
     */
    activate() {
        this.active = true;
        this.health = this.maxHealth;
    }

    /**
     * Деактивировать босса
     */
    deactivate() {
        this.active = false;
    }

    /**
     * Нанести урон боссу
     * @returns {boolean} побежден ли босс
     */
    takeDamage() {
        if (!this.active) {
            return false;
        }

        this.health--;
        this.hurtTimer = this.hurtDuration;

        if (this.health <= 0) {
            this.active = false;
            return true; // Босс побежден
        }

        return false;
    }

    /**
     * Обновить босса
     * @param {number} deltaTime - время с последнего кадра
     */
    update(deltaTime) {
        if (!this.active) {
            return;
        }

        // Обновление таймера получения урона
        if (this.hurtTimer > 0) {
            this.hurtTimer -= deltaTime;
            if (this.hurtTimer < 0) {
                this.hurtTimer = 0;
            }
        }
    }

    /**
     * Отрисовать босса
     * @param {CanvasRenderingContext2D} ctx - контекст canvas
     * @param {number} cameraX - позиция камеры
     */
    render(ctx, cameraX) {
        if (!this.active) {
            return;
        }

        const screenX = this.x - cameraX;
        
        // Не рисуем, если за пределами экрана
        if (screenX + this.width < 0 || screenX > ctx.canvas.width) {
            return;
        }

        // Эффект получения урона (мигание)
        if (this.hurtTimer > 0) {
            const alpha = Math.sin((this.hurtTimer / this.hurtDuration) * Math.PI * 10);
            ctx.globalAlpha = 0.5 + alpha * 0.5;
        } else {
            ctx.globalAlpha = 1.0;
        }

        if (this.spriteLoaded && this.sprite) {
            // Отрисовка спрайта
            ctx.drawImage(this.sprite, screenX, this.y, this.width, this.height);
        } else {
            // Заглушка: большой фиолетовый/темный прямоугольник
            ctx.fillStyle = '#6A0DAD';
            ctx.fillRect(screenX, this.y, this.width, this.height);
            
            // Глаза босса
            ctx.fillStyle = '#FF0000';
            ctx.fillRect(screenX + 30, this.y + 30, 20, 20);
            ctx.fillRect(screenX + 78, this.y + 30, 20, 20);
            
            // Рот
            ctx.fillStyle = '#000000';
            ctx.fillRect(screenX + 40, this.y + 70, 48, 20);
        }

        ctx.globalAlpha = 1.0;
    }

    /**
     * Проверить, попал ли клик по боссу
     * @param {number} clickX - X координата клика (в мировых координатах)
     * @param {number} clickY - Y координата клика (в мировых координатах)
     * @returns {boolean} попал ли клик
     */
    checkClick(clickX, clickY) {
        if (!this.active) {
            return false;
        }

        return (
            clickX >= this.x &&
            clickX <= this.x + this.width &&
            clickY >= this.y &&
            clickY <= this.y + this.height
        );
    }

    /**
     * Получить текущее здоровье
     * @returns {number} текущее здоровье
     */
    getHealth() {
        return this.health;
    }

    /**
     * Получить максимальное здоровье
     * @returns {number} максимальное здоровье
     */
    getMaxHealth() {
        return this.maxHealth;
    }

    /**
     * Проверить, активен ли босс
     * @returns {boolean} активен ли босс
     */
    isActive() {
        return this.active;
    }
}

