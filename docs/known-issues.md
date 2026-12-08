# Known issues

- PMD 7 does not analyse 12 files (a processing error in `build/reports/pmd/main.xml`, an NPE in type resolution).
  Cause: in ForgeGradle's `forgeBin` jar, `net.minecraft.util.IObjectIntIterable` has no generic signature, but
  `RegistryNamespaced` extends `IObjectIntIterable<V>`. PMD 6 did not resolve types this far. Files that reach a
  `RegistryNamespaced` (for example `Item.REGISTRY`) get no PMD findings. The fix is in ForgeGradle or PMD, not here.
