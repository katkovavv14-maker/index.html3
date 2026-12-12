<!DOCTYPE html>
<html lang="ru">
<head>
<meta charset="UTF-8">
<title>Bunker Defense</title>
<style>
  * { margin: 0; padding: 0; box-sizing: border-box; }
  body {
    background: #1a1a1a;
    display: flex;
    justify-content: center;
    align-items: center;
    min-height: 100vh;
    font-family: Arial, sans-serif;
    color: #fff;
    overflow: hidden;
  }
  #gameContainer {
    position: relative;
    width: 800px;
    height: 600px;
  }
  canvas {
    display: block;
    background: #2a2a2a;
    border: 3px solid #444;
    box-shadow: 0 0 30px rgba(0,0,0,0.7);
  }
  .screen {
    position: absolute;
    top: 0; left: 0;
    width: 100%; height: 100%;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    background: rgba(0,0,0,0.85);
    z-index: 10;
  }
  .screen.hidden { display: none; }
  .screen h1 {
    font-size: 56px;
    margin-bottom: 20px;
    text-shadow: 3px 3px 0 #000;
  }
  .screen h2 {
    font-size: 32px;
    margin-bottom: 20px;
    color: #f1c40f;
  }
  .screen p {
    font-size: 18px;
    margin: 5px 0;
    color: #ecf0f1;
  }
  .btn {
    margin-top: 15px;
    padding: 15px 40px;
    font-size: 22px;
    background: #27ae60;
    border: none;
    border-radius: 6px;
    color: white;
    cursor: pointer;
    transition: all 0.2s;
    font-weight: bold;
    box-shadow: 0 4px 0 #1e8449;
  }
  .btn:hover { background: #2ecc71; transform: translateY(-2px); }
  .btn:active { transform: translateY(2px); box-shadow: 0 2px 0 #1e8449; }
  .btn.red { background: #c0392b; box-shadow: 0 4px 0 #922b21; }
  .btn.red:hover { background: #e74c3c; }
  .controls {
    margin-top: 30px;
    padding: 15px 25px;
    background: rgba(0,0,0,0.5);
    border-radius: 8px;
    border: 1px solid #555;
    font-size: 14px;
    line-height: 1.8;
    text-align: center;
  }
  .controls b { color: #f1c40f; }
  #hud {
    position: absolute;
    top: 0; left: 0;
    width: 100%; height: 100%;
    pointer-events: none;
    z-index: 5;
  }
  .hud-bar {
    position: absolute;
    left: 10px;
    width: 220px;
    height: 22px;
    background: #222;
    border: 2px solid #555;
    border-radius: 3px;
    overflow: hidden;
  }
  #healthBar { top: 10px; }
  #shieldBar { top: 38px; }
  .bar-fill { height: 100%; transition: width 0.2s; }
  #healthFill { background: linear-gradient(90deg, #c0392b, #e74c3c); width: 100%; }
  #shieldFill { background: linear-gradient(90deg, #2980b9, #3498db); width: 100%; }
  .bar-text {
    position: absolute;
    top: 0; left: 0;
    width: 100%; height: 100%;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 13px;
    font-weight: bold;
    text-shadow: 1px 1px 2px #000;
  }
  #waveInfo {
    position: absolute;
    top: 10px; left: 50%;
    transform: translateX(-50%);
    font-size: 24px;
    font-weight: bold;
    text-shadow: 2px 2px 4px #000;
  }
  #scoreInfo {
    position: absolute;
    top: 10px; right: 10px;
    font-size: 18px;
    text-align: right;
    text-shadow: 2px 2px 4px #000;
  }
  #weaponInfo {
    position: absolute;
    bottom: 10px; left: 10px;
    background: rgba(0,0,0,0.75);
    padding: 10px 14px;
    border-radius: 6px;
    border: 2px solid #666;
    pointer-events: auto;
    cursor: pointer;
    user-select: none;
  }
  #weaponInfo:hover { border-color: #f1c40f; }
  #weaponName { font-size: 16px; font-weight: bold; color: #f1c40f; }
  #weaponKey { font-size: 12px; color: #aaa; margin-top: 3px; }
  #abilities {
    position: absolute;
    bottom: 10px; right: 10px;
    display: flex;
    gap: 8px;
    pointer-events: auto;
  }
  .ability {
    width: 70px; height: 70px;
    background: rgba(0,0,0,0.75);
    border: 2px solid #666;
    border-radius: 6px;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    font-size: 11px;
    position: relative;
    cursor: pointer;
    overflow: hidden;
    user-select: none;
  }
  .ability.locked { opacity: 0.35; }
  .ability .key { font-size: 10px; color: #aaa; margin-top: 2px; }
  .ability .charges { position: absolute; top: 2px; right: 4px; font-size: 11px; color: #f1c40f; font-weight: bold; }
  .cooldown-overlay {
    position: absolute;
    bottom: 0; left: 0;
    width: 100%;
    background: rgba(0,0,0,0.7);
    pointer-events: none;
  }
  #adBtn {
    position: absolute;
    top: 70px; left: 10px;
    padding: 8px 14px;
    font-size: 13px;
    font-weight: bold;
    background: #f39c12;
    color: #fff;
    border: 2px solid #d68910;
    border-radius: 5px;
    cursor: pointer;
    pointer-events: auto;
    transition: background 0.2s;
  }
  #adBtn:hover:not(:disabled) { background: #e67e22; }
  #adBtn:disabled { background: #7f8c8d; cursor: not-allowed; opacity: 0.6; }
  #upgradeMenu {
    position: absolute;
    top: 50%; left: 50%;
    transform: translate(-50%, -50%);
    background: rgba(0,0,0,0.95);
    padding: 30px;
    border-radius: 12px;
    border: 3px solid #f1c40f;
    z-index: 20;
  }
  #upgradeMenu.hidden { display: none; }
  #upgradeMenu h2 { text-align: center; margin-bottom: 20px; }
  .upgrade-cards { display: flex; gap: 15px; }
  .upgrade-card {
    width: 180px;
    padding: 18px;
    background: #2c3e50;
    border: 2px solid #34495e;
    border-radius: 8px;
    cursor: pointer;
    transition: all 0.2s;
  }
  .upgrade-card:hover {
    background: #34495e;
    border-color: #f1c40f;
    transform: translateY(-5px);
  }
  .upgrade-title { font-size: 17px; font-weight: bold; color: #f1c40f; margin-bottom: 8px; }
  .upgrade-desc { font-size: 13px; color: #ecf0f1; line-height: 1.4; }
  #waveAnnounce {
    position: absolute;
    top: 40%; left: 50%;
    transform: translate(-50%, -50%);
    font-size: 48px;
    font-weight: bold;
    color: #f1c40f;
    text-shadow: 3px 3px 0 #000;
    pointer-events: none;
    opacity: 0;
    transition: opacity 0.5s;
    z-index: 6;
  }
  #waveAnnounce.show { opacity: 1; }
  #nameModal input {
    padding: 10px 15px;
    font-size: 18px;
    width: 280px;
    border-radius: 5px;
    border: 2px solid #555;
    background: #222;
    color: #fff;
    text-align: center;
    outline: none;
  }
  #nameModal input:focus { border-color: #f1c40f; }
  @keyframes pulse {
    0%, 100% { transform: scale(1); }
    50% { transform: scale(1.05); }
  }
  #recordsList table {
    width: 100%;
    border-collapse: collapse;
  }
  #recordsList th {
    color: #f1c40f;
    font-size: 12px;
    text-align: left;
    padding: 4px 6px;
    border-bottom: 1px solid #555;
  }
  #recordsList td {
    padding: 4px 6px;
    color: #ecf0f1;
    font-size: 13px;
    border-bottom: 1px solid #333;
  }
  #recordsList tr:first-child td { color: #f1c40f; font-weight: bold; }
  #recordsList tr:nth-child(2) td { color: #bdc3c7; }
  #recordsList tr:nth-child(3) td { color: #cd7f32; }
</style>
</head>
<body>
<div id="gameContainer">
  <canvas id="gameCanvas" width="800" height="600"></canvas>

  <!-- Стартовое меню -->
  <div id="startScreen" class="screen">
    <h1 style="color:#f1c40f;">BUNKER DEFENSE</h1>
    <p style="font-size:20px; margin-bottom:10px;">Отстреливайся от волн врагов из укрытия!</p>
    <button class="btn" id="playBtn">ИГРАТЬ</button>
    <div id="recordsBlock" style="
      margin-top:25px; padding:15px 25px;
      background:rgba(0,0,0,0.6); border-radius:8px;
      border:2px solid #555; min-width:340px;
    ">
      <h3 style="color:#f1c40f; margin-bottom:10px; text-align:center;">🏆 РЕКОРДЫ</h3>
      <div id="recordsList" style="font-size:14px; line-height:1.8;">
        <p style="color:#888; text-align:center;">Пока пусто...</p>
      </div>
    </div>
    <div class="controls">
      <div><b>1-4</b> — выбор оружия</div>
      <div><b>Space</b> — граната | <b>Q</b> — замедление | <b>E</b> — ремонт</div>
      <div>Стрельба — автоматическая</div>
      <div style="margin-top:8px; color:#f39c12;">📺 Реклама — уничтожить всех врагов</div>
      <div style="color:#aaa; font-size:12px;">💡 Двойной клик по оружию — дать ему имя</div>
    </div>
  </div>

  <!-- Game Over -->
  <div id="gameOverScreen" class="screen hidden">
    <h1 style="color:#e74c3c;">ПОРАЖЕНИЕ</h1>
    <p id="finalScore" style="font-size:22px;">Счёт: 0</p>
    <p id="finalWave">Волн пройдено: 0</p>
    <p id="finalKills">Врагов убито: 0</p>
    <div id="newRecordBadge" class="hidden" style="
      margin-top:15px; padding:8px 20px;
      background:#f39c12; color:#fff; font-weight:bold;
      border-radius:5px; font-size:18px;
      animation: pulse 1s infinite;
    ">🏆 НОВЫЙ РЕКОРД!</div>
    <button class="btn red" id="restartBtn">НАЧАТЬ ЗАНОВО</button>
    <button class="btn" id="menuBtn" style="background:#34495e; box-shadow:0 4px 0 #2c3e50;">В МЕНЮ</button>
  </div>

  <!-- Реклама -->
  <div id="adModal" class="screen hidden" style="background:rgba(0,0,0,0.95); z-index:30;">
    <h2 style="color:#f39c12;">📺 РЕКЛАМА</h2>
    <p id="adTimer" style="font-size:96px; font-weight:bold; color:#f1c40f; margin:20px 0;">5</p>
    <p style="color:#aaa;">Подождите окончания ролика...</p>
    <p style="color:#f39c12; margin-top:15px;">🎁 Награда: уничтожение всех врагов!</p>
    <p style="color:#666; font-size:12px; margin-top:15px;">(это имитация рекламы, без перехода на сайт)</p>
  </div>

  <!-- Имя оружия -->
  <div id="nameModal" class="screen hidden" style="background:rgba(0,0,0,0.95); z-index:30;">
    <h2>✏️ Назовите своё оружие</h2>
    <p style="color:#aaa; margin-bottom:10px;">Разгадай ребус 🔥</p>
    <div id="rebus" style="
      display:flex; align-items:center; justify-content:center;
      gap:8px; font-size:42px; margin-bottom:15px;
      padding:12px 20px; background:#1a1a1a; border-radius:8px;
      border:2px dashed #f1c40f;
    ">
      <span title="око">👁️</span>
      <span style="font-size:24px; color:#666;">+</span>
      <span title="гусь">🦆</span>
      <span style="font-size:24px; color:#666;">+</span>
      <span title="око">👁️</span>
      <span style="font-size:24px; color:#666;">+</span>
      <span title="нить">🧵</span>
    </div>
    <p style="color:#888; font-size:12px; margin-bottom:10px;">(око + гусь + око + нить = ?)</p>
    <input id="weaponNameInput" type="text" maxlength="20" placeholder="Имя оружия...">
    <div style="margin-top:20px; display:flex; gap:10px;">
      <button class="btn" id="confirmNameBtn">Подтвердить</button>
      <button class="btn red" id="cancelNameBtn">Отмена</button>
    </div>
  </div>

  <!-- HUD -->
  <div id="hud" class="hidden">
    <div id="healthBar" class="hud-bar">
      <div id="healthFill" class="bar-fill"></div>
      <div class="bar-text" id="healthText">100 / 100</div>
    </div>
    <div id="shieldBar" class="hud-bar">
      <div id="shieldFill" class="bar-fill"></div>
      <div class="bar-text" id="shieldText">50 / 50</div>
    </div>
    <button id="adBtn">📺 Реклама (+уничтожить всех)</button>
    <div id="waveInfo">Волна: 1</div>
    <div id="scoreInfo">
      <div id="scoreText">Счёт: 0</div>
      <div id="levelText">Уровень: 1</div>
      <div id="xpText" style="font-size:12px; color:#aaa;">XP: 0 / 10</div>
    </div>
    <div id="weaponInfo">
      <div id="weaponName">Пистолет</div>
      <div id="weaponKey">[1]</div>
    </div>
    <div id="abilities">
      <div class="ability" data-ability="0">
        <div>Граната</div>
        <div class="key">[Space]</div>
        <div class="charges" id="charges0">3</div>
        <div class="cooldown-overlay" id="cd0" style="height:0%"></div>
      </div>
      <div class="ability" data-ability="1">
        <div>Замедл.</div>
        <div class="key">[Q]</div>
        <div class="cooldown-overlay" id="cd1" style="height:0%"></div>
      </div>
      <div class="ability" data-ability="2">
        <div>Ремонт</div>
        <div class="key">[E]</div>
        <div class="cooldown-overlay" id="cd2" style="height:0%"></div>
      </div>
    </div>
  </div>

  <!-- Меню улучшений -->
  <div id="upgradeMenu" class="hidden">
    <h2>Выберите улучшение</h2>
    <div class="upgrade-cards" id="upgradeCards"></div>
  </div>

  <div id="waveAnnounce"></div>
</div>

<script>
(() => {
  const canvas = document.getElementById('gameCanvas');
  const ctx = canvas.getContext('2d');
  const W = canvas.width, H = canvas.height;
  const CX = W / 2, CY = H / 2;

  // --- DOM ---
  const startScreen = document.getElementById('startScreen');
  const gameOverScreen = document.getElementById('gameOverScreen');
  const hud = document.getElementById('hud');
  const upgradeMenu = document.getElementById('upgradeMenu');
  const upgradeCards = document.getElementById('upgradeCards');
  const waveAnnounce = document.getElementById('waveAnnounce');
  const adModal = document.getElementById('adModal');
  const nameModal = document.getElementById('nameModal');

  const healthFill = document.getElementById('healthFill');
  const shieldFill = document.getElementById('shieldFill');
  const healthText = document.getElementById('healthText');
  const shieldText = document.getElementById('shieldText');
  const waveInfo = document.getElementById('waveInfo');
  const scoreText = document.getElementById('scoreText');
  const levelText = document.getElementById('levelText');
  const xpText = document.getElementById('xpText');
  const weaponNameEl = document.getElementById('weaponName');
  const weaponKeyEl = document.getElementById('weaponKey');
  const adBtn = document.getElementById('adBtn');

  // --- Состояния игры ---
  const STATE = { MENU: 'menu', PLAYING: 'playing', UPGRADE: 'upgrade', GAMEOVER: 'gameover' };
  let state = STATE.MENU;

  // --- Игрок ---
  const player = {
    x: CX, y: CY, radius: 22,
    health: 100, maxHealth: 100,
    shield: 50, maxShield: 50,
    shieldRegen: 0.25,
    weapons: [
      { name: 'Пистолет', customName: null, damage: 10, fireRate: 333, range: 300, piercing: 1, unlocked: true, key: '1', pellets: 1, spread: 0 },
      { name: 'Дробовик', customName: null, damage: 5, fireRate: 900, range: 200, piercing: 1, unlocked: false, key: '2', pellets: 5, spread: 30 },
      { name: 'Автомат', customName: null, damage: 7, fireRate: 125, range: 350, piercing: 1, unlocked: false, key: '3', pellets: 1, spread: 0 },
      { name: 'Снайперка', customName: null, damage: 50, fireRate: 1800, range: 500, piercing: 3, unlocked: false, key: '4', pellets: 1, spread: 0 }
    ],
    currentWeapon: 0,
    lastShot: 0,
    abilities: [
      { name: 'Граната', cooldown: 10000, lastUsed: -10000, charges: 3, maxCharges: 3, unlocked: true },
      { name: 'Замедление', cooldown: 20000, lastUsed: -20000, duration: 3000, active: false, activeUntil: 0, unlocked: true },
      { name: 'Ремонт', cooldown: 30000, lastUsed: -30000, unlocked: false }
    ],
    damageFlash: 0
  };

  // --- Сущности ---
  let enemies = [];
  let projectiles = [];
  let enemyProjectiles = [];
  let particles = [];
  let explosions = [];

  // --- Волна ---
  let currentWave = 1;
  let score = 0;
  let totalKills = 0;
  let playerLevel = 1;
  let playerXP = 0;
  let xpToNext = 10;

  let waveQueue = [];
  let spawnTimer = 0;
  let waveActive = false;
  let waveStartTime = 0;

  // --- Тайминг ---
  let lastTime = performance.now();
  let gameTime = 0;

  // --- Реклама ---
  let adCooldownUntil = 0;
  let adWatching = false;
  let adTimerStart = 0;
  const AD_DURATION = 5000;
  const AD_COOLDOWN = 60000;

  // --- Имя оружия / режим "Огонь" ---
  let weaponIsFire = false;

  // --- Рекорды ---
  const RECORDS_KEY = 'bunkerDefenseRecords';
  const MAX_RECORDS = 10;

  function loadRecords() {
    try {
      const data = localStorage.getItem(RECORDS_KEY);
      return data ? JSON.parse(data) : [];
    } catch (e) { return []; }
  }

  function saveRecords(records) {
    try { localStorage.setItem(RECORDS_KEY, JSON.stringify(records)); }
    catch (e) {}
  }

  function addRecord(score, wave, kills) {
    const records = loadRecords();
    const record = {
      score,
      wave,
      kills,
      date: new Date().toLocaleDateString('ru-RU', { day: '2-digit', month: '2-digit' })
    };
    records.push(record);
    records.sort((a, b) => b.score - a.score);
    const trimmed = records.slice(0, MAX_RECORDS);
    saveRecords(trimmed);
    return trimmed[0].score === score && trimmed[0].wave === wave && trimmed[0].kills === kills;
  }

  function renderRecords() {
    const records = loadRecords();
    const list = document.getElementById('recordsList');
    if (records.length === 0) {
      list.innerHTML = '<p style="color:#888; text-align:center;">Пока пусто...</p>';
      return;
    }
    let html = '<table><thead><tr><th>#</th><th>Счёт</th><th>Волна</th><th>Убито</th><th>Дата</th></tr></thead><tbody>';
    records.forEach((r, i) => {
      html += `<tr><td>${i + 1}</td><td>${r.score}</td><td>${r.wave}</td><td>${r.kills}</td><td>${r.date}</td></tr>`;
    });
    html += '</tbody></table>';
    list.innerHTML = html;
  }

  // --- Ввод ---
  const keys = {};
  window.addEventListener('keydown', e => {
    keys[e.key.toLowerCase()] = true;
    if (state === STATE.PLAYING) handleKey(e.key.toLowerCase(), e);
  });
  window.addEventListener('keyup', e => { keys[e.key.toLowerCase()] = false; });

  function handleKey(key, e) {
    if (key >= '1' && key <= '4') {
      const idx = parseInt(key) - 1;
      if (player.weapons[idx].unlocked) {
        player.currentWeapon = idx;
        weaponIsFire = (player.weapons[idx].customName === 'Огонь');
        updateWeaponUI();
      }
    }
    if (key === ' ' || key === 'space') { e.preventDefault(); useAbility(0); }
    if (key === 'q') useAbility(1);
    if (key === 'e') useAbility(2);
  }

  document.querySelectorAll('.ability').forEach(el => {
    el.addEventListener('click', () => {
      if (state !== STATE.PLAYING) return;
      const idx = parseInt(el.dataset.ability);
      useAbility(idx);
    });
  });

  function useAbility(idx) {
    const ab = player.abilities[idx];
    const now = performance.now();
    if (!ab.unlocked) return;
    if (now - ab.lastUsed < ab.cooldown) return;
    if (idx === 0 && ab.charges <= 0) return;

    ab.lastUsed = now;

    if (idx === 0) {
      ab.charges--;
      createExplosion(player.x, player.y, 100, 40);
    } else if (idx === 1) {
      ab.active = true;
      ab.activeUntil = now + ab.duration;
    } else if (idx === 2) {
      player.shield = Math.min(player.maxShield, player.shield + 30);
      createParticles(player.x, player.y, '#3498db', 15);
    }
    updateHealthUI();
  }

  // --- Типы врагов ---
  const ENEMY_TYPES = {
    grunt:   { health: 20, damage: 10, speed: 90,  radius: 15, color: '#e74c3c', xp: 1 },
    runner:  { health: 10, damage: 5,  speed: 150, radius: 12, color: '#f39c12', xp: 2, zigzag: true },
    tank:    { health: 80, damage: 25, speed: 48,  radius: 25, color: '#c0392b', xp: 5 },
    shooter: { health: 15, damage: 5,  speed: 60,  radius: 15, color: '#9b59b6', xp: 3, shoots: true },
    boss:    { health: 500, damage: 40, speed: 60, radius: 40, color: '#1a1a1a', xp: 20, isBoss: true }
  };

  function spawnEnemy(type) {
    const t = ENEMY_TYPES[type];
    const angle = Math.random() * Math.PI * 2;
    const dist = 450;
    const healthMult = 1 + (currentWave - 1) * 0.1;
    const speedMult = Math.pow(1.25, currentWave - 1);

    enemies.push({
      type,
      x: player.x + Math.cos(angle) * dist,
      y: player.y + Math.sin(angle) * dist,
      vx: 0, vy: 0,
      radius: t.radius,
      health: t.health * healthMult,
      maxHealth: t.health * healthMult,
      damage: t.damage,
      speed: t.speed * speedMult,
      color: t.color,
      xp: t.xp,
      zigzag: t.zigzag || false,
      shoots: t.shoots || false,
      isBoss: t.isBoss || false,
      lastShot: 0,
      zigzagPhase: Math.random() * Math.PI * 2,
      bobPhase: Math.random() * Math.PI * 2,
      hitFlash: 0,
      bossDashCd: 0,
      bossAoeCd: 0
    });
  }

  function buildWaveQueue(waveNum) {
    const queue = [];
    let g = 0, r = 0, t = 0, s = 0, b = 0;

    if (waveNum <= 3) {
      g = 10 + (waveNum - 1) * 5;
    } else if (waveNum <= 6) {
      const total = 25 + (waveNum - 4) * 5;
      g = Math.floor(total * 0.7);
      r = Math.floor(total * 0.2);
      t = total - g - r;
    } else if (waveNum <= 9) {
      const total = 40 + (waveNum - 7) * 5;
      g = Math.floor(total * 0.5);
      r = Math.floor(total * 0.25);
      t = Math.floor(total * 0.15);
      s = total - g - r - t;
    } else if (waveNum === 10) {
      g = 18; r = 6; t = 6; b = 1;
    } else {
      const total = 50 + (waveNum - 10) * 5;
      g = Math.floor(total * 0.5);
      r = Math.floor(total * 0.25);
      t = Math.floor(total * 0.15);
      s = Math.floor(total * 0.1);
      b = waveNum % 5 === 0 ? 1 : 0;
    }

    const countMult = Math.pow(1.25, waveNum - 1);
    g = Math.max(g, Math.floor(g * countMult));
    r = Math.max(r, Math.floor(r * countMult));
    t = Math.max(t, Math.floor(t * countMult));
    s = Math.max(s, Math.floor(s * countMult));

    for (let i = 0; i < g; i++) queue.push('grunt');
    for (let i = 0; i < r; i++) queue.push('runner');
    for (let i = 0; i < t; i++) queue.push('tank');
    for (let i = 0; i < s; i++) queue.push('shooter');
    for (let i = 0; i < b; i++) queue.push('boss');

    const bosses = queue.filter(x => x === 'boss');
    const others = queue.filter(x => x !== 'boss');
    for (let i = others.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [others[i], others[j]] = [others[j], others[i]];
    }
    return [...others, ...bosses];
  }

  function startWave(n) {
    currentWave = n;
    waveQueue = buildWaveQueue(n);
    spawnTimer = 0;
    waveActive = true;
    waveStartTime = performance.now();
    announceWave(n);
    updateWaveUI();
  }

  function announceWave(text) {
    const content = typeof text === 'number'
      ? (text % 5 === 0 ? `ВОЛНА ${text} — БОСС!` : `ВОЛНА ${text}`)
      : text;
    waveAnnounce.textContent = content;
    waveAnnounce.classList.add('show');
    setTimeout(() => waveAnnounce.classList.remove('show'), 1800);
  }

  function createProjectile(x, y, angle, damage, piercing, speed = 480) {
    projectiles.push({
      x, y,
      vx: Math.cos(angle) * speed,
      vy: Math.sin(angle) * speed,
      damage,
      piercing,
      radius: 4,
      life: 1.5,
      hitEnemies: new Set()
    });
  }

  function createEnemyProjectile(x, y, angle, damage) {
    enemyProjectiles.push({
      x, y,
      vx: Math.cos(angle) * 240,
      vy: Math.sin(angle) * 240,
      damage,
      radius: 5,
      life: 3
    });
  }

  function createExplosion(x, y, radius, damage) {
    explosions.push({ x, y, radius: 0, maxRadius: radius, life: 0.4, maxLife: 0.4 });
    for (let i = enemies.length - 1; i >= 0; i--) {
      const e = enemies[i];
      const dx = e.x - x, dy = e.y - y;
      const dist = Math.hypot(dx, dy);
      if (dist < radius + e.radius) {
        damageEnemy(i, damage);
      }
    }
    for (let i = 0; i < 24; i++) {
      const a = (Math.PI * 2 * i) / 24;
      const sp = 100 + Math.random() * 150;
      particles.push({
        x, y,
        vx: Math.cos(a) * sp,
        vy: Math.sin(a) * sp,
        life: 0.6, maxLife: 0.6,
        color: '#f39c12',
        radius: 4 + Math.random() * 3
      });
    }
  }

  function createParticles(x, y, color, count) {
    for (let i = 0; i < count; i++) {
      const a = Math.random() * Math.PI * 2;
      const sp = 50 + Math.random() * 150;
      particles.push({
        x, y,
        vx: Math.cos(a) * sp,
        vy: Math.sin(a) * sp,
        life: 0.5, maxLife: 0.5,
        color,
        radius: 2 + Math.random() * 2
      });
    }
  }

  function createFirework(x, y) {
    for (let i = 0; i < 35; i++) {
      const a = Math.random() * Math.PI * 2;
      const sp = 120 + Math.random() * 280;
      const hue = Math.floor(Math.random() * 360);
      particles.push({
        x, y,
        vx: Math.cos(a) * sp,
        vy: Math.sin(a) * sp - 60,
        life: 0.9 + Math.random() * 0.5,
        maxLife: 1.4,
        color: `hsl(${hue}, 100%, 60%)`,
        radius: 3 + Math.random() * 3,
        firework: true
      });
    }
  }

  function damageEnemy(idx, dmg) {
    const e = enemies[idx];
    if (!e) return;
    e.health -= dmg;
    e.hitFlash = 0.1;
    createParticles(e.x, e.y, e.color, 3);
    if (e.health <= 0) {
      killEnemy(idx);
    }
  }

  function killEnemy(idx) {
    const e = enemies[idx];
    if (!e) return;

    if (weaponIsFire) {
      createFirework(e.x, e.y);
    } else {
      createParticles(e.x, e.y, e.color, 12);
    }

    score += e.damage * 10;
    totalKills++;
    playerXP += e.xp;
    checkLevelUp();
    enemies.splice(idx, 1);
  }

  function checkLevelUp() {
    while (playerXP >= xpToNext) {
      playerXP -= xpToNext;
      playerLevel++;
      xpToNext = Math.floor(10 * Math.pow(playerLevel, 1.5));
    }
  }

  function findNearestEnemy() {
    let nearest = null;
    let minDist = Infinity;
    for (let i = 0; i < enemies.length; i++) {
      const e = enemies[i];
      const dx = e.x - player.x, dy = e.y - player.y;
      const d = dx * dx + dy * dy;
      if (d < minDist) { minDist = d; nearest = e; }
    }
    return nearest;
  }

  function tryShoot() {
    const w = player.weapons[player.currentWeapon];
    const now = performance.now();
    if (now - player.lastShot < w.fireRate) return;

    if (w.name === 'Снайперка') {
      const target = findNearestEnemy();
      if (!target) return;
      const dx = target.x - player.x, dy = target.y - player.y;
      const dist = Math.hypot(dx, dy);
      if (dist > w.range) return;
      player.lastShot = now;
      const angle = Math.atan2(dy, dx);
      projectiles.push({
        x: player.x, y: player.y,
        vx: Math.cos(angle) * 900,
        vy: Math.sin(angle) * 900,
        damage: w.damage,
        piercing: w.piercing,
        radius: 6,
        life: 1.0,
        hitEnemies: new Set(),
        isSniper: true
      });
    } else if (w.pellets > 1) {
      const target = findNearestEnemy();
      if (!target) return;
      const dx = target.x - player.x, dy = target.y - player.y;
      const dist = Math.hypot(dx, dy);
      if (dist > w.range) return;
      player.lastShot = now;
      const baseAngle = Math.atan2(dy, dx);
      const spreadRad = (w.spread * Math.PI) / 180;
      for (let i = 0; i < w.pellets; i++) {
        const t = w.pellets === 1 ? 0 : (i / (w.pellets - 1) - 0.5);
        const a = baseAngle + t * spreadRad;
        createProjectile(player.x, player.y, a, w.damage, w.piercing, 540);
      }
    } else {
      const target = findNearestEnemy();
      if (!target) return;
      const dx = target.x - player.x, dy = target.y - player.y;
      const dist = Math.hypot(dx, dy);
      if (dist > w.range) return;
      player.lastShot = now;
      const angle = Math.atan2(dy, dx);
      createProjectile(player.x, player.y, angle, w.damage, w.piercing);
    }
  }

  function update(dt) {
    updateAd();
    gameTime += dt;

    const slowActive = player.abilities[1].active && performance.now() < player.abilities[1].activeUntil;
    if (player.abilities[1].active && !slowActive) player.abilities[1].active = false;
    const slowMult = slowActive ? 0.5 : 1.0;

    if (waveActive && waveQueue.length > 0 && enemies.length < 50) {
      spawnTimer -= dt;
      if (spawnTimer <= 0) {
        const interval = currentWave <= 3 ? 2.0 : currentWave <= 6 ? 1.5 : 1.0;
        spawnTimer = interval;
        spawnEnemy(waveQueue.shift());
      }
    }

    tryShoot();

    for (let i = enemies.length - 1; i >= 0; i--) {
      const e = enemies[i];
      const dx = player.x - e.x, dy = player.y - e.y;
      const dist = Math.hypot(dx, dy);

      let nx = 0, ny = 0;
      if (dist > 0.01) { nx = dx / dist; ny = dy / dist; }

      if (e.shoots && dist < 200 && dist > 50) {
      } else if (e.zigzag) {
        e.zigzagPhase += dt * 5;
        const perpX = -ny, perpY = nx;
        const zig = Math.sin(e.zigzagPhase) * 60;
        e.x += (nx * e.speed + perpX * zig) * dt * slowMult;
        e.y += (ny * e.speed + perpY * zig) * dt * slowMult;
      } else {
        e.x += nx * e.speed * dt * slowMult;
        e.y += ny * e.speed * dt * slowMult;
      }

      e.bobPhase += dt * 5;
      if (e.hitFlash > 0) e.hitFlash -= dt;

      if (e.shoots) {
        e.lastShot -= dt;
        if (e.lastShot <= 0 && dist < 250 && dist > 30) {
          e.lastShot = 2.0;
          const a = Math.atan2(-dy, -dx);
          createEnemyProjectile(e.x, e.y, a, 15);
        }
      }

      if (e.isBoss) {
        e.bossDashCd -= dt;
        e.bossAoeCd -= dt;
        if (e.bossAoeCd <= 0) {
          e.bossAoeCd = 5;
          createExplosion(e.x, e.y, 100, 20);
        }
        if (e.bossDashCd <= 0 && dist > 100) {
          e.bossDashCd = 8;
          e.x += nx * 80;
          e.y += ny * 80;
          createParticles(e.x, e.y, '#e74c3c', 10);
        }
      }

      for (let j = i - 1; j >= 0; j--) {
        const o = enemies[j];
        const ddx = e.x - o.x, ddy = e.y - o.y;
        const d2 = Math.hypot(ddx, ddy);
        const minD = e.radius + o.radius;
        if (d2 < minD && d2 > 0.01) {
          const push = (minD - d2) * 0.5;
          const pnx = ddx / d2, pny = ddy / d2;
          e.x += pnx * push;
          e.y += pny * push;
          o.x -= pnx * push;
          o.y -= pny * push;
        }
      }

      if (dist < e.radius + player.radius) {
        applyDamageToPlayer(e.damage);
        createParticles(e.x, e.y, e.color, 10);
        enemies.splice(i, 1);
        continue;
      }
    }

    for (let i = projectiles.length - 1; i >= 0; i--) {
      const p = projectiles[i];
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.life -= dt;

      let removed = false;
      for (let j = enemies.length - 1; j >= 0; j--) {
        const e = enemies[j];
        if (p.hitEnemies.has(j)) continue;
        const dx = p.x - e.x, dy = p.y - e.y;
        const d = Math.hypot(dx, dy);
        if (d < p.radius + e.radius) {
          p.hitEnemies.add(j);
          damageEnemy(j, p.damage);
          p.piercing--;
          if (p.piercing <= 0) {
            projectiles.splice(i, 1);
            removed = true;
            break;
          }
        }
      }
      if (removed) continue;

      if (p.life <= 0 || p.x < -50 || p.x > W + 50 || p.y < -50 || p.y > H + 50) {
        projectiles.splice(i, 1);
      }
    }

    for (let i = enemyProjectiles.length - 1; i >= 0; i--) {
      const p = enemyProjectiles[i];
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.life -= dt;

      const dx = p.x - player.x, dy = p.y - player.y;
      const d = Math.hypot(dx, dy);
      if (d < p.radius + player.radius) {
        applyDamageToPlayer(p.damage);
        enemyProjectiles.splice(i, 1);
        continue;
      }
      if (p.life <= 0 || p.x < -50 || p.x > W + 50 || p.y < -50 || p.y > H + 50) {
        enemyProjectiles.splice(i, 1);
      }
    }

    for (let i = particles.length - 1; i >= 0; i--) {
      const p = particles[i];
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      if (p.firework) {
        p.vy += 200 * dt;
        p.vx *= 0.98;
      } else {
        p.vx *= 0.92;
        p.vy *= 0.92;
      }
      p.life -= dt;
      if (p.life <= 0) particles.splice(i, 1);
    }

    for (let i = explosions.length - 1; i >= 0; i--) {
      const ex = explosions[i];
      ex.life -= dt;
      ex.radius = ex.maxRadius * (1 - ex.life / ex.maxLife);
      if (ex.life <= 0) explosions.splice(i, 1);
    }

    if (player.damageFlash > 0) player.damageFlash -= dt;

    if (waveActive && waveQueue.length === 0 && enemies.length === 0) {
      waveActive = false;
      endWave();
    }

    updateHUD();
  }

  function applyDamageToPlayer(dmg) {
    if (player.shield > 0) {
      const absorbed = Math.min(player.shield, dmg);
      player.shield -= absorbed;
      dmg -= absorbed;
    }
    if (dmg > 0) player.health -= dmg;
    player.damageFlash = 0.2;
    if (player.health <= 0) {
      player.health = 0;
      gameOver();
    }
    updateHealthUI();
  }

  function endWave() {
    player.shield = Math.min(player.maxShield, player.shield + player.maxShield * player.shieldRegen);
    player.abilities[0].charges = Math.min(player.abilities[0].maxCharges, player.abilities[0].charges + 1);

    if (currentWave === 3) { player.weapons[1].unlocked = true; showUnlock('ДРОБОВИК [2]'); }
    if (currentWave === 5) { player.weapons[2].unlocked = true; showUnlock('АВТОМАТ [3]'); }
    if (currentWave === 8) { player.weapons[3].unlocked = true; showUnlock('СНАЙПЕРКА [4]'); }
    if (currentWave === 10) { player.abilities[2].unlocked = true; showUnlock('РЕМОНТ [E]'); }

    updateHealthUI();
    showUpgradeMenu();
  }

  function showUnlock(text) {
    waveAnnounce.textContent = 'НОВОЕ: ' + text;
    waveAnnounce.classList.add('show');
    setTimeout(() => waveAnnounce.classList.remove('show'), 2000);
  }

  function startAd() {
    const now = performance.now();
    if (now < adCooldownUntil) return;
    if (state !== STATE.PLAYING) return;
    if (enemies.length === 0 && waveQueue.length === 0) return;

    adWatching = true;
    adTimerStart = now;
    adModal.classList.remove('hidden');
    document.getElementById('adTimer').textContent = '5';
  }

  function updateAd() {
    if (!adWatching) return;
    const elapsed = performance.now() - adTimerStart;
    const remaining = Math.max(0, Math.ceil((AD_DURATION - elapsed) / 1000));
    document.getElementById('adTimer').textContent = remaining;

    if (elapsed >= AD_DURATION) {
      adWatching = false;
      adModal.classList.add('hidden');
      adCooldownUntil = performance.now() + AD_COOLDOWN;

      let killed = 0;
      for (let i = enemies.length - 1; i >= 0; i--) {
        const e = enemies[i];
        if (weaponIsFire) {
          createFirework(e.x, e.y);
        } else {
          createExplosion(e.x, e.y, 40, 1000);
        }
        score += e.damage * 10;
        totalKills++;
        playerXP += e.xp;
        killed++;
      }
      enemies = [];
      checkLevelUp();
      announceWave(`📺 УНИЧТОЖЕНО: ${killed}`);
    }
  }

  function openWeaponNameModal() {
    if (state !== STATE.PLAYING) return;
    nameModal.classList.remove('hidden');
    const input = document.getElementById('weaponNameInput');
    const w = player.weapons[player.currentWeapon];
    input.value = w.customName || '';
    setTimeout(() => { input.focus(); input.select(); }, 50);
  }

  function confirmWeaponName() {
    const input = document.getElementById('weaponNameInput');
    const name = input.value.trim();
    if (!name) return;

    const w = player.weapons[player.currentWeapon];
    w.customName = name;
    weaponIsFire = (name === 'Огонь');

    nameModal.classList.add('hidden');
    updateWeaponUI();

    if (weaponIsFire) {
      announceWave('🔥 РЕЖИМ ОГНЯ АКТИВИРОВАН! 🔥');
      for (let i = 0; i < 3; i++) {
        setTimeout(() => {
          createFirework(CX + (Math.random() - 0.5) * 200, CY + (Math.random() - 0.5) * 200);
        }, i * 200);
      }
    }
  }

  const UPGRADES = [
    { title: 'Урон +15%', desc: 'Увеличивает урон текущего оружия', apply: () => { player.weapons[player.currentWeapon].damage *= 1.15; } },
    { title: 'Скорострельность +15%', desc: 'Уменьшает время между выстрелами', apply: () => { player.weapons[player.currentWeapon].fireRate *= 0.85; } },
    { title: 'Дальность +30px', desc: 'Увеличивает радиус действия', apply: () => { player.weapons[player.currentWeapon].range += 30; } },
    { title: 'Пробитие +1', desc: 'Пули пробивают больше врагов', apply: () => { player.weapons[player.currentWeapon].piercing++; } },
    { title: 'Здоровье +25', desc: 'Увеличивает максимальное HP', apply: () => { player.maxHealth += 25; player.health += 25; } },
    { title: 'Щит +20', desc: 'Увеличивает максимальный щит', apply: () => { player.maxShield += 20; player.shield += 20; } },
    { title: 'Регенерация щита', desc: '+10% щита восстанавливается между волнами', apply: () => { player.shieldRegen += 0.1; } },
    { title: 'Быстрые гранаты', desc: '-20% перезарядка гранат', apply: () => { player.abilities[0].cooldown *= 0.8; } },
    { title: '+1 граната', desc: 'Максимум гранат увеличен', apply: () => { player.abilities[0].maxCharges++; player.abilities[0].charges++; } }
  ];

  function showUpgradeMenu() {
    state = STATE.UPGRADE;
    upgradeCards.innerHTML = '';
    const pool = [...UPGRADES];
    const selected = [];
    for (let i = 0; i < 3 && pool.length > 0; i++) {
      const idx = Math.floor(Math.random() * pool.length);
      selected.push(pool.splice(idx, 1)[0]);
    }
    selected.forEach(upg => {
      const card = document.createElement('div');
      card.className = 'upgrade-card';
      card.innerHTML = `<div class="upgrade-title">${upg.title}</div><div class="upgrade-desc">${upg.desc}</div>`;
      card.onclick = () => {
        upg.apply();
        upgradeMenu.classList.add('hidden');
        startWave(currentWave + 1);
        state = STATE.PLAYING;
      };
      upgradeCards.appendChild(card);
    });
    upgradeMenu.classList.remove('hidden');
  }

  function updateHealthUI() {
    const hpPct = Math.max(0, player.health / player.maxHealth * 100);
    const shPct = Math.max(0, player.shield / player.maxShield * 100);
    healthFill.style.width = hpPct + '%';
    shieldFill.style.width = shPct + '%';
    healthText.textContent = `${Math.ceil(player.health)} / ${player.maxHealth}`;
    shieldText.textContent = `${Math.ceil(player.shield)} / ${player.maxShield}`;
  }

  function updateWeaponUI() {
    const w = player.weapons[player.currentWeapon];
    const displayName = w.customName || w.name;
    weaponNameEl.textContent = displayName + (weaponIsFire ? ' 🔥' : '');
    weaponKeyEl.textContent = `[${w.key}]`;
  }

  function updateWaveUI() {
    waveInfo.textContent = `Волна: ${currentWave}`;
  }

  function updateHUD() {
    const now = performance.now();
    scoreText.textContent = `Счёт: ${score}`;
    levelText.textContent = `Уровень: ${playerLevel}`;
    xpText.textContent = `XP: ${playerXP} / ${xpToNext}`;

    player.abilities.forEach((ab, i) => {
      const el = document.querySelector(`.ability[data-ability="${i}"]`);
      const cdEl = document.getElementById('cd' + i);
      const elapsed = now - ab.lastUsed;
      const remaining = Math.max(0, ab.cooldown - elapsed);
      const pct = (remaining / ab.cooldown) * 100;
      cdEl.style.height = pct + '%';
      if (!ab.unlocked) el.classList.add('locked');
      else el.classList.remove('locked');
    });
    document.getElementById('charges0').textContent = player.abilities[0].charges;

    if (state !== STATE.PLAYING || adWatching) {
      adBtn.disabled = true;
    } else if (now < adCooldownUntil) {
      adBtn.disabled = true;
      const sec = Math.ceil((adCooldownUntil - now) / 1000);
      adBtn.textContent = `📺 Реклама (${sec}с)`;
    } else {
      adBtn.disabled = false;
      adBtn.textContent = '📺 Реклама (+уничтожить всех)';
    }
  }

  function render() {
    ctx.fillStyle = '#2a2a2a';
    ctx.fillRect(0, 0, W, H);

    ctx.strokeStyle = '#333';
    ctx.lineWidth = 1;
    for (let x = 0; x < W; x += 40) {
      ctx.beginPath();
      ctx.moveTo(x, 0); ctx.lineTo(x, H);
      ctx.stroke();
    }
    for (let y = 0; y < H; y += 40) {
      ctx.beginPath();
      ctx.moveTo(0, y); ctx.lineTo(W, y);
      ctx.stroke();
    }

    ctx.strokeStyle = 'rgba(255,255,255,0.05)';
    ctx.lineWidth = 2;
    [150, 250, 350, 450].forEach(r => {
      ctx.beginPath();
      ctx.arc(player.x, player.y, r, 0, Math.PI * 2);
      ctx.stroke();
    });

    const w = player.weapons[player.currentWeapon];
    ctx.strokeStyle = weaponIsFire ? 'rgba(255,100,50,0.25)' : 'rgba(241,196,15,0.15)';
    ctx.setLineDash([5, 5]);
    ctx.beginPath();
    ctx.arc(player.x, player.y, w.range, 0, Math.PI * 2);
    ctx.stroke();
    ctx.setLineDash([]);

    explosions.forEach(ex => {
      const alpha = ex.life / ex.maxLife;
      const grad = ctx.createRadialGradient(ex.x, ex.y, 0, ex.x, ex.y, ex.radius);
      grad.addColorStop(0, `rgba(255,200,50,${alpha})`);
      grad.addColorStop(0.5, `rgba(255,100,0,${alpha * 0.6})`);
      grad.addColorStop(1, `rgba(255,50,0,0)`);
      ctx.fillStyle = grad;
      ctx.beginPath();
      ctx.arc(ex.x, ex.y, ex.radius, 0, Math.PI * 2);
      ctx.fill();
    });

    enemies.forEach(e => {
      const bob = Math.sin(e.bobPhase) * 2;
      ctx.fillStyle = 'rgba(0,0,0,0.4)';
      ctx.beginPath();
      ctx.ellipse(e.x, e.y + e.radius + 3, e.radius * 0.8, e.radius * 0.3, 0, 0, Math.PI * 2);
      ctx.fill();

      ctx.fillStyle = e.hitFlash > 0 ? '#fff' : e.color;
      ctx.beginPath();
      ctx.arc(e.x, e.y + bob, e.radius, 0, Math.PI * 2);
      ctx.fill();
      ctx.strokeStyle = '#000';
      ctx.lineWidth = 2;
      ctx.stroke();

      const dx = player.x - e.x, dy = player.y - e.y;
      const d = Math.hypot(dx, dy) || 1;
      const eyeOff = e.radius * 0.3;
      const ex1 = e.x + (dx / d) * eyeOff - (dy / d) * eyeOff * 0.5;
      const ey1 = e.y + bob + (dy / d) * eyeOff + (dx / d) * eyeOff * 0.5;
      const ex2 = e.x + (dx / d) * eyeOff + (dy / d) * eyeOff * 0.5;
      const ey2 = e.y + bob + (dy / d) * eyeOff - (dx / d) * eyeOff * 0.5;
      ctx.fillStyle = '#fff';
      ctx.beginPath(); ctx.arc(ex1, ey1, e.radius * 0.18, 0, Math.PI * 2); ctx.fill();
      ctx.beginPath(); ctx.arc(ex2, ey2, e.radius * 0.18, 0, Math.PI * 2); ctx.fill();
      ctx.fillStyle = '#000';
      ctx.beginPath(); ctx.arc(ex1, ey1, e.radius * 0.08, 0, Math.PI * 2); ctx.fill();
      ctx.beginPath(); ctx.arc(ex2, ey2, e.radius * 0.08, 0, Math.PI * 2); ctx.fill();

      if (e.health < e.maxHealth) {
        const bw = e.radius * 2;
        const bh = 4;
        const bx = e.x - bw / 2;
        const by = e.y - e.radius - 10;
        ctx.fillStyle = '#000';
        ctx.fillRect(bx - 1, by - 1, bw + 2, bh + 2);
        ctx.fillStyle = '#555';
        ctx.fillRect(bx, by, bw, bh);
        ctx.fillStyle = '#2ecc71';
        ctx.fillRect(bx, by, bw * (e.health / e.maxHealth), bh);
      }

      if (e.isBoss) {
        ctx.fillStyle = '#f1c40f';
        ctx.font = 'bold 12px Arial';
        ctx.textAlign = 'center';
        ctx.fillText('BOSS', e.x, e.y - e.radius - 15);
      }
    });

    ctx.fillStyle = '#5d4e37';
    ctx.beginPath();
    ctx.arc(player.x, player.y, player.radius + 8, 0, Math.PI * 2);
    ctx.fill();
    ctx.strokeStyle = '#3d3224';
    ctx.lineWidth = 3;
    ctx.stroke();

    for (let i = 0; i < 8; i++) {
      const a = (Math.PI * 2 * i) / 8;
      const bx = player.x + Math.cos(a) * (player.radius + 8);
      const by = player.y + Math.sin(a) * (player.radius + 8);
      ctx.fillStyle = '#8b6f47';
      ctx.beginPath();
      ctx.arc(bx, by, 6, 0, Math.PI * 2);
      ctx.fill();
      ctx.strokeStyle = '#5d4e37';
      ctx.lineWidth = 1;
      ctx.stroke();
    }

    ctx.fillStyle = weaponIsFire ? '#ff6b35' : '#4a90e2';
    ctx.beginPath();
    ctx.arc(player.x, player.y, player.radius, 0, Math.PI * 2);
    ctx.fill();
    ctx.strokeStyle = weaponIsFire ? '#c44520' : '#2c5f9e';
    ctx.lineWidth = 3;
    ctx.stroke();

    const target = findNearestEnemy();
    let gunAngle = 0;
    if (target) {
      gunAngle = Math.atan2(target.y - player.y, target.x - player.x);
    }
    ctx.save();
    ctx.translate(player.x, player.y);
    ctx.rotate(gunAngle);
    ctx.fillStyle = weaponIsFire ? '#8b2500' : '#2c3e50';
    ctx.fillRect(10, -4, 20, 8);
    ctx.strokeStyle = '#000';
    ctx.lineWidth = 1;
    ctx.strokeRect(10, -4, 20, 8);
    ctx.restore();

    projectiles.forEach((p, idx) => {
      if (weaponIsFire) {
        const hue = (gameTime * 360 + idx * 30) % 360;
        const color = `hsl(${hue}, 100%, 60%)`;
        const grad = ctx.createRadialGradient(p.x, p.y, 0, p.x, p.y, 16);
        grad.addColorStop(0, `hsla(${hue}, 100%, 70%, 0.9)`);
        grad.addColorStop(1, `hsla(${hue}, 100%, 50%, 0)`);
        ctx.fillStyle = grad;
        ctx.beginPath();
        ctx.arc(p.x, p.y, 16, 0, Math.PI * 2);
        ctx.fill();

        ctx.fillStyle = color;
        ctx.beginPath();
        ctx.arc(p.x, p.y, p.radius + 1, 0, Math.PI * 2);
        ctx.fill();
        ctx.strokeStyle = '#fff';
        ctx.lineWidth = 1.5;
        ctx.stroke();

        if (Math.random() < 0.6) {
          particles.push({
            x: p.x + (Math.random() - 0.5) * 4,
            y: p.y + (Math.random() - 0.5) * 4,
            vx: (Math.random() - 0.5) * 30,
            vy: (Math.random() - 0.5) * 30,
            life: 0.3, maxLife: 0.3,
            color: `hsl(${(hue + Math.random() * 60) % 360}, 100%, 60%)`,
            radius: 2 + Math.random() * 2
          });
        }
      } else {
        const grad = ctx.createRadialGradient(p.x, p.y, 0, p.x, p.y, 12);
        grad.addColorStop(0, 'rgba(255,255,150,0.8)');
        grad.addColorStop(1, 'rgba(255,200,0,0)');
        ctx.fillStyle = grad;
        ctx.beginPath();
        ctx.arc(p.x, p.y, 12, 0, Math.PI * 2);
        ctx.fill();

        ctx.fillStyle = p.isSniper ? '#e74c3c' : '#f1c40f';
        ctx.beginPath();
        ctx.arc(p.x, p.y, p.radius, 0, Math.PI * 2);
        ctx.fill();
        ctx.strokeStyle = '#fff';
        ctx.lineWidth = 1;
        ctx.stroke();
      }
    });

    enemyProjectiles.forEach(p => {
      ctx.fillStyle = '#9b59b6';
      ctx.beginPath();
      ctx.arc(p.x, p.y, p.radius, 0, Math.PI * 2);
      ctx.fill();
      ctx.strokeStyle = '#fff';
      ctx.lineWidth = 1;
      ctx.stroke();
    });

    particles.forEach(p => {
      const alpha = p.life / p.maxLife;
      ctx.fillStyle = p.color;
      ctx.globalAlpha = alpha;
      ctx.beginPath();
      ctx.arc(p.x, p.y, p.radius * alpha, 0, Math.PI * 2);
      ctx.fill();
    });
    ctx.globalAlpha = 1;

    if (player.damageFlash > 0) {
      ctx.fillStyle = `rgba(231,76,60,${player.damageFlash * 1.5})`;
      ctx.fillRect(0, 0, W, H);
    }

    if (player.abilities[1].active) {
      ctx.fillStyle = 'rgba(180,130,60,0.15)';
      ctx.fillRect(0, 0, W, H);
    }

    if (weaponIsFire) {
      const grad = ctx.createRadialGradient(CX, CY, 200, CX, CY, 500);
      grad.addColorStop(0, 'rgba(255,100,0,0)');
      grad.addColorStop(1, 'rgba(255,50,0,0.15)');
      ctx.fillStyle = grad;
      ctx.fillRect(0, 0, W, H);
    }
  }

  function loop(now) {
    const dt = Math.min(0.05, (now - lastTime) / 1000);
    lastTime = now;

    if (state === STATE.PLAYING) {
      update(dt);
      render();
    } else if (state === STATE.UPGRADE) {
      render();
    } else if (state === STATE.MENU || state === STATE.GAMEOVER) {
      ctx.fillStyle = '#2a2a2a';
      ctx.fillRect(0, 0, W, H);
    }

    requestAnimationFrame(loop);
  }

  function startGame() {
    document.getElementById('newRecordBadge').classList.add('hidden');
    resetGame();
    startScreen.classList.add('hidden');
    gameOverScreen.classList.add('hidden');
    hud.classList.remove('hidden');
    state = STATE.PLAYING;
    startWave(1);
    updateHealthUI();
    updateWeaponUI();
  }

  function resetGame() {
    player.health = 100; player.maxHealth = 100;
    player.shield = 50; player.maxShield = 50;
    player.shieldRegen = 0.25;
    player.weapons.forEach((w, i) => {
      w.unlocked = i === 0;
      w.customName = null;
      if (i === 0) { w.damage = 10; w.fireRate = 333; w.range = 300; w.piercing = 1; }
      if (i === 1) { w.damage = 5; w.fireRate = 900; w.range = 200; w.piercing = 1; }
      if (i === 2) { w.damage = 7; w.fireRate = 125; w.range = 350; w.piercing = 1; }
      if (i === 3) { w.damage = 50; w.fireRate = 1800; w.range = 500; w.piercing = 3; }
    });
    player.currentWeapon = 0;
    player.abilities[0] = { name: 'Граната', cooldown: 10000, lastUsed: -10000, charges: 3, maxCharges: 3, unlocked: true };
    player.abilities[1] = { name: 'Замедление', cooldown: 20000, lastUsed: -20000, duration: 3000, active: false, activeUntil: 0, unlocked: true };
    player.abilities[2] = { name: 'Ремонт', cooldown: 30000, lastUsed: -30000, unlocked: false };
    player.damageFlash = 0;

    enemies = []; projectiles = []; enemyProjectiles = []; particles = []; explosions = [];
    currentWave = 1; score = 0; totalKills = 0;
    playerLevel = 1; playerXP = 0; xpToNext = 10;
    waveQueue = []; waveActive = false;

    weaponIsFire = false;
    adCooldownUntil = 0;
    adWatching = false;
  }

  function gameOver() {
    state = STATE.GAMEOVER;
    hud.classList.add('hidden');
    upgradeMenu.classList.add('hidden');
    document.getElementById('finalScore').textContent = `Счёт: ${score}`;
    document.getElementById('finalWave').textContent = `Волн пройдено: ${currentWave - 1}`;
    document.getElementById('finalKills').textContent = `Врагов убито: ${totalKills}`;
    gameOverScreen.classList.remove('hidden');

    const isNewRecord = addRecord(score, currentWave - 1, totalKills);
    const badge = document.getElementById('newRecordBadge');
    if (isNewRecord && score > 0) {
      badge.classList.remove('hidden');
    } else {
      badge.classList.add('hidden');
    }
  }

  function backToMenu() {
    state = STATE.MENU;
    gameOverScreen.classList.add('hidden');
    hud.classList.add('hidden');
    upgradeMenu.classList.add('hidden');
    startScreen.classList.remove('hidden');
    renderRecords();
  }

  document.getElementById('playBtn').onclick = startGame;
  document.getElementById('restartBtn').onclick = startGame;
  document.getElementById('menuBtn').onclick = backToMenu;

  adBtn.onclick = startAd;

  document.getElementById('weaponInfo').addEventListener('dblclick', openWeaponNameModal);
  document.getElementById('confirmNameBtn').onclick = confirmWeaponName;
  document.getElementById('cancelNameBtn').onclick = () => {
    nameModal.classList.add('hidden');
  };
  document.getElementById('weaponNameInput').addEventListener('keydown', e => {
    if (e.key === 'Enter') confirmWeaponName();
    if (e.key === 'Escape') nameModal.classList.add('hidden');
    e.stopPropagation();
  });

  renderRecords();
  requestAnimationFrame(loop);
})();
</script>
</body>
</html>
