- **D-GROUP-ELEMENTARY-MATCH — an alphanumeric group and an elementary alphanumeric item of the same length, argument and parameter of a method, BY REFERENCE**. The pair conforms at compile time and does not match when the statement runs, from COBOL-2014. §2023:14.8.2.2
  SR1 (§2014:14.8.1.1 SR1) admits it: "that argument or the formal parameter corresponding to that argument shall be an alphanumeric group item or an elementary
  item of category alphanumeric". The method is located by §2023:9.3.6 (§2014:9.3.6), whose match rule 3 e) asks "the same … PICTURE … and USAGE clauses" of an argument and a
  parameter that is no object reference; the elementary item has those clauses and the group has none, so neither matches the other, in either direction, and with no other
  method that matches step 6 applies: "otherwise, the EC-OO-METHOD exception condition is set to exist". The sentence "An alphanumeric group item that is not strongly
  typed is, for the purpose of conformance checking, considered to be equivalent to an elementary alphanumeric data item of the same length" (§2023:9.3.8.2.3) is limited to
  conformance checking, and the match is no conformance check. A group formal of the same length or shorter, an ANY LENGTH formal opposite a group, and a
  reference-modified argument, which is an elementary item (D-RM1 (d)), opposite a group formal are the same case. **Every route answers alike**: a reference described with a class-name, a class-name itself, SELF, SUPER, an interface reference, a universal reference
  and an inline invocation, because it is the class of the object that resolves the method. **The compiler warns** with COBOL9508 and accepts the source: for an
  argument that matches no method of the described class or prototype, and through an interface also for one that matches the prototype and no method of a class of the compilation
  that implements the interface. The warning says what to do: describe a group formal as the elementary item the argument is or with the ANY LENGTH clause, or pass the argument BY CONTENT. A universal reference names no method at compile time, so nothing is reported for it, and a class compiled elsewhere is not seen. BY CONTENT both
  pairs match (rule 4 d): a valid MOVE) and are no exact match. **The tension** the text leaves: §2023:14.8 is written for a method too and admits a pair that no method can
  receive, and D-RM1 (a) reads the ANY LENGTH item of the same rule 3 e) through §2023:14.8.2.3.2, because the literal reading would empty §2023:13.18.2 for methods. Here the literal
  reading empties nothing: a group matches a group, an elementary item its like, and either is passed BY CONTENT. COBOL-2002 binds a method by its name alone (§2002:9.3.5), so the
  method runs there. GnuCOBOL 3.2 has no object orientation and gives no answer. <!-- maintainers: Witnesses: `conformance:cases/9.3.6-Method-invocation/pb7812_interface_method_of_other_kind`,
  `conformance:cases/9.3.6-Method-invocation/pb7810_search_two_superclasses`, `conformance:cases/_unassigned/pb2077_refmod_argument_both_lanes`, `conformance:cases/9.3@2002-Objects/pb7812_interface_method_by_name_2002`. -->
  **The item opposite the group.** §2023:14.8.2.2 SR1 (§2014:14.8.1.1 SR1, §2002:14.7.1.1 p1) applies where "either the formal parameter or the argument is an alphanumeric group item" and then asks that
  one of the two "shall be an alphanumeric group item or an elementary item of category alphanumeric", which is always so as printed. **Wise Owl COBOL's reading**: the sentence is about the other item of the
  pair, so a numeric, alphabetic, national or boolean item, a bit group or a national group opposite an alphanumeric group does not conform by reference. A compiler that takes the
  sentence as printed conforms, so a portable program does not rely on the reading. <!-- maintainers: Witnesses: `conformance:wiseowl/cases/14.8.2.2-Group-items/pb165_group_opposite_a_numeric_item`,
  `conformance:wiseowl/cases/14.8.2.2-Group-items/w61b-pb1166-group-kind-pairing`. -->
