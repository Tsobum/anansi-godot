// Records the HTML game's own heroes and raids, so tests/test_parity.gd can check that the Godot rules give the same result.
// Usage: NODE_PATH=<playwright> node tools/make_combat_fixture.js ../anansi/dist/index.html
// A snapshot (heroes, buildings, trees, random state) is taken right before each raid starts; Godot continues from it.
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
const SUBS = { Paladin: 'Fighter', 'Red Wizard': 'Mage', Astrologer: 'Mage', 'Forest Ranger': 'Archer', 'Fire Ranger': 'Archer', 'Arctic Ranger': 'Archer', Assassin: 'Thief', Pirate: 'Thief', Druid: 'Archer' };

function page_fns() { // runs in the page
  const r4 = v => Math.round(v * 1e4) / 1e4;
  const heroIn = h => ({ cls: h.cls, sub: h.sub || null, stats: h.stats, level: h.level, xp: h.xp, units: h.unitCount, gear: h.gear || {}, hp: h.hp, max_hp: h.maxHp, x: h.x, y: h.y, cd: h.abilityCd, job: h.learnedJob });
  const fresh = seed => { __reseed(seed); state = createInitialState(); window.state = state; state.paused = false; state.guideSeen = state.sanctGuideSeen = state.tutFarmDone = true; state.weathermanInterventionUsed = true; return state; };
  const randGear = h => { // any items: this checks the numbers, not who may wear what
    const fams = Object.keys(EQUIP.families), uq = Object.keys(EQUIP.uniques); h.gear = {};
    for (let i = 0; i < 4; i++) if (Math.random() < 0.7) { const it = { fam: fams[Math.floor(Math.random() * fams.length)], tier: 1 + Math.floor(Math.random() * 3), enh: Math.floor(Math.random() * 3), rarity: ['Common', 'Magic', 'Rare'][Math.floor(Math.random() * 3)] }; const sl = itemSlot(it); if (!h.gear[sl]) h.gear[sl] = it; }
    if (Math.random() < 0.3) { const id = uq[Math.floor(Math.random() * uq.length)], it = { uq: id, tier: 1, enh: 0, rarity: EQUIP.uniques[id].rarity }; h.gear[itemSlot(it)] = it; }
  };
  window.FX = {
    sheets(subs) {
      fresh(41); const out = [];
      for (let i = 0; i < 280; i++) {
        const keys = ['Fighter', 'Cleric', 'Mage', 'Archer', 'Thief', ...Object.keys(subs)], k = keys[i % keys.length];
        let h = generateHero(state, subs[k] || k); if (subs[k]) h = makePathHero(h, k);
        randGear(h); setHeroLevel(h, 1 + Math.floor(Math.random() * 20)); h.unitCount = 1 + Math.floor(Math.random() * 30); syncHeroHp(h);
        const g = heroGear(h), m = getTownModifiers();
        out.push({ hero: heroIn(h), attack: heroAttack(h, m), power: getHeroCombatPower(h, m), armor: g.armor, armor_mit: heroArmorMit(h, m), dodge: statDodge(h), aoe_dodge: aoeDodge(h), heal: healScale(h), dps: refreshHeroDps(h, m), command: unitCommand(h, 1), command3: unitCommand(h, 3) });
      }
      return out;
    },
    births() {
      fresh(43); const out = [];
      for (let i = 0; i < 40; i++) { const cls = ['Fighter', 'Cleric', 'Mage', 'Archer', 'Thief'][i % 5], rng = __rng(), h = generateHero(state, cls); const after = __rng(); syncHeroHp(h); out.push({ rng, after, name: h.name, cost: h.hireCost, ...heroIn(h) }); }
      return out;
    },
    raid(j) {
      const s = fresh(j.seed);
      if (j.heroes) {
        s.rankIndex = j.rank; s.raid.waveNum = j.wave - 1; s.heroes = [];
        for (let i = 0; i < j.heroes; i++) { const h = generateHero(s, ['Fighter', 'Cleric', 'Mage', 'Archer', 'Thief'][i % 5]); if (i % 3) randGear(h); setHeroLevel(h, 1 + Math.floor(Math.random() * j.lv)); h.unitCount = 1 + Math.floor(Math.random() * 6); syncHeroHp(h); h.hp = h.maxHp; s.heroes.push(h); }
        const add = (id, tier, tx, ty) => { const d = getBDef(id).durability[tier - 1], x = tx * 32 - 512 + 16, y = ty * 32 - 512 + 16; if (s.buildings.some(b => b.x === x && b.y === y)) return; s.wildTrees = s.wildTrees.filter(t => t.x !== x || t.y !== y); s.buildings.push({ uid: 'b' + s.buildings.length, id, tier, x, y, built: true, progress: 1, buildTotal: 1, durability: d, maxDurability: d, managerId: null }); };
        for (const [id, tier, tx, ty] of j.build || []) add(id, tier, tx, ty);
        if (j.ring) for (let k = -j.ring; k < j.ring; k++) for (const [tx, ty] of [[16 + k, 16 - j.ring], [15 + j.ring, 16 + k], [16 + k, 15 + j.ring], [16 - j.ring, 16 + k]]) if (!(j.gap && ty === 16 - j.ring && tx === 16)) add('fighter_house', 1 + ((tx + ty) % 3), tx, ty);
      }
      for (const h of s.heroes) { syncHeroHp(h); h.hp = h.maxHp; } // as after any game tick
      const snap = { seed: j.seed, rank: s.rankIndex, wave: s.raid.waveNum + 1, dir: s.nextRaidDir, monolith: s.monolithHp, heroes: s.heroes.map(heroIn),
        buildings: s.buildings.map(b => ({ id: b.id, tier: b.tier, x: b.x, y: b.y, dur: b.durability, max: b.maxDurability })), trees: s.wildTrees.map(t => [t.x, t.y]), variants: j.variants || null, rng: __rng() };
      const live = s.buildings.slice(); startDefensiveRaid();
      if (j.variants) s.raid.enemies.forEach((e, i) => { if (!e.isOgre) e.variant = j.variants[i % j.variants.length]; });
      const trace = []; let t = 0, n = 0;
      const mark = () => trace.push({ t: n, rng: __rng(), h: s.heroes.map(h => [r4(h.x), r4(h.y), r4(h.hp), h.status === 'Active' ? 1 : 0]), e: s.raid.enemies.map(e => [r4(e.x), r4(e.y), r4(e.hp)]) });
      while (n < 4800 && s.raid.active && !s.gameOver) { raiderHooks(0.05); updateCombatAndMovement(0.05); n++; if (n % 40 === 0 && n <= 2000 && s.raid.active) mark(); }
      return { ...snap, trace, end: { steps: n, won: !s.gameOver && !s.raid.active, monolith: r4(s.monolithHp), standing: live.map(b => s.buildings.includes(b) ? 1 : 0), heroes: s.heroes.map(h => ({ level: h.level, xp: r4(h.xp), hp: r4(h.hp), max_hp: h.maxHp, active: h.status === 'Active' })) } };
    }
  };
}
(async () => {
  const b = await chromium.launch(), p = await b.newPage();
  await p.addInitScript(() => { window.requestAnimationFrame = () => 0; let a = 1; window.__reseed = n => { a = n >>> 0; }; window.__rng = () => a;
    Math.random = () => { a = (a + 0x6D2B79F5) >>> 0; let t = a; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; });
  await p.goto('file://' + path.resolve(process.argv[2])); await p.waitForFunction(() => window.state && window.state.heroes, null, { polling: 100 });
  await p.evaluate('window.showToast=()=>{};window.saveGame=()=>{};window.showModal=()=>{};localStorage.clear();');
  await p.evaluate(`(${page_fns})()`);
  const raids = []; for (let k = 0; k < 12; k++) raids.push({ id: 'first_' + k, seed: 100 + k });
  const towers = [['tower', 1, 13, 13], ['tower', 2, 18, 18], ['tower', 3, 13, 18], ['barracks', 2, 18, 13], ['university', 1, 11, 16]];
  const kinds = ['hobgoblin', 'skeleton', 'zombie', 'giant_ant', 'giant_toad', 'carrion_crawler', 'troll', 'half_giant', 'giant_scorpion', 'wood_golem', 'dire_wolf', 'dire_wolf', 'stone_giant', 'fire_giant'];
  for (let k = 0; k < 18; k++) raids.push({ id: 'party_' + k, seed: 500 + k, heroes: 3 + k, lv: 1 + k % 6, wave: 2 + k % 8, rank: k % 3, build: k % 2 ? towers.slice(0, 1 + k % 5) : [] });
  for (let k = 0; k < 4; k++) raids.push({ id: 'traits_' + k, seed: 700 + k, heroes: 18, lv: 8, wave: 6 + k, rank: 2, build: k % 2 ? towers : [], variants: kinds.slice(k * 3).concat(kinds.slice(0, k * 3)) });
  for (let k = 0; k < 4; k++) raids.push({ id: 'revive_' + k, seed: 900 + k, heroes: 15, lv: 14, wave: 13 + k, rank: 2, build: [], variants: kinds.slice(k * 2, k * 2 + 7) });
  raids.push({ id: 'boxed_in', seed: 801, heroes: 5, lv: 3, wave: 4, rank: 1, ring: 4 }, { id: 'boxed_in_2', seed: 802, heroes: 2, lv: 1, wave: 6, rank: 2, ring: 5 }, { id: 'one_gap', seed: 803, heroes: 4, lv: 3, wave: 5, rank: 0, ring: 5, gap: true });
  const out = { sheets: await p.evaluate(s => FX.sheets(s), SUBS), births: await p.evaluate(() => FX.births()), raids: {} };
  for (const j of raids) { const r = out.raids[j.id] = await p.evaluate(j => FX.raid(j), j); console.log(j.id, r.end.won ? 'won' : 'LOST', (r.end.steps * 0.05).toFixed(1) + 's', 'down', r.end.heroes.filter(h => !h.active).length, 'razed', r.end.standing.filter(x => !x).length, r.trace[0] ? r.trace[0].e.length : ''); }
  await b.close(); fs.writeFileSync(path.join(__dirname, '../tests/fixtures/html_combat.json'), JSON.stringify(out));
})().catch(e => { console.error(e); process.exit(1); });
