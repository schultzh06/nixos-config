.pragma library
// Fuzzy matching. Every word has to match; higher scores are better, 0 is no match.

function word(w, text, loose) {
    const at = text.indexOf(w);
    if (at === 0) return text.length === w.length ? 120 : 100;
    if (at > 0) return /[\s\-_./(]/.test(text[at - 1]) ? 80 : 60;
    if (!loose) return 0;
    // the letters in order and close together
    let from = -1, first = -1;
    for (const ch of w) {
        from = text.indexOf(ch, from + 1);
        if (from < 0) return 0;
        if (first < 0) first = from;
    }
    const gaps = from - first + 1 - w.length;
    return gaps > w.length + 2 ? 0 : Math.max(1, 40 - gaps - first);
}

// `loose` also takes letters with gaps: "ffx" for firefox
function score(query, text, loose) {
    let total = 0;
    const lower = text.toLowerCase();
    for (const w of query.toLowerCase().split(/\s+/)) {
        if (!w) continue;
        const s = word(w, lower, loose);
        if (s === 0) return 0;
        total += s;
    }
    return total;
}
