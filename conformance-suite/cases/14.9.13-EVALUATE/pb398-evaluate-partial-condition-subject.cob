      *>--- conformance-case
      *> id: pb398-evaluate-partial-condition-subject
      *> rules: [2002-SR-14.8.12.2-7, 2014-SR-14.9.12.2-7,
      *>    SR-14.9.13.3-7, SR-14.9.13.3-10, 2002-SR-14.8.12.2-9,
      *>    2014-SR-14.9.12.2-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb398-evaluate-partial-condition-subject-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR7: each
      *> selection object shall correspond to the selection subject at
      *> the same position. d): partial-expression-1 shall correspond to
      *> an identifier, a literal or an arithmetic or boolean
      *> expression. The subject is a class condition. The control makes
      *> it a numeric data item. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB398NEG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(3) VALUE "123".
       PROCEDURE DIVISION.
       MAIN-P.
<<         EVALUATE WS-X NUMERIC WHEN > 5   DISPLAY "GT5"
               WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
