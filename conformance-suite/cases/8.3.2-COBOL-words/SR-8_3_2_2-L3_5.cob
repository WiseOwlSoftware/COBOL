      *>--- conformance-case
      *> id: SR-8_3_2_2-L3_5
      *> rules: [SR-8.3.2.2-L3.5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.2.2 SRL3.5 (COBOL words). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:8.3.2.2 SRL3.5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET PP TO NULL
           SET PP TO ADDRESS OF PROGRAM "SUBPROG"
           IF PP NOT = NULL
               DISPLAY "POINTER SET"
           ELSE
               DISPLAY "POINTER NULL"
           END-IF
           CALL PP
           DISPLAY "BACK IN MAIN"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG AS "SUBPROG".
       PROCEDURE DIVISION.
           DISPLAY "SUBPROG CALLED"
           GOBACK.
       END PROGRAM SUBPROG.
