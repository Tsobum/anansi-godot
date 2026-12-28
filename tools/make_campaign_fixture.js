// Records whole games of the HTML build, played by a simple bot, so tests/test_campaign.gd can replay every order in Godot.
// Usage: NODE_PATH=<playwright> node tools/make_campaign_fixture.js ../anansi/dist/index.html [id]
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');

function page_fns() { // runs in the page
  const r3 = v => Math.round(v * 1e3) / 1e3, KEY = k => k.toLowerCase().replace(/ /g, '_');
  const heroIn = h => ({ cls: h.cls, sub: h.sub || null, name: h.name, stats: h.stats, level: h.level, xp: h.xp, units: h.unitCount, gear: h.gear || {}, hp: h.hp, max_hp: h.maxHp, x: h.x, y: h.y, cd: h.abilityCd, job: h.learnedJob, free: !!h.exemptPopCap, cost: h.hireCost, waits: h.tavernTicksLeft });
  const born = generateHero; window.generateHero = (...a) => { const h = born(...a); h.wanderTarget = { x: 1e9, y: 1e9 }; h.at0 = [h.x, h.y]; return h; };
  window.play = j => {
    __reseed(j.seed); state = createInitialState(); window.state = state; let s = state;
    s.paused = false; s.guideSeen = s.sanctGuideSeen = s.tutFarmDone = true; window.setTimeout = () => 0;
    Object.assign(s, j.start || {});
    for (const r of s.rockNodes) { r.x = snapTile(r.x); r.y = snapTile(r.y); } // the HTML rock lies off the grid; Godot keeps it on a tile
    if (j.wave) s.raid.waveNum = j.wave;
    for (let i = 0; i < (j.army || 0); i++) { // a veteran warband, for the later cycles
      const ids = ['Fighter', 'Cleric', 'Mage', 'Archer', 'Thief', 'Fighter'], h = generateHero(s, ids[i % 6], i % 3 === 0); if (i % 6 === 2 && s.subclass) makePathHero(h, s.subclass); setHeroLevel(h, 17 + i % 4); h.unitCount = 12 + i % 5; h.at0 = [h.x, h.y]; s.heroes.push(h); }
    for (const h of s.heroes) { h.unitHp = h.unitHp || 0; syncHeroHp(h); h.hp = h.maxHp; }
    let seed = j.seed * 7919; const bot = () => { seed = (Math.imul(seed, 1103515245) + 12345) >>> 0; return (seed >>> 8) / 16777216; }, pick = a => a[Math.floor(bot() * a.length)];
    const tile = v => Math.floor((v + 512) / 32), B = () => s.buildings, H = h => s.heroes.indexOf(h);
    const start = { seed: j.seed, start: j.start || {}, lanes: roadDirsFor(s.terrainSeed), next: s.nextRaidDir, streak: s.classStreak && { ...s.classStreak }, heroes: s.heroes.map(heroIn), tavern: s.tavern.map(heroIn), board: s.availableQuests.map(q => q.id),
      buildings: B().map(b => ({ id: b.id, x: tile(b.x), y: tile(b.y), dur: b.durability, max: b.maxDurability })), trees: s.wildTrees.map(t => [t.x, t.y]), rocks: s.rockNodes.map(r => [tile(r.x), tile(r.y)]), rng: __rng() };
    const orders = [], trace = [], seen = {}; let frame = 0; const did = (...a) => { orders.push([frame, ...a]); seen[a[0]] = (seen[a[0]] || 0) + 1; };
    const free = b => { for (let i = 0; i < 60; i++) { const r = 3 + Math.floor(bot() * j.spread), a = bot() * 6.283, x = snapTile(Math.cos(a) * r * 32), y = snapTile(Math.sin(a) * r * 32); if (!tileBlockReason(s, x, y, { avoidRoad: true })) return [x, y]; } return null; };
    const onward = () => {
      if (s.victoryAchieved) { let k = null; window.showPathChoice = (c, cb) => { k = c === 2 ? pick(['forest_ranger', 'fire_ranger', 'arctic_ranger']) : pick(['assassin', 'pirate', 'druid']); cb(k); }; continueCycle(); s.paused = false; did('cycle', k || ''); const g = s.heroes[s.heroes.length - 1]; g.unitHp = 0; syncHeroHp(g); } // HTML forgets the HP of a Gifted One's own unit
    };
    const orderUp = () => {
      onward();
      if (s.rankIndex >= 5 && !s.subclass) { const k = pick(['Paladin', 'Red Wizard', 'Astrologer']); s.subclass = k; const h = makePathHero(generateHero(s, k === 'Paladin' ? 'Fighter' : 'Mage', true), k); h.name = k + ' ' + h.name.split(' ').slice(-1)[0]; s.heroes.push(h); did('subclass', KEY(k)); }
      if (s.raid.active) { const up = s.heroes.filter(h => h.status === 'Active').length;
        if (s.potions > 0 && s.heroes.some(h => h.status === 'Active' && h.hp < h.maxHp * 0.3)) { usePotionInRaid(); did('potion'); }
        if (up < 2 && s.sanctuaryCharges > 0) { useSanctuarySpell(); did('sanctuary'); } }
      for (let n = 0; n < j.builds; n++) {
        const can = s.buildingsCatalog.filter(d => bldAvail(d) && s.gold >= d.cost[0] && d.id !== 'tree' && (d.id !== 'inn' || bot() < 0.5)); if (!can.length || B().length > j.most) break;
        const m = getTownModifiers(), want = j.ring && s.tick < 3 ? can.find(d => d.id === 'tower') : j.nofood ? can.filter(d => ['inn', 'keep', 'fighter_house', 'temple'].includes(d.id))[Math.floor(bot() * 4)] : m.netFood < 4 ? can.find(d => d.id === 'farm') : m.popCap - m.activePopUsed < 4 ? can.find(d => d.id === 'inn') : null, d = want || pick(can);
        const at = d.placement_rule === 'rock_node' ? s.rockNodes.filter(r => !r.occupiedBy).map(r => [r.x, r.y])[0] : free(d); if (!at) continue;
        placementMode = { bId: d.id }; const n0 = B().length; handleMapTap(at[0], at[1]); placementMode = null; if (B().length > n0) did('build', d.id, tile(at[0]), tile(at[1]));
      }
      const ups = B().filter(b => b.built && !b.upgrading && b.tier < 3 && b.id !== 'tree' && s.gold >= getBDef(b.id).cost[b.tier]);
      if (ups.length && bot() < 0.7) { const b = pick(ups); did('upgrade', B().indexOf(b)); upgradeBuilding(b.uid); }
      for (const h of [...s.tavern]) { const m = getTownModifiers(); if (s.heroes.length < j.heroes && s.gold >= hirePrice(h) && m.activePopUsed < m.popCap && !foodRanOut() && (m.netFood > 1 || j.greedy)) { did('hire', s.tavern.indexOf(h)); hireHero(h.id); } }
      const idle = s.heroes.filter(h => !h.managedBuildingUid), open = B().filter(b => b.built && !b.managerId); if (idle.length && open.length && bot() < 0.6) { const h = pick(idle), b = pick(open); did('assign', B().indexOf(b), H(h)); assignBuildingManager(b.uid, h.id); }
      if (bot() < 0.04) { const b = pick(B()); did('assign', B().indexOf(b), -1); assignBuildingManager(b.uid, null); }
      if (!j.wave && !s.raid.active && bot() < 0.05 && B().length > 6) { const b = pick(B()); demolishArmed = b.uid; demolishArmedAt = performance.now(); did('demolish', B().indexOf(b)); demolishBuilding(b.uid); }
      const go = (q, sh, target, least) => { const need = s.nextRaidTick - s.tick; const party = autoParty(q, sh, null, target); if (party.length < q.minH || s.food < q.foodCost) return; const pot = s.potions > 2, ch = questSuccessChance(q, party, getTownModifiers(), pot); if (ch < least) return;
        questPartySelection[q.id] = new Set(party.map(h => h.id)); questUsePotion[q.id] = pot; did(sh ? 'raze' : 'quest', q.id, party.map(H), pot ? 1 : 0, ch, target); dispatchQuest(q.id, sh, ch); };
      if (s.nextRaidTick - s.tick > 3) for (const q of [...s.availableQuests]) if (bot() < 0.5) go(q, false, 90, j.least || 60);
      const sh = ENEMY_STRONGHOLDS.find(q => !s.destroyedStrongholds.includes(q.id) && q.rankReqIdx <= s.rankIndex && !s.activeQuests.some(a => a.quest.id === q.id)); if (sh && s.nextRaidTick - s.tick > 5) go(sh, true, 85, 50);
    };
    const settle = () => { for (const h of s.heroes) if (!h.unitHp) syncHeroHp(h); };
    const mark = () => { const m = getTownModifiers(), full = s.tick % 5 === 0;
      trace.push([frame, s.tick, __rng(), s.gold, r3(s.food), s.potions, s.sanctuaryCharges, s.rankIndex, s.cycle, s.raid.active ? 1 : 0, s.raid.waveNum, r3(s.monolithHp), s.bossDefeatedCount, m.goldProd, m.netFood, m.popCap, computeRankScore(), s.availableQuests.map(q => q.id).join(), s.tavern.map(h => h.name).join(),
        B().map(b => b.id + b.tier + (b.built ? '' : '?') + (b.upgrading ? '+' : '')).join(), r3(B().reduce((a, b) => a + b.durability, 0)), full ? s.heroes.map(h => [h.name, h.level, r3(h.xp), r3(h.hp), h.maxHp, h.unitCount, h.status[0], h.learnedJob || '', Object.keys(h.gear || {}).map(k => k[0] + (h.gear[k].uq || h.gear[k].fam) + h.gear[k].tier + (h.gear[k].enh || 0) + (h.gear[k].rarity || '')[0]).sort().join()]) : s.heroes.map(h => [h.name, h.level, r3(h.hp), h.unitCount])]); };
    if (j.ring) for (let k = -5; k < 5; k++) for (const [tx, ty] of [[k, -5], [4, k], [k, 4], [-5, k]]) { const x = tx * 32 + 16, y = ty * 32 + 16; if (tileBlockReason(s, x, y)) continue; const id = !j.wave && (tx + ty) % 4 ? 'fighter_house' : 'tower'; placementMode = { bId: id }; handleMapTap(x, y); placementMode = null; did('build', id, tile(x), tile(y)); }
    settle(); orderUp(); onward(); settle();
    while (s.tick < j.ticks && !s.gameOver && frame < 200000) { // the same order as the game's own loop
      frame++; const dt = 0.05, rr = s.raid, t0 = s.tick, was = rr.active;
      if (rr.active) rr.elapsedSec = (rr.elapsedSec || 0) + dt; else rr.elapsedSec = 0;
      if (!(rr.active && rr.elapsedSec > 180)) s.tickElapsed += dt;
      raiderHooks(dt);
      if (s.tickElapsed >= TICK_SECONDS) { s.tickElapsed -= TICK_SECONDS; processTick(); }
      settle(); // HTML adds the HP of a newcomer's own unit one tick late
      const calm = !rr.active, at = calm ? s.heroes.map(h => [h, h.x, h.y]) : null; if (calm) for (const h of s.heroes) h.wanderTarget = { x: 1e9, y: 1e9 }; // strolling costs dice and changes nothing else
      s.paused = false; if (!s.victoryAchieved) updateCombatAndMovement(dt); if (at) for (const h of s.heroes) { const o = at.find(a => a[0] === h); [h.x, h.y] = o ? [o[1], o[2]] : h.at0; }
      if (j.dump && frame >= j.dump[0] && frame <= j.dump[1]) (window.__dump = window.__dump || []).push([frame, __rng(), s.heroes.map(h => [r3(h.x), r3(h.y), r3(h.hp), h.status[0]]), rr.enemies.map(e => [r3(e.x), r3(e.y), r3(e.hp), r3(e.atk)])]);
      if (was && !rr.active) seen[rr.bossSpawned ? 'boss_raid' : 'raid'] = (seen[rr.bossSpawned ? 'boss_raid' : 'raid'] || 0) + 1;
      if (s.tick !== t0 || s.victoryAchieved) { settle(); mark(); orderUp(); onward(); settle(); }
    }
    return { id: j.id, wave: j.wave || 0, real: start, orders, trace, seen, end: { over: s.gameOver, frame, ticks: s.tick, rank: s.rankIndex, cycle: s.cycle, heroes: s.heroes.length, storm: s.weathermanInterventionUsed } };
  };
}
(async () => {
  const b = await chromium.launch(), p = await b.newPage();
  await p.addInitScript(() => { // one fixed stable sort, as in make_combat_fixture.js
    const native = Array.prototype.sort;
    Array.prototype.sort = function (cmp) {
      const n = this.length; if (!cmp || n < 2 || n > 63) return native.call(this, cmp);
      const falling = cmp(this[1], this[0]) < 0; let run = 2;
      while (run < n && (cmp(this[run], this[run - 1]) < 0) === falling) run++;
      if (falling) for (let i = 0, j = run - 1; i < j; i++, j--) [this[i], this[j]] = [this[j], this[i]];
      for (let k = run; k < n; k++) { const v = this[k]; let lo = 0, hi = k; while (lo < hi) { const mid = lo + ((hi - lo) >> 1); if (cmp(v, this[mid]) < 0) hi = mid; else lo = mid + 1; } for (let q = k; q > lo; q--) this[q] = this[q - 1]; this[lo] = v; }
      return this;
    };
    window.requestAnimationFrame = () => 0; let a = 1; window.__reseed = n => { a = n >>> 0; }; window.__rng = () => a;
    Math.random = () => { a = (a + 0x6D2B79F5) >>> 0; let t = a; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
  });
  await p.goto('file://' + path.resolve(process.argv[2])); await p.waitForFunction(() => window.state && window.state.heroes, null, { polling: 100 });
  await p.evaluate('window.showToast=()=>{};window.saveGame=()=>{};window.showModal=()=>{};window.updateTopBar=()=>{};window.renderDrawerContent=()=>{};window.showSubclassModal=()=>{};window.cycleVictoryModal=()=>{};window.cycleInfoModal=(c,cb)=>cb();localStorage.clear();');
  await p.evaluate(`(${page_fns})()`);
  const rich = { gold: 60000, food: 3000, potions: 6 }, games = [
    { id: 'poor_1', seed: 11, ticks: 90, spread: 7, builds: 1, most: 40, heroes: 14 }, { id: 'poor_2', seed: 12, ticks: 90, spread: 9, builds: 1, most: 40, heroes: 18 },
    { id: 'greedy', seed: 13, ticks: 70, spread: 6, builds: 2, most: 25, heroes: 30, greedy: true, least: 5 },
    { id: 'rich_1', seed: 21, ticks: 130, spread: 10, builds: 3, most: 60, heroes: 24, start: rich }, { id: 'rich_2', seed: 22, ticks: 130, spread: 11, builds: 3, most: 60, heroes: 28, start: rich },
    { id: 'rich_3', seed: 23, ticks: 130, spread: 8, builds: 4, most: 70, heroes: 26, start: { ...rich, gold: 200000 } },
    { id: 'hungry', seed: 31, ticks: 60, spread: 6, builds: 2, most: 30, heroes: 30, greedy: true, nofood: true, start: { gold: 20000, food: 400 } },
    { id: 'boxed', seed: 32, ticks: 80, spread: 7, builds: 1, most: 60, heroes: 5, ring: true, start: { gold: 30000, food: 2000 } },
    { id: 'reckless', seed: 33, ticks: 100, spread: 9, builds: 2, most: 40, heroes: 9, least: 5, start: { gold: 15000, food: 1500 } },
    { id: 'storm', seed: 34, ticks: 34, spread: 5, builds: 0, most: 60, heroes: 2, ring: true, wave: 12, start: { gold: 40000, food: 9000, rankIndex: 2, sanctuaryCharges: 0 } },
    { id: 'endless', seed: 35, ticks: 60, spread: 10, builds: 3, most: 50, heroes: 60, army: 50, wave: 4, start: { gold: 90000, food: 60000, potions: 9, rankIndex: 8, cycle: 2, cycleBosses: 6, bossDefeatedCount: 13, subclass: 'Red Wizard', paths: { 2: 'fire_ranger' }, destroyedStrongholds: ['sh_1', 'sh_2', 'sh_3', 'sh_4'] } },
    { id: 'endless_4', seed: 36, ticks: 40, spread: 10, builds: 3, most: 50, heroes: 30, army: 22, wave: 4, start: { gold: 200000, food: 90000, potions: 9, rankIndex: 8, cycle: 3, cycleBosses: 7, bossDefeatedCount: 20, subclass: 'Astrologer', paths: { 2: 'arctic_ranger', 3: 'druid' }, destroyedStrongholds: ['sh_1', 'sh_2', 'sh_3', 'sh_4'] } }];
  if (process.argv[4]) { games.find(g => g.id === process.argv[3]).dump = process.argv[4].split('-').map(Number); } // e.g. 3920-4400: every step of a stretch, to find where a replay goes wrong
  const file = path.join(__dirname, '../tests/fixtures/html_campaign.json'), only = process.argv[3], out = only && fs.existsSync(file) ? JSON.parse(fs.readFileSync(file)) : {};
  for (const j of games) if (!only || only === j.id) { const r = out[j.id] = await p.evaluate(j => play(j), j); console.log(j.id, JSON.stringify(r.end), JSON.stringify(r.seen)); }
  if (process.argv[4]) { fs.writeFileSync('campaign_steps.json', JSON.stringify(await p.evaluate(() => window.__dump))); await b.close(); return; }
  await b.close(); fs.writeFileSync(file, JSON.stringify(out)); console.log((fs.statSync(file).size / 1024).toFixed(0) + ' KB');
})().catch(e => { console.error(e); process.exit(1); });
