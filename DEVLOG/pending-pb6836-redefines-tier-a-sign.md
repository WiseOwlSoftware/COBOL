## REDEFINES Tier A compares the representation of the shared characters (PB6836)

Re-probe: `FA PIC 9(4)` under `FS PIC S9(4)` after `MOVE -3 TO FS` answered FA NUMERIC (0003) at --std 85 and 2023, while the same pair with a third `PIC X(4)` view answered NOT NUMERIC (000L). The class was Tier A (one typed long field) because CLR type and byte width matched; the pass never compared sign.

Fix: `ClassifyRedefinesClassesPass.SameCharacterRepresentation` joins the Tier A test. Members must agree on USAGE, byte form, digit count, sign presence and sign kind (LEADING/TRAILING, SEPARATE); otherwise the class is Tier B, one character backing. Sweep: the existing conditions compared only the unit (bit, national); USAGE, digit count and sign kind had the same gap and are covered. Scale and JUSTIFIED are deliberately not compared (scale is per view over shared digits; JUSTIFIED acts at the store). DESIGN-data-model.md section on Tier A updated.

Goldens: `g85_redef_sign_views` (85, §1985:VI.5.10.4 GR2 and §1985:VI.6.3.1.2) and `redef_sign_views` (2002-2023, GR-13.18.44.4-2): the pair and its X-view twin must answer alike (NOT NUMERIC, value -3), and `MOVE "0003"` makes both NUMERIC. No refusal test: the rule has no edition below 85 and no diagnostic.

Verification: Unit filter Redefine/AliasView/Overlay/StorageForm 133 passed; Conformance REDEFINES filter 364 passed; ConformanceSuiteTests 20547 passed, 0 failed; generate.py --check GREEN.
