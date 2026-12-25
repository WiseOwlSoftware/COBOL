      *>--- conformance-case
      *> id: pb398-evaluate-partial-true-subject
      *> rules: [2002-SR-14.8.12.2-7, 2014-SR-14.9.12.2-7,
      *>    SR-14.9.13.3-7, SR-14.9.13.3-8, SR-14.9.13.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb398-evaluate-partial-true-subject-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR7: each
      *> selection object shall correspond to the selection subject at
      *> the same position. d): partial-expression-1 shall correspond to
      *> an identifier, a literal or an arithmetic or boolean
      *> expression. The subject is TRUE. The control makes it a data
      *> item. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB398NEG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC S9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
<<         EVALUATE TRUE WHEN > 5   DISPLAY "GT5"
               WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
