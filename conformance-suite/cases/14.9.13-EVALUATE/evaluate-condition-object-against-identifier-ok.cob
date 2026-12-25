      *>--- conformance-case
      *> id: evaluate-condition-object-against-identifier-ok
      *> rules: [1985-SR-VI.6.13.3-6, 2002-SR-14.8.12.2-7,
      *>    2014-SR-14.9.12.2-7, SR-14.9.13.3-7]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of evaluate-condition-object-against-identifier:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVCOID-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       01 Z PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE TRUE WHEN Z > 1
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE
           STOP RUN.
