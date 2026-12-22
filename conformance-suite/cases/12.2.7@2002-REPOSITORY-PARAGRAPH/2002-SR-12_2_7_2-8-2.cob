      *>--- conformance-case
      *> id: 2002-SR-12_2_7_2-8-2
      *> rules: [2002-SR-12.2.7.2-8, 2014-SR-12.3.7.2-8]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.7.2 SR8 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1 AS "NOWHERE-EXT".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE I1.
       PROCEDURE DIVISION RETURNING R.
       END METHOD M1.
       END INTERFACE I1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE OBJECT REFERENCE I1.
       PROCEDURE DIVISION.
           SET X TO NULL
           IF X = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINP.
