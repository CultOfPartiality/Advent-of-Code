const { assert } = require('console');
const fs = require('fs');
const os = require('node:os');

function part1(filepath) {
    elements = fs.readFileSync(filepath, 'UTF8').toString().split(os.EOL)
    grouped = Object.groupBy(elements,(el) => el)
    sorted = Object.entries(grouped).sort(([,a],[,b]) => b.length-a.length)
    return sorted.slice(0,3).reduce((acc,x) => acc * Number(x[0]),1)
}

assert(part1(__dirname+'/../testcases/test1.txt')==186276)
assert(part1(__dirname+'/../input.txt')==65837772)
console.log("Part 1:",part1(__dirname+'/../input.txt'))

