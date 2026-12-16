function known(ids, preferred) {
    return preferred.find(id => ids.includes(id)) || "";
}

function unique(ids, pattern) {
    const matches = ids.filter(id => pattern.test(id));
    return matches.length === 1 ? matches[0] : "";
}

function gpuBases(ids) {
    const matches = ids.filter(id => /^gpu\/gpu[0-9]+\/(usage|temperature)$/.test(id));
    return Array.from(new Set(matches.map(id => id.substring(0, id.lastIndexOf("/")))));
}
