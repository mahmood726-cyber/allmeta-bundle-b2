# Configurable replay port

Both archive browser wrappers now read `REPLAY_PORT`, defaulting to `8000`:

```javascript
const port = Number(process.env.REPLAY_PORT || 8000);
const origin = `http://127.0.0.1:${port}`;
```

File:line references below are relative to `archive/`; before/after line numbers refer to the original and edited files respectively.

| File:line before -> after | Before | After |
|---|---|---|
| `validation-plus/replay.mjs:13` -> `:13-14` | `const origin = 'http://127.0.0.1:8000';` | Port and origin declarations shown above. |
| `validation-plus/replay.mjs:30` -> `:31` | `server.listen(8000, '127.0.0.1', resolve)` | `server.listen(port, '127.0.0.1', resolve)` |
| `bench/ui_smoke.mjs:10` -> `:11-12` | No shared port/origin declarations after `appRoot`. | Port and origin declarations shown above, inserted after `appRoot`. |
| `bench/ui_smoke.mjs:13` -> `:15` | `new URL(req.url,'http://127.0.0.1:8000')` | `new URL(req.url,origin)` |
| `bench/ui_smoke.mjs:22` -> `:24` | `server.listen(8000,'127.0.0.1',resolve)` | `server.listen(port,'127.0.0.1',resolve)` |
| `bench/ui_smoke.mjs:26` -> `:28` | `new URL(route.request().url()).origin==='http://127.0.0.1:8000'` | `new URL(route.request().url()).origin===origin` |
| `bench/ui_smoke.mjs:31` -> `:33` | `page.goto('http://127.0.0.1:8000/multilevel-ma/index.html')` | `page.goto(origin+'/multilevel-ma/index.html')` |
| `RUN_PLAN.cmd:18` -> `:19` | No replay port setting after the Playwright setting. | Added `if not defined REPLAY_PORT set REPLAY_PORT=8000`. |
| `RUN_PLAN_EXPECTED.md:3` -> `:5` | No replay port documentation after the introduction. | Documents the default, both wrappers, preservation of existing values, and `set REPLAY_PORT=8765` as an override example. |

`SOURCE_SHA256.json` is regenerated with the archive's own `analysis/recut.py manifest` command, including this report. The app manifest remains byte-identical. No app assets, corpus data, reference results, expected counts, or tolerances are changed.

Scope check before regeneration: exactly the four source files listed above changed; all other inventoried files were unchanged. No UTF-8 BOMs were introduced. The script search found no remaining hard-coded `127.0.0.1:8000` or `listen(8000` in archive-owned scripts outside the excluded app/data directories; dependency directories and `.git` were excluded from the search.

Node/browser execution was not run: TASK.md states Node cannot start in this sandbox. The integrity result below does not claim a browser replay pass.

Commands run from the archive root:

```text
python -X utf8 -B analysis/recut.py manifest
python -X utf8 -B analysis/recut.py verify
```

Observed output:

```text
$ python -X utf8 -B analysis/recut.py manifest
MANIFESTS REGENERATED (integrity only, not a validation pass)
Exit code: 0

$ python -X utf8 -B analysis/recut.py verify
FAIL: original validation changed: bench/ui_smoke.mjs
Exit code: 1
```

Verification is **FAIL**. The baseline verify passed before these edits (185 app hashes; 385 source hashes; 18 validation pins; 9 webR package pins). The required smoke-wrapper change conflicts with its original-validation hash at `RECUT_PROVENANCE.json:24`. Regenerating the inventory does not change that provenance lock. Its original SHA-256 is `6b3ced96a018a22f32cbc920e78bbd09a7374de73c3bf04bed43ea067eabfbb5`; the edited script is `f788e19222b794eef0e742e61ba71642ba0e863778550adfd31bc909eca28fbf`.

The pin and verifier are preserved under TASK.md's "Change nothing else" constraint. `RUN_PLAN.cmd` will stop at step 07 until the provenance conflict is resolved. This report records the blocker rather than claiming an integrity pass. The manifest is regenerated again after recording this output so it includes the final report.
