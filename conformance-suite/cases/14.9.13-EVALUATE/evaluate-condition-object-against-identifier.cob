      *>--- conformance-case
      *> id: evaluate-condition-object-against-identifier
      *> rules: [1985-SR-VI.6.13.3-6, 2002-SR-14.8.12.2-7,
      *>    2014-SR-14.9.12.2-7, SR-14.9.13.3-7, 2002-SR-14.8.12.2-9,
      *>    2014-SR-14.9.12.2-10, SR-14.9.13.3-10]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: evaluate-condition-object-against-identifier-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR7: each
      *> selection object shall correspond to the selection subject at
      *> the same position. b) (§1985:VI.6.13.3 SR6b): a condition as an
      *> object shall correspond to a conditional expression or TRUE or
      *> FALSE. The subject is a data item. The control makes it TRUE.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVCOID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       01 Z PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
<<         EVALUATE N WHEN Z > 1
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE
           STOP RUN.
