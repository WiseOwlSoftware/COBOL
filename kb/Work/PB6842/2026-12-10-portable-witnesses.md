**2026-12-10: four portable witnesses written for the rows only the unverified tests carried; what is left.** Of the 21 tests of
PB6842/PB6843 still `portable: unverified`, 16 carry rows another cleared test already witnesses. Four rows had no cleared
witness and now have one (each run on Wise Owl PASS and on GnuCOBOL 3.2 under WSL; verdicts recorded in the baseline and the
measurements):
- `1985-GR-VI.5.12.4-4`: `pb6842_default_operational_sign_value_85` (PASS on both).
- `1985-GR-XIII.3.17.4-2`: `pb6842_report_default_operational_sign_85` (GnuCOBOL FAIL: its sum counter prints `TOT= \0\00`;
  recorded `gnucobol-nonconformance`, §1985:XIII.4.4.4 GR1).
- `1985-GR-X.5.1-3`: `pb6842_linkage_description_governs_reference_85` (PASS on both).
- `1985-FMT-VI.5.13.2`, `1985-GR-VI.5.13.4-1/-2/-8`: `pb6842_synchronized_items_keep_their_values_85` (PASS on both).

Not witnessable portably: `1985-GR-XV.1.2-p2` and `1985-GR-XV.1.3.4-p1` (the object-time debug switch is controlled outside
COBOL; no program text observes it on a second compiler). The float tests (`float_intrinsic`, `pb420`) and the tool-shape
tests (`pb1153`, `pb5787`) stay unverified: cleared tests witness their rows.

Left for this note: the 28 tests themselves are not rewritten. Next step: a `rewrite.py` arm that compares field by field
(shape a) and inserts a separator literal where adjacency is not the test's point, each with a `selftests/rewrite` case.
Status stays `half`.
