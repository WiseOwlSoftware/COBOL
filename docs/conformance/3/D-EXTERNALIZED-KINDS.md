- **D-EXTERNALIZED-KINDS — which names take part in "all instances of a given name that is externalized to the operating environment
  shall identify the same kind of entity or item"** (§2023:8.3.2.2; §2014:8.3.1.1.1; §2002:8.3.1.1.1). The clause lists the names:
  "program-names of outermost programs, object-class-names, function-prototype-names, interface-names, method-names,
  program-prototype-names, property-names, and user-function-names", and the "data-names, file-names, and record-names of items described
  with the EXTERNAL attribute". It states the rule for a run unit, which no compilation sees whole, and leaves open whether a name the
  user did not write takes part. **Wise Owl COBOL:** (1) The check is made of one compilation group, over every name on the list that the
  group writes: a definition, a prototype, a REPOSITORY specifier, a METHOD-ID, a PROPERTY clause or property method, an EXTERNAL item. A
  name with an AS phrase takes part as its literal; names compare by the mapping of A.1 item 68, so without regard to case. (2) The kinds
  are the program, the function, the class, the interface, the method, the property, the EXTERNAL data item (a record is one) and the
  EXTERNAL file; a prototype-name is a name of the program or function it is a prototype of. (3) A pair of different kinds is refused
  (COBOL2213), a method-name or property-name included: "Except for method-names and property-names" opens the next sentence, which lets
  two methods, or two properties, of one name be two instances and says nothing of kinds. A method and a property of one name are two
  kinds. (4) The methods of the standard class BASE (New, FactoryObject) and the members of a class or interface read from the external
  repository do **not** take part. The clause externalizes "user-defined words" of the source, the standard class is described by the
  standard and written by no user, and an imported class's method-names are not visible in the source a user can correct: a program named
  NEW, or named like a method an imported class happens to have, is accepted. The class-name or interface-name such a class is known by is
  written in the REPOSITORY paragraph, and takes part. (5) A property method's own name takes no part: it is implementor-defined
  (§2023:11.7.4 GR1a) and no user can write it; its property-name takes part. (6) An EXTERNAL record that carries the PROPERTY clause
  under its own name is one item, "a property of the object" (§2023:13.18.42.1), and no conflict with itself. (7) Under `--permissive` a pair in which a
  method-name or property-name takes part is accepted with a warning, because nothing finds a method or a property by a name alone; any
  other pair is an error under either, because the operating environment would have two entities to find. GnuCOBOL compiles no class, so it
  gives no precedent. <!-- maintainers: Witnesses:
  `conformance:cases/8.3.2.2-User-defined-words/pb8150_externalized_names_of_one_kind`,
  `conformance:wiseowl/cases/8.3.2.2-User-defined-words/pb8150_program_new_beside_the_method_of_base` (the program named NEW),
  `conformance:cases/8.3.2.2-User-defined-words/pb8150-method-and-class`,
  `conformance:cases/8.3.2.2-User-defined-words/pb8150-method-and-program`,
  `conformance:cases/8.3.2.2-User-defined-words/pb8150-property-and-method`,
  `unit-test:DefinitionNameUniquenessTests.UnderPermissive_AMethodNamedLikeAProgramIsAWarning`. -->
