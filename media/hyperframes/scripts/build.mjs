#!/usr/bin/env node
/**
 * FitLife · build de demostraciones de ejercicios con HyperFrames.
 *
 * Uso (desde media/hyperframes):
 *   node scripts/build.mjs --validate            # solo cinemática en Node
 *   node scripts/build.mjs --check [--only id]   # proyecto + hyperframes check + fotogramas
 *   node scripts/build.mjs --render [--only id]  # render MP4, póster y manifiesto
 *   node scripts/build.mjs --verify             # confirma archivos y decodificación
 *
 * Por cada demostración genera `build/<id>/` (un proyecto
 * HyperFrames autónomo de 512 × 512 px), lee los músculos de
 * `assets/exercises/catalog.json` y, al renderizar, copia el MP4 optimizado y
 * el póster a `assets/exercises/` y actualiza `media_manifest.json`.
 */
import { execFile, execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';
import { fileURLToPath } from 'node:url';
import { promisify } from 'node:util';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(HERE, '..');
const APP = path.resolve(ROOT, '..', '..');
const CATALOG = path.join(APP, 'assets', 'exercises', 'catalog.json');
const MANIFEST = path.join(APP, 'assets', 'exercises', 'media_manifest.json');
const OUT_VIDEO = path.join(APP, 'assets', 'exercises', 'videos');
const OUT_POSTER = path.join(APP, 'assets', 'exercises', 'posters');
const SIZE = 512;
const VIEWBOX_SIZE = 540;
const FPS = 30;
const RIG_VERSION = 1;
const COMPOSITIONS = path.join(ROOT, 'compositions');
const GROUPS = path.join(COMPOSITIONS, 'catalog');
const groupSources = fs.readdirSync(GROUPS).filter((name) => name.endsWith('.js')).sort();
const individualIds = fs.readdirSync(COMPOSITIONS)
  .filter((name) => name.endsWith('.js'))
  .map((name) => name.slice(0, -3));

const args = process.argv.slice(2);
const flag = (name) => args.includes(`--${name}`);
const option = (name, fallback) => {
  const index = args.indexOf(`--${name}`);
  return index < 0 ? fallback : args[index + 1];
};
const only = option('only', '')?.split(',').filter(Boolean);
const jobs = Number(option('jobs', '1'));
const workers = Number(option('workers', '2'));
if (![jobs, workers].every((value) => Number.isInteger(value) && value > 0)) {
  throw new Error('--jobs y --workers deben ser enteros positivos.');
}
const execFileAsync = promisify(execFile);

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

/** Evalúa el código que también usa el navegador, con un DOM mínimo. */
function motionContext() {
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
  return { window: ctx.window, run };
}

const catalogContext = motionContext();
catalogContext.run(path.join(ROOT, 'shared', 'catalog-poses.js'));
for (const name of groupSources) catalogContext.run(path.join(GROUPS, name));
const catalogMotions = catalogContext.window.FitLifeMotions.exercises;

function loadExercise(id) {
  if (catalogMotions[id]) {
    return { ex: catalogMotions[id], R: catalogContext.window.FitLifeRig };
  }
  if (!individualIds.includes(id)) throw new Error(`${id}: falta una demostración`);
  const ctx = motionContext();
  ctx.run(path.join(COMPOSITIONS, `${id}.js`));
  const ex = ctx.window.FITLIFE_EXERCISE;
  if (!ex || ex.id !== id) throw new Error(`${id}: la composición declara un ID distinto`);
  return { ex, R: ctx.window.FitLifeRig };
}

const dist = (a, b) => Math.hypot(a.x - b.x, a.y - b.y);
const get = (obj, dotted) => dotted.split('.').reduce((o, k) => (o ? o[k] : undefined), obj);

function jointPoints(value) {
  if (value === null || typeof value !== 'object') return [];
  if ('x' in value && 'y' in value) return [value];
  return Object.values(value).flatMap(jointPoints);
}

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
  const firstPoints = jointPoints(first);
  let biggestMovement = 0;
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
    const cam = ex.camera || [0, 0, VIEWBOX_SIZE, VIEWBOX_SIZE];
    const points = jointPoints(p);
    if (points.length !== firstPoints.length) {
      issues.push('La composición cambia el conjunto de articulaciones.');
      continue;
    }
    for (const [i, point] of points.entries()) {
      const { x, y } = point;
      biggestMovement = Math.max(biggestMovement, dist(point, firstPoints[i]));
      if (!Number.isFinite(x) || !Number.isFinite(y) ||
          x < cam[0] + 8 || x > cam[0] + cam[2] - 8 ||
          y < cam[1] + 8 || y > cam[1] + cam[3] - 4) {
        issues.push(`t=${t.toFixed(2)} punto inválido o fuera del lienzo (${x}, ${y})`);
      }
    }
  }
  if (biggestMovement < 0.5) issues.push('La composición no muestra movimiento.');
  const end = jointPoints(ex.pose(ex.duration));
  const loopGap = Math.max(...firstPoints.map((point, i) => dist(point, end[i])));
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
  fs.mkdirSync(path.join(dir, 'assets'), { recursive: true });
  fs.copyFileSync(path.join(ROOT, 'shared', 'rig.js'), path.join(dir, 'assets', 'rig.js'));
  fs.copyFileSync(path.join(ROOT, 'node_modules', 'gsap', 'dist', 'gsap.min.js'), path.join(dir, 'assets', 'gsap.min.js'));
  let compositionScripts = '<script src="assets/exercise.js"></script>';
  if (catalogMotions[id]) {
    fs.copyFileSync(path.join(ROOT, 'shared', 'catalog-poses.js'), path.join(dir, 'assets', 'catalog-poses.js'));
    for (const name of groupSources) fs.copyFileSync(path.join(GROUPS, name), path.join(dir, 'assets', name));
    compositionScripts = [
      '<script src="assets/catalog-poses.js"></script>',
      ...groupSources.map((name) => `<script src="assets/${name}"></script>`),
      `<script>window.FITLIFE_EXERCISE = window.FitLifeMotions.exercises[${JSON.stringify(id)}];</script>`,
    ].join('\n    ');
  } else {
    fs.copyFileSync(path.join(COMPOSITIONS, `${id}.js`), path.join(dir, 'assets', 'exercise.js'));
  }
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
      <svg id="stage" class="clip" data-start="0" data-duration="${ex.duration}" data-track-index="0" viewBox="0 0 ${VIEWBOX_SIZE} ${VIEWBOX_SIZE}" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="${entry.name}"></svg>
    </div>
    <script>window.FITLIFE_MUSCLES = ${muscles};</script>
    <script src="assets/rig.js"></script>
    ${compositionScripts}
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
  const out = execFileSync('ffprobe', ['-v', 'error', '-select_streams', 'v:0', '-show_entries', 'stream=codec_name,profile,level,width,height,r_frame_rate,pix_fmt,nb_frames,has_b_frames:format=duration,size', '-of', 'json', file], { encoding: 'utf8' });
  const j = JSON.parse(out);
  const s = j.streams[0];
  const audio = execFileSync('ffprobe', ['-v', 'error', '-select_streams', 'a', '-show_entries', 'stream=index', '-of', 'csv=p=0', file], { encoding: 'utf8' }).trim();
  return {
    codec: s.codec_name, profile: s.profile, level: s.level, width: s.width, height: s.height, fps: s.r_frame_rate,
    pixFmt: s.pix_fmt, frames: Number(s.nb_frames), bFrames: s.has_b_frames,
    duration: Number(j.format.duration), bytes: Number(j.format.size), hasAudio: audio !== '',
  };
}

function assertVideoEncoding(info, duration) {
  if (info.codec !== 'h264' || info.profile !== 'Constrained Baseline' || info.level !== 31 ||
      info.width !== SIZE || info.height !== SIZE || info.fps !== `${FPS}/1` ||
      info.pixFmt !== 'yuv420p' || info.bFrames !== 0 || info.hasAudio ||
      info.bytes <= 0 || !Number.isInteger(info.frames) ||
      Math.abs(info.frames - duration * FPS) > 1 ||
      !Number.isFinite(info.duration) || Math.abs(info.duration - duration) > 1 / FPS + 0.001) {
    throw new Error(`El MP4 no cumple el perfil de reproducción: ${JSON.stringify(info)}`);
  }
}

async function verifyExport(ids, manifest) {
  const checksums = new Set();
  let bytes = 0;
  let decoded = 0;
  for (const id of ids) {
    const entry = manifest.media[id];
    if (entry?.encoding !== 'avc-baseline-512-v1' ||
        entry.video !== `assets/exercises/videos/${id}.mp4` ||
        entry.poster !== `assets/exercises/posters/${id}.jpg`) {
      throw new Error(`${id}: falta su demostración con el perfil vigente.`);
    }
    const video = path.join(APP, entry.video);
    const poster = path.join(APP, entry.poster);
    const source = fs.readFileSync(video);
    const checksum = createHash('sha256').update(source).digest('hex');
    if (checksums.has(checksum)) throw new Error(`${id}: el MP4 es idéntico al de otra ficha.`);
    checksums.add(checksum);
    const info = probe(video);
    assertVideoEncoding(info, loadExercise(id).ex.duration);
    if (+info.duration.toFixed(2) !== entry.durationSeconds || info.bytes !== entry.bytes ||
        fs.statSync(poster).size !== entry.posterBytes || entry.posterBytes === 0) {
      throw new Error(`${id}: la duración o los tamaños difieren del manifiesto.`);
    }
    await execFileAsync('ffmpeg', [
      '-nostdin', '-v', 'error', '-xerror', '-threads', '1',
      '-i', video, '-map', '0:v:0', '-f', 'null', '-',
    ]);
    decoded++;
    bytes += info.bytes + entry.posterBytes;
    console.log(`decodificado ${id} (${info.frames} cuadros)`);
  }
  console.log(`${decoded} MP4 distintos decodificados; con pósteres: ${bytes} bytes.`);
}

function readManifest() {
  if (!fs.existsSync(MANIFEST)) return { schemaVersion: 1, rigVersion: RIG_VERSION, media: {} };
  return JSON.parse(fs.readFileSync(MANIFEST, 'utf8'));
}

async function main() {
  const catalog = loadCatalog();
  const known = [...individualIds, ...Object.keys(catalogMotions)];
  const selected = only?.length > 0;
  const ids = (selected ? [...new Set(only)] : known).sort();
  if (new Set(known).size !== known.length) throw new Error('Hay IDs de composición duplicados.');
  if (ids.some((id) => !catalog.has(id) || !known.includes(id))) {
    throw new Error('Se solicitó una composición o ID de catálogo desconocido.');
  }
  const missing = [...catalog.keys()].filter((id) => !known.includes(id));
  if (!selected && missing.length > 0) {
    throw new Error(`Faltan ${missing.length} demostraciones: ${missing.join(', ')}`);
  }
  const results = new Map();
  for (const id of ids) {
    const v = validate(id);
    results.set(id, v);
    console.log(`${v.ok ? 'OK  ' : 'FAIL'} ${id}  huesos ±${v.maxBone}px  apoyos ±${v.maxSlide}px  bucle ${v.loopGap}px`);
    for (const i of v.issues) console.log(`     - ${i}`);
  }
  if ([...results.values()].some((r) => !r.ok)) process.exitCode = 1;
  if (!flag('check') && !flag('render') && !flag('verify')) return;

  const manifest = readManifest();
  if (flag('verify')) {
    if (!selected && Object.keys(manifest.media).length !== ids.length) {
      throw new Error('El manifiesto y el catálogo no tienen la misma cobertura.');
    }
    await verifyExport(ids, manifest);
    return;
  }
  manifest.rigVersion = RIG_VERSION;
  const eligible = ids.filter((id) => results.get(id).ok);
  const queue = eligible.filter((id) => {
    const current = manifest.media[id];
    return !flag('resume') ||
      current?.encoding !== 'avc-baseline-512-v1' ||
      fs.statSync(path.join(APP, current.video), { throwIfNoEntry: false })?.size !== current.bytes ||
      fs.statSync(path.join(APP, current.poster), { throwIfNoEntry: false })?.size !== current.posterBytes;
  });
  console.log(`\n${queue.length} de ${ids.length} composiciones por procesar.`);
  async function processOne(id) {
    const entry = catalog.get(id);
    const { dir, ex } = writeProject(id, entry);
    console.log(`\n== ${id} (${ex.duration}s) ==`);
    if (flag('check')) {
      const report = JSON.parse(hf(['check', dir, '--json']));
      if (!report.ok || report.browserSkipped) throw new Error('Falló la comprobación de HyperFrames.');
      console.log(`OK HyperFrames check ${id}`);
      const snaps = path.join(ROOT, 'renders', 'snapshots', id);
      const times = [0, ex.duration * 0.125, ex.duration * 0.25, ex.duration * 0.375, ex.posterTime].map((t) => t.toFixed(2)).join(',');
      hf(['snapshot', dir, '--at', times, '--no-end', '--output', snaps]);
      console.log(`fotogramas: ${snaps}`);
    }
    if (flag('render')) {
      fs.mkdirSync(path.join(ROOT, 'renders'), { recursive: true });
      fs.mkdirSync(OUT_VIDEO, { recursive: true });
      fs.mkdirSync(OUT_POSTER, { recursive: true });
      const raw = path.join(ROOT, 'renders', `${id}.raw.mp4`);
      const started = Date.now();
      await execFileAsync(process.execPath, [hfBin, 'render', dir,
        '--output', raw, '--fps', String(FPS), '--quality', 'looks',
        '--workers', String(workers), '--quiet'], { cwd: ROOT, env, maxBuffer: 12 * 1024 * 1024 });
      const video = path.join(ROOT, 'renders', `${id}.mp4`);
      const poster = path.join(ROOT, 'renders', `${id}.jpg`);
      // AVC Baseline con resolución múltiplo de 16, 30 fps y cuadros de
      // referencia simples. Mantiene bordes sólidos y facilita la decodificación.
      execFileSync('ffmpeg', [
        '-y', '-v', 'error', '-i', raw, '-an', '-c:v', 'libx264',
        '-profile:v', 'baseline', '-level', '3.1', '-pix_fmt', 'yuv420p',
        '-preset', 'fast', '-tune', 'animation', '-crf', '17',
        '-bf', '0', '-refs', '1', '-g', '30', '-keyint_min', '30',
        '-sc_threshold', '0', '-threads', '2', '-movflags', '+faststart', video,
      ]);
      execFileSync('ffmpeg', ['-y', '-v', 'error', '-ss', String(ex.posterTime), '-i', raw, '-frames:v', '1', '-q:v', '4', poster]);
      const info = probe(video);
      assertVideoEncoding(info, ex.duration);
      fs.copyFileSync(video, path.join(OUT_VIDEO, `${id}.mp4`));
      fs.copyFileSync(poster, path.join(OUT_POSTER, `${id}.jpg`));
      manifest.media[id] = {
        status: 'rendered',
        encoding: 'avc-baseline-512-v1',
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
        kinematics: { maxBoneErrorPx: results.get(id).maxBone, maxContactSlidePx: results.get(id).maxSlide },
      };
      console.log(`render ${id} ${((Date.now() - started) / 1000).toFixed(1)} s → ${info.width}x${info.height} ${info.codec}/${info.profile} ${info.duration.toFixed(2)} s ${(info.bytes / 1024).toFixed(0)} KB, audio: ${info.hasAudio}`);
    }
  }

  let cursor = 0;
  async function work() {
    while (cursor < queue.length) {
      const id = queue[cursor++];
      try {
        await processOne(id);
      } catch (error) {
        console.error(`${id}: ${error.stderr?.trim() || error.message}`);
        process.exitCode = 1;
      }
    }
  }
  await Promise.all(Array.from({ length: Math.min(jobs, queue.length) }, work));

  if (flag('render')) {
    const sorted = Object.fromEntries(Object.entries(manifest.media).sort(([a], [b]) => a.localeCompare(b)));
    manifest.media = sorted;
    fs.writeFileSync(MANIFEST, JSON.stringify(manifest, null, 2) + '\n');
    console.log(`\nmanifiesto: ${MANIFEST} (${Object.keys(sorted).length} clips)`);
  }
}

await main();
