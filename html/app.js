const crosshair = document.getElementById('crosshair');
const hitmarker = document.getElementById('hitmarker');
const killmarker = document.getElementById('killmarker');
const menu = document.getElementById('menu');
const menuPreview = document.getElementById('menuPreview');
const choiceGrid = document.getElementById('choiceGrid');
const noResults = document.getElementById('noResults');
const saveBtn = document.getElementById('saveBtn');
const closeBtn = document.getElementById('closeBtn');
const root = document.documentElement;

const sizeSlider = document.getElementById('sizeSlider');
const sizeValue = document.getElementById('sizeValue');
const opacitySlider = document.getElementById('opacitySlider');
const opacityValue = document.getElementById('opacityValue');
const stepBtns = Array.from(document.querySelectorAll('.step-btn[data-adjust]'));

const colorWheel = document.getElementById('colorWheel');
const colorMarker = document.getElementById('colorMarker');
const colorChip = document.getElementById('colorChip');
const colorValue = document.getElementById('colorValue');
const colorReset = document.getElementById('colorReset');
const swatches = Array.from(document.querySelectorAll('.swatch'));
const searchInput = document.getElementById('searchInput');
const filterTabs = Array.from(document.querySelectorAll('.filter-tab'));
const profileBtns = Array.from(document.querySelectorAll('.profile-btn'));
const bindWeaponBtn = document.getElementById('bindWeaponBtn');
const unbindWeaponBtn = document.getElementById('unbindWeaponBtn');
const weaponStatus = document.getElementById('weaponStatus');

// ---- Style registry ----
// Every reticle is pure CSS/HTML so nothing can ever render as a broken image box.
const STYLE_DEFS = [
  { key: "gravity", name: "Center Gravity", desc: "5-dot tight aim", category: "Simple", layer: "<span class=\"reticle-layer layer-gravity\"><span class=\"gravity-dot center\"></span><span class=\"gravity-dot top\"></span><span class=\"gravity-dot right\"></span><span class=\"gravity-dot bottom\"></span><span class=\"gravity-dot left\"></span></span>" },
  { key: "dot", name: "3D Dot / Sphere", desc: "tiny clean dot", category: "Simple", layer: "<span class=\"reticle-layer layer-dot\"><span class=\"sphere-dot\"></span></span>" },
  { key: "minidot", name: "Micro Dot", desc: "bare precision point", category: "Simple", layer: "<span class=\"reticle-layer layer-minidot\"><span class=\"md-dot\"></span></span>" },
  { key: "microplus", name: "Micro Plus", desc: "tiny plus aim", category: "Simple", layer: "<span class=\"reticle-layer layer-microplus\"><span class=\"mp h\"></span><span class=\"mp v\"></span></span>" },
  { key: "focusdot", name: "Focus Dot", desc: "dot with fine ticks", category: "Simple", layer: "<span class=\"reticle-layer layer-focusdot\"><span class=\"fd-ring\"></span><span class=\"fd-dot\"></span><span class=\"fd-t t\"></span><span class=\"fd-t r\"></span><span class=\"fd-t b\"></span><span class=\"fd-t l\"></span></span>" },
  { key: "quadgap", name: "Quad Gap", desc: "four clean posts", category: "Simple", layer: "<span class=\"reticle-layer layer-quadgap\"><span class=\"qg t\"></span><span class=\"qg r\"></span><span class=\"qg b\"></span><span class=\"qg l\"></span></span>" },
  { key: "dotburst", name: "Dot Burst", desc: "center and satellites", category: "Simple", layer: "<span class=\"reticle-layer layer-dotburst\"><span class=\"db c\"></span><span class=\"db n\"></span><span class=\"db e\"></span><span class=\"db s\"></span><span class=\"db w\"></span></span>" },
  { key: "centerpoint", name: "Centre Point", desc: "dotted round reticle", category: "Simple", layer: "<span class=\"reticle-layer layer-centerpoint\"><span class=\"cp-ring\"></span><span class=\"cp-dot\"></span><span class=\"cp-dash d1\"></span><span class=\"cp-dash d2\"></span><span class=\"cp-dash d3\"></span><span class=\"cp-dash d4\"></span></span>" },
  { key: "opencircle", name: "Open Circle", desc: "clean circle hold", category: "Simple", layer: "<span class=\"reticle-layer layer-opencircle\"><span class=\"oc-ring\"></span><span class=\"oc-gap g1\"></span><span class=\"oc-gap g2\"></span><span class=\"oc-dot\"></span></span>" },
  { key: "dotcross", name: "Dot Cross", desc: "dotted cross arms", category: "Simple", layer: "<span class=\"reticle-layer layer-dotcross\"><span class=\"dc-dot c\"></span><span class=\"dc-dot n1\"></span><span class=\"dc-dot n2\"></span><span class=\"dc-dot e1\"></span><span class=\"dc-dot e2\"></span><span class=\"dc-dot s1\"></span><span class=\"dc-dot s2\"></span><span class=\"dc-dot w1\"></span><span class=\"dc-dot w2\"></span></span>" },
  { key: "doubletap", name: "Double Tap", desc: "paired side posts", category: "Classic", layer: "<span class=\"reticle-layer layer-doubletap\"><span class=\"dt l1\"></span><span class=\"dt l2\"></span><span class=\"dt r1\"></span><span class=\"dt r2\"></span><span class=\"dt-dot\"></span></span>" },
  { key: "shotgun", name: "Shotgun Spread", desc: "wide pellet dots", category: "Classic", layer: "<span class=\"reticle-layer layer-shotgun\"><span class=\"sg c\"></span><span class=\"sg n\"></span><span class=\"sg ne\"></span><span class=\"sg se\"></span><span class=\"sg s\"></span><span class=\"sg sw\"></span><span class=\"sg nw\"></span></span>" },
  { key: "thinx", name: "Thin X", desc: "fine diagonal mark", category: "Classic", layer: "<span class=\"reticle-layer layer-thinx\"><span class=\"tx a\"></span><span class=\"tx b\"></span><span class=\"tx-dot\"></span></span>" },
  { key: "diamond", name: "Diamond Points", desc: "four inward points", category: "Simple", layer: "<span class=\"reticle-layer layer-diamond\"><span class=\"dm n\"></span><span class=\"dm e\"></span><span class=\"dm s\"></span><span class=\"dm w\"></span><span class=\"dm-dot\"></span></span>" },
  { key: "boxdot", name: "Box Dot", desc: "box frame + center", category: "Simple", layer: "<span class=\"reticle-layer layer-boxdot\"><span class=\"bd-box\"></span><span class=\"bd-dot\"></span></span>" },
  { key: "duckhunt", name: "Retro Hunt", desc: "8-bit light-gun target", category: "Classic", layer: "<span class=\"reticle-layer layer-duckhunt\"><span class=\"dh-ring\"></span><span class=\"dh-line dh-h\"></span><span class=\"dh-line dh-v\"></span><span class=\"dh-center\"></span></span>" },
  { key: "classic", name: "Classic FPS", desc: "iconic gap cross", category: "Classic", layer: "<span class=\"reticle-layer layer-classic\"><span class=\"cl-line cl-top\"></span><span class=\"cl-line cl-right\"></span><span class=\"cl-line cl-bottom\"></span><span class=\"cl-line cl-left\"></span></span>" },
  { key: "tcross", name: "T-Cross", desc: "three-post tactical", category: "Classic", layer: "<span class=\"reticle-layer layer-tcross\"><span class=\"tc-line tc-left\"></span><span class=\"tc-line tc-right\"></span><span class=\"tc-line tc-bottom\"></span></span>" },
  { key: "chevron", name: "Chevron", desc: "arrow tip aim", category: "Classic", layer: "<span class=\"reticle-layer layer-chevron\"><span class=\"ch-b ch-l\"></span><span class=\"ch-b ch-r\"></span><span class=\"ch-dot\"></span></span>" },
  { key: "sniper", name: "Sniper Fine", desc: "hairline + mil ticks", category: "Classic", layer: "<span class=\"reticle-layer layer-sniper\"><span class=\"sn-line sn-h\"></span><span class=\"sn-line sn-v\"></span><span class=\"sn-tick th1\"></span><span class=\"sn-tick th2\"></span><span class=\"sn-tick tv1\"></span><span class=\"sn-tick tv2\"></span><span class=\"sn-dot\"></span></span>" },
  { key: "arc", name: "Arc Brackets", desc: "curved side guards", category: "Classic", layer: "<span class=\"reticle-layer layer-arc\"><span class=\"arc-c arc-l\"></span><span class=\"arc-c arc-r\"></span><span class=\"arc-dot\"></span></span>" },
  { key: "pixelbracket", name: "Pixel Brackets", desc: "old-school square aim", category: "Classic", layer: "<span class=\"reticle-layer layer-pixelbracket\"><span class=\"pb-corner p1\"></span><span class=\"pb-corner p2\"></span><span class=\"pb-corner p3\"></span><span class=\"pb-corner p4\"></span><span class=\"pb-dot\"></span></span>" },
  { key: "railcross", name: "Rail Cross", desc: "side rail bars", category: "Classic", layer: "<span class=\"reticle-layer layer-railcross\"><span class=\"rc-line rc-l\"></span><span class=\"rc-line rc-r\"></span><span class=\"rc-line rc-t\"></span><span class=\"rc-line rc-b\"></span><span class=\"rc-dot\"></span></span>" },
  { key: "hollowdot", name: "Hollow Dot", desc: "small ring dot", category: "Classic", layer: "<span class=\"reticle-layer layer-hollowdot\"><span class=\"hd-ring\"></span><span class=\"hd-core\"></span></span>" },
  { key: "location", name: "Location Icon", desc: "marker style aim", category: "Tactical", layer: "<span class=\"reticle-layer layer-location\"><span class=\"loc-ring\"></span><span class=\"loc-dot\"></span><span class=\"loc-line loc-h\"></span><span class=\"loc-line loc-v\"></span><span class=\"loc-corner c1\"></span><span class=\"loc-corner c2\"></span><span class=\"loc-corner c3\"></span><span class=\"loc-corner c4\"></span></span>" },
  { key: "xring", name: "X Ring", desc: "bold X target", category: "Tactical", layer: "<span class=\"reticle-layer layer-xring\"><span class=\"xr-ring\"></span><span class=\"xr-line a\"></span><span class=\"xr-line b\"></span></span>" },
  { key: "gravityring", name: "Gravity Ring", desc: "clean round posts", category: "Tactical", layer: "<span class=\"reticle-layer layer-gravityring\"><span class=\"gr-ring\"></span><span class=\"gr-post top\"></span><span class=\"gr-post right\"></span><span class=\"gr-post bottom\"></span><span class=\"gr-post left\"></span><span class=\"gr-dot\"></span></span>" },
  { key: "targetring", name: "Target Ring", desc: "chunky center ring", category: "Tactical", layer: "<span class=\"reticle-layer layer-targetring\"><span class=\"tr-ring\"></span><span class=\"tr-cross h\"></span><span class=\"tr-cross v\"></span><span class=\"tr-dot\"></span></span>" },
  { key: "triprong", name: "Tri Prong", desc: "three-way spread", category: "Tactical", layer: "<span class=\"reticle-layer layer-triprong\"><span class=\"tp p1\"></span><span class=\"tp p2\"></span><span class=\"tp p3\"></span><span class=\"tp-dot\"></span></span>" },
  { key: "hex", name: "Hex Tech", desc: "slow-spin hex frame", category: "Tactical", layer: "<span class=\"reticle-layer layer-hex\"><span class=\"hx-wrap\"><span class=\"hx e1\"></span><span class=\"hx e2\"></span><span class=\"hx e3\"></span><span class=\"hx e4\"></span><span class=\"hx e5\"></span><span class=\"hx e6\"></span></span><span class=\"hx-dot\"></span></span>" },
  { key: "tacticalbox", name: "Tactical Box", desc: "corner box frame", category: "Tactical", layer: "<span class=\"reticle-layer layer-tacticalbox\"><span class=\"tb c1\"></span><span class=\"tb c2\"></span><span class=\"tb c3\"></span><span class=\"tb c4\"></span><span class=\"tb-dot\"></span></span>" },
  { key: "compass", name: "Compass", desc: "north/south posts", category: "Tactical", layer: "<span class=\"reticle-layer layer-compass\"><span class=\"co-ring\"></span><span class=\"co-post n\"></span><span class=\"co-post e\"></span><span class=\"co-post s\"></span><span class=\"co-post w\"></span><span class=\"co-dot\"></span></span>" },
  { key: "bullseye", name: "Bullseye", desc: "double ring target", category: "Tactical", layer: "<span class=\"reticle-layer layer-bullseye\"><span class=\"be r1\"></span><span class=\"be r2\"></span><span class=\"be-dot\"></span></span>" },
  { key: "combat", name: "Combat Bars", desc: "wide side bars", category: "Tactical", layer: "<span class=\"reticle-layer layer-combat\"><span class=\"cb left\"></span><span class=\"cb right\"></span><span class=\"cb top\"></span><span class=\"cb-dot\"></span></span>" },
  { key: "circlecross", name: "Circle Cross", desc: "ring plus posts", category: "Tactical", layer: "<span class=\"reticle-layer layer-circlecross\"><span class=\"cc-ring\"></span><span class=\"cc h\"></span><span class=\"cc v\"></span><span class=\"cc-dot\"></span></span>" },
  { key: "objective", name: "Objective Lock", desc: "boxed target lock", category: "Tactical", layer: "<span class=\"reticle-layer layer-objective\"><span class=\"ol-box\"></span><span class=\"ol-line h\"></span><span class=\"ol-line v\"></span><span class=\"ol-dot\"></span></span>" },
  { key: "anglelock", name: "Angle Lock", desc: "four angled hooks", category: "Tactical", layer: "<span class=\"reticle-layer layer-anglelock\"><span class=\"al a1\"></span><span class=\"al a2\"></span><span class=\"al a3\"></span><span class=\"al a4\"></span><span class=\"al-dot\"></span></span>" },
  { key: "bracketring", name: "Bracket Ring", desc: "round bracket lock", category: "Tactical", layer: "<span class=\"reticle-layer layer-bracketring\"><span class=\"br-ring\"></span><span class=\"br b1\"></span><span class=\"br b2\"></span><span class=\"br b3\"></span><span class=\"br b4\"></span><span class=\"br-dot\"></span></span>" },
  { key: "depthfocus", name: "Depth Focus", desc: "soft focus rings", category: "Tactical", layer: "<span class=\"reticle-layer layer-depthfocus\"><span class=\"df r1\"></span><span class=\"df r2\"></span><span class=\"df h\"></span><span class=\"df v\"></span><span class=\"df-dot\"></span></span>" },
  { key: "neonv", name: "Neon V", desc: "bright V sight", category: "Tactical", layer: "<span class=\"reticle-layer layer-neonv\"><span class=\"nv left\"></span><span class=\"nv right\"></span><span class=\"nv post\"></span><span class=\"nv-dot\"></span></span>" },
  { key: "animated", name: "Animated Tactical HUD", desc: "neon motion rig", category: "Animated", layer: "<span class=\"reticle-layer layer-animated\"><span class=\"anim-ring anim-outer\"></span><span class=\"anim-ring anim-inner\"></span><span class=\"anim-line anim-h\"></span><span class=\"anim-line anim-v\"></span><span class=\"anim-tick anim-tick-top\"></span><span class=\"anim-tick anim-tick-right\"></span><span class=\"anim-tick anim-tick-bottom\"></span><span class=\"anim-tick anim-tick-left\"></span><span class=\"anim-orbit\"><span></span></span><span class=\"anim-center\"></span></span>" },
  { key: "accuracy", name: "Accuracy Ring", desc: "spinning sweep ring", category: "Animated", layer: "<span class=\"reticle-layer layer-accuracy\"><span class=\"acc-ring outer\"></span><span class=\"acc-ring inner\"></span><span class=\"acc-line h\"></span><span class=\"acc-line v\"></span><span class=\"acc-dot\"></span><span class=\"acc-sweep\"></span></span>" },
  { key: "segmented", name: "Segment Spin", desc: "animated rotating arcs", category: "Animated", layer: "<span class=\"reticle-layer layer-segmented\"><span class=\"seg-wrap\"><span class=\"seg s1\"></span><span class=\"seg s2\"></span><span class=\"seg s3\"></span></span><span class=\"seg-dot\"></span></span>" },
  { key: "radar", name: "Radar Sweep", desc: "animated scanner cone", category: "Animated", layer: "<span class=\"reticle-layer layer-radar\"><span class=\"rd-ring\"></span><span class=\"rd-sweep\"></span><span class=\"rd-dot\"></span></span>" },
  { key: "pulse", name: "Pulse Wave", desc: "animated ping rings", category: "Animated", layer: "<span class=\"reticle-layer layer-pulse\"><span class=\"pu-ring p1\"></span><span class=\"pu-ring p2\"></span><span class=\"pu-dot\"></span></span>" },
  { key: "scanner", name: "Scanner Lock", desc: "sweeping box lock", category: "Animated", layer: "<span class=\"reticle-layer layer-scanner\"><span class=\"sc-box\"></span><span class=\"sc-sweep\"></span><span class=\"sc-line h\"></span><span class=\"sc-line v\"></span><span class=\"sc-dot\"></span></span>" },
  { key: "pulsecross", name: "Pulse Cross", desc: "breathing cross lock", category: "Animated", layer: "<span class=\"reticle-layer layer-pulsecross\"><span class=\"pc-ring\"></span><span class=\"pc h\"></span><span class=\"pc v\"></span><span class=\"pc-dot\"></span></span>" },
  { key: "orbit", name: "Orbit Dot", desc: "rotating satellite dot", category: "Animated", layer: "<span class=\"reticle-layer layer-orbit\"><span class=\"ob-ring\"></span><span class=\"ob-dot\"></span><span class=\"ob-sat\"></span></span>" },
  { key: "chroma", name: "Chroma Split", desc: "RGB offset cross", category: "Animated", layer: "<span class=\"reticle-layer layer-chroma\"><span class=\"chr h main\"></span><span class=\"chr v main\"></span><span class=\"chr h off a\"></span><span class=\"chr v off a\"></span><span class=\"chr h off b\"></span><span class=\"chr v off b\"></span><span class=\"chr-dot\"></span></span>" },
  { key: "bloomring", name: "Bloom Ring", desc: "glowing pulse ring", category: "Animated", layer: "<span class=\"reticle-layer layer-bloomring\"><span class=\"bl r1\"></span><span class=\"bl r2\"></span><span class=\"bl h\"></span><span class=\"bl v\"></span><span class=\"bl-dot\"></span></span>" },
  { key: "scanline", name: "Scanline Lock", desc: "horizontal sweep", category: "Animated", layer: "<span class=\"reticle-layer layer-scanline\"><span class=\"sl-box\"></span><span class=\"sl-sweep\"></span><span class=\"sl h\"></span><span class=\"sl v\"></span><span class=\"sl-dot\"></span></span>" },
  { key: "glitchlock", name: "Glitch Lock", desc: "jittered target box", category: "Animated", layer: "<span class=\"reticle-layer layer-glitchlock\"><span class=\"gl-core\"></span><span class=\"gl g1\"></span><span class=\"gl g2\"></span><span class=\"gl g3\"></span><span class=\"gl g4\"></span><span class=\"gl-dot\"></span></span>" }
];

const styleNames = STYLE_DEFS.map((def) => def.key);
const validStyles = new Set(styleNames);
const styleMap = {};
STYLE_DEFS.forEach((def) => { styleMap[def.key] = def; });
const DEFAULT_STYLE = 'dot';

let selectedStyle = DEFAULT_STYLE;
let savedStyle = DEFAULT_STYLE;
let activeProfile = 1;
let selectedProfile = 1;
let profiles = {};
let favoriteStyles = new Set();
let weaponProfiles = {};
let currentWeapon = 'unarmed';
let weaponProfilesEnabled = true;
let currentFilter = 'all';
let searchTerm = '';
let hitTimer = null;
let killTimer = null;

const limits = { minScale: 0.5, maxScale: 2.0, minOpacity: 0.2, maxOpacity: 1.0 };
const STEP = 0.05;
let selectedScale = 1;
let selectedOpacity = 1;
let savedScale = 1;
let savedOpacity = 1;
let selectedColor = '#ffffff';
let savedColor = '#ffffff';

// Base pixel size per style; multiplied by Config.ReticleScale and GlobalScale.
const sizeVarDefs = {
  dot: { cssVar: '--rs-sphere-dot', base: 3.5 },
  duckhunt: { cssVar: '--rs-duckhunt-size', base: 16 },
  location: { cssVar: '--rs-location-size', base: 15 },
  animated: { cssVar: '--rs-animated-size', base: 28, fallback: 0.5 },
  accuracy: { cssVar: '--rs-accuracy-size', base: 17 },
  centerpoint: { cssVar: '--rs-centerpoint-size', base: 16 },
  xring: { cssVar: '--rs-xring-size', base: 16 },
  gravityring: { cssVar: '--rs-gravityring-size', base: 16 },
  targetring: { cssVar: '--rs-targetring-size', base: 16 },
  pixelbracket: { cssVar: '--rs-pixelbracket-size', base: 15 },
  classic: { cssVar: '--rs-classic-size', base: 18 },
  tcross: { cssVar: '--rs-tcross-size', base: 18 },
  chevron: { cssVar: '--rs-chevron-size', base: 16 },
  dotcross: { cssVar: '--rs-dotcross-size', base: 18 },
  sniper: { cssVar: '--rs-sniper-size', base: 22 },
  diamond: { cssVar: '--rs-diamond-size', base: 16 },
  arc: { cssVar: '--rs-arc-size', base: 16 },
  triprong: { cssVar: '--rs-triprong-size', base: 20 },
  segmented: { cssVar: '--rs-segmented-size', base: 18 },
  radar: { cssVar: '--rs-radar-size', base: 18 },
  pulse: { cssVar: '--rs-pulse-size', base: 20 },
  hex: { cssVar: '--rs-hex-size', base: 18 },
  minidot: { cssVar: '--rs-minidot-size', base: 6 },
  microplus: { cssVar: '--rs-microplus-size', base: 12 },
  focusdot: { cssVar: '--rs-focusdot-size', base: 16 },
  quadgap: { cssVar: '--rs-quadgap-size', base: 18 },
  dotburst: { cssVar: '--rs-dotburst-size', base: 18 },
  opencircle: { cssVar: '--rs-opencircle-size', base: 15 },
  doubletap: { cssVar: '--rs-doubletap-size', base: 18 },
  shotgun: { cssVar: '--rs-shotgun-size', base: 18 },
  thinx: { cssVar: '--rs-thinx-size', base: 18 },
  boxdot: { cssVar: '--rs-boxdot-size', base: 15 },
  railcross: { cssVar: '--rs-railcross-size', base: 18 },
  hollowdot: { cssVar: '--rs-hollowdot-size', base: 10 },
  tacticalbox: { cssVar: '--rs-tacticalbox-size', base: 18 },
  compass: { cssVar: '--rs-compass-size', base: 18 },
  bullseye: { cssVar: '--rs-bullseye-size', base: 17 },
  combat: { cssVar: '--rs-combat-size', base: 19 },
  circlecross: { cssVar: '--rs-circlecross-size', base: 18 },
  objective: { cssVar: '--rs-objective-size', base: 18 },
  anglelock: { cssVar: '--rs-anglelock-size', base: 18 },
  bracketring: { cssVar: '--rs-bracketring-size', base: 18 },
  depthfocus: { cssVar: '--rs-depthfocus-size', base: 19 },
  neonv: { cssVar: '--rs-neonv-size', base: 18 },
  scanner: { cssVar: '--rs-scanner-size', base: 20 },
  pulsecross: { cssVar: '--rs-pulsecross-size', base: 18 },
  orbit: { cssVar: '--rs-orbit-size', base: 18 },
  chroma: { cssVar: '--rs-chroma-size', base: 19 },
  bloomring: { cssVar: '--rs-bloomring-size', base: 19 },
  scanline: { cssVar: '--rs-scanline-size', base: 20 },
  glitchlock: { cssVar: '--rs-glitchlock-size', base: 19 }
};

const gravityBases = { center: 2.4, side: 1.7, gap: 4 };

function nuiPost(name, payload = {}) {
  return fetch(`https://${GetParentResourceName()}/${name}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: JSON.stringify(payload),
  }).catch(() => {});
}

function normalizeStyle(style) {
  const clean = String(style || '').toLowerCase();
  return validStyles.has(clean) ? clean : DEFAULT_STYLE;
}

function normalizeHex(value, fallback = '#ffffff') {
  const clean = String(value || '').toLowerCase();
  return /^#[0-9a-f]{6}$/.test(clean) ? clean : fallback;
}

function cleanScale(value, fallback = 1) {
  const number = Number(value);
  if (!Number.isFinite(number) || number <= 0) return fallback;
  return Math.max(0.15, Math.min(number, 4.0));
}

function clamp(value, min, max, fallback) {
  const number = Number(value);
  if (!Number.isFinite(number)) return fallback;
  return Math.max(min, Math.min(number, max));
}

function round2(value) { return Math.round(value * 100) / 100; }
function setPx(name, value) { root.style.setProperty(name, `${value}px`); }

function getDefaultProfile(slot = 1) {
  return { slot, style: DEFAULT_STYLE, scale: 1, opacity: 1, color: '#ffffff', name: `Profile ${slot}` };
}

function normalizeProfile(slot, raw = {}) {
  const fallback = getDefaultProfile(slot);
  return {
    slot,
    style: normalizeStyle(raw.style || fallback.style),
    scale: clamp(raw.scale, limits.minScale, limits.maxScale, fallback.scale),
    opacity: clamp(raw.opacity, limits.minOpacity, limits.maxOpacity, fallback.opacity),
    color: normalizeHex(raw.color, fallback.color),
    name: String(raw.name || fallback.name).slice(0, 24),
  };
}

function getRawProfile(rawProfiles = {}, slot = 1) {
  // FiveM/Lua numeric tables can arrive in NUI either as {1:{...}} objects or
  // as zero-based JS arrays. Check both so style/size/opacity/color do not jump
  // to the wrong profile after a resource/server restart.
  if (Array.isArray(rawProfiles)) return rawProfiles[slot - 1] || rawProfiles[slot] || rawProfiles[String(slot)] || {};
  return rawProfiles[slot] || rawProfiles[String(slot)] || {};
}

function normalizeProfiles(rawProfiles = {}) {
  const next = {};
  for (let i = 1; i <= 5; i += 1) next[i] = normalizeProfile(i, getRawProfile(rawProfiles, i));
  return next;
}

function loadProfileToEditor(slot, shouldPreview = true) {
  selectedProfile = Math.max(1, Math.min(Number(slot) || 1, 5));
  const profile = profiles[selectedProfile] || getDefaultProfile(selectedProfile);
  selectedStyle = normalizeStyle(profile.style);
  selectedScale = clamp(profile.scale, limits.minScale, limits.maxScale, 1);
  selectedOpacity = clamp(profile.opacity, limits.minOpacity, limits.maxOpacity, 1);
  selectedColor = normalizeHex(profile.color, '#ffffff');
  setChoice(selectedStyle);
  applyUserAdjust();
  updateProfileButtons();
  updateWeaponStatus();
  if (shouldPreview) nuiPost('previewStyle', { style: selectedStyle, scale: selectedScale, opacity: selectedOpacity, color: selectedColor });
}

function saveEditorToProfile() {
  profiles[selectedProfile] = normalizeProfile(selectedProfile, {
    style: selectedStyle,
    scale: selectedScale,
    opacity: selectedOpacity,
    color: selectedColor,
    name: `Profile ${selectedProfile}`,
  });
  activeProfile = selectedProfile;
  savedStyle = selectedStyle;
  savedScale = selectedScale;
  savedOpacity = selectedOpacity;
  savedColor = selectedColor;
}

// ---- Color helpers ----
function hslToHex(h, s, l) {
  s /= 100; l /= 100;
  const k = (n) => (n + h / 30) % 12;
  const a = s * Math.min(l, 1 - l);
  const f = (n) => l - a * Math.max(-1, Math.min(k(n) - 3, Math.min(9 - k(n), 1)));
  const to = (x) => Math.round(x * 255).toString(16).padStart(2, '0');
  return `#${to(f(0))}${to(f(8))}${to(f(4))}`;
}

function hexToHsl(hex) {
  const r = parseInt(hex.slice(1, 3), 16) / 255;
  const g = parseInt(hex.slice(3, 5), 16) / 255;
  const b = parseInt(hex.slice(5, 7), 16) / 255;
  const max = Math.max(r, g, b);
  const min = Math.min(r, g, b);
  const l = (max + min) / 2;
  const d = max - min;
  let h = 0; let s = 0;
  if (d !== 0) {
    s = d / (1 - Math.abs(2 * l - 1));
    if (max === r) h = ((g - b) / d) % 6;
    else if (max === g) h = (b - r) / d + 2;
    else h = (r - g) / d + 4;
    h *= 60;
    if (h < 0) h += 360;
  }
  return { h, s: s * 100, l: l * 100 };
}

function placeMarkerFromColor(hex) {
  if (!colorMarker) return;
  const { h, s } = hexToHsl(hex);
  const rFrac = Math.min(s / 100, 1) * 50;
  const rad = (h * Math.PI) / 180;
  colorMarker.style.left = `${50 + Math.sin(rad) * rFrac}%`;
  colorMarker.style.top = `${50 - Math.cos(rad) * rFrac}%`;
}

function applyUserAdjust() {
  root.style.setProperty('--rs-user-scale', String(selectedScale));
  root.style.setProperty('--rs-user-opacity', String(selectedOpacity));
  root.style.setProperty('--rs-user-color', selectedColor);

  if (sizeSlider) sizeSlider.value = String(selectedScale);
  if (opacitySlider) opacitySlider.value = String(selectedOpacity);
  if (sizeValue) sizeValue.textContent = `${Math.round(selectedScale * 100)}%`;
  if (opacityValue) opacityValue.textContent = `${Math.round(selectedOpacity * 100)}%`;
  if (colorChip) colorChip.style.background = selectedColor;
  if (colorValue) colorValue.textContent = selectedColor.toUpperCase();
  placeMarkerFromColor(selectedColor);
  swatches.forEach((btn) => btn.classList.toggle('active', normalizeHex(btn.dataset.color) === selectedColor));
}

function applyCrosshairAdjust(data = {}) {
  // Runtime display sync. This is intentionally separate from the editor state:
  // the real weapon crosshair must keep the saved profile color after save,
  // resource restart, reconnect, and profile/weapon-profile changes.
  if (data.scale !== undefined) root.style.setProperty('--rs-user-scale', String(clamp(data.scale, limits.minScale, limits.maxScale, selectedScale)));
  if (data.opacity !== undefined) root.style.setProperty('--rs-user-opacity', String(clamp(data.opacity, limits.minOpacity, limits.maxOpacity, selectedOpacity)));
  if (data.color !== undefined) root.style.setProperty('--rs-user-color', normalizeHex(data.color, savedColor));
}

function setColor(hex) { selectedColor = normalizeHex(hex, selectedColor); applyUserAdjust(); }

function applyTheme(theme = {}) {
  const pairs = {
    accentRed: '--rs-red',
    accentOrange: '--rs-orange',
    accentCyan: '--rs-cyan',
    panelBorder: '--rs-panel-border',
    panelWidth: '--rs-panel-width',
    backgroundOpacity: '--rs-bg-opacity',
    backgroundBrightness: '--rs-bg-brightness',
  };
  Object.entries(pairs).forEach(([key, cssVar]) => {
    if (theme[key] !== undefined && theme[key] !== null && theme[key] !== '') root.style.setProperty(cssVar, String(theme[key]));
  });

  // Menu branding comes from Config.Theme so server owners need not edit the HTML.
  if (theme.menuKicker) {
    const kickerEl = document.querySelector('.kicker');
    if (kickerEl) kickerEl.textContent = String(theme.menuKicker).slice(0, 40);
  }
  if (theme.menuTitle) {
    const titleEl = document.querySelector('.title-wrap h1');
    if (titleEl) titleEl.textContent = String(theme.menuTitle).slice(0, 40);
  }
}

function applyConfig(data = {}) {
  const scales = data.scales || {};
  const globalScale = cleanScale(data.globalScale, 1);
  const gravityScale = cleanScale(scales.gravity, 1) * globalScale;
  weaponProfilesEnabled = data.weaponProfilesEnabled !== false;
  applyTheme(data.theme || {});

  if (data.limits) {
    limits.minScale = clamp(data.limits.minScale, 0.1, 4, limits.minScale);
    limits.maxScale = clamp(data.limits.maxScale, 0.1, 4, limits.maxScale);
    limits.minOpacity = clamp(data.limits.minOpacity, 0.05, 1, limits.minOpacity);
    limits.maxOpacity = clamp(data.limits.maxOpacity, 0.05, 1, limits.maxOpacity);
    if (sizeSlider) { sizeSlider.min = String(limits.minScale); sizeSlider.max = String(limits.maxScale); }
    if (opacitySlider) { opacitySlider.min = String(limits.minOpacity); opacitySlider.max = String(limits.maxOpacity); }
  }

  if (data.userScale !== undefined) { savedScale = clamp(data.userScale, limits.minScale, limits.maxScale, savedScale); selectedScale = savedScale; }
  if (data.userOpacity !== undefined) { savedOpacity = clamp(data.userOpacity, limits.minOpacity, limits.maxOpacity, savedOpacity); selectedOpacity = savedOpacity; }
  if (data.userColor !== undefined) { savedColor = normalizeHex(data.userColor, savedColor); selectedColor = savedColor; }

  Object.keys(sizeVarDefs).forEach((key) => {
    const def = sizeVarDefs[key];
    setPx(def.cssVar, def.base * cleanScale(scales[key], def.fallback || 1) * globalScale);
  });
  setPx('--rs-center-dot', gravityBases.center * gravityScale);
  setPx('--rs-side-dot', gravityBases.side * gravityScale);
  setPx('--rs-dot-gap', gravityBases.gap * gravityScale);
  applyUserAdjust();
}

function applyStyleTo(el, style) {
  const next = normalizeStyle(style);
  styleNames.forEach((name) => el.classList.toggle(`style-${name}`, next === name));
  if (el.dataset.builtStyle !== next) {
    el.innerHTML = styleMap[next].layer;
    el.dataset.builtStyle = next;
  }
}

let choices = [];

function isFavorite(style) { return favoriteStyles.has(style); }
function styleMatches(def) {
  if (currentFilter === 'favorite' && !isFavorite(def.key)) return false;
  if (!['all', 'favorite'].includes(currentFilter) && def.category.toLowerCase() !== currentFilter) return false;
  if (!searchTerm) return true;
  const haystack = `${def.name} ${def.desc} ${def.category} ${def.key}`.toLowerCase();
  return haystack.includes(searchTerm);
}

function buildChoiceCard(def, index, visibleCount) {
  const btn = document.createElement('button');
  btn.type = 'button';
  btn.className = 'choice';
  btn.dataset.style = def.key;
  btn.dataset.category = def.category.toLowerCase();
  btn.innerHTML = `<span class="fav-btn ${isFavorite(def.key) ? 'on' : ''}" role="button" title="Favorite" aria-label="Favorite">★</span><span class="choice-category">${def.category}</span><span class="reticle-shell choice-reticle style-${def.key}">${def.layer}</span><strong>${def.name}</strong><small>${def.desc}</small>`;
  btn.addEventListener('click', () => {
    setChoice(def.key);
    nuiPost('previewStyle', { style: selectedStyle, scale: selectedScale, opacity: selectedOpacity, color: selectedColor });
  });
  const favBtn = btn.querySelector('.fav-btn');
  favBtn.addEventListener('click', (event) => {
    event.stopPropagation();
    if (favoriteStyles.has(def.key)) favoriteStyles.delete(def.key); else favoriteStyles.add(def.key);
    nuiPost('toggleFavorite', { style: def.key, favorite: favoriteStyles.has(def.key) });
    renderChoices();
  });
  return btn;
}

function renderChoices() {
  choiceGrid.innerHTML = '';
  const filtered = STYLE_DEFS.filter(styleMatches);
  choices = filtered.map((def, index) => {
    const card = buildChoiceCard(def, index, filtered.length);
    choiceGrid.appendChild(card);
    return card;
  });
  if (noResults) noResults.classList.toggle('show', filtered.length === 0);
  updateFilterCounts();
  updateChoiceState();
}

function buildChoices() { renderChoices(); }

function updateChoiceState() {
  choices.forEach((btn) => {
    btn.classList.toggle('active', btn.dataset.style === selectedStyle);
    btn.classList.toggle('saved', btn.dataset.style === savedStyle && selectedProfile === activeProfile);
  });
}

function setChoice(style) {
  selectedStyle = normalizeStyle(style);
  applyStyleTo(menuPreview, selectedStyle);
  updateChoiceState();
}

function updateFilterCounts() {
  filterTabs.forEach((tab) => {
    const filter = tab.dataset.filter || 'all';
    let count = 0;
    STYLE_DEFS.forEach((def) => {
      if (filter === 'all') count += 1;
      else if (filter === 'favorite' && favoriteStyles.has(def.key)) count += 1;
      else if (def.category.toLowerCase() === filter) count += 1;
    });
    const label = tab.dataset.label || tab.textContent.replace(/\s+\d+$/, '');
    tab.dataset.label = label;
    tab.textContent = `${label} ${count}`;
    tab.classList.toggle('active', currentFilter === filter);
  });
}

function updateProfileButtons() {
  profileBtns.forEach((btn) => {
    const slot = Number(btn.dataset.profile) || 1;
    btn.classList.toggle('active', slot === selectedProfile);
    btn.classList.toggle('saved-profile', slot === activeProfile);
    const profile = profiles[slot] || getDefaultProfile(slot);
    btn.title = `${profile.name} · ${styleMap[normalizeStyle(profile.style)].name}`;
  });
}

function updateWeaponStatus() {
  if (!weaponStatus) return;
  if (!weaponProfilesEnabled) {
    weaponStatus.textContent = 'Weapon profiles disabled in config';
    return;
  }
  const bound = weaponProfiles[String(currentWeapon)];
  if (bound) weaponStatus.textContent = `Current weapon bound to Profile ${bound}`;
  else weaponStatus.textContent = 'No weapon profile bound for current weapon';
}

// ---- Size / opacity controls ----
if (sizeSlider) sizeSlider.addEventListener('input', () => { selectedScale = clamp(sizeSlider.value, limits.minScale, limits.maxScale, selectedScale); applyUserAdjust(); });
if (opacitySlider) opacitySlider.addEventListener('input', () => { selectedOpacity = clamp(opacitySlider.value, limits.minOpacity, limits.maxOpacity, selectedOpacity); applyUserAdjust(); });
stepBtns.forEach((btn) => btn.addEventListener('click', () => {
  const dir = Number(btn.dataset.dir) || 0;
  if (btn.dataset.adjust === 'size') selectedScale = round2(clamp(selectedScale + dir * STEP, limits.minScale, limits.maxScale, selectedScale));
  else selectedOpacity = round2(clamp(selectedOpacity + dir * STEP, limits.minOpacity, limits.maxOpacity, selectedOpacity));
  applyUserAdjust();
}));

// ---- Color wheel ----
let wheelDragging = false;
function pickFromEvent(event) {
  const rect = colorWheel.getBoundingClientRect();
  const cx = rect.left + rect.width / 2;
  const cy = rect.top + rect.height / 2;
  const dx = event.clientX - cx;
  const dy = event.clientY - cy;
  const rMax = rect.width / 2;
  const rFrac = Math.min(Math.hypot(dx, dy) / rMax, 1);
  const hue = (Math.atan2(dx, -dy) * 180 / Math.PI + 360) % 360;
  const sat = rFrac * 100;
  const light = 100 - rFrac * 52;
  setColor(hslToHex(hue, sat, light));
}
if (colorWheel) {
  colorWheel.addEventListener('pointerdown', (event) => { wheelDragging = true; colorWheel.setPointerCapture(event.pointerId); pickFromEvent(event); });
  colorWheel.addEventListener('pointermove', (event) => { if (wheelDragging) pickFromEvent(event); });
  window.addEventListener('pointerup', () => { wheelDragging = false; });
}
swatches.forEach((btn) => btn.addEventListener('click', () => setColor(btn.dataset.color)));
if (colorReset) colorReset.addEventListener('click', () => setColor('#ffffff'));

menuPreview.addEventListener('click', () => menuPreview.classList.toggle('target-preview'));

filterTabs.forEach((tab) => tab.addEventListener('click', () => {
  currentFilter = tab.dataset.filter || 'all';
  renderChoices();
}));
if (searchInput) searchInput.addEventListener('input', () => {
  searchTerm = String(searchInput.value || '').trim().toLowerCase();
  renderChoices();
});
profileBtns.forEach((btn) => btn.addEventListener('click', () => loadProfileToEditor(btn.dataset.profile, true)));

if (bindWeaponBtn) bindWeaponBtn.addEventListener('click', () => {
  weaponProfiles[String(currentWeapon)] = selectedProfile;
  updateWeaponStatus();
  nuiPost('bindWeaponProfile', { profile: selectedProfile });
});
if (unbindWeaponBtn) unbindWeaponBtn.addEventListener('click', () => {
  delete weaponProfiles[String(currentWeapon)];
  updateWeaponStatus();
  nuiPost('unbindWeaponProfile', {});
});

saveBtn.addEventListener('click', () => {
  saveEditorToProfile();
  setChoice(selectedStyle);
  renderChoices();
  updateProfileButtons();
  nuiPost('saveStyle', { profile: activeProfile, style: selectedStyle, scale: selectedScale, opacity: selectedOpacity, color: selectedColor });
});

function closeWithoutSaving() {
  selectedProfile = activeProfile;
  selectedStyle = savedStyle;
  selectedScale = savedScale;
  selectedOpacity = savedOpacity;
  selectedColor = savedColor;
  setChoice(savedStyle);
  applyUserAdjust();
  updateProfileButtons();
  nuiPost('closeMenu', { save: false });
}
closeBtn.addEventListener('click', closeWithoutSaving);
window.addEventListener('keydown', (event) => { if (event.key === 'Escape') closeWithoutSaving(); });

function showHitmarker(data = {}) {
  const kill = !!data.kill;
  const text = String(data.text || (kill ? 'KILL' : 'HIT')).slice(0, 42);
  if (hitmarker) {
    hitmarker.classList.remove('show', 'kill');
    void hitmarker.offsetWidth;
    hitmarker.classList.toggle('kill', kill);
    hitmarker.classList.add('show');
    clearTimeout(hitTimer);
    hitTimer = setTimeout(() => hitmarker.classList.remove('show', 'kill'), kill ? 360 : 160);
  }
  if (kill && killmarker) {
    killmarker.textContent = text;
    killmarker.classList.remove('show');
    void killmarker.offsetWidth;
    killmarker.classList.add('show');
    clearTimeout(killTimer);
    killTimer = setTimeout(() => killmarker.classList.remove('show'), 900);
  }
}

window.addEventListener('message', (event) => {
  const data = event.data || {};
  if (data.action === 'setConfig') { applyConfig(data); return; }
  if (data.action === 'setCrosshair') {
    applyStyleTo(crosshair, data.style);
    applyCrosshairAdjust(data);
    crosshair.classList.toggle('visible', !!data.visible);
    crosshair.classList.toggle('target', !!data.target);
    return;
  }
  if (data.action === 'setWeapon') {
    currentWeapon = String(data.weapon || 'unarmed');
    updateWeaponStatus();
    return;
  }
  if (data.action === 'hitmarker') { showHitmarker(data); return; }
  if (data.action === 'setMenu') {
    profiles = normalizeProfiles(data.profiles || profiles);
    activeProfile = Math.max(1, Math.min(Number(data.activeProfile) || 1, 5));
    selectedProfile = activeProfile;
    favoriteStyles = new Set(Array.isArray(data.favorites) ? data.favorites.map(normalizeStyle).filter((s) => validStyles.has(s)) : []);
    weaponProfiles = data.weaponProfiles || {};
    currentWeapon = String(data.currentWeapon || currentWeapon);
    const active = normalizeProfile(activeProfile, profiles[activeProfile] || getRawProfile(data.profiles || {}, activeProfile) || { style: data.style, scale: data.scale, opacity: data.opacity, color: data.color });
    profiles[activeProfile] = active;
    savedStyle = active.style; selectedStyle = active.style;
    savedScale = active.scale; selectedScale = active.scale;
    savedOpacity = active.opacity; selectedOpacity = active.opacity;
    savedColor = active.color; selectedColor = active.color;
    setChoice(selectedStyle);
    applyUserAdjust();
    renderChoices();
    updateProfileButtons();
    updateWeaponStatus();
    menuPreview.classList.remove('target-preview');
    menu.classList.toggle('open', !!data.visible);
    menu.setAttribute('aria-hidden', data.visible ? 'false' : 'true');
    return;
  }
});

// ---- Init ----
profiles = normalizeProfiles();
buildChoices();
applyStyleTo(crosshair, DEFAULT_STYLE);
setChoice(DEFAULT_STYLE);
applyConfig({ scales: { animated: 0.5 } });
updateProfileButtons();
updateWeaponStatus();
