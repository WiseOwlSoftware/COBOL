## Entry 4110 — 2026-11-28 15:08 PST — A floating extended string beside a floating currency string is two floating insertion strings (PB6214)

Re-probe at `--std 2023`: `PIC LL$$9` and `PIC $$LL9` (each with `EDITING L FOR NEGATIVE`) bound clean, while `++LL9`, `LL++9` and `--LL9` were
already COBOL1596 (SR12 b) and `$$++9` COBOL1935. The Table-10 walk cannot ask the pair: a floating extended string joins no `seen` set
(PB6177), and putting it there would refuse `LLLL9.99F` and `LLLZZ9`. The fix is in `PictureComposition.Validate` beside the PB6116 count: a
floating extended string plus a floating run of the currency symbol is two floating insertion strings (§2023:13.18.40.5 GR6; SR27 and
NOTE 5), COBOL1934, in either order. `LL$9`, `$LL99`, `$$99` and `LLLZZ9` stay legal.

Goldens: negative `pb6214-picture-floating-extended-beside-floating-currency` (refused at 2023, COBOL1934; the EDITING phrase is a 2023
introduction); unit theory `AFloatingExtendedString_BesideAFloatingCurrencyString_IsRefusedBySR27`. No inventory row closed (`closes_rows: []`).

