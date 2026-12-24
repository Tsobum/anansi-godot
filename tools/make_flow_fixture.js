// Runs the HTML game's own getFlowField / breachPick on random towns and saves the results,
// so tests/test_paths.gd can check that Godot walks and breaches exactly like the HTML build.
// Usage: node tools/make_flow_fixture.js <path to 00-main.js>
const fs = require('fs'), path = require('path');
const src = fs.readFileSync(process.argv[2], 'utf8');
const cut = src.slice(src.indexOf('const FLOW_N ='), src.indexOf('function findLowestHpBlockingBuilding'));
const mk = new Function('state', 'GRID_HALF', 'TILE', 'BREACH_DUR_PER_TILE', cut + '; return { getFlowField, breachPick, flowCentre, breach: () => breachCache };');
let a = 7; const rnd = () => { a = (a + 0x6D2B79F5) >>> 0; let t = a; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
const rng = [...Array(20)].map(rnd);
const N = 32, cases = [];
for (const [density, ring] of [[0, 0], [0.15, 0], [0.3, 0], [0.42, 0], [0.1, 5], [0.2, 9]]) {
  const state = { buildings: [] }, g = mk(state, 512, 32, 10), walls = [];
  for (let k = 0; k < N * N; k++) {
    const i = k % N, j = (k - i) / N, cx = Math.abs(i - 15.5), cy = Math.abs(j - 15.5);
    if (cx < 1 && cy < 1) continue;
    if (rnd() < density || (ring && Math.max(cx, cy) === ring + 0.5)) { const dur = 10 + Math.floor(rnd() * 80); walls.push([k, dur]); state.buildings.push({ id: 'w', durability: dur, k, ...g.flowCentre(k) }); }
  }
  const dist = [...g.getFlowField()].map(d => isFinite(d) ? Math.round(d * 1000) : -1);
  const picks = [];
  for (const k of [0, 31, 992, 1023, 16, 500]) { const c = g.flowCentre(k), b = g.breachPick(c.x, c.y); if (!walls.some(w => w[0] === k)) picks.push([k, b ? b.k : -1]); }
  g.breachPick(0, 0);
  cases.push({ walls, dist, breach: walls.length ? [...g.breach().dist].map(d => Math.round(d * 1000)) : [], picks });
}
fs.writeFileSync(path.join(__dirname, '../tests/fixtures/html_flow.json'), JSON.stringify({ n: N, rng, cases }));
