      *>--- conformance-case
      *> id: evaluate-noninteger-subject-alphanumeric-range-ok
      *> rules: [1985-SR-VI.6.13.3-6, 2002-SR-14.8.12.2-7,
      *>    2014-SR-14.9.12.2-7, SR-14.9.13.3-7]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> evaluate-noninteger-subject-alphanumeric-range: the same
      *> program with the violation removed. 1.5 lies in the range 1
      *> through 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVNIAR-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9V9 VALUE 1.5.
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE N WHEN 1 THRU 3
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE
           STOP RUN.
