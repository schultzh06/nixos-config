.pragma library
// A calculator for the prompt: + - * / % ^ ( ), a few functions, pi and e.
// Returns null for anything that isn't a sum. (No eval: the text is only parsed.)

const FUNCS = {
    sqrt: Math.sqrt, sin: Math.sin, cos: Math.cos, tan: Math.tan, abs: Math.abs, ln: Math.log,
    log: Math.log10, exp: Math.exp, round: Math.round, floor: Math.floor, ceil: Math.ceil
};
const NAMES = { pi: Math.PI, e: Math.E };

function calc(text) {
    const tokens = text.toLowerCase().replace(/\*\*/g, "^").match(/0x[0-9a-f]+|\d+\.?\d*|\.\d+|[a-z]+|\S/g) || [];
    let i = 0;
    let worked = false; // a lone number isn't a sum

    function fail() { throw new Error("not a sum"); }
    function atom() {
        const t = tokens[i++];
        if (t === undefined) fail();
        if (t === "(") {
            const v = sum();
            if (tokens[i++] !== ")") fail();
            return v;
        }
        if (/^[\d.]/.test(t)) {
            if (t.startsWith("0x")) worked = true;
            const v = Number(t);
            return isNaN(v) ? fail() : v;
        }
        if (Object.prototype.hasOwnProperty.call(FUNCS, t)) {
            if (tokens[i++] !== "(") fail();
            const v = sum();
            if (tokens[i++] !== ")") fail();
            worked = true;
            return FUNCS[t](v);
        }
        if (Object.prototype.hasOwnProperty.call(NAMES, t)) return NAMES[t];
        return fail();
    }
    function power() {
        const base = atom();
        if (tokens[i] !== "^") return base;
        i++;
        worked = true;
        return Math.pow(base, sign()); // right to left
    }
    function sign() {
        if (tokens[i] === "-") { i++; return -sign(); }
        if (tokens[i] === "+") { i++; return sign(); }
        return power();
    }
    function product() {
        let v = sign();
        while (["*", "/", "%"].includes(tokens[i])) {
            const op = tokens[i++], w = sign();
            v = op === "*" ? v * w : op === "/" ? v / w : v % w;
            worked = true;
        }
        return v;
    }
    function sum() {
        let v = product();
        while (["+", "-"].includes(tokens[i])) {
            const op = tokens[i++], w = product();
            v = op === "+" ? v + w : v - w;
            worked = true;
        }
        return v;
    }

    try {
        const v = sum();
        if (i < tokens.length || !worked || !isFinite(v)) return null;
        return String(Number(v.toPrecision(12))); // 0.1+0.2 is 0.3
    } catch (e) {
        return null;
    }
}
