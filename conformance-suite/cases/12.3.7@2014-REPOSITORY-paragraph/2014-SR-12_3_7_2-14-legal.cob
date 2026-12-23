      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-14-legal
      *> rules: [2014-SR-12.3.7.2-14]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.7.2 SR14 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PENTRY1.
       PROCEDURE DIVISION.
           CALL "PMAIN5"
           STOP RUN.
       END PROGRAM PENTRY1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PREAL1.
       PROCEDURE DIVISION.
           DISPLAY "REAL"
           GOBACK.
       END PROGRAM PREAL1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWORD.
       PROCEDURE DIVISION.
           DISPLAY "WORD"
           GOBACK.
       END PROGRAM PWORD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PMAIN5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PWORD AS "PREAL1".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER PIC X.
       PROCEDURE DIVISION.
           CALL PWORD
           STOP RUN.
       END PROGRAM PMAIN5.
