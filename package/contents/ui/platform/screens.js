function matchScreen(screens, geometry, windowScreenName) {
    if (screens.length === 1) return screens[0];

    const matches = Array.from(screens).filter(screen =>
        Math.abs(screen.virtualX - geometry.x) <= 1 &&
        Math.abs(screen.virtualY - geometry.y) <= 1 &&
        Math.abs(screen.width - geometry.width) <= 1 &&
        Math.abs(screen.height - geometry.height) <= 1);

    // A host window can report the primary output even for a secondary containment.
    // Use its connector only among matches for the containment's geometry.
    const identity = windowScreenName && matches.find(screen => screen.name === windowScreenName);
    if (identity) return identity;
    if (matches.length === 1) return matches[0];

    const exact = matches.filter(screen => screen.virtualX === geometry.x &&
        screen.virtualY === geometry.y && screen.width === geometry.width && screen.height === geometry.height);
    return exact.length === 1 ? exact[0] : null;
}
