/**
 * Game - основной класс игры
 * Управляет игровым циклом, камерой, генерацией объектов
 */
class Game {
    constructor(canvasId) {
        this.canvas = document.getElementById(canvasId);
        this.ctx = this.canvas.getContext('2d');
        
        // Установка размера canvas
        this.resizeCanvas();
        window.addEventListener('resize', () => this.resizeCanvas());
        
        // Игровое состояние
        this.state = 'playing'; // 'playing', 'boss', 'victory', 'gameover'
        this.starsCollected = 0;
        this.requiredStars = 10;
        
        // Камера (движение справа налево)
        this.cameraX = 0;
        this.cameraSpeed = 200; // пикселей в секунду
        
        // Игрок
        const playerX = 100;
        const groundLevel = this.canvas.height - 200; // Уровень земли (верхний край)
        const playerHeight = 64;
        const playerY = groundLevel - playerHeight; // Игрок стоит НА земле (нижний край игрока на уровне земли)
        this.player = new Player(playerX, playerY);
        this.player.groundY = groundLevel - playerHeight; // Позиция игрока на земле
        
        // Объекты игры
        this.obstacles = [];
        this.stars = [];
        this.boss = null;
        
        // Генерация объектов
        this.lastObstacleX = 0;
        this.lastStarX = 0;
        this.obstacleSpacing = 400;
        this.starSpacing = 300;
        
        // Менеджеры
        this.uiManager = new UIManager(this.canvas);
        this.soundManager = new SoundManager();
        this.particleSystem = new ParticleSystem(this.canvas);
        this.animationManager = new AnimationManager();
        this.saveManager = new SaveManager();
        
        // Время
        this.lastTime = 0;
        this.isRunning = false;
        
        // Обработчики событий
        this.setupEventListeners();
        
        // Начальная генерация объектов
        this.generateInitialObjects();
    }

    /**
     * Установить размер canvas под размер экрана
     */
    resizeCanvas() {
        this.canvas.width = window.innerWidth;
        this.canvas.height = window.innerHeight;
        
        // Обновляем позицию земли для игрока
        if (this.player) {
            const groundLevel = this.canvas.height - 200;
            const playerHeight = 64;
            this.player.groundY = groundLevel - playerHeight; // Игрок стоит на земле
            if (!this.player.isJumping) {
                this.player.y = this.player.groundY;
            }
        }
    }

    /**
     * Настроить обработчики событий
     */
    setupEventListeners() {
        // Touch события для мобильных
        this.canvas.addEventListener('touchstart', (e) => {
            e.preventDefault();
            this.handleTouch(e.touches[0]);
        });

        this.canvas.addEventListener('touchend', (e) => {
            e.preventDefault();
        });

        // Клики для десктопа (для тестирования)
        this.canvas.addEventListener('click', (e) => {
            this.handleClick(e);
        });
    }

    /**
     * Обработать touch событие
     * @param {Touch} touch - объект touch события
     */
    handleTouch(touch) {
        const rect = this.canvas.getBoundingClientRect();
        const x = touch.clientX - rect.left;
        const y = touch.clientY - rect.top;
        
        this.handleInput(x, y);
    }

    /**
     * Обработать клик
     * @param {MouseEvent} e - событие мыши
     */
    handleClick(e) {
        const rect = this.canvas.getBoundingClientRect();
        const x = e.clientX - rect.left;
        const y = e.clientY - rect.top;
        
        this.handleInput(x, y);
    }

    /**
     * Обработать ввод (touch/click)
     * @param {number} x - X координата в экранных координатах
     * @param {number} y - Y координата в экранных координатах
     */
    handleInput(x, y) {
        if (this.state === 'boss' && this.boss && this.boss.isActive()) {
            // Бой с боссом: клик по боссу наносит урон
            const worldX = x + this.cameraX;
            const worldY = y;
            
            if (this.boss.checkClick(worldX, worldY)) {
                const defeated = this.boss.takeDamage();
                this.soundManager.playBossHit();
                
                // Обновляем UI
                this.uiManager.setBossHealth(
                    this.boss.getHealth(),
                    this.boss.getMaxHealth()
                );
                
                if (defeated) {
                    this.state = 'victory';
                    this.showVictory();
                }
            }
        } else if (this.state === 'playing') {
            // Обычная игра: прыжок
            this.player.jump();
            this.soundManager.playJump();
        }
    }

    /**
     * Сгенерировать начальные объекты
     */
    generateInitialObjects() {
        // Генерируем препятствия и звездочки на начальном участке
        for (let i = 0; i < 20; i++) {
            this.generateObstacle();
            this.generateStar();
        }
    }

    /**
     * Сгенерировать препятствие
     */
    generateObstacle() {
        const x = this.lastObstacleX + this.obstacleSpacing + Math.random() * 200;
        const groundLevel = this.canvas.height - 200; // Уровень земли (верхний край)
        const height = 64 + Math.random() * 64; // Высота от 64 до 128
        const width = 64;
        const y = groundLevel - height; // Препятствие стоит НА земле (нижний край на уровне земли)
        
        const obstacle = new Obstacle(x, y, width, height);
        this.obstacles.push(obstacle);
        this.lastObstacleX = x;
    }

    /**
     * Сгенерировать звездочку
     */
    generateStar() {
        const x = this.lastStarX + this.starSpacing + Math.random() * 200;
        // Звездочки на высоте, доступной для прыжка игрока (максимум ~150 пикселей)
        // Размещаем звездочки от 80 до 140 пикселей над уровнем земли
        const groundLevel = this.canvas.height - 200; // Уровень земли (верхний край)
        const y = groundLevel - 110 - Math.random() * 60; // От 80 до 140 пикселей над землей
        const size = 32;
        
        const star = new Star(x, y, size);
        this.stars.push(star);
        this.lastStarX = x;
    }

    /**
     * Обновить игру
     * @param {number} currentTime - текущее время в миллисекундах
     */
    update(currentTime) {
        if (!this.isRunning) {
            this.lastTime = currentTime;
            this.isRunning = true;
            return;
        }

        const deltaTime = (currentTime - this.lastTime) / 1000; // в секундах
        this.lastTime = currentTime;

        // Ограничиваем deltaTime для стабильности
        const clampedDeltaTime = Math.min(deltaTime, 0.1);

        if (this.state === 'playing') {
            // Движение камеры справа налево
            this.cameraX += this.cameraSpeed * clampedDeltaTime;

            // Обновление игрока
            this.player.update(clampedDeltaTime);

            // Получаем границы игрока один раз
            const playerBounds = this.player.getBounds();

            // Проверка сбора звездочек (ДО обновления и фильтрации)
            for (let i = this.stars.length - 1; i >= 0; i--) {
                const star = this.stars[i];
                if (!star.collected && star.active) {
                    const starBounds = star.getBounds();
                    // Проверка коллизии: используем прямую проверку для надежности
                    const collision = (
                        playerBounds.x < starBounds.x + starBounds.width &&
                        playerBounds.x + playerBounds.width > starBounds.x &&
                        playerBounds.y < starBounds.y + starBounds.height &&
                        playerBounds.y + playerBounds.height > starBounds.y
                    );
                    
                    if (collision) {
                        // Собираем звездочку
                        star.collected = true;
                        star.active = false;
                        this.starsCollected++;
                        
                        // Обновляем UI счетчика
                        this.uiManager.setStarsCount(this.starsCollected);
                        
                        // Звук и эффекты
                        this.soundManager.playStarCollect();
                        this.particleSystem.createStarCollectEffect(star.x, star.y);
                        
                        // Отладочный вывод
                        console.log(`Звездочка собрана! Всего: ${this.starsCollected}/10`);
                        
                        // Удаляем собранную звездочку из массива немедленно
                        this.stars.splice(i, 1);

                        // Проверка на достижение 10 звездочек
                        if (this.starsCollected >= this.requiredStars) {
                            this.spawnBoss();
                        }
                    }
                }
            }

            // Обновление препятствий
            this.obstacles.forEach(obstacle => {
                obstacle.update(clampedDeltaTime, this.cameraX);
            });
            this.obstacles = this.obstacles.filter(obs => obs.active);

            // Обновление звездочек
            this.stars.forEach(star => {
                star.update(clampedDeltaTime, this.cameraX);
            });
            this.stars = this.stars.filter(star => star.active);

            // Генерация новых объектов
            while (this.lastObstacleX < this.cameraX + this.canvas.width + 1000) {
                this.generateObstacle();
            }
            while (this.lastStarX < this.cameraX + this.canvas.width + 1000) {
                this.generateStar();
            }

            // Проверка коллизий с препятствиями
            for (const obstacle of this.obstacles) {
                if (obstacle.checkCollision(playerBounds)) {
                    this.gameOver();
                    return;
                }
            }

        } else if (this.state === 'boss') {
            // Обновление босса
            if (this.boss) {
                this.boss.update(clampedDeltaTime);
            }
        }

        // Обновление систем
        this.animationManager.update(clampedDeltaTime);
        this.particleSystem.update(clampedDeltaTime);
    }

    /**
     * Создать босса
     */
    spawnBoss() {
        this.state = 'boss';
        const bossX = this.cameraX + this.canvas.width - 200;
        const bossY = this.canvas.height - 300;
        this.boss = new Boss(bossX, bossY);
        this.boss.activate();
        this.uiManager.setBossHealth(
            this.boss.getHealth(),
            this.boss.getMaxHealth()
        );
    }

    /**
     * Показать экран победы
     */
    showVictory() {
        this.uiManager.hideBossHealth();
        // Простой alert для MVP
        setTimeout(() => {
            alert('Поздравляем! Вы победили босса!');
            this.restart();
        }, 500);
    }

    /**
     * Игра окончена
     */
    gameOver() {
        this.state = 'gameover';
        // Простой alert для MVP
        setTimeout(() => {
            alert('Игра окончена! Попробуйте еще раз!');
            this.restart();
        }, 500);
    }

    /**
     * Перезапустить игру
     */
    restart() {
        this.state = 'playing';
        this.starsCollected = 0;
        this.cameraX = 0;
        this.obstacles = [];
        this.stars = [];
        this.boss = null;
        this.lastObstacleX = 0;
        this.lastStarX = 0;
        this.player.reset();
        this.uiManager.setStarsCount(0);
        this.uiManager.hideBossHealth();
        this.generateInitialObjects();
    }

    /**
     * Отрисовать игру
     */
    render() {
        // Очистка canvas
        this.ctx.clearRect(0, 0, this.canvas.width, this.canvas.height);

        // Фон (градиент)
        const gradient = this.ctx.createLinearGradient(0, 0, 0, this.canvas.height);
        gradient.addColorStop(0, '#87CEEB');
        gradient.addColorStop(1, '#98FB98');
        this.ctx.fillStyle = gradient;
        this.ctx.fillRect(0, 0, this.canvas.width, this.canvas.height);

        // Земля
        this.ctx.fillStyle = '#8B7355';
        this.ctx.fillRect(0, this.canvas.height - 200, this.canvas.width, 200);

        if (this.state === 'playing' || this.state === 'boss') {
            // Отрисовка препятствий
            this.obstacles.forEach(obstacle => {
                obstacle.render(this.ctx, this.cameraX);
            });

            // Отрисовка звездочек
            this.stars.forEach(star => {
                star.render(this.ctx, this.cameraX);
                
                // Отладочная визуализация зоны коллизии (можно убрать позже)
                if (false) { // установите true для отладки
                    const starBounds = star.getBounds();
                    const screenX = starBounds.x - this.cameraX;
                    this.ctx.strokeStyle = 'rgba(255, 0, 0, 0.5)';
                    this.ctx.lineWidth = 2;
                    this.ctx.strokeRect(screenX, starBounds.y, starBounds.width, starBounds.height);
                }
            });

            // Отрисовка игрока
            this.player.render(this.ctx);

            // Отрисовка босса
            if (this.boss && this.boss.isActive()) {
                this.boss.render(this.ctx, this.cameraX);
            }
        }

        // Отрисовка эффектов
        this.particleSystem.render(this.ctx);

        // Отрисовка UI
        this.uiManager.render();
    }

    /**
     * Игровой цикл
     * @param {number} currentTime - текущее время
     */
    gameLoop(currentTime) {
        this.update(currentTime);
        this.render();
        requestAnimationFrame((time) => this.gameLoop(time));
    }

    /**
     * Запустить игру
     */
    start() {
        requestAnimationFrame((time) => this.gameLoop(time));
    }
}

// Инициализация игры при загрузке страницы
window.addEventListener('DOMContentLoaded', () => {
    const game = new Game('gameCanvas');
    game.start();
});

