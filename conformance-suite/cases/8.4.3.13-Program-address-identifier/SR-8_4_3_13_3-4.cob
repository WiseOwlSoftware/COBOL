      *>--- conformance-case
      *> id: SR-8_4_3_13_3-4
      *> rules: [SR-8.4.3.13.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.13.3 SR4 (Program-address-identifier). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET PP TO ADDRESS OF PROGRAM "SUBPROG"
           IF PP = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           CALL PP
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       PROCEDURE DIVISION.
           DISPLAY "IN SUBPROG"
           GOBACK.
       END PROGRAM SUBPROG.
