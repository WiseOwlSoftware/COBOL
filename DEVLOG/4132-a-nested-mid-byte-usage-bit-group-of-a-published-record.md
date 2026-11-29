## Entry 4132 — 2026-11-28 22:29 PST — A nested mid-byte USAGE BIT group of a published record keeps its image (PB6371); PB6208: bare ALTER. and ENTER. at 2002+ are paragraph headers, not an under-reject; PB5752: the COMMUNICATION SECTION refusal in an OO definition names itself; COBOL2729 says a report is not visible when it is not, instead of blaming the qualifier (PB5916)

### A nested mid-byte USAGE BIT group of a published record keeps its image (PB6371)

PB6270 gave every published record struct an `__image`, except a nested USAGE BIT group starting mid-byte, whose emitted
`__TryGet` guarded the byte-granular `Substring` with `__at % 8 == 0`. Its `AsImage` then landed into an all-zero blank and
dropped the FILLER bits. Re-probe on this tree (new test, a record with `LK-S` at bit 3 holding X(2), FILLER(3), Y(2)):
the old emission gave C0 for `LK-S.AsImage()`; the filler bits 101 were lost.

Fix at the one place: for a bit group `PublishedRecordEmitter.Emit` now emits `__r.__image = CobolBits.Pack(CobolBits.ReadWindow(__s, __at, <WidthBits>), <WidthBits>)`,
the group's own bit window packed from bit zero (ceil(bits/8) characters, trailing bits zero), for the root, a byte-aligned
nested group and a mid-byte one alike, so there is no second arm. Golden:
`HostEntryTests.AHost_KeepsTheFillerBitsOfAMidByteNestedBitGroup_AcrossFromImageAndAsImage` (E8, one character; the root
image 1D 3F unchanged). Citations checked: §2023:8.5.1.6.3, §2023:14.2.3 GR8. Targeted run: HostEntryTests 12 passed, 0 failed
(includes the PB6270 bit tests). Sibling sweep: the only other `__at % 8` image guard was this one (`grep "__at % 8"`).

### PB6208: bare ALTER. and ENTER. at 2002+ are paragraph headers, not an under-reject

PB6119's probe saw no error for `ALTER.` and `ENTER.` at --std 2023. Re-probe on a fresh build: at --std 85 both draw
COBOL5506 (an operand still due); at 2002, 2014 and 2023 both compile and run. ALTER and ENTER are reserved only at 85
(ReservedWords.Table.cs; absent from §2023:8.9), so at 2002+ the bare word before a period is a paragraph header and a legal
user-defined word (§2023:8.3.2.1 SR1). A program defining and PERFORMing paragraphs ALTER and ENTER prints both DISPLAYs at
2023 and draws COBOL0901 at 85; the real `ALTER P1 TO PROCEED TO P2.` draws COBOL0810 and COBOL1757 at 2023. Nothing to
fix; PB6208 is retired with that evidence. No code, golden or diagnostic code used (COBOL8299-COBOL8301 returned).

### PB5752: the COMMUNICATION SECTION refusal in an OO definition names itself

A COMMUNICATION SECTION in a method, factory or instance definition was already refused COBOL1519, but `SectionName` and `AdmittedIn` fell to their `_` defaults, so the message said "SCREEN SECTION ... only in a factory or instance definition", and the clause was the non-citation "ISO/IEC 1989:2002 Annex A". Re-probe on this build (g2-cg-method-cd-instance.cob, --std 2002) showed it. Fix in `OoDefinitionRules`: a Communication arm in both switches ("COMMUNICATION SECTION", "it may appear only in a program definition"), both switches now total (unknown section throws), and the clause is `§2002:10.5.2 SR4` for a method, `§2002:A` for factory and instance (both cite.py-checked). Now: "method 'M1': a method definition shall not contain a COMMUNICATION SECTION — it may appear only in a program definition (ISO §2002:10.5.2 SR4)". Drift tests: every section has its own name and phrase; the Communication verdicts. OoDefinitionRulesDriftTests: 27 passed. Existing refusal cases already cover the program-level behavior.

### COBOL2729 says a report is not visible when it is not, instead of blaming the qualifier (PB5916)

`PAGE-COUNTER OF R1` in a contained program, where R1 is a non-GLOBAL report of the containing program, was refused with "the qualifier shall name a report description entry", which blames a qualifier that does name one. Re-probed on this tree at --std 85 and 2023: reproduced. `CounterResolver.ReportOf` now gives the PB5906 shape the file side already had in `LinageFileOf`: the qualifier "names no report this program can reference", the GLOBAL rule of the running edition (§1985:II.6.2.1, §2002:8.4.5.1.1, §2014:8.4.5.1.1, §2023:8.4.6.2.2, each checked with cite.py), and the counter qualification rule as before. The sibling arm (unqualified, no or several reports) already states its own cause. Test: `EditionCitationTests.PageCounterOfALocalReportOfTheContainer_SaysItIsNotVisible`, four editions; the EditionCitation, ReferenceIdentificationDrift and ResolutionModeDrift filters pass 22/22. No new code, no inventory row.

