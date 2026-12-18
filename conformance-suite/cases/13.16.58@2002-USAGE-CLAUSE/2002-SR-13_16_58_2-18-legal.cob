      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-18-legal
      *> rules: [2002-SR-13.16.58.2-18]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR18 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROTO IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM PROTO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PROTO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP-T TYPEDEF USAGE PROGRAM-POINTER TO PROTO.
       01  PP TYPE PP-T.
       PROCEDURE DIVISION.
           SET PP TO NULL
           IF PP = NULL
               DISPLAY "NULL OK"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           STOP RUN.
       END PROGRAM MAINPGM.
