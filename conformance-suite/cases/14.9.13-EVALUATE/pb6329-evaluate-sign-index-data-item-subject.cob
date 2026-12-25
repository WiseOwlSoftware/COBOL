      *>--- conformance-case
      *> id: pb6329-evaluate-sign-index-data-item-subject
      *> rules: [2002-SR-14.8.12.2-7, 2014-SR-14.9.12.2-7,
      *>    SR-14.9.13.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb6329-evaluate-sign-index-data-item-subject-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR7: each
      *> selection object shall correspond to the selection subject at
      *> the same position. d): the subject followed by
      *> partial-expression-1 shall be a conditional expression. An
      *> index data item followed by POSITIVE is none. The control makes
      *> the item numeric. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6329IX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN.
<<         EVALUATE IDX WHEN POSITIVE DISPLAY "P"
              WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
