# Changelog

## 2.0.1 (unreleased)

Patch release: accuracy fixes, no API changes.

- `lunation(containing:)` now includes the exact instant of `newMoon(number:)`, so `age(at: newMoon(number: k))` is 0 for every k. About 40 new moons in 1900–2100 used to fall into the previous lunation.
- `MoonIllumination.elongation` is now computed from the Moon's and Sun's apparent longitudes (Meeus ch. 47 and ch. 25) instead of the ch. 48 mean elements. It is within 0.006° of DE440s (was up to 0.44°) and is exactly 0° at `newMoon(number:)`. `isWaxing` therefore changes at the same instant as `lunation(containing:)`; before, it could be up to about 37 minutes off. `fraction` and `phaseAngle` are unchanged.
- `illumination(at:)` now takes about 2 µs per call, up from about 0.1 µs.
