# Exact DOM-text assertion fix

Changed `validation-plus/replay.mjs:55` (line 55 before and after).

Before:

```javascript
assert.equal(await page.locator('#alm-plus-validate h2').innerText(), 'Validate the extras in R');
```

After:

```javascript
assert.equal((await page.locator('#alm-plus-validate h2').textContent()).replace(/\s+/g, ' ').trim(), 'Validate the extras in R');
```

The heading is styled with `text-transform: uppercase`, so `innerText()`
returns rendered uppercase text. The assertion now reads DOM `textContent()`,
collapses whitespace, and trims it before comparing the unchanged expected string.

Reviewed all five `.mjs` files under `validation-plus/`, including subdirectories.
This was the only exact-string assertion using `innerText`. The remaining uses
are the regex status assertion at `replay.mjs:54` and diagnostic panel capture at
`upstream-tests/validation-fixture.mjs:14`.

Expected strings, counts, tolerances, app assets, and upstream validation inputs
are unchanged.

Manifest regeneration and verification commands, run from the archive root:

```text
python -B analysis/recut.py manifest
python -B analysis/recut.py verify
```

Node/browser replay was not run, as TASK.md assigns that execution to the
coordinator.

INNERTEXT_FIX_DONE
