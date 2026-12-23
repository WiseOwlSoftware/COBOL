      *>--- conformance-case
      *> id: 2014-FMT-13_16_1
      *> rules: [2014-FMT-13.16.1, 2014-FMT-13.18.42.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.16.1 (Data description entry). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFPNG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RFPNGC
           PROPERTY PSET.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO PSET OF RFPNGC
           INVOKE RFPNGC "SHOWIT"
           STOP RUN.
       END PROGRAM RFPNG.
       IDENTIFICATION DIVISION.
       CLASS-ID. RFPNGC.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PSET PIC 9(3) VALUE 22 PROPERTY NO GET.
       PROCEDURE DIVISION.
       METHOD-ID. SHOWIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E PIC 999.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE PSET TO E
           DISPLAY "IN  " E(1:3).
       END METHOD SHOWIT.
       END FACTORY.
       END CLASS RFPNGC.
