- **D-SUPER-RUNTIME-CLASS — an unqualified SUPER searches the runtime class's methods (kb/Work PB5580, review R1-1).**
  §2023:8.4.3.8.4 GR3: "If SUPER is specified for a method invocation, the method resolution is based on the set of methods
  defined within the runtime class of the object that invoked the object referenced by SELF and ignores all the methods
  defined in the class containing the invocation and all the methods defined in any subclass of that class." NOTE 2 ("The
  invoked method will be one that is defined in a superclass") is informative, and a superclass of the runtime class meets it.
  §2002:8.4.2.8.3 GR3 and §2014:8.4.2.8.3 GR3 lack the first clause, but §2002:9.3.5 makes every binding "depend on the class,
  at runtime, of the object on which the method is invoked", and the restricted search of GR3 is a binding of that clause, so
  the three editions are read alike. The search runs over the runtime class's lineage in the §2002:9.3.5 item L2.2 order
  (`OoClassSymbol.Lineage`, depth-first, left to right, a class reached twice taking its first place), skipping the containing
  class and every subclass of it (`OoClassSymbol.SuperSearchAnswer`). `object-class-name-1 OF SUPER` is GR4's search, over
  object-class-name-1's methods only, and does not depend on the runtime class. In a lineage of single superclasses, and on a
  diamond's first arm, the answer is the containing class's superclass's method whatever the runtime class, which the binder
  selects statically (`OoBinder.OoPredefinedSearchRoot`): `P58DD INHERITS FROM P58DB P58DC`, both inheriting P58DA, has the
  lineage P58DD P58DB P58DA P58DC, so P58DB's `SUPER "M"` in a P58DD object runs P58DA's M (a breadth-first reading would run
  P58DC's). On a diamond's second arm the answer depends on the runtime class: P58DC's `SUPER "M"` runs P58DA's M in a P58DC
  object and P58DB's M in a P58DD object. A SUPER that dispatches on the runtime class needs a per-class SUPER entry that a
  class compiled in another module must also publish and override, a contract deferred by decision
  (kb/Work/PB5580/2026-12-05-decision-super-runtime-class.md). Until it is built, a class of the compilation whose lineage
  changes the answer of an unqualified SUPER of any class it inherits, an imported one's included (its repository entry
  records its searches, `CobolUnitAttribute.SuperSearches`), is refused COBOL8991 (`OoConformance.ValidateSuperRuntimeClasses`),
  never run with the static answer. Witnessed by `conformance:cases/8.4.2.8@2002-SELF-AND-SUPER/pb5580_super_reaches_shadowed_method`
  and `conformance:wiseowl/cases/8.4.3.8-SELF-and-SUPER/pb5580-super-on-second-arm`. There is no prior art to follow: GnuCOBOL has no OO, and IBM Enterprise COBOL and
  Micro Focus have single class inheritance, where the two answers never differ.
