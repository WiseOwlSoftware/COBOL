## Listing: the character-position rule and the printed-line decision each written once; the enum converter built in source (PB6227, PB6324, PB6326)

Wave 20262190 group A, three R2 findings of the PB1754 review, behavior-neutral.

**PB6227, the character-position rule.** The renderers re-spelled "a valid surrogate pair is one position" four times
(`TextListingRenderer.IndexAfterPositions`, `Positions`, `Wrap`; `HtmlListingRenderer.SourceWriter.Marked`), the compiler's
`SyntaxSpanBuilder.Finish` counted pairs backwards, and `ReferenceFormatMap.CharacterPositionAt` did the same in the front end.
The Listing assembly references no project, so it now carries the listing side's one definition, `ListingPositions` (public, for
a reader of a JSON column too); every listing site and `SyntaxSpanBuilder` call it (the compiler cannot see the front end's
internal `CharacterPositions`), and `ReferenceFormatMap` calls `CharacterPositions.PositionAt`. Two drift tests in
`PhysicalLinesDriftTests`: the two definitions answer alike on all 341 texts of up to four of {X, space, high, low}, and no other
site under the Frontend, the Listing assembly or Compiler/Listing spells a surrogate test. Re-probe: the six sites were read at
the base (ac48bc9080) as the note describes; the backward pair count equals the forward walk (a low surrogate is paired only
after a high one, which always starts a character).

**PB6324, whether a line prints.** `ListingLine.Printing` (`Printed`, `NotListed`, `ReplacedWithDateCompiled`) is derived from
`Listed` and `Replacement` in the model, `[JsonIgnore]`, so the JSON listing is unchanged and a reader derives the same answer.
The text renderer's source rows, `HtmlListingRenderer.HiddenReason` and the statistics count read it. `Unlisted` still counts
`NotListed` only (neutral); its description, and the schema's (regenerated, descriptions only), now say so. Whether it should
also count the DATE-COMPILED entry lines is a defect lead in the report.

**PB6326, the enum converter.** `EnumNameConverterFactory.CreateConverter` no longer calls `Activator.CreateInstance`: it closes
the source-written `ConverterOf<T>` (`new EnumNameConverter<T>(laterMinor)`), so the constructor's call is visible to the compiler,
CA1812 and the census (R0-0188 answered), and deleting the constructor fails the build.

`docs/rearchitecture/DESIGN-listing.md` sections 4.5, 4.6 and the HTML source paragraph describe the new shape.

Self-review: architecture (one definition per assembly side, pinned; the printed answer has one owner), full code (each rewrite
equals the code it replaced, including `CharacterPositionAt` past the text's end and before 0, and `Wrap`'s last piece),
performance (`SyntaxSpanBuilder` now scans each prefix for a surrogate, vectorized; `CaretRow` gains the fast path), duplication
(no surrogate test left in the scanned trees outside the two definitions).

Verdicts: unit `Passed! - Failed: 0, Passed: 1172` (filter Listing, PhysicalLinesDrift, CharacterPositions, ReferenceFormat,
SourceTextClass, ArchitectureEdges); conformance `Passed! - Failed: 0, Passed: 100` (filter Listing); `=== ARCH-ORACLE: IDENTICAL —
23833 cases (baseline ac48bc9080ec, new b7c040cc8ffa) ===`.
