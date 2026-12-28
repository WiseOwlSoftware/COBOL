- **D-RM1 — the description of a reference-modified item, and the length of an item whose length is known only when the program runs, opposite a formal parameter or a returning item**.
  §2023:8.4.3.3.4 GR5 and GR6 (§2014:8.4.2.3.3, §2002:8.4.2.3.3) say what the unique data item is: "The unique data item is considered to be
  an elementary data item without the JUSTIFIED clause", of the class, category and usage of identifier-1 (an edited or numeric item reads as alphanumeric or national) and of
  the evaluated length. They do not say what its PICTURE clause is, and §2023:14.8.2.3.2 rule 2, §2023:14.8.3.3 and §2023:9.3.6 match rule 3 e) ask for "the same … PICTURE …
  clauses" (§2014:14.8.1.2.1, §2014:14.8.2.2, §2014:9.3.6; §2002:14.7.1.2.1, §2002:14.7.2.2). **Wise Owl COBOL's reading**: the item is described as a whole
  item of its category, usage and length is: as many repetitions of X, A, N or 1 as it has positions, its USAGE clause and no other clause. A slice `X(3:2)` is what an item `PIC X(2)` is, for every
  activation and in both directions:
  **(a)** an ANY LENGTH formal parameter of its category and usage takes a slice of any length, constant or not ("its length is considered to match the length of the
  corresponding argument", §2023:14.8.2.3.2 "Additionally" d)), as §2023:9.3.6 match rule 3 e) is read too: the literal reading of its ANY LENGTH item would empty §2023:13.18.2 for
  methods. An argument passed BY CONTENT or BY VALUE matches by the MOVE statement whatever its description, so its exact match (criterion 3, "the same ANY LENGTH … clauses") is read as
  written: an item without the ANY LENGTH clause is no exact match of an ANY LENGTH formal parameter. An ANY LENGTH argument needs an ANY LENGTH formal parameter, and through a universal reference §2023:14.9.23.4 GR7 c) then raises EC-OO-UNIVERSAL;
  **(b)** an elementary formal parameter of a fixed length takes a slice of that length. Where the length is constant (a literal, or none with a constant leftmost position in an item of a
  fixed length) the compiler decides (COBOL2470, COBOL1688, COBOL0828). A length that is a run-time value is not known when the rule applies (§2023:14.8.1), so the pair is refused and the message says
  so; pass it BY CONTENT or describe the formal parameter with ANY LENGTH. Where the activated element is known only when the statement runs, the evaluated length decides: a universal INVOKE raises
  EC-OO-METHOD (at COBOL-2002, which binds by name, EC-OO-UNIVERSAL) and a CALL of a program of the REPOSITORY paragraph EC-PROGRAM-ARG-MISMATCH. The bounds of the reference modification are tested
  first (EC-BOUND-REF-MOD);
  **(c)** a bit or national group of the same number of positions takes a bit or national slice (§2023:14.8.2.3.2 "Additionally" b) and c)), with the
  lengths known as in (b), and matches it, because the group is "described with PICTURE 1(m)" or N(m) (§2023:13.18.29.4);
  **(d)** an alphanumeric group formal parameter of no more bytes conforms (§2023:14.8.2.2 SR1). A slice whose length is a run-time value is measured for that rule by its maximum, the model §2023:14.8.2.2
  gives an occurs-depending group ("the maximum length is used"): identifier-1's positions from a constant leftmost position on, or all of them; for a DYNAMIC LENGTH item its
  §2023:8.5.1.10.1 maximum size, and for an ANY LENGTH item, whose description fixes no bound, the largest character string the run time holds. Such a slice states its storage area with its evaluated length: a formal parameter occupies the storage of the slice (§2023:14.2.3 GR8), and the positions of one longer than the evaluated length that the slice does not have are its own and hold spaces. From
  COBOL-2014 a method has to match too, and an elementary item never matches an alphanumeric group (D-GROUP-ELEMENTARY-MATCH): the INVOKE compiles with the warning COBOL9508, which says to describe the
  formal parameter as an elementary or ANY LENGTH item or to pass the argument BY CONTENT, and raises EC-OO-METHOD when it runs. A CALL, a function and every COBOL-2002 activation ask for conformance alone and run;
  **(e)** a reference-modified RETURNING item is the receiving item of its own length: an elementary result of its category, usage and length and an ANY LENGTH result are returned into it, a group result as
  §2023:14.8.3.2 and §2023:14.8.3.3 "Additionally" 2) and 3) say, and any other pair is refused (COBOL1736, COBOL0828) or, compared when the statement runs, raises EC-OO-UNIVERSAL or EC-PROGRAM-ARG-MISMATCH.
  A slice of a numeric item is alphanumeric, so it conforms to no numeric formal parameter; one opposite a JUSTIFIED formal parameter lacks its clause and is refused;
  **(f)** a whole DYNAMIC LENGTH or ANY LENGTH item has a length that is known only when the program runs, and it is measured as such a slice of it is, wherever a rule asks for its size. As the argument passed BY
  REFERENCE to an alphanumeric group formal parameter it conforms at compile time when the most it can have is at least the size of the group: the LIMIT, or without one the largest size of a dynamic-length item, and no
  bound for an ANY LENGTH item. When the statement runs the length it then has decides: a CALL, and the activation of a function, raises EC-PROGRAM-ARG-MISMATCH for one shorter than the group where the checking of that
  exception is enabled, and otherwise the formal parameter holds the item padded as in (d). The standard states the conformance of a function's arguments as a syntax rule alone (§2023:8.4.3.2.3 SR13)
  and names no exception for it; a function is activated as a program is, so the exception is the CALL statement's. A method is selected as (d) says. As the formal parameter opposite a group argument, an ANY
  LENGTH item is as long as its argument (§2023:13.18.2.4 GR1) and takes every group, and a DYNAMIC LENGTH item is measured by the most it can have, so a smaller group, whose storage could not hold that, is
  refused. A returning item has to be "of the same length" as the group opposite it (§2023:14.8.3.2), which an item of a length that is a run-time value is not known to be when the program is compiled: the pair is refused, and compared by the
  length the item has where the activated element is known only when the statement runs. An ANY LENGTH result is as long as the item that receives it.
  **The rejected readings.** That the item has no PICTURE clause: then a slice conforms to no elementary formal parameter, ANY LENGTH included, although
  (d) of "Additionally" lifts the length alone, and §2023:14.9.23.3 SR12, which states how a reference-modified bit item is aligned as an argument BY REFERENCE of a method, and §2023:8.4.3.2.3 SR14
  for a function would have next to nothing to govern; it would match an alphanumeric group formal parameter of a method, which has no PICTURE clause either. That a slice is both, without a PICTURE clause opposite a group and with one
  opposite an elementary item: one item would have two descriptions, and a slice `X(1:4)` would match a method that a whole item `PIC X(4)` does not.
  GnuCOBOL 3.2 gives no answer: its prototype conformance check reads identifier-1's description and ignores the modifier (measured).
  <!-- maintainers: The evaluated length is `CellPointer.Extent`. Pinned by, for (a), `conformance:cases/8.4.3.3-Reference-modification/pb9146_slice_into_any_length_function`,
  `conformance:cases/14.9.4-CALL/pb9146_slice_into_any_length_nested`, `conformance:wiseowl/cases/14.9.4-CALL/pb9213_slice_of_any_length_item` (the slice of an ANY LENGTH item in each format of CALL),
  `conformance:cases/14.9.23-INVOKE/pb9146_slice_into_any_length_method`; for (b)
  `conformance:wiseowl/cases/14.8.2.3.2-Elementary-items-passed-by-reference/pb9146_slice_into_fixed_length_formal`,
  `conformance:wiseowl/cases/14.8.2.3.2-Elementary-items-passed-by-reference/pb9146_bit_and_national_slices`,
  `conformance:wiseowl/cases/9.3.6-Method-invocation/pb9146_slice_universal_evaluated_length`,
  `conformance:wiseowl/cases/14.8.22@2002-INVOKE-STATEMENT/pb9146_slice_universal_by_name`,
  `conformance:wiseowl/cases/14.9.4-CALL/pb9146_slice_call_by_name_evaluated_length`,
  `conformance:wiseowl/cases/9.3.6-Method-invocation/pb9146_slice_method_of_the_objects_class`,
  `conformance:wiseowl/cases/9.3.6-Method-invocation/pb9146_checking_off_evaluated_length`, `unit:TypedAndUniversalInvokeVerdictsAgreeDriftTests` and the refusals
  `pb9146-function-slice-of-run-time-length`, `pb9146-invoke-slice-of-run-time-length`, `pb9146-nested-slice-of-other-length`,
  `pb9146-prototype-slice-of-numeric-into-numeric`, `pb9146-function-slice-into-justified-formal`; for (c)
  `conformance:wiseowl/cases/9.3.6-Method-invocation/pb8112_slice_into_bit_national_group`,
  `conformance:cases/14.8.22@2002-INVOKE-STATEMENT/pb8112_slice_into_bit_national_group_by_name`, `pb8112-invoke-slice-into-bit-group-other-length`,
  `pb9146-bit-slice-of-run-time-length-into-bit-group`; for (d) `conformance:cases/_unassigned/pb2077_refmod_argument_both_lanes`,
  `conformance:cases/_unassigned/pb480_universal_refmod_evaluated_length`, `conformance:cases/_unassigned/pb3101_activation_lanes_one_relation`,
  `conformance:cases/_unassigned/pb3128_refmod_any_length_argument`, `conformance:cases/_unassigned/pb3128_refmod_dynamic_length_argument`,
  `conformance:cases/_unassigned/pb480_universal_any_length_omitted`; for (e) `conformance:wiseowl/cases/14.8.3.3-Elementary-items/pb9146_returning_into_slice`,
  `conformance:cases/14.8.3-Returning-items/pb8110_returning_into_slice`, `conformance:cases/14.9.23-INVOKE/pb8110_returning_slice_run_time_check` and the refusals
  `pb8110-invoke-returning-shorter-slice`, `pb8110-call-nested-returning-shorter-slice`, `pb9146-invoke-returning-into-longer-slice`, `pb9146-nested-returning-slice-of-run-time-length`; for (f)
  `conformance:cases/14.8.2.2-Group-items/any_length_item_into_group_formal`, `conformance:cases/14.8.2.2-Group-items/dynamic_length_item_into_group_formal`,
  `conformance:cases/14.7.1@2002-Parameters/any_length_item_into_group_formal_of_a_method`,
  `conformance:wiseowl/cases/14.8.2.2-Group-items/item_shorter_than_group_formal_checked`,
  `conformance:wiseowl/cases/14.9.4-CALL/item_shorter_than_group_formal_unchecked`,
  `conformance:wiseowl/cases/14.8.3.2-Group-items/group_result_into_dynamic_length_item_by_name` and the refusals
  `dynamic-length-item-limit-below-group-formal`, `group-argument-below-dynamic-length-formal`, `group-result-into-dynamic-length-item`. -->
