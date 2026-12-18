      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-17
      *> rules: [2002-GR-13.16.58.3-17]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.3 GR17 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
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
       01 PP USAGE PROGRAM-POINTER TO PROTO.
       PROCEDURE DIVISION.
           SET PP TO NULL
           IF PP = NULL
               DISPLAY "NULL OK"
           END-IF
           SET PP TO ADDRESS OF PROGRAM "SUBP"
           IF PP NOT = NULL
               DISPLAY "SET OK"
           END-IF
           CALL PP
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       PROCEDURE DIVISION.
           DISPLAY "IN SUBP"
           EXIT PROGRAM.
       END PROGRAM SUBP.
