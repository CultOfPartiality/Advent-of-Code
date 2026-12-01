const { assert } = require('console');
const fs = require('fs');
const os = require('node:os');

function part1(filepath) {
    elements = fs.readFileSync(filepath, 'UTF8').toString().split(os.EOL)
    grouped = Object.groupBy(elements,(el) => el)
    sorted = Object.entries(grouped).sort(([,a],[,b]) => a.length-b.length)
    return sorted.slice(0,3).reduce((acc,x) => acc * Number(x[0]),1)
}

assert(part1(__dirname+'/../testcases/test1.txt')==193050)
assert(part1(__dirname+'/../input.txt')==49776384)
console.log("Part 1:",part1(__dirname+'/../input.txt'))

