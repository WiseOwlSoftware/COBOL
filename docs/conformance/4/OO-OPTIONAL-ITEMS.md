---
order: 5
---
Beyond these four whole facilities, one of the three **optional items of an otherwise-claimed module** is likewise
refused by name (Annex **A.4.10**, "Object orientation" — the OO core itself is mandatory and is implemented),
by a diagnostic of the `--suppress` group `declined-optional-element` <!-- maintainers: its own `DiagnosticCatalog` descriptor, `Annex: A4` -->:
item 3, **parametric polymorphism** (§2023:9.3.5.3 — overloading by method resolution signature: a
second method of one name in a factory or instance definition, or a second prototype of one name in an interface),
**COBOL0822**. A method or prototype declared beside an INHERITED one of its name and another signature is no use of it: §2023:11.7.3 SR4
states what an inherited one may be and makes no optional feature its condition, so it is accepted (D-INH1). Item 1, the repetition of `object-class-name-2` in a `CLASS-ID … INHERITS` clause (§2023:11.3.2 —
multiple class inheritance), is **implemented** (an imported class is copied from the definition its module carries,
which a module carries when compiled with `--repository-definitions on`; one published without it cannot be copied, COBOL9467); item 2, the `INTERFACE-ID … INHERITS` repetition
(§2023:11.6.2), is **implemented** — `INHERITS FROM interface-name-2 …` parses, resolves and enforces §2023:11.6.3 SR2
(COBOL0840) and SR3/SR6 (COBOL2791, the INHERITS-clause rule it shares with §2023:11.3.3 SR3/SR4/SR5/SR6/SR7).
