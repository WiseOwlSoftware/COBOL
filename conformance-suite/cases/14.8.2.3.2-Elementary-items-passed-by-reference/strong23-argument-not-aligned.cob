      *>--- conformance-case
      *> id: strong23-argument-not-aligned
      *> rules: [GR-14.8.2.3.2-L2.2]
      *> flag: {kind: syntax, at: {from: 2023}, why: "the 2023 text
      *>    states the rule among its general rules of conformance"}
      *> control: strong23_argument_aligned_as_the_parameter
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.2: for a program called with the NESTED phrase
      *> "the definition of the formal parameter and the definition of
      *> the argument shall have the same ALIGN, BLANK WHEN ZERO,
      *> DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses".
      *> Only the formal parameter has the ALIGNED clause.
      *> Fails if the marked line is accepted in silence.
       PROGRAM-ID. S23ALA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(4) USAGE BIT VALUE B"1010".
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "S23ALB" AS NESTED USING A
           STOP RUN.
       PROGRAM-ID. S23ALB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC X(4).
       LINKAGE SECTION.
       01 L PIC 1(4) USAGE BIT ALIGNED.
       PROCEDURE DIVISION USING L.
       P1.
           MOVE L TO E
           DISPLAY "PARAMETER " E
           GOBACK.
       END PROGRAM S23ALB.
       END PROGRAM S23ALA.
