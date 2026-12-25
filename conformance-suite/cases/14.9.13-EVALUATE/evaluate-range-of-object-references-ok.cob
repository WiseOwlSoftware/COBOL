      *>--- conformance-case
      *> id: evaluate-range-of-object-references-ok
      *> rules: [2002-SR-14.8.12.2-4, 2014-SR-14.9.12.2-4,
      *>    SR-14.9.13.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of evaluate-range-of-object-references:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVRGOB-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EVRGOBC-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X VALUE "B".
       01 LO PIC X VALUE "A".
       01 HI PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE S WHEN LO THRU HI
                   DISPLAY "IN"
               WHEN OTHER
                   DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
       END PROGRAM EVRGOB-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. EVRGOBC-C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EVRGOBC-C.
