# Additional verification

**Modeled:** Action-loop detection: reversed action window, contiguous suffix and cap.

**Source replay:** 86,016 native action updates (two distinct action keys), with reset also checked after each sequence. This compares source behavior to the modeled contract on bounded inputs, not a proof of semantic equivalence.

**Not verified:** Action JSON equality is assumed; screen hashes, UI-tree parsing, actual ADB, time budgets outside the initial proof, tool dispatch, marketplace, notifications and workflows are not verified.

Reproduce from repository root with Lean 4.35.0:

```sh
lean docs/verification/ExtendedAudit.lean
node --input-type=module - <<'JS'
import assert from 'node:assert/strict'; import {DefaultStuckDetector} from './src/adb/stuck-detector.ts';
let count=0;
for(let w=1;w<=6;w++)for(let t=1;t<=7;t++)for(let i=0;i<256;i++){
 let window=[]; const d=new DefaultStuckDetector({actionWindowSize:w,actionRepeatThreshold:t,onStuck:()=>seen++}); let seen=0;
 for(let j=0;j<8;j++){const v=Boolean(i&(1<<j));window.unshift(v);window=window.slice(0,w);let trailing=0;for(let x of window){if(x!==v)break;trailing++;}
 const before=seen; d.recordAction(v?'A':'B',{});assert.equal(seen-before,Number(trailing>=t));count++;}
 d.reset();assert.equal(d.isStuck().stuck,false);
}
console.log(count)
JS
```
