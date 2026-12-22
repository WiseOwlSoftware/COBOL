      *>--- conformance-case
      *> id: 2014-SR-13_16_2-10
      *> rules: [2014-SR-13.16.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.16.2 SR10 (Data description entry). A refusal: the
      *> rule forbids line 16 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2168 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FPROTO IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION FPROTO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ERXVALUE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FPROTO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P USAGE FUNCTION-POINTER TO FPROTO VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM ERXVALUE.
