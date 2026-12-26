      *>--- conformance-case
      *> id: evaluate-noninteger-subject-alphanumeric-object-ok
      *> rules: [1985-SR-VI.6.13.3-6, 2002-SR-14.8.12.2-7,
      *>    2014-SR-14.9.12.2-7, SR-14.9.13.3-7, 2002-GR-14.8.12.3-3,
      *>    2014-GR-14.9.12.3-3, GR-14.9.13.4-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of evaluate-noninteger-subject-alphanumeric-object:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVNIAN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE N WHEN "A"
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE
           STOP RUN.
