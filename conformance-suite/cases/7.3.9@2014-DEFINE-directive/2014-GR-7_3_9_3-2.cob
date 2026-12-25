      *>--- conformance-case
      *> id: 2014-GR-7_3_9_3-2
      *> rules: [2014-GR-7.3.9.3-2, 2002-GR-7.2.9.3-2, GR-7.3.11.4-2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The operands of
      *>    the relation shall be literals, by syntax rule 1 of the
      *>    constant conditional expression"}
      *> control: variable_in_a_relation_directive_not_off
      *> source-format: fixed
      *>---
      *> §2014:7.3.9.3 GR2 (§2002:7.2.9.3, §2023:7.3.11.4): "Following
      *> a DEFINE directive in which the OFF phrase is specified,
      *> compilation-variable-name-1 shall not be used except in a
      *> defined condition unless it is redefined in a subsequent
      *> DEFINE directive." The marked line uses V in a relation.
      *> Fails if the marked line is accepted in silence, as by a
      *> compiler for which the variable without a value makes the
      *> relation false.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OFF1.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
       >>DEFINE V OFF
<<     >>IF V = 1
           DISPLAY "ONE"
       >>END-IF
           DISPLAY "END"
           STOP RUN.
