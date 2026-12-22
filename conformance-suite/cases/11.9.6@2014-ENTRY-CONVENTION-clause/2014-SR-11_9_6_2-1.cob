      *>--- conformance-case
      *> id: 2014-SR-11_9_6_2-1
      *> rules: [2014-SR-11.9.6.2-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.9.6.2 SR1 (ENTRY-CONVENTION clause). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. EC18F IS PROTOTYPE.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION EC18F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EC18P IS PROTOTYPE.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       END PROGRAM EC18P.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. EC18F.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FUNC" TO R.
           GOBACK.
       END FUNCTION EC18F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EC18M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION EC18F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION EC18F TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM EC18M.
