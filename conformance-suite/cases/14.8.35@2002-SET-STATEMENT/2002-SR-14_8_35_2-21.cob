      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-21
      *> rules: [2002-SR-14.8.35.2-21]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR21 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROTO IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM PROTO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PROTO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP-T TYPEDEF USAGE PROGRAM-POINTER TO PROTO.
       01 P1 TYPE PP-T.
       01 P2 TYPE PP-T.
       PROCEDURE DIVISION.
           SET P1 TO NULL
           IF P1 = NULL
               DISPLAY "P1 IS NULL"
           ELSE
               DISPLAY "P1 NOT NULL"
           END-IF
           SET P2 TO P1
           IF P2 = NULL
               DISPLAY "P2 IS NULL"
           ELSE
               DISPLAY "P2 NOT NULL"
           END-IF
           IF P1 = P2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
       END PROGRAM MAINP.
