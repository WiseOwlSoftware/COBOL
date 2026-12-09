## 2026-11-28 - retired: the 2002 refusal is the determination D-PARAMETERIZED-UNEXPANDED (wave 20262186 group C)

**Re-probe** (`p6220.cob`, a parameterized class `P6220HOLD USING ELEM` named by `USAGE OBJECT REFERENCE P6220HOLD` in a program
whose REPOSITORY lists it without EXPANDS), `--std 2002` on the merged base: COBOL0813 "... may be specified only in the REPOSITORY
paragraph ... (ISO §2023:13.18.60.2/.4; ISO §2002:9.3.12; §2002:9.3.13; determination D-PARAMETERIZED-UNEXPANDED)".

**Verdict.** The refusal at 2002 is not the 2023 rule applied at the wrong edition. It is the recorded determination
`docs/conformance/3/D-PARAMETERIZED-UNEXPANDED.md`, adjudicated under kb/Work PB5625 (reading A, 2026-11-15) before this note was filed.
§2002:12.2.7.3 GR1 grants the name in general words, but §2002:9.3.12 makes a parameterized class a skeleton that becomes a class
only when it is expanded, and the only rule that supplies actual parameters is the EXPANDS phrase (§2002:12.2.7.3 GR5). So an
unexpanded reference has no meaning in the 2002 text, and the determination refuses it rather than invent one.
`SymbolTable.ClassNames.ParameterizedGround` already cites that ground at 2002 and the 2014 rule (§2014:12.3.7.3 GR1/GR7) at 2014. The
note's question, "what a reference to a skeleton means at 2002", is the question that determination answers. Overturning it is the
owner's call, and would mean implementing the unexpanded reference at `--std 2002` only.

**What did change here (kb/Work PB6118's sweep, the same probe).** The rest of the probe's output cited 2023 rules at 2002 and 2014.
They now name each edition's own rule:
- COBOL0813: the USAGE clause, `§2002:13.16.58.1; §2002:13.16.58.3 GR14` (GR14c for the interface phrase).
- COBOL2240: the EXPANDS-names-the-skeleton arm, `§2002:12.2.7.3 GR5; §2002:8.3.1.1.1`.
- COBOL1761: `§2002:12.2.7.2 SR1`.
- The other `OoExpansion.Expand` messages: SR4/SR7, GR5/GR8, 9.3.12/9.3.13 and the uniqueness rule `§2002:8.4.5.3 / §2002:8.3.1.1.1`.

Every one went through `cite.py --check`.
