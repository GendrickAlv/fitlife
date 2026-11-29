#!/usr/bin/env node
/**
 * FitLife · build de demostraciones de ejercicios con HyperFrames.
 *
 * Uso (desde media/hyperframes):
 *   node scripts/build.mjs --validate            # solo cinemática en Node
 *   node scripts/build.mjs --check [--only id]   # proyecto + hyperframes check + fotogramas
 *   node scripts/build.mjs --render [--only id]  # render MP4, póster y manifiesto
 *
 * Por cada `compositions/<id>.js` genera `build/<id>/` (un proyecto
 * HyperFrames autónomo de 540 × 540 px), lee los músculos de
 * `assets/exercises/catalog.json` y, al renderizar, copia el MP4 optimizado y
 * el póster a `assets/exercises/` y actualiza `media_manifest.json`.
 */
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';
import { fileURLToPath } from 'node:url';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(HERE, '..');
const APP = path.resolve(ROOT, '..', '..');
const CATALOG = path.join(APP, 'assets', 'exercises', 'catalog.json');
const MANIFEST = path.join(APP, 'assets', 'exercises', 'media_manifest.json');
const OUT_VIDEO = path.join(APP, 'assets', 'exercises', 'videos');
const OUT_POSTER = path.join(APP, 'assets', 'exercises', 'posters');
const SIZE = 540;
const FPS = 30;
const RIG_VERSION = 1;

const args = process.argv.slice(2);
const flag = (name) => args.includes(`--${name}`);
const only = args.includes('--only') ? args[args.indexOf('--only') + 1].split(',') : null;

const env = { ...process.env, HYPERFRAMES_NO_TELEMETRY: '1', DO_NOT_TRACK: '1', HYPERFRAMES_SKIP_SKILLS: '1' };
const hfBin = path.join(ROOT, 'node_modules', 'hyperframes', 'bin', 'hyperframes.mjs');

function hf(cmdArgs, opts = {}) {
  const bin = fs.existsSync(hfBin) ? hfBin : null;
  if (!bin) throw new Error('Falta node_modules/hyperframes: ejecuta `npm ci` en media/hyperframes.');
  return execFileSync(process.execPath, [bin, ...cmdArgs], { cwd: ROOT, env, encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'], ...opts });
}

function loadCatalog() {
  if (!fs.existsSync(CATALOG)) throw new Error(`No existe ${CATALOG}`);
  const data = JSON.parse(fs.readFileSync(CATALOG, 'utf8'));
  return new Map(data.exercises.map((e) => [e.id, e]));
}

/** Evalúa rig + ejercicio en Node para validar la cinemática sin navegador. */
function loadExercise(id) {
  const ctx = {
    console,
    Math,
    window: { addEventListener() {} },
    document: { readyState: 'complete', getElementById: () => null, addEventListener() {} },
  };
  ctx.window.window = ctx.window;
  vm.createContext(ctx);
  const run = (file) => vm.runInContext(`(function(window, document){${fs.readFileSync(file, 'utf8')}\n})(window, document);`, ctx, { filename: file });
  run(path.join(ROOT, 'shared', 'rig.js'));
  run(path.join(ROOT, 'compositions', `${id}.js`));
  const ex = ctx.window.FITLIFE_EXERCISE;
  if (!ex || ex.id !== id) throw new Error(`${id}: el archivo no define FITLIFE_EXERCISE con ese id`);
  return { ex, R: ctx.window.FitLifeRig };
}

const dist = (a, b) => Math.hypot(a.x - b.x, a.y - b.y);
const get = (obj, dotted) => dotted.split('.').reduce((o, k) => (o ? o[k] : undefined), obj);

/**
 * Comprobaciones automáticas por fotograma:
 * - longitud constante de cada hueso (sin estiramientos),
 * - puntos de apoyo declarados en `contacts` sin desplazarse (sin deslizar),
 * - el clip empieza y termina en la misma pose (bucle sin salto),
 * - nada sale del lienzo.
 */
function validate(id) {
  const { ex, R } = loadExercise(id);
  const issues = [];
  const frames = Math.round(ex.duration * FPS);
  const bones = (p) => {
    if (p.view === 'front') {
      const out = [];
      for (const s of ['left', 'right']) {
        out.push([`${s}.upperArm`, p[s].arm.shoulder, p[s].arm.elbow, R.L.upperArm]);
        out.push([`${s}.forearm`, p[s].arm.elbow, p[s].arm.wrist, R.L.forearm]);
        out.push([`${s}.thigh`, p[s].leg.hip, p[s].leg.knee, R.L.thigh]);
        out.push([`${s}.shin`, p[s].leg.knee, p[s].leg.ankle, R.L.shin]);
      }
      return out;
    }
    const out = [];
    for (const s of ['near', 'far']) {
      out.push([`${s}.upperArm`, p[s].arm.shoulder, p[s].arm.elbow, R.L.upperArm]);
      out.push([`${s}.forearm`, p[s].arm.elbow, p[s].arm.wrist, R.L.forearm]);
      out.push([`${s}.thigh`, p[s].leg.hip, p[s].leg.knee, R.L.thigh]);
      out.push([`${s}.shin`, p[s].leg.knee, p[s].leg.ankle, R.L.shin]);
    }
    out.push(['torso', p.hip, p.shoulder, R.L.torso]);
    return out;
  };
  const first = ex.pose(0);
  const contactRef = (ex.contacts || []).map(([k]) => [k, get(first, k)]);
  let maxBone = 0;
  let maxSlide = 0;
  for (let f = 0; f <= frames; f += 1) {
    const t = f / FPS;
    const p = ex.pose(t);
    for (const [name, a, b, expected] of bones(p)) {
      const err = Math.abs(dist(a, b) - expected);
      maxBone = Math.max(maxBone, err);
      if (err > 1.5) issues.push(`t=${t.toFixed(2)} ${name}: longitud ${dist(a, b).toFixed(1)} ≠ ${expected}`);
    }
    for (const [k, ref] of contactRef) {
      const cur = get(p, k);
      const slide = dist(cur, ref);
      maxSlide = Math.max(maxSlide, slide);
      if (slide > 0.75) issues.push(`t=${t.toFixed(2)} apoyo ${k} se desplaza ${slide.toFixed(1)} px`);
    }
    const cam = ex.camera || [0, 0, SIZE, SIZE];
    const pts = JSON.stringify(p).match(/"x":-?[\d.]+,"y":-?[\d.]+/g) || [];
    for (const m of pts) {
      const [x, y] = m.match(/-?[\d.]+/g).map(Number);
      if (x < cam[0] + 8 || x > cam[0] + cam[2] - 8 || y < cam[1] + 8 || y > cam[1] + cam[3] - 4) issues.push(`t=${t.toFixed(2)} punto fuera del lienzo (${x}, ${y})`);
    }
  }
  const end = ex.pose(ex.duration);
  const loopGap = Math.max(...bones(first).map(([, a], i) => dist(a, bones(end)[i][1])));
  if (loopGap > 0.5) issues.push(`el bucle no cierra: diferencia ${loopGap.toFixed(2)} px entre t=0 y t=${ex.duration}`);
  const unique = [...new Set(issues)];
  return { id, ok: unique.length === 0, issues: unique.slice(0, 12), maxBone: +maxBone.toFixed(3), maxSlide: +maxSlide.toFixed(3), loopGap: +loopGap.toFixed(3), frames };
}

function muscleSpec(entry) {
  return {
    primary: entry.primaryMuscles || [],
    secondary: entry.secondaryMuscles || [],
    regions: entry.bodyRegions || [],
  };
}

function writeProject(id, entry) {
  const { ex } = loadExercise(id);
  const dir = path.join(ROOT, 'build', id);
  fs.rmSync(dir, { recursive: true, force: true });
  fs.mkdirSync(path.join(dir, 'assets'), { recursive: true });
  fs.copyFileSync(path.join(ROOT, 'shared', 'rig.js'), path.join(dir, 'assets', 'rig.js'));
  fs.copyFileSync(path.join(ROOT, 'node_modules', 'gsap', 'dist', 'gsap.min.js'), path.join(dir, 'assets', 'gsap.min.js'));
  fs.copyFileSync(path.join(ROOT, 'compositions', `${id}.js`), path.join(dir, 'assets', 'exercise.js'));
  const muscles = JSON.stringify(muscleSpec(entry));
  const html = `<!doctype html>
<html lang="es">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=${SIZE}, height=${SIZE}" />
    <title>${entry.name}</title>
    <style>
      * { margin: 0; padding: 0; box-sizing: border-box; }
      html, body { width: ${SIZE}px; height: ${SIZE}px; overflow: hidden; background: #F6F8F4; }
      #root { position: relative; width: 100%; height: 100%; }
      #stage { position: absolute; inset: 0; width: 100%; height: 100%; }
    </style>
  </head>
  <body>
    <div id="root" data-composition-id="main" data-start="0" data-duration="${ex.duration}" data-width="${SIZE}" data-height="${SIZE}">
      <svg id="stage" class="clip" data-start="0" data-duration="${ex.duration}" data-track-index="0" viewBox="0 0 ${SIZE} ${SIZE}" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="${entry.name}"></svg>
    </div>
    <script>window.FITLIFE_MUSCLES = ${muscles};</script>
    <script src="assets/rig.js"></script>
    <script src="assets/exercise.js"></script>
    <script src="assets/gsap.min.js"></script>
    <script>
      // Línea de tiempo pausada que HyperFrames recorre fotograma a fotograma.
      // Un único tween lineal lleva el tiempo del clip al dibujo del rig.
      const clock = { t: 0 };
      const tl = gsap.timeline({ paused: true });
      tl.to(clock, { t: ${ex.duration}, duration: ${ex.duration}, ease: 'none', onUpdate: () => window.FitLifeRig.render(clock.t) }, 0);
      window.__timelines = window.__timelines || {};
      window.__timelines["main"] = tl;
    </script>
  </body>
</html>
`;
  fs.writeFileSync(path.join(dir, 'index.html'), html);
  fs.writeFileSync(path.join(dir, 'hyperframes.json'), JSON.stringify({ name: id }, null, 2));
  return { dir, ex };
}

function probe(file) {
  const out = execFileSync('ffprobe', ['-v', 'error', '-select_streams', 'v:0', '-show_entries', 'stream=codec_name,profile,width,height,r_frame_rate,pix_fmt,nb_frames:format=duration,size', '-of', 'json', file], { encoding: 'utf8' });
  const j = JSON.parse(out);
  const s = j.streams[0];
  const audio = execFileSync('ffprobe', ['-v', 'error', '-select_streams', 'a', '-show_entries', 'stream=index', '-of', 'csv=p=0', file], { encoding: 'utf8' }).trim();
  return {
    codec: s.codec_name, profile: s.profile, width: s.width, height: s.height, fps: s.r_frame_rate,
    pixFmt: s.pix_fmt, frames: Number(s.nb_frames), duration: Number(j.format.duration), bytes: Number(j.format.size), hasAudio: audio !== '',
  };
}

function readManifest() {
  if (!fs.existsSync(MANIFEST)) return { schemaVersion: 1, rigVersion: RIG_VERSION, media: {} };
  return JSON.parse(fs.readFileSync(MANIFEST, 'utf8'));
}

function main() {
  const ids = fs.readdirSync(path.join(ROOT, 'compositions')).filter((f) => f.endsWith('.js')).map((f) => f.replace(/\.js$/, '')).filter((id) => !only || only.includes(id)).sort();
  const catalog = flag('validate') && !flag('check') && !flag('render') ? null : loadCatalog();
  const results = [];
  for (const id of ids) {
    const v = validate(id);
    results.push(v);
    console.log(`${v.ok ? 'OK  ' : 'FAIL'} ${id}  huesos ±${v.maxBone}px  apoyos ±${v.maxSlide}px  bucle ${v.loopGap}px`);
    for (const i of v.issues) console.log(`     - ${i}`);
  }
  if (results.some((r) => !r.ok)) process.exitCode = 1;
  if (!catalog) return;

  const manifest = readManifest();
  manifest.rigVersion = RIG_VERSION;
  for (const id of ids) {
    const entry = catalog.get(id);
    if (!entry) { console.error(`${id}: no existe en catalog.json; se omite.`); process.exitCode = 1; continue; }
    if (!results.find((r) => r.id === id).ok) { console.error(`${id}: validación cinemática fallida; se omite.`); continue; }
    const { dir, ex } = writeProject(id, entry);
    console.log(`\n== ${id} (${ex.duration}s) ==`);
    if (flag('check')) {
      try { console.log(hf(['check', dir, '--json']).slice(0, 2000)); } catch (e) { console.log((e.stdout || '') + (e.stderr || '')); }
      const snaps = path.join(ROOT, 'renders', 'snapshots', id);
      const times = [0, ex.duration * 0.125, ex.duration * 0.25, ex.duration * 0.375, ex.posterTime].map((t) => t.toFixed(2)).join(',');
      try { hf(['snapshot', dir, '--at', times, '--no-end', '--output', snaps]); console.log(`fotogramas: ${snaps}`); } catch (e) { console.log((e.stdout || '') + (e.stderr || '')); }
    }
    if (flag('render')) {
      fs.mkdirSync(path.join(ROOT, 'renders'), { recursive: true });
      fs.mkdirSync(OUT_VIDEO, { recursive: true });
      fs.mkdirSync(OUT_POSTER, { recursive: true });
      const raw = path.join(ROOT, 'renders', `${id}.raw.mp4`);
      const started = Date.now();
      hf(['render', dir, '--output', raw, '--fps', String(FPS), '--quality', 'standard', '--quiet']);
      const video = path.join(OUT_VIDEO, `${id}.mp4`);
      const poster = path.join(OUT_POSTER, `${id}.jpg`);
      // H.264 Main, yuv420p, sin audio y con faststart: compatible con Android.
      execFileSync('ffmpeg', ['-y', '-v', 'error', '-i', raw, '-an', '-c:v', 'libx264', '-profile:v', 'main', '-level', '3.1', '-pix_fmt', 'yuv420p', '-crf', '30', '-preset', 'veryslow', '-tune', 'animation', '-movflags', '+faststart', video]);
      execFileSync('ffmpeg', ['-y', '-v', 'error', '-ss', String(ex.posterTime), '-i', raw, '-frames:v', '1', '-q:v', '4', poster]);
      const info = probe(video);
      manifest.media[id] = {
        status: 'rendered',
        renderer: `hyperframes@${JSON.parse(fs.readFileSync(path.join(ROOT, 'node_modules', 'hyperframes', 'package.json'), 'utf8')).version}`,
        rigVersion: RIG_VERSION,
        video: `assets/exercises/videos/${id}.mp4`,
        poster: `assets/exercises/posters/${id}.jpg`,
        view: loadExercise(id).ex.pose(0).view,
        durationSeconds: +info.duration.toFixed(2),
        width: info.width,
        height: info.height,
        fps: FPS,
        codec: `${info.codec} ${info.profile}`,
        bytes: info.bytes,
        posterBytes: fs.statSync(poster).size,
        renderedAt: new Date().toISOString().slice(0, 10),
        reviewStatus: 'pending_review',
        kinematics: { maxBoneErrorPx: results.find((r) => r.id === id).maxBone, maxContactSlidePx: results.find((r) => r.id === id).maxSlide },
      };
      console.log(`render ${((Date.now() - started) / 1000).toFixed(1)} s → ${info.width}x${info.height} ${info.codec}/${info.profile} ${info.duration.toFixed(2)} s ${(info.bytes / 1024).toFixed(0)} KB, audio: ${info.hasAudio}`);
    }
  }
  if (flag('render')) {
    const sorted = Object.fromEntries(Object.entries(manifest.media).sort(([a], [b]) => a.localeCompare(b)));
    manifest.media = sorted;
    fs.writeFileSync(MANIFEST, JSON.stringify(manifest, null, 2) + '\n');
    console.log(`\nmanifiesto: ${MANIFEST} (${Object.keys(sorted).length} clips)`);
  }
}

main();
