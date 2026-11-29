// zzGroundedQoL_P patch table and JSON patcher/verifier (UAssetGUI JSON, UE 4.27): 4 storage BPs + GlobalBuildingData.
// Hauling 20 / StorageRadius 20000 live in qol-values.json and are applied to the stock BP chunk by transplant-bp.js
// (retoc to-zen corrupts BP_SurvivalPlayerCharacter, see docs/GOTCHAS.md).
//   node patch-qol.js assets                      list asset paths (relative to Maine/Content), one per line
//   node patch-qol.js baseline <jsonDir>          assert unpatched stock values
//   node patch-qol.js patch <jsonDir> <outDir>    write patched JSON (only edited assets)
//   node patch-qol.js verify <jsonDir>            assert patched values (and the added coziness property)
// <jsonDir> holds <AssetName>.json per asset (UAssetGUI tojson output).
const fs = require('fs');
const path = require('path');

const STORE = 'Blueprints/Items/Buildings/Storage/';

// op 'set' edits an existing property (base = expected stock value);
// op 'add-float' clones a FloatProperty (template) into the export and adds the name-map entry (base null).
const TABLE = [
  { id: 'plank-storage', asset: STORE + 'BP_PlankStorage', export: 'Default__BP_PlankStorage_C', prop: 'Capacity', base: 24, value: 40, op: 'set' },
  { id: 'log-storage', asset: STORE + 'BP_LogStorage', export: 'Default__BP_LogStorage_C', prop: 'Capacity', base: 21, value: 40, op: 'set' },
  { id: 'plank-tier3', asset: STORE + 'BP_PlankStorage_Tier3', export: 'Default__BP_PlankStorage_Tier3_C', prop: 'Capacity', base: 60, value: 200, op: 'set' },
  { id: 'log-tier3', asset: STORE + 'BP_LogStorage_Tier3', export: 'Default__BP_LogStorage_Tier3_C', prop: 'Capacity', base: 60, value: 200, op: 'set' },
  { id: 'coziness-radius', asset: 'Blueprints/Global/GlobalBuildingData', export: 'GlobalBuildingData', prop: 'CozinessCheckRadius', base: null, value: 4000, op: 'add-float', template: 'BuildSoundRange' },
];

const assetName = (a) => path.basename(a);
const assets = () => [...new Set(TABLE.map((r) => r.asset))];
const loadJson = (dir, asset) => JSON.parse(fs.readFileSync(path.join(dir, assetName(asset) + '.json'), 'utf8'));
const exportData = (doc, row) => {
  const matches = doc.Exports.filter((e) => e.ObjectName === row.export);
  if (matches.length !== 1) throw new Error(`${row.id}: export ${row.export} matched ${matches.length} times in ${row.asset}`);
  return matches[0].Data;
};
const findProp = (data, row) => data.find((p) => p.Name === row.prop);

function read(dir, row, doc) {
  const p = findProp(exportData(doc, row), row);
  return p ? p.Value : undefined;
}

function check(dir, which) {
  const docs = {};
  let bad = 0;
  for (const row of TABLE) {
    const doc = docs[row.asset] || (docs[row.asset] = loadJson(dir, row.asset));
    const got = read(dir, row, doc);
    const want = which === 'baseline' ? (row.base === null ? undefined : row.base) : row.value;
    const ok = got === want;
    if (!ok) bad++;
    console.log(`${ok ? 'PASS' : 'FAIL'} ${which} ${row.id}: ${row.export}.${row.prop} = ${got === undefined ? '(absent)' : got} (want ${want === undefined ? '(absent)' : want})`);
    if (which === 'verify' && row.op === 'add-float' && !doc.NameMap.includes(row.prop)) {
      bad++;
      console.log(`FAIL verify ${row.id}: NameMap lacks ${row.prop}`);
    }
  }
  return bad;
}

function patch(dir, outDir) {
  fs.mkdirSync(outDir, { recursive: true });
  for (const asset of assets()) {
    const doc = loadJson(dir, asset);
    for (const row of TABLE.filter((r) => r.asset === asset)) {
      const data = exportData(doc, row);
      const existing = findProp(data, row);
      if (row.op === 'set') {
        if (!existing) throw new Error(`${row.id}: ${row.prop} not found`);
        if (existing.Value !== row.base) throw new Error(`${row.id}: stock value ${existing.Value}, expected ${row.base} (game patched? update the table)`);
        existing.Value = row.value;
      } else {
        if (existing) throw new Error(`${row.id}: ${row.prop} already serialized; use op set`);
        const tmpl = data.find((p) => p.Name === row.template);
        if (!tmpl) throw new Error(`${row.id}: template ${row.template} not found`);
        const np = JSON.parse(JSON.stringify(tmpl));
        np.Name = row.prop;
        np.Value = row.value;
        data.push(np);
        if (!doc.NameMap.includes(row.prop)) doc.NameMap.push(row.prop);
      }
    }
    fs.writeFileSync(path.join(outDir, assetName(asset) + '.json'), JSON.stringify(doc));
    console.log(`patched ${asset}`);
  }
}

const [cmd, a1, a2] = process.argv.slice(2);
try {
  if (cmd === 'assets') console.log(assets().join('\n'));
  else if (cmd === 'baseline' || cmd === 'verify') process.exit(check(a1, cmd) ? 1 : 0);
  else if (cmd === 'patch') patch(a1, a2);
  else throw new Error('usage: patch-qol.js assets | baseline <dir> | patch <dir> <out> | verify <dir>');
} catch (e) {
  console.error('ERROR ' + e.message);
  process.exit(2);
}
