# PB6127, 2026-11-28: the §2023:4.2.2 conformance-checking suboption (decision, scope, wave 20262186 group H)

**Re-probe (base 23520041f3).** `cobol nest.cob --std 2023` (a PIC 9(4) argument BY REFERENCE into a PIC X(4) formal of a `CALL ... AS NESTED`)
printed `error COBOL1688 ... (ISO §2023:14.8.2 via §2023:14.9.4.3 SR25)`, exit 65, and no option let the program compile. After the change,
`--conformance-checking off` compiles and runs it (`0007`, `DONE`), and `--conformance-checking maybe` is an argument error.

**Spec.** §2023:4.2.2 ¶2 (both phrases checked with `cite.py --check`): "This warning mechanism shall provide a suboption for selection or
suppression of checking for violations of the set of conformance rules specified in 14.8.2, Parameters and 14.8.3, Returning items, and in
9.3.8.2.3, Conformance between interfaces."

**Decision 1: the suboption is its own option, `--conformance-checking on|off` (default on), not a `--suppress` name.** `--suppress` mutes a
warning and never an error (PB2652 decision 1); every check of this set is an error. One option with the two values the existing on/off
options use (`--repository-update`, `--repository-check`) is both "selection" and "suppression".

**Decision 2: the set is the rules the three clauses state, asked at the sites the design doc lists (INTERPROGRAM_DESIGN D9).** CALL (count,
BY REFERENCE and BY CONTENT / BY VALUE argument relations, the address-identifier's class-pointer law, the returning-item presence and
description rules), INVOKE (count, argument relations, returning item), the function-identifier (count, argument relations) and
§2023:9.3.8.2.3 for an override. Not in the set, so asked whatever the option says: a syntax rule of the statement
(mode agreement SR19/SR21, OMITTED needing OPTIONAL SR24, bit alignment SR6/SR8, the storage-section screens), the activation boundary's
carrier residue (no emission exists for it), an argument beyond the last formal (no formal to cross into), a CALL or INVOKE RETURNING item for a
method or program that declares none (nothing to deliver from), an IMPLEMENTS pair (the emitted class realizes the prototype's signature as a .NET interface member; review round 1 measured the backend failure with it off), and `ValidateInterfaceInheritance` (it CHOOSES the one inherited prototype that
conforms to the others, so it is a selection, not a check).

**Decision 3: off means the rules are not asked, and the compile proceeds.** PB2652's concern (what the generated activation does with a
nonconforming argument) was measured, not assumed: for CALL, INVOKE, function and override each arm compiles through Roslyn with the check
off (`ConformanceCheckingSuboptionTests`, 8 tests, each refused on and compiled off at 2002, 2014 and 2023), and a nonconforming CALL runs
(the formal reads the argument's storage image). The standard defines no result for a nonconforming activation, so none is promised.

**Decision 4: no inventory row.** `docs/rearchitecture/spec-rule-catalog.json` holds rows for rules and lists; §2023:4.2.2's paragraphs are prose and
carry none (4.2.10, a list, has them). The witnesses are unassigned suite tests (`rules: []`) and the conformance tests above.
