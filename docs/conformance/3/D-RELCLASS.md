- **D-RELCLASS — a relation outside §2023:8.8.4.2.1's "Comparisons are defined for the following:" list is refused.** The list is closed, and two of its limits are class/usage/form facts of the source, so §2023:4.2.2
  ("This warning mechanism shall indicate violations of such rules") reaches them; the severity is ours. **§2023:8.8.4.2.5**
  ("The numeric integer operand shall be an integer literal or an integer numeric data item of usage display or
  national"): a non-integer, COMPUTATIONAL, packed-decimal or floating-point item, a non-integer literal, an arithmetic
  expression or a numeric, integer or index intrinsic function-identifier against an operand of class alphanumeric,
  alphabetic or national is an **ERROR, COBOL2532**, and `--permissive` keeps it as a warning evaluated as the
  character comparison of the value's text; an operand whose class §2023:8.8.1.1 or §2023:15.3 does not admit is likewise an error, and a warning under `--permissive`. **An
  INTEGER function-identifier is not admitted as the integer operand: see D-FNUSE's relation-condition paragraph.**
  **§2023:8.8.4.2.13** ("Relation tests
  may be made only between" two index-names; an index-name and a numeric data item or numeric literal; an index data
  item and an index-name or another index data item) is an **unconditional ERROR, COBOL2533** — the pairs outside
  it have no comparison to keep under `--permissive`. The figurative ZERO opposite an index-name is the numeric literal of the second of these pairs (§2023:8.3.3.6.4 GR4, "the numeric value
  '0'"); an arithmetic expression opposite an index-name is not "a numeric data item or numeric literal" and is
  refused. **A numeric or integer FUNCTION-IDENTIFIER is the numeric data item of that pair:**
  §2023:8.4.3.2.1 — "A function-identifier references the unique data item that results from the evaluation of a function"
  — and §2023:15.2 items 4 and 5 (class and category numeric) make it one, so `IF I1 = FUNCTION LENGTH(X)` (a value the
  compiler can compute), `IF I1 = FUNCTION INTEGER(3.7)` and `IF FUNCTION SQRT(9) = I1` are all defined: each is the item the function references, whether or not the compiler can compute its value. A COUNTER REGISTER is a numeric data item likewise: LINAGE-COUNTER "references a temporary unsigned integer data item
  of class and category numeric" (§2023:8.4.3.14.4 GR1), and PAGE-COUNTER and LINE-COUNTER "reference temporary unsigned
  integer data items of class and category numeric" (§2023:8.4.3.15.4 GR1). <!-- maintainers: Implemented in `RelationComparability` at the one relation checkpoint; pinned by
  `conformance:RelationComparabilityTests`, `conformance:wiseowl/cases/8.8.4.2-Simple-relation-conditions/pb1468_relation_defined_pairs`,
  `conformance:cases/_unassigned/pb1662_index_name_against_function`,
  `conformance:cases/8.8.4.2-Simple-relation-conditions/pb1468-relation-numeric-not-integer` and `conformance:cases/8.8.4.2-Simple-relation-conditions/pb1468-relation-index-pair`. -->
