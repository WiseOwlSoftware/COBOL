- **D-ACTIVE-CLASS-MATCH — the SET of match rules 4 c) and 5 c) for a formal parameter described ACTIVE-CLASS, argument by content or by value**. An argument described with a class-name and the ONLY phrase matches an ACTIVE-CLASS formal parameter of a method invoked with that class-name, or with an object
  reference described with it and ONLY, when the FACTORY phrase is present in both descriptions or in neither. The pair conforms at every edition: §2023:14.8.2.3.3, ACTIVE-CLASS paragraph,
  2) (§2014:14.8.1.2.2, §2002:14.7.1.2.2) asks for a valid SET of the argument into "an object reference described with that object-class-name and the ONLY phrase". From COBOL-2014 the method is
  located by §2023:9.3.6 (§2014:9.3.6), whose match rules 4 c) and 5 c) ask whether the formal parameter "may be a receiving data item in a SET statement with the parameter of the invocation as a sending
  data item". Read against the formal parameter's own words, that SET is §2023:14.9.39.3 SR14's (§2014:14.9.35.2 SR14), which admits only an ACTIVE-CLASS reference, SELF and NULL. **It is read as the SET the
  conformance rule states**, with the receiving operand that rule names. Two reasons: only a method has an ACTIVE-CLASS formal parameter, so the literal reading would leave
  alternative 2) with no invocation that runs but one with NULL; and the exact-match criteria 2 d) and e) of §2023:9.3.6 name the pair, an argument that evaluates "to an object reference of the same class specified in the
  invocation" or "to the factory of the class specified in the invocation", which such an argument always does. The counter-reading, that the exact-match criteria are additional to the match rules and rule 4 c) fails first, makes the same
  argument match by reference (rule 3 d) 4) and not by content. COBOL-2002 binds a method by its name alone (§2002:9.3.5). An argument that does not conform (another class, no ONLY phrase, another FACTORY
  presence) is refused with COBOL0828; under `--conformance-checking off` it is no match. GnuCOBOL 3.2 has no object orientation and gives no answer. <!-- maintainers: Witnesses:
  `conformance:cases/14.8.2.3.3-Elementary-items-passed-by-content-or/pb7819_active_class_content_only`,
  `conformance:cases/14.8.2.3.2-Elementary-items-passed-by-reference/pb1112_active_class_invocation`. -->
