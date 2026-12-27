pragma Singleton

import Quickshell

Singleton {
    // Higher is better, -1 is no match. Both in lower case.
    function score(word: string, text: string, loose: bool): real {
        const at = text.indexOf(word);
        if (at >= 0) {
            const wordStart = at === 0 || /[^\p{L}\p{N}]/u.test(text[at - 1]);
            return 100 + (at === 0 ? 40 : wordStart ? 25 : 0) + 30 * word.length / text.length;
        }
        if (!loose)
            return -1;
        // Letters in order, best when close together or at word starts.
        let points = 0;
        let previous = -1;
        for (const letter of word) {
            const next = text.indexOf(letter, previous + 1);
            if (next < 0)
                return -1;
            if (next === previous + 1)
                points += 6;
            else if (/[^\p{L}\p{N}]/u.test(text[next - 1] ?? " "))
                points += 5;
            else
                points -= Math.min(3, (next - previous) / 4);
            previous = next;
        }
        // Scattered letters are no match.
        return points > word.length ? Math.min(90, 20 + points) : -1;
    }

    // Items need `name` and may have `words` (both lower case) and `uses`.
    // Every word of the query has to match.
    function search(query: string, items: var): var {
        const parts = query.toLowerCase().split(/\s+/).filter(p => p);
        if (!parts.length)
            return items;
        const found = [];
        for (const item of items) {
            let total = Math.min(30, 4 * (item.uses ?? 0));
            for (const part of parts) {
                const best = Math.max(score(part, item.name, true), item.words ? 0.6 * score(part, item.words, false) : -1);
                if (best < 0) {
                    total = -1;
                    break;
                }
                total += best;
            }
            if (total >= 0)
                found.push({ item, total });
        }
        return found.sort((a, b) => b.total - a.total).map(f => f.item);
    }
}
