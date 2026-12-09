---
order: 5
---
Beyond these four whole facilities, one of the three **optional items of an otherwise-claimed module** is likewise
refused by name (Annex **A.4.10**, "Object orientation" — the OO core itself is mandatory surface and is implemented),
through its own `DiagnosticCatalog` descriptor carrying `Annex: A4` and the `declined-optional-element` suppress family
(kb/Work PB745): item 3, **parametric polymorphism** (§2023:9.3.5.3 — overloading by method resolution signature: a
second method of one name in a factory or instance definition, or a second prototype of one name in an interface),
**COBOL0822**. Item 1, the repetition of `object-class-name-2` in a `CLASS-ID … INHERITS` clause (§2023:11.3.2 —
multiple class inheritance), is **implemented** (kb/Work PB5580; the A.4.10 row names the one narrow shape it does
not build, two imported classes on two lineages, COBOL8989); item 2, the `INTERFACE-ID … INHERITS` repetition
(§2023:11.6.2), is **implemented** — `INHERITS FROM interface-name-2 …` parses, resolves and enforces §2023:11.6.3 SR2
(COBOL0840) and SR3/SR6 (COBOL2791, the INHERITS-clause rule it shares with §2023:11.3.3 SR3/SR4/SR5/SR6/SR7).
