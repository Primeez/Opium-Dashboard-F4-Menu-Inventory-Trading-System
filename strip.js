const fs = require('fs');
const path = require('path');

const luaDir = path.join(__dirname, 'lua');

function stripLuaComments(code) {
    let out = [];
    let i = 0;
    let n = code.length;
    let inString = false;
    let stringChar = '';
    let inMultilineString = false;
    
    while (i < n) {
        if (!inString && !inMultilineString) {
            if (code.substr(i, 4) === '--[[') {
                i += 4;
                while (i < n && code.substr(i, 2) !== ']]') {
                    i++;
                }
                i += 2;
                continue;
            } else if (code.substr(i, 2) === '--') {
                i += 2;
                while (i < n && code[i] !== '\n') {
                    i++;
                }
                continue;
            } else if (code.substr(i, 2) === '[[') {
                inMultilineString = true;
                out.push(code.substr(i, 2));
                i += 2;
                continue;
            } else if (code[i] === "'" || code[i] === '"') {
                inString = true;
                stringChar = code[i];
                out.push(code[i]);
                i++;
                continue;
            } else {
                out.push(code[i]);
                i++;
            }
        } else if (inString) {
            if (code[i] === '\\') {
                out.push(code[i]);
                i++;
                if (i < n) {
                    out.push(code[i]);
                    i++;
                }
                continue;
            } else if (code[i] === stringChar) {
                inString = false;
                out.push(code[i]);
                i++;
                continue;
            } else {
                out.push(code[i]);
                i++;
            }
        } else if (inMultilineString) {
            if (code.substr(i, 2) === ']]') {
                inMultilineString = false;
                out.push(code.substr(i, 2));
                i += 2;
                continue;
            } else {
                out.push(code[i]);
                i++;
            }
        }
    }
    
    return out.join("");
}

function walk(dir) {
    let results = [];
    const list = fs.readdirSync(dir);
    list.forEach(file => {
        file = path.join(dir, file);
        const stat = fs.statSync(file);
        if (stat && stat.isDirectory()) {
            results = results.concat(walk(file));
        } else {
            results.push(file);
        }
    });
    return results;
}

const files = walk(luaDir);
files.forEach(file => {
    if (file.endsWith('.lua') && !file.endsWith('sh_config.lua') && !file.includes(path.sep + 'lang' + path.sep)) {
        let content = fs.readFileSync(file, 'utf8');
        let stripped = stripLuaComments(content);
        let lines = stripped.split('\n');
        let cleanLines = [];
        for (let j = 0; j < lines.length; j++) {
            if (lines[j].trim() === '') {
                if (cleanLines.length > 0 && cleanLines[cleanLines.length - 1].trim() !== '') {
                    cleanLines.push(lines[j]);
                }
            } else {
                cleanLines.push(lines[j]);
            }
        }
        fs.writeFileSync(file, cleanLines.join('\n'));
    }
});
console.log("Finished stripping comments.");
