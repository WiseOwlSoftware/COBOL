---
heading: "## 1. Conformance summary (§2023:4.2.16)"
---
WiseOwl COBOL is a **standard-conforming** COBOL implementation targeting ISO/IEC 1989:2023, with correct support for
the 1985, 2002, and 2014 editions selected by `--std`. The COBOL-85 claim (`--std 85`: the high subset of ANSI X3.23-1985
with the highest level of every optional module) is §9, computed from the 1985 rules and their states. It implements the required nucleus and the standard modules
except the optional/processor-dependent facilities listed as **not supported** below; the per-module
optional-element dispositions are §5 (only Claimed/Partial rows there are claimed). Per §2023:4.2.6, an
implementation need not implement processor-dependent elements for which support is not claimed; per §2023:4.2.7, an
optional element is implemented only when support is claimed. The **documented non-support facilities**
(§4; the asynchronous messaging facility is provided and is not one of them) are recognized at compile time with a NAMED diagnostic.
The VALIDATE facility (A.4.14) is built and claimed; §4 item 3 documents it. **SCREEN handling is a REFUSAL** —
**COBOL1560** (the data / environment surface) and **COBOL1707** (the procedure surface), both Errors,
at every edition where the words are reserved — because Annex A.4.1 admits an optional element's syntax
"only when support for that language element is claimed", which is a prohibition on ACCEPTING and not a
licence to accept-and-flag. The A.4.13 module (WRITE / REWRITE FILE, **Claimed**) is provided. The A.4.8 module (FORMAT / SELECT WHEN) is **Partial**: provided except for the three record shapes §5 names. Commit and rollback (A.4.3, **Claimed**) is
**provided for every organization §2023:9.1.18.2 admits** — RELATIVE and INDEXED files in the keyed store engine, SEQUENTIAL
and LINE SEQUENTIAL files (the print stream included) in a transaction journal — complete for the sequential
and keyed organizations alike: an OPEN OUTPUT that replaces a RELATIVE or INDEXED file, a DELETE FILE that removes one and an OPEN that creates one are journaled in the same transaction journal (the keyed CAPTURE of DESIGN-runtime-library.md 2.2.2.14), so a ROLLBACK restores such a file as at the last COMMIT (§2023:14.9.36.4 GR3; the NOTE under §2023:14.9.10.4 GR15) and a DELETE FILE after a CLOSE under commit control proceeds (§5, A.4.3; §4 item 2).

> ⚖ **An unsupported element is named by a warning or by an error, and the axis is whether a program can still mean what it
> says.** For an Annex A.3 element §2023:4.2.6 ¶3 requires a warning mechanism and adds that "The implementor is not required
> to produce executable code when unsupported processor-dependent language elements are used", so both severities conform
> there. For an Annex A.4 element §2023:4.2.7 asks only for the documentation, and A.4.1 accepts the syntax "only when support
> for that language element is claimed", so an unclaimed one is refused.
> **Three A.3 elements warn**, because nothing the program observes is lost to it unnamed: the STANDARD-1 phrase of the RECORD
> DELIMITER clause (COBOL1778: the framing is outside the record area), the FLOAT-DECIMAL clause (COBOL2424: no data item it
> could apply to can be declared) and a numeric literal of CONTINUE AFTER with a nonzero digit after the third decimal place
> (COBOL9540: the suspension is the interval in whole milliseconds).
> **`ARITHMETIC IS STANDARD-BINARY` is an error (COBOL0806)** because it is *pervasive*: §2023:8.8.1.4.1 makes
> it "a method of evaluating an arithmetic expression, an arithmetic statement, the SUM clause, and certain
> integer and numeric functions", in effect for the whole unit the moment the phrase is written, so there is
> no inert reading: compiling it with the clause ignored would run the whole program under a different
> arithmetic than the source selected, and the divergence would appear as wrong VALUES, not as a missing
> facility. The usages FLOAT-BINARY-128, FLOAT-DECIMAL-16 and FLOAT-DECIMAL-34 (COBOL1564) and a CODE-SET alphabet
> with no encoding on the medium (COBOL1672) are errors for the same reason: another format or the native code in their place
> would put other data in the program's items or its file.
> **Screen handling is an error (COBOL1560, COBOL1707)**: it is an optional module, and it has no inert reading either.
> `ACCEPT screen-name-1` and `DISPLAY screen-name-1` are token-identical to their format-1 DEVICE forms, so "inert" would mean
> *silently binding the other statement* and moving the wrong data.
> `ARITHMETIC IS STANDARD` (removed 2023) and the removed and introduced edition gates are errors for the same reason.

> ℹ **A bare `COMMIT` or `ROLLBACK` after an open operand list** (a `DISPLAY` operand tail, the first statement of an
> `EVALUATE … WHEN` arm, the arithmetic receiver lists) is its statement at 2023, where §2023:8.9 reserves the words: no operand
> list absorbs them. Below 2023 both are ordinary user-defined words. §2023:14.9.7.3 and §2023:14.9.36.3 SR1 (recursive source
> elements, functions and methods included) and SR2 (SORT and MERGE input and output procedures) are checked at compile time
> (COBOL1690).
