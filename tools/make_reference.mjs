// Runs the original web prototype's code outside a browser with a fixed set of
// orders, and records what happens. The Godot tests compare against the result.
//   node tools/make_reference.mjs
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';
import { fileURLToPath } from 'node:url';

const root = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const html = fs.readFileSync(path.join(root, 'reference/web_prototype.html'), 'utf8');
const hook = 'window.__S=()=>S;';
const code = html.match(/<script>([\s\S]*?)<\/script>/)[1];
if (!code.includes(hook)) throw new Error('prototype hook not found');
// The prototype has a bug: when an order reaches a ship partway through a crossing,
// the ship's past is rewritten as if it had finished that crossing. Fixed here and in
// the Godot version, so the two can be compared.
const bug = 'const st=stateAt(sh,td);l.t1=td;';
if (!code.includes(bug)) throw new Error('prototype replan code not found');
const script = new vm.Script(code
  .replace(hook, hook + 'window.__order=order;window.__known=known;')
  .replace(bug, "const st=stateAt(sh,td);if(l.k==='cross')l.f1=st.f;l.t1=td;"));

const TICKS = 16, DAYS = 900;
// [day, ship, destination star]
const ORDERS = [[0, 0, 5], [0, 1, 11], [0, 2, 17], [0, 3, 23], [20, 1, 30], [75, 0, 8], [101, 2, 0], [140, 3, 9],
  [200, 0, 33], [230, 3, 14], [260, 1, 1], [300, 2, 39], [333, 3, 27], [400, 0, 0], [410, 1, 21], [480, 3, 35],
  [500, 2, 12], [560, 0, 19], [610, 1, 37], [650, 3, 6], [700, 2, 25]];

function run(seed, era) {
  const els = {};
  const el = id => els[id] ??= { value: '', checked: false, style: {}, addEventListener() {},
    getContext: () => ({}), getBoundingClientRect: () => ({ width: 800, height: 600, left: 0, top: 0 }) };
  el('seed').value = String(seed);
  el('era').value = era;
  const window = {};
  script.runInNewContext({ window, document: { getElementById: el }, devicePixelRatio: 1, performance: { now: () => 0 },
    requestAnimationFrame() {}, ResizeObserver: class { observe() {} } });
  const S = window.__S();
  const start = {
    stars: S.stars.map(s => ({ name: s.name, type: s.t[0], x: s.x, y: s.y, z: s.z, claim: s.claim || '', planets: s.planets,
      world: s.world, resources: s.res, find: s.find || '' })),
    lanes: S.adj.map(a => [...a]), hops: [...S.hops],
    raiders: S.raiders.map(r => r.legs.map(leg)),
  };
  const positions = [];
  const todo = ORDERS.map(o => [...o]);
  for (let n = 0; n <= DAYS * TICKS; n++) {
    if (n) window.__step(n / TICKS);
    while (todo.length && todo[0][0] * TICKS === n) { const [, ship, dest] = todo.shift(); if (!S.ships[ship].gone) window.__order(S.ships[ship], dest); }
    if (n % (50 * TICKS) === 0) positions.push(S.ships.map(sh => { const k = window.__known(sh); return { time: k.t, state: state(k.st) }; }));
  }
  return { seed, era, ...start, positions,
    ships: S.ships.map(s => ({ alive: s.alive, gone: s.gone, legs: s.legs.map(leg) })),
    known: S.stars.map(s => [s.known, s.outKnown]),
    sightings: S.raiders.map(r => r.known ? [r.known.star, r.known.d] : null),
    log: S.log.map(e => [e.t, e.text, e.cls]) };
}
const KINDS = { stay: 0, jump: 1, cross: 2 };
function leg(l) {
  return l.k === 'jump' ? [1, l.from, l.to, l.t0, l.t1] : [KINDS[l.k], l.star, l.k === 'stay' ? l.f : l.f0, l.t0, l.t1];
}
function state(s) { return s.k === 'jump' ? [1, s.from, s.to, s.p] : [KINDS[s.k], s.star, s.f]; }

const runs = [];
for (const seed of [1977, 1, 42, 8675309]) for (const era of ['Early', 'Middle', 'Late']) runs.push(run(seed, era));
const out = path.join(root, 'tests/fixtures/web_prototype.json');
fs.writeFileSync(out, JSON.stringify({ ticksPerDay: TICKS, days: DAYS, orders: ORDERS, runs }) + '\n');
console.log(`${runs.length} runs, ${runs.reduce((n, r) => n + r.log.length, 0)} log lines, ${runs.reduce((n, r) => n + r.known.filter(k => k[1]).length - 1, 0)} outposts, ${(fs.statSync(out).size / 1024).toFixed(0)} KB`);
