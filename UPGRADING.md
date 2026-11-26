# Upgrading & Compatibility Guide (`UPGRADING.md`)

MONODROMIA follows [Semantic Versioning 2.0.0](https://semver.org/).

## `v1.0.0` (Initial Public Release — 2026-11-25)
- **Stable Public API (`src/engine/monodromia-core.js`):** All exported pillar functions (`hatanoNelsonEigenvalues`, `epPetermannAnalysis`, `geronoBlochBands`, `geronoDiscriminant`, `geronoKnotDeterminant`, `tl3WordBracket`, `traceBraid3`, `ptDimerAnalysis`, `stepChasePde2D`, `dipoleExactFrozenCount`, `dipoleKrylovSectors`) are frozen for the `1.x` series.
- **Stable Lean Contract (`lean/Challenge.lean`):** The eight contract definitions (`T1_HatanoNelsonGBZ` through `T7_NonVacuitySanity` and `AllMonodromiaTheorems`) are frozen for `1.x`. Any breaking signature change will increment the major version (`2.0.0`).
- **Deprecation Policy:** Deprecated JS exports or Lean theorems emit warnings for at least one minor release before removal in the next major release.
