**What is not a row, and why.** (1) Behaviours that the standard leaves to the implementor and that have a standard
default and a selector — `--sign-encoding ibm|ascii` (§2023:13.18.52.4 GR4/GR5, Annex A.1 items 177/178) — are implementor
latitude, not an extension; they are documented where the latitude is (§7). (2) Constructs that are accepted, by default or under `--permissive`, against a rule — a
removed ISO construct, or a violation of a syntax rule the user opts into (COBOL0844, COBOL0819,
COBOL2326, …), or one of the relaxed rules (section 3.14) — are flagged unconditionally, by their own named warning, which IS the §2023:4.2.10 warning mechanism for them; they are never accepted in silence, so they need no second warning. <!-- maintainers: `EditionContext.Removed`. --> (3)
Extensions of **class 3** (§2023:4.2.10: a required element with different functionality, "provided that standard-conforming
behavior is also implemented and that an implementor-defined mechanism exists for selection of the nonstandard behavior")
are the options themselves: `--source-format` selects its nonstandard auto mode, and the standard behavior is the default.
The reserved words added for these extensions are D-RW1. (4) **Embedded precompiler blocks** (`EXEC SQL … END-EXEC`,
`EXEC CICS … END-EXEC`, `EXEC DLI …`): no support is claimed, and no word is reserved for them. ISO/IEC
1989 defines no EXEC construct; the block's text is another language that a vendor's precompiler translates to COBOL
before compilation, the arrangement §2023:4.2.14 permits, and this implementation has no precompiler.
Each block (EXEC, a word naming the language, and the text through the first END-EXEC with no separator period between)
is refused by **COBOL5818**, once, at its EXEC; the compiler reads it as the statements the precompiler writes in its place
(or as nothing, where no statement may stand), so every block and every fault of the program's own is reported, and the
block's text, another language, draws no COBOL diagnostic of its own. EXEC and END-EXEC stay user-defined words (no
edition's §2023:8.9 list holds them): a source that writes EXEC as a word anywhere (a declaration, a reference) is read as
COBOL throughout, so `01 EXEC PIC X.` … `DISPLAY EXEC SQL END-EXEC.` names three data items and compiles<!-- maintainers: `wiseowl/cases/4.2.10-Nonstandard-extensions/pb4341-*` -->. A block left without its END-EXEC is not such a word: an EXEC followed by a user-defined word whose sentence ends at a separator period (§2023:8.3.5 SR3) before any
END-EXEC is **COBOL5842**, once, at its EXEC, taken through the text before that period, and the blocks that do close
stay one **COBOL5818** each. A declaration that takes a list of user-defined words (`INDEXED BY EXEC IDX.`, `SYMBOLIC CHARACTERS EXEC BEL ARE …`) has the same shape and is no such block: the source is read as COBOL, EXEC a word, when it has no syntax error that way<!-- maintainers: `wiseowl/cases/4.2.10-Nonstandard-extensions/pb4381-exec-is-an-index-name` -->. The block's text is another language and draws no separator diagnostic, not even for a semicolon with no space after it (§2023:8.3.5 SR2) <!-- maintainers: `wiseowl/cases/4.2.10-Nonstandard-extensions/pb4384-*` -->.
