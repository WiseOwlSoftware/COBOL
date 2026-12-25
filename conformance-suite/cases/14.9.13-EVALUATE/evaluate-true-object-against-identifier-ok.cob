      *>--- conformance-case
      *> id: evaluate-true-object-against-identifier-ok
      *> rules: [1985-SR-VI.6.13.3-6, 2002-SR-14.8.12.2-7,
      *>    2014-SR-14.9.12.2-7, SR-14.9.13.3-7]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of evaluate-true-object-against-identifier:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVTRID-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE X = "A" WHEN TRUE
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE
           STOP RUN.
