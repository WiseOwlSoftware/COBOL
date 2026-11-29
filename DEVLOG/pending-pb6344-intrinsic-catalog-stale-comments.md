## PB6344: IntrinsicCatalog.Build's block comments state the live catalog, and a drift test holds them

**The mechanism.** `IntrinsicCatalog.Build` carried two comments that contradicted the rows beneath them (R2 finding
`data-binding-6--code--f1#2` of the PB1754 review). The COBOL-2002 block heading read "implemented where the runtime body is
trivial; Deferred otherwise", and the A.4.9 locale paragraph read "documented non-support until their increment lands".

**Re-probe at 4c9dbe7e4b.** `grep "IntrinsicBind.Deferred"` over the file finds it only in two doc comments, and no `Add` row
binds anything but `IntrinsicBind.Runtime` or `IntrinsicBind.Fold`, so both comments were stale as the note said.

**The fix.** The heading now says every 2002 row binds Runtime or Fold, and names the new `IntrinsicBindDriftTests`, which
holds every clause 15 function's row to Runtime or Fold. Before this nothing checked the claim. The test was mutation-checked:
with ABS set to Deferred it fails, reporting "ABS binds Deferred". The locale paragraph keeps only the live facts: the
positional `[locale-name-1]` (§2023:15.51.2 to 15.54.2, each cite-checked), the `l` kind (§2023:15.3 AR8) and CobolLocale.*.
The sibling sweep found the same retired history in the same file. The STANDARD-COMPARE paragraph explained its ArgKinds column
by the deleted `Unsupported` member, and a "⚙ Until PB64 T4" paragraph described the COBOL1518 route. Both now state the
current facts only, and the history stays in the DEVLOG. A repository grep for the stale phrases in `src/` found no other site.

**Neutrality.** The `src/` diff changes comment text only. The one code line it touches, the LOCALE-TIME-FROM-SECONDS row,
loses only its trailing "— LIVE (PB64 T4)".

**Goldens.** None. This is a behavior-neutral comment correction, and the note closes no inventory row (`closes_rows: []`,
with its reason).

**Targeted tests.** The unit intrinsic drift classes (IntrinsicBind, IntrinsicIntroduction, IntrinsicArgumentClass,
IntrinsicEditionClauses, Intrinsic1989Module): `Passed!  - Failed:     0, Passed:    49`.
