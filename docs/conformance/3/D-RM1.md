- **D-RM1 — a reference-modified argument passed BY REFERENCE to a method, a prototyped program, a program the NESTED phrase activates or a function**
  (decision PB3098). §2023:8.4.3.3.4 GR5/GR6 define the unique data item with class, category,
  usage and no JUSTIFIED clause — and no PICTURE clause; §2023:9.3.6 match rule 3 e) and §2023:14.8.2.3.2 rule 2 require "the
  same … PICTURE … clauses". So BY REFERENCE the slice conforms to no elementary formal, on the typed lane (a compile-time refusal, COBOL0828) and the universal lane
  (EC-OO-METHOD) alike; an elementary formal takes it BY CONTENT (§2023:9.3.6 4 d)). It conforms to two kinds of group formal: an alphanumeric
  group of no more bytes (§2023:14.8.2.2 SR1), which it also matches (3 c), 3 e)), and, for a bit or national slice, a bit or national group of the
  same number of positions (decision PB8112): "A bit group item matches an elementary bit data item described with the same number of boolean
  positions" and the national sentence after it (§2023:14.8.2.3.2, §2014:14.8.1.2.1 and §2002:14.7.1.2.1, "Additionally" b), c)) compare the usage and
  the number of positions and ask for no PICTURE clause. The second pair does not match by 3 e), because the group is "described with
  PICTURE 1(m)" (§2023:13.18.29.4 GR1b), so a CALL AS NESTED, a prototyped CALL and a function take the slice, and from COBOL-2014 an INVOKE of it is legal source
  that raises EC-OO-METHOD when it runs (COBOL9508 at compile time), as for an alphanumeric group opposite an elementary formal (kb/Work PB7491);
  COBOL-2002 locates the method by its name (§2002:9.3.5), so there the method runs. Two readings the text leaves open:
  **(a)** a slice whose length is a run-time value is measured for the compile-time rule 1 by its MAXIMUM extent — the
  model §2023:14.8.2.2 gives an occurs-depending group ("the maximum length is used"): identifier-1's positions from a
  static leftmost position on, or all of them, where identifier-1's positions are at their bound when its own length
  is a run-time value — a DYNAMIC LENGTH item's §2023:8.5.1.10.1 maximum size (so a slice of a `LIMIT 3` item never fits a
  4-byte group formal), and for an ANY LENGTH item, whose description fixes no bound (§2023:13.18.2.4 GR1b: its length
  is the argument's), the largest character string the run time holds, so every group formal is admitted — and by its evaluated length at the boundary: the universal lane raises
  EC-OO-UNIVERSAL when it is shorter than the group formal; the typed lane's formal holds the slice padded to the
  formal's width and writes back through the slice, truncated to it. Such a slice states its storage area WITH its
  evaluated length (`CellPointer.Extent`), so a formal is laid over a slice at least as long as itself (§2023:14.2.3 GR8: a
  second argument over the same positions sees its stores, on the CALL lane too) and never reads or writes past a
  shorter one; **(b)** the ANY LENGTH item of match rule 3 e) is read through §2023:14.8.2.3.2
  "Additionally" d)/e) (a formal's ANY LENGTH matches any argument length, every other clause still compared; an ANY
  LENGTH argument needs an ANY LENGTH formal), because the literal reading empties §2023:13.18.2 for methods. One relation
  serves both lanes, so through a universal receiver a `PIC X(4)` argument matches a `PIC X ANY LENGTH` formal and the
  bound method is then refused by §2023:14.9.23.4 GR7c (EC-OO-UNIVERSAL, not EC-OO-METHOD); a slice matches no ANY LENGTH
  formal (it has no PICTURE clause). **A reference-modified RETURNING item** (decision PB8110) is read the same way: the receiving
  operand is the slice, of its own length and without a PICTURE clause. So an alphanumeric group result is returned into an
  alphanumeric slice of the same length (§2023:14.8.3.2, §2014:14.8.2.1, §2002:14.7.2.1: "the receiving operand shall be of the same length
  as the sending operand"), a bit or national group result into a bit or national slice of the same number of positions (§2023:14.8.3.3
  "Additionally" 2), 3)), and an elementary result into no slice, because the receiving operand "shall have the same … PICTURE … clauses"
  (§2023:14.8.3.3, §2014:14.8.2.2, §2002:14.7.2.2). An INVOKE through a class-name or a described reference (COBOL0828) and a CALL whose
  program is known (COBOL1736) refuse any other pair at compile time, where a length that is a run-time value is measured by the maximum of (a); a
  universal INVOKE (EC-OO-UNIVERSAL) and a CALL located by name (EC-PROGRAM-ARG-MISMATCH) compare the evaluated length. GnuCOBOL 3.2 gives no answer: its prototype conformance check reads identifier-1's
  description and ignores the modifier (measured). Witnesses: `conformance:cases/_unassigned/pb480_universal_refmod_evaluated_length`,
  `conformance:cases/_unassigned/pb2077_refmod_argument_both_lanes`, `conformance:cases/_unassigned/pb480_universal_any_length_omitted`,
  `conformance:cases/_unassigned/pb3128_refmod_any_length_argument`, `conformance:cases/_unassigned/pb3128_refmod_dynamic_length_argument`; RETURNING: `conformance:cases/14.8.3-Returning-items/pb8110_returning_into_slice`,
  `conformance:cases/14.9.23-INVOKE/pb8110_returning_slice_run_time_check` the bit and national group formals: `conformance:cases/9.3.6-Method-invocation/pb8112_slice_into_bit_national_group_no_match`,
  `conformance:cases/14.8.22@2002-INVOKE-STATEMENT/pb8112_slice_into_bit_national_group_by_name` and the refusal `pb8112-invoke-slice-into-bit-group-other-length`; and the refusals `pb8110-invoke-returning-shorter-slice`,
  `pb8110-invoke-returning-elementary-into-slice`, `pb8110-call-nested-returning-shorter-slice`, `pb8110-call-nested-returning-elementary-into-slice`; the CALL and function lanes ask the same relation at bind time: `conformance:cases/_unassigned/pb3101_activation_lanes_one_relation` and the negatives `pb3101-prototype-call-refmod-by-reference`, `pb3101-function-refmod-by-reference`, `pb3101-nested-refmod-into-any-length`.
