      *>--- conformance-case
      *> id: pb398-evaluate-partial-true-subject-ok
      *> rules: [2002-SR-14.8.12.2-7, 2014-SR-14.9.12.2-7,
      *>    SR-14.9.13.3-7, SR-14.9.13.3-8, SR-14.9.13.3-10,
      *>    2002-SR-14.8.12.2-8, 2014-SR-14.9.12.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb398-evaluate-partial-true-subject:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB398NEG2-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC S9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-N WHEN > 5   DISPLAY "GT5"
               WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
