      *>--- conformance-case
      *> id: evaluate-partial-expression-forms-no-condition-ok
      *> rules: [2002-SR-14.8.12.2-7, 2014-SR-14.9.12.2-7,
      *>    SR-14.9.13.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of evaluate-partial-expression-forms-no-condition:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVPANC-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X(3) VALUE "123".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE N WHEN ALPHABETIC
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE
           STOP RUN.
