      *>--- conformance-case
      *> id: evaluate-false-object-against-identifier
      *> rules: [2002-SR-14.8.12.2-7, 2014-SR-14.9.12.2-7,
      *>    SR-14.9.13.3-7, 2002-SR-14.8.12.2-9, 2014-SR-14.9.12.2-10,
      *>    SR-14.9.13.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate-false-object-against-identifier-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 SR7b (§2014:14.9.12.2, §2002:14.8.12.2):
      *> "Condition-2 or the words TRUE or FALSE appearing as a
      *> selection object shall correspond to condition-1 or the words
      *> TRUE or FALSE in the set of selection subjects". The subject is
      *> a data item, a combination that Table 15 leaves blank too
      *> (SR10). The control makes it a condition.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVFAID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
<<         EVALUATE X WHEN FALSE
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE
           STOP RUN.
