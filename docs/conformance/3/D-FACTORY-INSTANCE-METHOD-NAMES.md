- **D-FACTORY-INSTANCE-METHOD-NAMES — a factory method and an instance method of one class may share a method-name
 .** This entry speaks for 2002, 2014 and 2023. A class's factory definition and its instance
  definition each hold their own set of method-names: two methods of one name in the same half are refused (COBOL0822),
  and a factory method and an instance method of one name in one class are accepted and are two methods. The
  sentence "The methods declared in a class definition shall have unique method-names within that class definition"
  (`§2002:8.4.5.4 p2`; the same rule in 2014 and, as "object class definition", in 2023) does not by itself say whether
  the factory's methods and the instance methods share one namespace. Read alone it could mean one namespace, but that
  reading contradicts the rest of the text, which treats the two halves as separate interfaces:
  - each half names its own interfaces: "The IMPLEMENTS clause specifies the names of the interfaces that are
    implemented by the factory object of the containing class" (`§2002:11.3.3 GR1`) and "... implemented by the object
    of the containing class" (`§2002:11.7.3 GR1`). Nothing forbids both halves from implementing one interface, and
    that needs a factory method and an instance method of the same name;
  - conformance is checked per half, against "the interface described by the factory or instance definition containing
    this method definition" (`§2002:11.6.2 SR9`);
  - a method is looked up in one half only: "if the identified object is a factory object, the method invocation will
    resolve to a factory method" (`§2002:9.3.5 GR1`), so a factory method and an instance method of one name never
    compete.

  So the uniqueness sentence is read per half (the factory definition's methods, the instance definition's methods).
  The order of precedence (the standard, then GnuCOBOL, then IBM and Micro Focus) settles it at the first step: the text, read as a whole, decides. GnuCOBOL
  implements no object orientation to compare with, and the IBM documentation does not
  address the pair. The compiler refuses a duplicate only within one half. <!-- maintainers: one method roster per half (`OoClassTableBuilder.AddMethods`, `OoClassSymbol.FactoryMethods`). Witnesses, accepted at 2002:
  `conformance:cases/11.4-FACTORY/oo_implements_repeated` (one interface implemented by both halves) and
  `conformance:cases/9.3@2002-Objects/2002-GR-9_3_5-1` (a factory method and an instance method resolved by the
  object's kind). -->
