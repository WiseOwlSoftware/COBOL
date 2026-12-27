- **D-SUPER-RUNTIME-CLASS — an unqualified SUPER searches the runtime class's methods.**
  §2023:8.4.3.8.4 GR3: "If SUPER is specified for a method invocation, the method resolution is based on the set of methods
  defined within the runtime class of the object that invoked the object referenced by SELF and ignores all the methods
  defined in the class containing the invocation and all the methods defined in any subclass of that class." NOTE 2 ("The
  invoked method will be one that is defined in a superclass") is informative, and a superclass of the runtime class meets it.
  §2002:8.4.2.8.3 GR3 and §2014:8.4.2.8.3 GR3 lack the first clause, but §2002:9.3.5 makes every binding "depend on the class,
  at runtime, of the object on which the method is invoked", and the restricted search of GR3 is a binding of that clause, so
  the three editions are read alike. The search runs over the runtime class's lineage in the §2002:9.3.5 GRL2.2 order
  (depth-first, left to right, a class reached twice taking its first place), skipping the containing
  class and every subclass of it. `object-class-name-1 OF SUPER` is GR4's search, over
  object-class-name-1's methods only, and does not depend on the runtime class. In a lineage of single superclasses, and on a
  diamond's first arm, the answer is the containing class's superclass's method whatever the runtime class:
  `P58DD INHERITS FROM P58DB P58DC`, both inheriting P58DA, has the lineage P58DD P58DB P58DA P58DC, so P58DB's `SUPER "M"`
  in a P58DD object runs P58DA's M (a breadth-first reading would run P58DC's). On a diamond's second arm the answer depends
  on the runtime class: P58DC's `SUPER "M"` runs P58DA's M in a P58DC object and P58DB's M in a P58DD object. So the
  compiled program chooses the method of an unqualified SUPER by the runtime class of the object: the method the superclass gives, unless the runtime
  class has another answer. This holds across modules too: the external repository's information about a class carries what this needs, so a
  subclass compiled in another module gives its own answer for them.
  <!-- maintainers: `OoClassSymbol.Lineage`, `OoClassSymbol.SuperSearchMethods`. The call is to a virtual SUPER entry of the containing class
  (`__SUPERCALL_<n>_<CLASS>_<METHOD>`), overridden by every class whose answer differs (`OoClassTable.ResolveSuperCalls`,
  `OoClassSymbol.SuperEntryOverrides`); the entry is part of the repository contract (schema 4). Witnessed by `conformance:cases/8.4.2.8@2002-SELF-AND-SUPER/pb5580_super_reaches_shadowed_method` (both arms at 2002) and
  `conformance:cases/8.4.3.8-SELF-and-SUPER/pb5580-super-on-second-arm` (instance and factory, 2002 to 2023), and across modules
  by `ExternalRepositoryClassImportTests.AnImportedClassesUnqualifiedSuper_DispatchesOnARuntimeClassInAnotherModule`. --> There is no prior art to follow: GnuCOBOL has no OO, and IBM Enterprise COBOL and
  Micro Focus have single class inheritance, where the two answers never differ.
