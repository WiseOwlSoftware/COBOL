      *>--- conformance-case
      *> id: 2014-SR-14_8_1_2_1-L2_2-3
      *> rules: [2014-SR-14.8.1.2.1-L2.2, GR-14.8.2.3.2-L2.2]
      *> flag: {kind: syntax, at: {from: 2014},
      *>    why: "The argument and the formal parameter are both
      *>    described in the compilation group."}
      *> control: 2014-SR-14_8_1_2_1-L2_2-3-control
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:14.8.1.2.1 SR2: for an argument of a program called AS
      *> NESTED "the definition of the formal parameter and the
      *> definition of the argument shall have the same BLANK WHEN
      *> ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE
      *> clauses". The argument has the DYNAMIC LENGTH clause and the
      *> formal parameter has none; the control has it in both. Fails
      *> if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
<<         CALL "SDYN1" AS NESTED USING A
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDYN1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F PIC X(4).
       PROCEDURE DIVISION USING F.
       P.
           DISPLAY "IN"
           GOBACK.
       END PROGRAM SDYN1.
       END PROGRAM DYN1.
