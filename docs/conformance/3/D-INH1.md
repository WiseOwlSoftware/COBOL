- **D-INH1 — interface multiple inheritance: what SR5 asks of the inheriting interface, and what "the same interface-name"
  means in SR6** (ISO §2023:11.6.3 SR5 and SR6, §2023:11.7.3 SR4b, §2023:9.3.10). (1) **SR5.** "If a
  given method-name is inherited from more than one interface, the method prototype in each inherited interface shall be
  such that this interface conforms to all inherited interfaces." The inheriting interface presents ONE method of that name:
  the prototype it declares (2), or an inherited one, so that the rule holds exactly when ONE inherited prototype conforms to every
  other, by the rules of §2023:9.3.8.2.3: identical prototypes inherited twice,
  and a covariant RETURNING pair (rule 5) through the more specific one. Wise Owl COBOL reads it that way, reports a
  violation on the INHERITING interface (COBOL2762) and takes the conforming prototype as the interface's own: a class that
  IMPLEMENTS the interface, the conformance of the interface to another one and the generated C# interface (a hiding `new` member, because C# member lookup over two base interfaces declaring one name is ambiguous) all
  go by it. Rejected reading: pairwise conformance in BOTH directions, which refuses the covariant pair that rule 5 makes
  legal. (2) **SR4 b).** From COBOL 2014 on a prototype with the method resolution signature of ANY prototype of the
  INHERITS closure is refused (COBOL2761): SR2 forbids OVERRIDE in a prototype, so there is no legal way to redeclare. One of the same name and
  another signature is legal, as SR4 a) makes it in a class, and needs no parametric polymorphism (§2023:A.4.10 item 3, not claimed), which is two
  methods of one name in one definition: SR4 b) speaks of an INHERITED prototype. SR9 ("a method-name inherited or implemented by the
  containing definition") and §2023:9.3.10 ("The inheriting interface shall always conform to each of the inherited interfaces") ask it to conform to the inherited one
  (COBOL0829). SR9 goes on to speak of a "factory or instance definition"; Wise Owl COBOL asks it of an interface definition too, because
  the interface shall conform whichever definition implements it. COBOL 2002 compares the names (§2002:11.6.2 SR4 b)). (3) **SR6.** The rule is of COBOL 2014 and later; COBOL 2002 has none for an interface (§2002:11.5.2), so a name written twice is accepted there and its interface is inherited once. It is about the WRITTEN interface-name (a case variant is the same
  word, §2023:8.1.3.2 GR3). Two different REPOSITORY names for one externalized interface (§2023:12.3.8.3: `INTERFACE
  ALX AS "EXT-ALI"` and `INTERFACE ALY AS "EXT-ALI"`) are two interface-names, no sentence of the standard forbids them,
  and the inheriting interface has ONE base — the generated C# interface names it once. This follows the
  determination for IMPLEMENTS (ISO controls where it states the prohibition; SR6 names the NAME). <!-- maintainers: Code: `OoConformance.MethodConformanceMismatches`, `ObjectClassNames.ChooseInheritedPrototype`, `InterfaceConformsTo`. Witnesses:
  `conformance:cases/11.6-INTERFACE-ID/pb1502_interface_inherits_legal`, `conformance:cases/11.6-INTERFACE-ID/pb1502-interface-inherits-conflicting-prototypes`,
  `conformance:cases/11.7-METHOD-ID/pb1502-interface-prototype-redeclares-inherited`,
  `conformance:cases/11.7-METHOD-ID/pb1502-interface-prototype-contradicts-inherited`,
  `conformance:cases/11.7-METHOD-ID/interface_prototype_of_another_signature`,
  `conformance:cases/11.7-METHOD-ID/interface_prototype_returns_a_subclass`,
  `conformance:cases/11.6-INTERFACE-ID/interfaces_whose_prototypes_have_other_signatures`,
  `conformance:cases/11.6-INTERFACE-ID/pb1502-interface-inherits-same-name-twice`,
  `conformance:cases/11.5@2002-INTERFACE-ID-PARAGRAPH/interface_name_twice_in_the_inherits_clause`. -->
