**2026-12-05, review finisher of train-20261205T013911Z: review round 1 (R1-1 to R1-6) answered, and one recorded refusal (decision).**

Fixed on the branch:
- R1-1: a DEFAULT or DESTINATION operand is resolved in the scope of the source element that declares the entry, at the screen and at
  each statement's stage two (`ValidateBinder.InDeclaringElement`, the owner method read from `OoDataBinder.RootOwner`, as
  `DataBinder.ScopeOf` reads it). A method's entry names the method's items; an object's entry validated inside a method names the
  object's items even where the method declares the same spelling (§2023:11.7.4 GR5). Golden `pb5577-destination-method-scope`.
- Sibling found in the sweep: a contained program that validated its container's GLOBAL record skipped stage two silently, because the
  clause facts were looked up only in the contained program's own binder (`nestglob2.cob`: `OUTER B=0`, expected 7). The containers'
  clause facts are now inherited (`InheritedGlobals.ValidationClauses`, offered by `InheritStep.Seed`). Golden
  `pb5577-destination-contained-program`.
- R1-2: GR9 and GR10 (§2002:14.8.46.3) compare "the data item referenced by identifier-1", as subscripted, with the clause's operand, as
  subscripted (`StorageExtent.CertainlyOverlap`); refusal only when the overlap is certain at compile time. Goldens
  `pb5577-validate-other-occurrence` (accepted) and `pb5577-validate-same-occurrence` (COBOL9098).
- R1-3: DESTINATION SR3 asks every data-name and index-name in identifier-1's subscripts and reference modifier. Golden
  `pb5577-destination-global-subscript` (COBOL9097).
- R1-4, R1-5, R1-6: the COBOL9097 catalog text, the PB5580 Sites line, and the method lookups (`MethodRoster.FindOwn`,
  `MethodRoster.FindInherited`; `MethodRosterLookupDriftTests` now also refuses `.OwnMethod(` and `RosterKey ==` outside the roster).

**Decision: one recorded refusal of legal source (CLAUDE.md rule 3).** A container's DEFAULT or DESTINATION clause whose operand (or a name
in its subscripts) is hidden in the contained program by a nearer declaration (§2023:8.4.6.2.1 GR3a) is refused by name, COBOL7363, in
the contained program's VALIDATE (golden `pb5577-destination-contained-hidden`). The clause names the container's item. Resolving it in the
container's scope from the contained program needs a resolver that looks up names at a given containment depth, which no reference
resolution has today. The case needs a contained program that re-declares a name its container's GLOBAL clause uses; the refusal is loud,
and the alternative, the nearer item, would be a silent wrong move. Lift it when the resolver gains a depth-bounded lookup
(`ValidateBinder.NearerDeclaration` marks the site).
