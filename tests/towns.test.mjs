// node tests/towns.test.mjs
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
const file = (name) => readFileSync(new URL(`../${name}`, import.meta.url), 'utf8')
const { read, plain } = new Function(`${file('Towns.js').replace('.pragma library', '')}; return { read, plain }`)()

assert.deepEqual(read('[{"name":"Demoville","latest":"DEMO\\n one","fresh":3}]'), [{ name: 'Demoville', latest: 'DEMO one', fresh: 3 }])
for (const odd of ['', 'x', '{}', 'null']) assert.equal(read(odd), null)
assert.deepEqual(read('[null, 1, {"name":5}, {"name":"A","latest":{},"fresh":"NaN"}, {"name":"B","fresh":-4}]'), [{ name: 'A', latest: '', fresh: 0 }, { name: 'B', latest: '', fresh: 0 }])
assert.equal(read(JSON.stringify(Array(50).fill({ name: 'A' }))).length, 6)
assert.equal(plain('a'.repeat(900), 140).length, 140)
assert.equal(plain('a\u202eb', 9), 'a b')
// Words from outside keep their markup as text: every Text is told so, and none reaches the shell's own tooltip or a command.
const qml = file('BarWidget.qml')
assert.equal(plain('<img src="https://example.invalid/x">', 99), '<img src="https://example.invalid/x">')
assert.equal(qml.match(/^\s+Text \{/gm), null)
assert.match(qml, /component PlainText: Text \{\s+textFormat: Text\.PlainText/)
assert.match(qml, /tooltipText: root\.popupOpen \? "" : "KRP\.MK"/)
for (const [, command] of qml.matchAll(/bar\.run\((.*)\)/g)) assert.doesNotMatch(command, /towns|modelData|\+/)
const [en, sv] = ['en', 'sv'].map((l) => Object.keys(JSON.parse(file(`i18n/${l}.json`))))
assert.deepEqual(sv, en)
console.log('passed')
