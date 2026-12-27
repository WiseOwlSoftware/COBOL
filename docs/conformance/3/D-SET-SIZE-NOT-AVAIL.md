- **D-SET-SIZE-NOT-AVAIL — SET SIZE OF — the storage-physically-unavailable EC-STORAGE-NOT-AVAIL leg (§2023:14.9.39.4 GR38 third sentence)**:
  **implemented, not assumed away.** All three of GR37/GR38's outcomes are live and each sets the nonfatal
  EC-STORAGE-NOT-AVAIL under `>>TURN EC-STORAGE-NOT-AVAIL CHECKING ON`: a value that does not evaluate to a
  nonnegative number gives length 0 (GR37: a floating-point NaN is not a number, and −∞ is negative) <!-- maintainers: so both take
  it — `conformance:cases/_unassigned/pb2647_set_size_not_finite` -->; a value above the item's §2023:8.5.1.10.1 **maximum size**,
  +∞ included (an infinity is a number in ISO/IEC 60559), is clamped to that
  maximum (GR38 second sentence); and, when the host cannot hand over the storage that expansion needs, **the size
  is not changed** (GR38 third sentence) — an `OutOfMemoryException` at the growth site inside
  `CobolDynString.SetSize`, which returns the item unchanged instead of letting a framework exception escape into
  generated code. The condition is raised ONCE per statement: a request that already took the clamp leg has set it
  to exist. <!-- maintainers: Goldens `conformance:cases/14.9.39-SET/ec_storage_not_avail` (a LIMIT-phrase item) and `conformance:cases/8.5.1.10-Variable-length-data-items/pb463_dyn_implementor_maximum` (an
  item with none). -->
  The maximum size is computed by the one producer
  `CobolDynString.MaxSizeOf` for EVERY dynamic-length item (A.1 item 62 below), which makes the clamp the one
  path for an over-large request and the narrowing exact by construction rather than by inspection. The integer-2
  literal form is compile-time bounded by SR34 (`SetCapacityBinder.BindSetSize` over `SetLiteralAmount`, COBOL2113),
  so its out-of-range
  cases are compile diagnostics, not this runtime EC.
