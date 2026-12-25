      *>--- conformance-case
      *> id: strong14-argument-dynamic-length-differs
      *> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2]
      *> flag: {kind: syntax, at: {from: 2014}, why: "the 2023 text
      *>    states the rule among its general rules of conformance"}
      *> control: strong14_argument_dynamic_length_the_same
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:14.8.1.2.1 (§2023:14.8.2.3.2): for a program called with
      *> the NESTED phrase "the definition of the formal parameter and
      *> the definition of the argument shall have the same BLANK WHEN
      *> ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE
      *> clauses". Only the argument has the DYNAMIC LENGTH clause.
      *> Fails if the marked line is accepted in silence.
       PROGRAM-ID. S14DLA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X DYNAMIC LENGTH LIMIT IS 8.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "Q" TO A
<<         CALL "S14DLB" AS NESTED USING A
           STOP RUN.
       PROGRAM-ID. S14DLB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X.
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "PARAMETER " L
           GOBACK.
       END PROGRAM S14DLB.
       END PROGRAM S14DLA.
