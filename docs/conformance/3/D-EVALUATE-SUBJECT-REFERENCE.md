- **D-EVALUATE-SUBJECT-REFERENCE — when an EVALUATE refers to the content of a selection subject (§2023:14.9.13.4 GR3).** This
  entry speaks for COBOL-2002, COBOL-2014 and COBOL-2023, whose words are the same (`§2002:14.8.12.2 SR8`, `§2002:14.8.12.3 GR3`,
  `§2014:14.9.12.2 SR8`, `§2014:14.9.12.3 GR3`); COBOL-85 has neither partial expressions nor exception conditions. The question
  matters under checking for EC-DATA-INCOMPATIBLE or EC-DATA-NOT-FINITE, for an item whose content its description does not
  admit. Two rules meet. "At the beginning of the execution of the EVALUATE statement, each selection subject is evaluated and
  assigned a value, a range of values, or a truth value" (`§2023:14.9.13.4 GR3`), and a subject that is an identifier "is assigned
  the value and class of the data item referenced by the identifier" (GR3 a). But where the selection object is a partial
  expression (`NUMERIC`, `NOT NUMERIC`, `= 5`, `POSITIVE`), "The corresponding selection subject is treated as though it were
  specified by the word TRUE" (`§2023:14.9.13.3 SR8`), and the subject is an operand of the condition formed. The text does not say
  what a statement with objects of both kinds does. Wise Owl COBOL decides for each subject:
  - **Every object paired with it is a partial expression, or some are and the others are ANY:** the statement refers to the
    content only in the conditions. A class condition raises nothing (`§2023:14.6.13.2 GR1`, GR2 and GR3); a relation or a sign
    condition raises when it is evaluated, and one that no pair reaches raises nothing.
  - **Some object is a literal, an identifier, an expression or a range, or none is a partial expression:** GR3 a) assigns the
    value at the beginning. That is a reference to the content, and it raises there, before any WHEN phrase is analyzed.
  So with W a PIC 9(3) view of "12A", `EVALUATE W WHEN NOT NUMERIC … WHEN 5 …` raises EC-DATA-INCOMPATIBLE although the first
  phrase tests for just that content. `EVALUATE W WHEN NOT NUMERIC … WHEN = 5 …`, or `IF W NOT NUMERIC` before the EVALUATE, does
  not. Another reading, not taken: the reference is deferred to the first pair that compares, which would make `WHEN 5` protected too;
  GR3 places the assignment "At the beginning of the execution", and the rule for a partial expression speaks only of the pair
  that has one. In every case the subject is identified, and a function in it activated, once at the beginning, and every WHEN
  phrase sees the content the subject had there, a class condition included, though a function in an earlier phrase changes the
  item. The subject can be an item, a part of one (reference modification), a group, a function's result or an object property.
  <!-- maintainers: Code: `SendingValueTemp.HoldSubject`. Witnesses:
  `conformance:cases/14.9.13-EVALUATE/pb9160_evaluate_class_condition_content`,
  `conformance:cases/14.9.13-EVALUATE/pb9160_evaluate_function_subject_content`,
  `conformance:cases/14.9.13-EVALUATE/pb9163_evaluate_subject_changed_by_object` and
  `conformance:wiseowl/cases/14.9.13-EVALUATE/pb9163_evaluate_boolean_slice_content`. -->
